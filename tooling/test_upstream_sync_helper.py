#!/usr/bin/env python3
from __future__ import annotations

import json
import pathlib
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


if __name__ == "__main__":
    unittest.main()
