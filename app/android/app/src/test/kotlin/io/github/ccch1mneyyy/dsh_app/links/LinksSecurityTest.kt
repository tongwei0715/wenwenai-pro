package io.github.ccch1mneyyy.dsh_app.links

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class LinksSecurityTest {
    @Test fun rejectsFileSchemeAndOwnContentProviders() {
        assertFalse(LinksPlugin.isExternalContentUri("file", null, "cn.wenwenai.pro"))
        assertFalse(LinksPlugin.isExternalContentUri("FILE", "", "cn.wenwenai.pro"))
        assertFalse(LinksPlugin.isExternalContentUri("content", "cn.wenwenai.pro", "cn.wenwenai.pro"))
        assertFalse(LinksPlugin.isExternalContentUri("content", "cn.wenwenai.pro.files", "cn.wenwenai.pro"))
        assertFalse(LinksPlugin.isExternalContentUri("content", "com.other;cn.wenwenai.pro.documents", "cn.wenwenai.pro"))
        assertFalse(LinksPlugin.isExternalContentUri("content", null, "cn.wenwenai.pro"))
        assertTrue(LinksPlugin.isExternalContentUri("content", "com.android.providers.downloads.documents", "cn.wenwenai.pro"))
        assertTrue(LinksPlugin.isExternalContentUri("CONTENT", "cn.wenwenai.pro.extra_unrelated_pkg", "cn.wenwenai.pro") == false)
    }

    @Test fun normalizesExternalSchemesCaseInsensitively() {
        assertEquals("dshgo://open/chat", LinksPlugin.normalizeIncomingLink("wenwenpro://open/chat"))
        assertEquals("dshgo://open/chat", LinksPlugin.normalizeIncomingLink("WENWENPRO://open/chat"))
        assertEquals("dshgo://open/chat", LinksPlugin.normalizeIncomingLink("WenWen://open/chat"))
        assertEquals("https://wenwenai.cn/f#v1", LinksPlugin.normalizeIncomingLink("https://wenwenai.cn/f#v1"))
    }
}
