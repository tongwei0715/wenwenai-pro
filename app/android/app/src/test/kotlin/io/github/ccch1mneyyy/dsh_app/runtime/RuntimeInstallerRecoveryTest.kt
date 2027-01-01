package io.github.ccch1mneyyy.dsh_app.runtime

import android.content.ContextWrapper
import java.io.File
import java.io.IOException
import java.io.InputStream
import java.nio.file.Files
import java.security.MessageDigest
import org.json.JSONObject
import org.junit.After
import org.junit.Assert.*
import org.junit.Test

class RuntimeInstallerRecoveryTest {
    private val files = Files.createTempDirectory("installer-recovery").toFile()
    private val base = File(files, "runtime")
    private val directories = setOf("opt/dsh", "opt/node", "opt/dsh-go", "etc/dsh-app", "usr/local/lib/node_modules/pnpm")
    private val spec = EngineUpgradeSpec("a".repeat(64), "24.04.5", ENGINE_PATHS)
    private class SpaceCheckReached : AssertionError("archive-space reservation reached")
    private val spaceCheck = SpaceCheckReached()
    // Observe the real installer's archive reservation without pretending to fill a disk.
    private val spaceFiles = object : File(files.path) {
        override fun getUsableSpace(): Long = throw spaceCheck
    }
    private val context = object : ContextWrapper(null) {
        override fun getFilesDir(): File = spaceFiles
    }

    @After fun cleanup() { files.deleteRecursively() }

    private fun write(path: String, text: String) {
        val file = File(base, path)
        file.parentFile!!.mkdirs()
        file.writeText(text)
    }

    private fun tree(name: String, version: String) {
        for (path in ENGINE_PATHS) {
            write("$name/$path" + if (path in directories) "/version" else "", version)
        }
    }

    private fun installed(version: String) {
        base.deleteRecursively()
        tree("rootfs", version)
        write("rootfs.version", version)
        write("rootfs/root/workspace/notes.txt", "user notes")
    }

    private fun interruptUpgrade(version: String, step: String) {
        tree("staging", version)
        val interrupted = IOException("interrupted at $step")
        assertSame(interrupted, assertThrows(IOException::class.java) {
            EngineUpgrade(base, sync = {}, afterStep = { if (it == step) throw interrupted })
                .activate(version, spec)
        })
    }

    private fun installer(version: String) = RuntimeInstaller(context, RuntimeManifest(
        runtimeVersion = version, abi = "arm64-v8a",
        archives = listOf(RuntimeArchive("engine-arm64-v8a.tar.xz", 1, null, 1024)),
        dshVersion = "0.2.2-rc.1", nodeVersion = "24.22.1",
        launchArgv = emptyList(), launchEnv = emptyMap(), raw = JSONObject(),
    ), onLog = {}, sync = {})

    private fun expectArchiveReservation(version: String) {
        assertSame(spaceCheck, assertThrows(SpaceCheckReached::class.java) {
            installer(version).install { _, _ -> }
        })
    }

    @Test fun incompleteLegacySwapBlocksBeforeDiscardingStagingOrReadingAnotherArchive() {
        installed("old")
        write("staging/opt/dsh/version", "extracted")
        write("home.carry/workspace/notes.txt", "carried notes")
        repeat(2) {
            val failure = assertThrows(RuntimeUpgradeBlocked::class.java) {
                installer("new").install { _, _ -> fail("must not start extraction") }
            }
            assertEquals("runtime_upgrade_blocked:legacy_interrupted", failure.message)
            assertEquals("extracted", File(base, "staging/opt/dsh/version").readText())
            assertEquals("carried notes", File(base, "home.carry/workspace/notes.txt").readText())
            assertEquals("user notes", File(base, "rootfs/root/workspace/notes.txt").readText())
        }
    }

    @Test fun committedLegacySwapReservesSpaceWithoutDeletingTheRetiredTreeDuringPreflight() {
        installed("old")
        write("rootfs/etc/dsh-app/runtime.json", JSONObject().put("runtimeVersion", "old").toString())
        write("rootfs.old/usr/bin/retired-tool", "retired user tool")
        expectArchiveReservation("new")
        assertEquals("retired user tool", File(base, "rootfs.old/usr/bin/retired-tool").readText())
    }

    @Test fun aPublishedJournalForThisApkFinishesWithoutReservingAnotherArchive() {
        for (step in listOf("journal", "marker")) {
            installed("old")
            interruptUpgrade("new", step)
            val installer = installer("new")
            assertFalse(installer.isCurrent())
            installer.install { _, _ -> }
            assertTrue(installer.isCurrent())
            assertEquals("new", File(base, "rootfs/opt/dsh/version").readText())
            assertEquals("user notes", File(base, "rootfs/root/workspace/notes.txt").readText())
            for (path in listOf("engine.upgrade", "engine.done", "staging")) {
                assertFalse("leftover $path after $step", File(base, path).exists())
            }
        }
    }

    @Test fun sameVersionRepairWithoutAJournalStillReservesAnArchive() {
        installed("new")
        expectArchiveReservation("new")
    }

    @Test fun unpublishedPreparationDoesNotSkipSameVersionRepair() {
        installed("new")
        interruptUpgrade("new", "prepared")
        expectArchiveReservation("new")
    }

    @Test fun aJournalFromAnEarlierApkStillNeedsTheCurrentArchive() {
        installed("old")
        interruptUpgrade("previous", "journal")
        expectArchiveReservation("new")
        assertEquals("previous", File(base, "rootfs.version").readText())
        assertFalse(File(base, "engine.upgrade").exists())
    }

    @Test fun sha256OfStreamHandlesPartialReadsAndHighBitBytes() {
        val payload = ByteArray(73_000) { i ->
            when (i % 6) {
                0 -> 0x00.toByte()
                1 -> 0x7f.toByte()
                2 -> 0x80.toByte()
                3 -> 0xcb.toByte()
                4 -> 0xfd.toByte()
                else -> (i * 31 and 0xff).toByte()
            }
        }
        val expectedHex = MessageDigest.getInstance("SHA-256").digest(payload)
            .joinToString("") { "%02x".format(it) }
        val chunked = object : InputStream() {
            private var pos = 0
            private var emittedZero = false
            override fun read(): Int = if (pos < payload.size) payload[pos++].toInt() and 0xff else -1
            override fun read(b: ByteArray, off: Int, len: Int): Int {
                if (len == 0) return 0
                if (pos >= payload.size) return -1
                if (!emittedZero) {
                    emittedZero = true
                    return 0
                }
                val n = minOf(len, 1021, payload.size - pos)
                System.arraycopy(payload, pos, b, off, n)
                pos += n
                return n
            }
        }
        val (actualHex, hashedBytes) = chunked.use(::sha256OfStream)
        assertEquals(payload.size.toLong(), hashedBytes)
        assertEquals(expectedHex, actualHex)
    }
}
