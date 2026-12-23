#!/usr/bin/env python3
from __future__ import annotations

import contextlib
import io
import json
import pathlib
import subprocess
import sys
import tempfile
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import upstream_sync_helper as helper


class UpstreamSyncHelperTest(unittest.TestCase):
    def test_monotonic_pro_version(self) -> None:
        self.assertEqual(helper.compute_next_pro_version("2.1.2", "v2.1.1"), "2.1.3")
        self.assertEqual(helper.compute_next_pro_version("2.1.2", "v2.1.2"), "2.1.3")
        self.assertEqual(helper.compute_next_pro_version("2.1.3", "v2.2.0"), "2.2.0")
        self.assertEqual(helper.compute_next_pro_version("2.1.3", "v2.1.4"), "2.1.4")
        self.assertLess(helper.compare_semver("2.1.1-rc.1", "2.1.1"), 0)
        self.assertLess(helper.compare_semver("2.1.1-alpha.1", "2.1.1-alpha.2"), 0)
        self.assertGreater(helper.compare_semver("2.1.1", "2.1.1-rc.1"), 0)

    def test_scrub_preserves_icu_placeholders_and_handles_cjk_particles(self) -> None:
        zh = helper.scrub_text(
            "欢迎来到 DSH Go，访问 dsh.r2049.cn 或 ccch1mneyyy/dsh-go，共 {dshCount} 条来自 Muse 与 Deepy。",
            zh=True,
        )
        self.assertIn("{dshCount}", zh)
        self.assertIn("问问Ai Pro", zh)
        self.assertIn("wenwenai.cn", zh)
        self.assertIn("tongwei0715/wenwenai-pro", zh)
        self.assertNotIn("DSH", zh)
        self.assertNotIn("Muse", zh)
        self.assertNotIn("Deepy", zh)

        en = helper.scrub_text(
            "Welcome to DSH Go! {dshCount, plural, =1{1 message on DSH} other{{dshCount} messages on DSH Remote}}",
            zh=False,
        )
        self.assertIn("{dshCount}", en)
        self.assertIn("WenWenAi Pro", en)
        self.assertIn("WenWen Remote", en)
        self.assertNotRegex(en, r"(?<![A-Za-z0-9_])DSH(?![A-Za-z0-9_])")

        ko = helper.scrub_text("DSH Go가 종료되면 DSH에 다시 물어보고 chimneys.ai를 확인하세요", zh=False)
        self.assertIn("WenWenAi Pro가", ko)
        self.assertIn("WenWenAi에", ko)
        self.assertIn("wenwenai.cn를", ko)
        self.assertNotIn("DSH", ko)
        self.assertNotIn("chimneys.ai", ko)

        ja = helper.scrub_text("スマホ後にDSH Goへ戻りDeepSeek Harnessを確認", zh=False)
        self.assertIn("WenWenAi Proへ", ja)
        self.assertIn("Wenwen.ai Agent Engine", ja)
        self.assertNotIn("DSH", ja)

    def test_desensitize_backfills_six_locales_and_scrubs_ios_xml_ohos(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            parts = root / "app/lib/l10n/parts"
            parts.mkdir(parents=True)
            (root / "app/tool").mkdir(parents=True)
            (root / "app/tool/l10n_merge.py").write_text(
                "LANGS = ('zh', 'en', 'ja', 'ru', 'es', 'ko')\n",
                encoding="utf-8",
            )
            (parts / "wenwen_en.arb").write_text(
                json.dumps({"wenwenBrandShort": "WenWenAi", "greeting": "Hello"}, indent=2) + "\n",
                encoding="utf-8",
            )
            (parts / "chat_ja.arb").write_text(
                json.dumps({"chatAppTitle": "DSH Goチャット {dshVer}"}, ensure_ascii=False, indent=2) + "\n",
                encoding="utf-8",
            )
            xml_ko = root / "app/android/app/src/main/res/values-ko"
            xml_ko.mkdir(parents=True)
            (xml_ko / "plurals.xml").write_text(
                '<resources><plurals name="p"><item quantity="other">DSH에서 %d자</item></plurals></resources>\n',
                encoding="utf-8",
            )
            ios_ko = root / "app/ios/Runner/ko.lproj"
            ios_ko.mkdir(parents=True)
            (ios_ko / "Localizable.strings").write_text(
                '"Wenwen.ai is working" = "Wenwen.ai Go가 작업 중입니다";\n'
                '"Ask Wenwen.ai" = "DSH Go에 물어보기";\n',
                encoding="utf-8",
            )
            ohos_ko = root / "app/ohos/entry/src/main/resources/ko_KR/element"
            ohos_ko.mkdir(parents=True)
            (ohos_ko / "string.json").write_text(
                json.dumps({"string": [{"name": "EntryAbility_label", "value": "DSH Go"}, {"name": "companion_widget_name", "value": "고래 소녀"}]}, ensure_ascii=False) + "\n",
                encoding="utf-8",
            )

            stats = helper.desensitize_l10n(root)
            self.assertEqual(stats["arb_created"], 4)
            self.assertEqual(stats["arb_updated"], 1)
            self.assertEqual(stats["xml_updated"], 1)
            self.assertEqual(stats["ios_updated"], 1)
            self.assertEqual(stats["ohos_updated"], 1)
            for lang in ("ja", "ru", "es", "ko"):
                self.assertTrue((parts / f"wenwen_{lang}.arb").is_file())
            chat_ja = json.loads((parts / "chat_ja.arb").read_text(encoding="utf-8"))
            self.assertEqual(chat_ja["chatAppTitle"], "WenWenAi Proチャット {dshVer}")

            strings_ko = (ios_ko / "Localizable.strings").read_text(encoding="utf-8")
            self.assertIn('"Wenwen.ai is working" = "Wenwen.ai가 작업 중입니다";', strings_ko)
            self.assertIn('"Ask Wenwen.ai" = "Wenwen.ai에 물어보기";', strings_ko)
            self.assertIn("WenWenAi에서", (xml_ko / "plurals.xml").read_text(encoding="utf-8"))
            ohos_data = json.loads((ohos_ko / "string.json").read_text(encoding="utf-8"))
            self.assertEqual(ohos_data["string"][0]["value"], "Wenwen.ai")
            self.assertEqual(ohos_data["string"][1]["value"], "WenWen")

    def test_apply_merge_resets_index_and_strips_upstream_only_files(self) -> None:
        def _run_git(repo: pathlib.Path, *args: str) -> None:
            subprocess.run(["git", "-C", str(repo), *args], check=True, capture_output=True, text=True)

        with tempfile.TemporaryDirectory() as tmp:
            base = pathlib.Path(tmp)
            up = base / "up"
            pro = base / "pro"
            up.mkdir()
            pro.mkdir()

            for repo in (up, pro):
                _run_git(repo, "init", "-b", "main")
                _run_git(repo, "config", "user.name", "Test User")
                _run_git(repo, "config", "user.email", "test@example.com")

            # Upstream v1.0.0 base
            (up / "shared.txt").write_text("line1\n", encoding="utf-8")
            (up / "README.md").write_text("Upstream v1.0.0 README\n", encoding="utf-8")
            (up / "CONTRIBUTING.md").write_text("See [README](README.zh.md)\n", encoding="utf-8")
            (up / "CONTRIBUTING.en.md").write_text("See [README](README.zh.md)\n", encoding="utf-8")
            _run_git(up, "add", ".")
            _run_git(up, "commit", "-m", "v1.0.0")
            _run_git(up, "tag", "v1.0.0")

            # Upstream v1.1.0 with conflicting edits, new file, and upstream-only README/workflows
            (up / "shared.txt").write_text("upstream-v1.1.0\n", encoding="utf-8")
            (up / "README.md").write_text("Upstream v1.1.0 README\n", encoding="utf-8")
            (up / "new_from_upstream.txt").write_text("hello\n", encoding="utf-8")
            (up / "README.ja.md").write_text("jp\n", encoding="utf-8")
            wf = up / ".github/workflows"
            wf.mkdir(parents=True)
            (wf / "desktop-linux.yml").write_text("name: linux\n", encoding="utf-8")
            (wf / "desktop-macos.yml").write_text("name: macos\n", encoding="utf-8")
            _run_git(up, "add", ".")
            _run_git(up, "commit", "-m", "v1.1.0")
            _run_git(up, "tag", "v1.1.0")

            # Pro repo diverging on shared.txt and owning README.md (plus pre-existing tracked workflow)
            (pro / "shared.txt").write_text("pro-custom\n", encoding="utf-8")
            (pro / "README.md").write_text("Pro README\n", encoding="utf-8")
            (pro / "CONTRIBUTING.md").write_text("See [README](README.zh.md)\n", encoding="utf-8")
            (pro / "CONTRIBUTING.en.md").write_text("See [README](README.zh.md)\n", encoding="utf-8")
            pro_wf = pro / ".github/workflows"
            pro_wf.mkdir(parents=True)
            (pro_wf / "desktop-linux.yml").write_text("old linux\n", encoding="utf-8")
            _run_git(pro, "add", ".")
            _run_git(pro, "commit", "-m", "pro head")
            _run_git(pro, "remote", "add", "upstream", str(up))

            buf = io.StringIO()
            with contextlib.redirect_stdout(buf):
                rc = helper.apply_merge(pro, "v1.0.0", "v1.1.0")

            self.assertEqual(rc, 0)
            payload = json.loads(buf.getvalue())
            self.assertIn("shared.txt", payload["remaining_conflict_markers"])
            self.assertIn("<<<<<<<", (pro / "shared.txt").read_text(encoding="utf-8"))
            cached = subprocess.run(
                ["git", "-C", str(pro), "diff", "--cached", "--name-only"],
                capture_output=True,
                text=True,
                check=True,
            ).stdout.strip()
            self.assertEqual(cached, "")
            unmerged = subprocess.run(
                ["git", "-C", str(pro), "ls-files", "-u"],
                capture_output=True,
                text=True,
                check=True,
            ).stdout.strip()
            self.assertEqual(unmerged, "")
            self.assertTrue((pro / "new_from_upstream.txt").is_file())
            self.assertEqual((pro / "README.md").read_text(encoding="utf-8"), "Pro README\n")
            self.assertFalse((pro / "README.ja.md").exists())
            self.assertFalse((pro / ".github/workflows/desktop-linux.yml").exists())
            self.assertFalse((pro / ".github/workflows/desktop-macos.yml").exists())
            self.assertIn("(README.md)", (pro / "CONTRIBUTING.md").read_text(encoding="utf-8"))
            self.assertIn("(README.en.md)", (pro / "CONTRIBUTING.en.md").read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
