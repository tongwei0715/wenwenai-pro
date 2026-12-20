#!/usr/bin/env python3
from __future__ import annotations

import pathlib
import tempfile
import unittest

import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import check_brand_hygiene as hygiene


def _write(root: pathlib.Path, rel: str, content: str) -> None:
    target = root / rel
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(content, encoding="utf-8")


def _seed_minimal_clean_repo(root: pathlib.Path) -> None:
    _write(
        root,
        "app/android/app/build.gradle.kts",
        'applicationId = "cn.wenwenai.pro"\nelse -> "问问Ai Pro"\n',
    )
    _write(
        root,
        "app/android/app/src/main/AndroidManifest.xml",
        '<application android:label="问问Ai Pro"><data android:scheme="wenwenpro" /></application>\n',
    )
    _write(
        root,
        "app/lib/state/app_info.dart",
        "static const name = '问问Ai Pro';\nstatic const wordmark = '问问Ai Pro';\n",
    )
    _write(
        root,
        "app/lib/update/update_config.dart",
        "const updateRepo = 'tongwei0715/wenwenai-pro';\n"
        "const updateMirrorOrigin = '';\n"
        "const updateDownloadOrigin = '';\n",
    )
    _write(root, "app/lib/ui/plugins/islands/island_gate.dart", "const x = '/dsh-go/v1/inventory';\n")
    _write(root, "app/lib/ui/chat/dsh_ui/dsh_ui_plugin.dart", "const x = 'dsh-go/view';\n")
    _write(root, "app/lib/ui/plugins/native/chat_plugins_sheet.dart", "const x = 'dsh-go:plugins';\n")
    _write(
        root,
        "app/lib/ui_config/ui_skill.dart",
        "const a = '# dsh-go:managed';\n"
        "const b = 'contract-review-pro';\n"
        "const c = 'official-document';\n"
        "const d = 'web-design-studio';\n"
        "const e = 'wenwen-self-evolve';\n",
    )
    _write(
        root,
        "app/android/app/src/main/kotlin/io/github/ccch1mneyyy/dsh_app/runtime/ManagedSkillInstaller.kt",
        'val s = setOf("contract-review-pro", "official-document", "web-design-studio", "wenwen-self-evolve")\n',
    )
    _write(
        root,
        "app/ios/Runner/EngineSkills.swift",
        'let s = ["contract-review-pro", "official-document", "web-design-studio", "wenwen-self-evolve"]\n',
    )
    _write(
        root,
        "app/ohos/entry/src/main/ets/runtime/ManagedSkillCore.ets",
        "const s = ['contract-review-pro', 'official-document', 'web-design-studio', 'wenwen-self-evolve'];\n",
    )
    _write(
        root,
        "app/lib/state/features_state.dart",
        "Future<List<AgentPresetInfo>?> fn(client) async => newChatPresets(await client.listAgentPresets());\n",
    )
    _write(
        root,
        "app/lib/state/engine_settings_state.dart",
        "final ok = !hiddenNewChatPresets.contains('standard');\n",
    )
    _write(
        root,
        "app/lib/share_code/profile_export.dart",
        "final ok = !hiddenNewChatPresets.contains('standard');\n",
    )


class BrandHygieneTest(unittest.TestCase):
    def test_real_repo_passes(self) -> None:
        self.assertEqual(hygiene.check_repo(hygiene.ROOT), [])

    def test_catches_injected_leaks_and_missing_pro_id(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            _seed_minimal_clean_repo(root)
            _write(
                root,
                "app/android/app/build.gradle.kts",
                'applicationId = "cn.wenwenai.app"\nelse -> "问问Ai"\n',
            )
            _write(root, "app/lib/l10n/parts/bad_zh.arb", '{"badKey": "欢迎使用 DSH Go", "botsPetFadeIdleHint": "宠物和伙伴会淡一些"}\n')
            _write(root, "app/lib/l10n/parts/bad_ko.arb", '{"badKo": "WenWenAi Go에 물어보세요", "badDomain": "chimneys.ai를 열기"}\n')
            _write(root, "app/lib/l10n/parts/bad_muse_zh.arb", '{"badMuse": "这只Muse很可爱"}\n')
            _write(root, "app/lib/l10n/parts/search_ja.arb", '{"searchKwSlimMode": "シンプル,タバーン"}\n')
            _write(root, "app/android/app/src/main/res/values-ko/plurals.xml", '<resources><plurals name="p"><item quantity="other">DSH에 물어보기</item></plurals></resources>\n')
            _write(root, "app/ios/Runner/ko.lproj/InfoPlist.strings", '"NSCameraUsageDescription" = "DSH에 보내기";\n')
            _write(root, "app/ohos/entry/src/main/resources/ja_JP/element/string.json", '{"string":[{"name":"EntryAbility_label","value":"DSH Go"}]}\n')
            _write(root, "app/lib/ui/bad_widget.dart", "const label = 'DSH Go';\nconst url = 'dsh.r2049.cn';\n")
            _write(
                root,
                "app/lib/ui/chat/composer.dart",
                "final holdTarget = true;\nWidget a = VoicePressTarget();\nWidget b = VoicePressTarget();\n",
            )

            errors = hygiene.check_repo(root)
            joined = "\n".join(errors)
            self.assertIn("cn.wenwenai.pro", joined)
            self.assertIn("bad_zh.arb [badKey]", joined)
            self.assertIn("bad_zh.arb [botsPetFadeIdleHint]", joined)
            self.assertIn("bad_ko.arb [badKo]", joined)
            self.assertIn("bad_ko.arb [badDomain]", joined)
            self.assertIn("bad_muse_zh.arb [badMuse]", joined)
            self.assertIn("search_ja.arb [searchKwSlimMode]", joined)
            self.assertIn("values-ko/plurals.xml [p]", joined)
            self.assertIn("ko.lproj/InfoPlist.strings [NSCameraUsageDescription]", joined)
            self.assertIn("ja_JP/element/string.json [EntryAbility_label]", joined)
            self.assertIn("bad_widget.dart", joined)
            self.assertIn("dsh.r2049.cn", joined)
            self.assertIn("composer.dart", joined)

    def test_composer_guard_checks_field_block_and_ignores_comments(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            _seed_minimal_clean_repo(root)
            _write(
                root,
                "app/lib/ui/chat/composer.dart",
                "// removed holdTarget and VoicePressTarget( around TextField\n"
                "final thresholdTarget = true;\n"
                "final field = TextField();\n"
                "if (fullscreen) {}\n"
                "final mic = VoicePressTarget();\n",
            )
            self.assertEqual(hygiene.check_repo(root), [])

            _write(
                root,
                "app/lib/ui/chat/composer.dart",
                "final field = VoicePressTarget(child: TextField());\n"
                "if (fullscreen) {}\n",
            )
            self.assertIn("composer.dart", "\n".join(hygiene.check_repo(root)))


if __name__ == "__main__":
    unittest.main()
