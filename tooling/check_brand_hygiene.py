#!/usr/bin/env python3
"""Check WenWenAi Pro brand hygiene, isolation, and upstream protocol redlines.

Usage:
    python3 tooling/check_brand_hygiene.py
"""
from __future__ import annotations

import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

ARB_ALLOWED_ENV_KEYS = {"shellSkillInstallDirectory"}
NON_COMPANION_ARB_KEYS = frozenset({
    "speechBackdropHint",
    "speechBackdropHintChange",
    "botsPetFadeIdleHint",
    "workshopInstalledEmptyMessage",
    "workshopMineEmptyMessage",
})
NO_RETIRED_KW_ARB_KEYS = frozenset({
    "searchKwPets",
    "searchKwPetOverlayShows",
    "searchKwWorkshop",
    "searchKwSlimMode",
    "harmonyKwPets",
})
RETIRED_KW_LEAK_RE = re.compile(
    r"伙伴|酒馆|鲸屿|\b(?:companion|tavern)\b|whale\s*island|"
    r"compañer|taberna|ballena|クジラ|コンパニオン|タバーン|고래|컴패니언|태번|작은 고래|кит|компаньон|таверна",
    re.IGNORECASE,
)

_AB = r"(?<![A-Za-z0-9_])"
_AE = r"(?![A-Za-z0-9_])"

ARB_LEAK_RE = re.compile(
    rf"{_AB}DSH{_AE}|WenWenAi\s+(?:Go|Remote|Web)|Wenwen\.ai\s+Go|"
    rf"DeepSeek\s+Harness|dsh-go|dshfind|dsh\.r2049\.cn|ccch1mneyyy|ccchimneyyy|liguobao|"
    rf"go\.dshtui\.com|chimneys\.ai(?![A-Za-z0-9_.-])|Deepy|小鲸鱼|鲸娘|小粉鱼|Pink fish|"
    rf"[Ee]sta ballenita|Chica ballena|Pez rosa|このクジラ|クジラ娘|クジラちゃん|ピンクの魚|"
    rf"고래 소녀|분홍 물고기|작은 고래|Девушка-кит|Девочка-кит|Розовая рыбка|[Кк]итён(?:ок|ка|ку|ком|ке)|"
    rf"(?<![A-Za-z])Muse(?![A-Za-z])"
)
XML_LEAK_RE = re.compile(
    rf"{_AB}DSH{_AE}|WenWenAi\s+Go|Wenwen\.ai\s+Go|DeepSeek\s+Harness|dsh-go|dshfind|"
    rf"dsh\.r2049\.cn|ccch1mneyyy|Deepy|小鲸鱼|鲸娘|小粉鱼|"
    rf"Chica ballena|クジラちゃん|고래 소녀|Девочка-кит|Китёнок|(?<![A-Za-z])Muse(?![A-Za-z])"
)
IOS_LEAK_RE = re.compile(
    rf"{_AB}DSH{_AE}|Wenwen\.ai\s+Go|WenWenAi\s+Go|DeepSeek\s+Harness|dsh-go|dsh\.r2049\.cn|ccch1mneyyy|Deepy|(?<![A-Za-z])Muse(?![A-Za-z])"
)
OHOS_LEAK_RE = re.compile(
    rf"{_AB}DSH{_AE}|WenWenAi\s+Go|Wenwen\.ai\s+Go|DeepSeek\s+Harness|dshfind|ccch1mneyyy|Deepy|"
    rf"Chica ballena|クジラちゃん|고래 소녀|Девочка-кит|Китёнок|(?<![A-Za-z])Muse(?![A-Za-z])"
)
GUIDE_LEAK_RE = re.compile(
    r"\bDSH\b|dsh-go|dshfind|dsh\.r2049\.cn|ccch1mneyyy|liguobao|Deepy|"
    r"小鲸鱼|鲸娘|小粉鱼|水墨黑|\bor Ink\.|(?<![A-Za-z])Muse(?![A-Za-z])"
)
UI_LEAK_RE = re.compile(
    r"\bDSH Go\b|\bDSH Remote\b|\bDSH Run\b|(?<![A-Za-z0-9_])DSH(?![A-Za-z0-9_])|"
    r"dsh_whale_island_|dshfind|dsh\.r2049\.cn|chimneys\.ai|ccch1mneyyy|liguobao"
)

UI_ALLOWED_EXACT = {
    "/dsh-go/v1/inventory",
    "dsh-go/view",
    "dsh-go:plugins",
    "dsh-go-schedule-authorization-",
    "dsh-go/",
    "dsh-go profile",
    "DSH exited unexpectedly",
}
UI_ALLOWED_SUBSTR = ("dsh-go-tab=",)

DART_SINGLE_STRING_RE = re.compile(
    r"(?<![r'])'(?:\\.|[^'\\])*'|(?<![r\"])\"(?:\\.|[^\"\\])*\""
)


def _require_contains(
    root: Path, rel: str, needles: tuple[str, ...], errors: list[str]
) -> None:
    path = root / rel
    if not path.is_file():
        errors.append(f"missing required file: {rel}")
        return
    text = path.read_text(encoding="utf-8")
    for needle in needles:
        if needle not in text:
            errors.append(f"{rel}: missing required token {needle!r}")


def _check_identity_and_redlines(root: Path, errors: list[str]) -> None:
    _require_contains(
        root,
        "app/android/app/build.gradle.kts",
        ('applicationId = "cn.wenwenai.pro"', 'else -> "问问Ai Pro"'),
        errors,
    )
    _require_contains(
        root,
        "app/android/app/src/main/AndroidManifest.xml",
        ('android:label="问问Ai Pro"', '<data android:scheme="wenwenpro" />'),
        errors,
    )
    _require_contains(
        root,
        "app/lib/state/app_info.dart",
        ("static const name = '问问Ai Pro';", "static const wordmark = '问问Ai Pro';"),
        errors,
    )
    app_info = root / "app/lib/state/app_info.dart"
    if app_info.is_file():
        txt = app_info.read_text(encoding="utf-8")
        for bad in ("ccch1mneyyy", "ccchimneyyy", "liguobao"):
            if bad in txt:
                errors.append(f"app/lib/state/app_info.dart: upstream author leak {bad!r}")

    _require_contains(
        root,
        "app/lib/update/update_config.dart",
        (
            "const updateRepo = 'tongwei0715/wenwenai-pro';",
            "const updateDownloadOrigin = '';",
            "const updateMirrorOrigin = '';",
        ),
        errors,
    )
    _require_contains(
        root, "app/lib/ui/plugins/islands/island_gate.dart", ("'/dsh-go/v1/inventory'",), errors
    )
    _require_contains(
        root, "app/lib/ui/chat/dsh_ui/dsh_ui_plugin.dart", ("'dsh-go/view'",), errors
    )
    _require_contains(
        root, "app/lib/ui/plugins/native/chat_plugins_sheet.dart", ("'dsh-go:plugins'",), errors
    )
    _require_contains(
        root,
        "app/lib/ui_config/ui_skill.dart",
        (
            "'# dsh-go:managed'",
            "'contract-review-pro'",
            "'official-document'",
            "'web-design-studio'",
            "'wenwen-self-evolve'",
        ),
        errors,
    )
    _require_contains(
        root,
        "app/android/app/src/main/kotlin/io/github/ccch1mneyyy/dsh_app/runtime/ManagedSkillInstaller.kt",
        (
            '"contract-review-pro"',
            '"official-document"',
            '"web-design-studio"',
            '"wenwen-self-evolve"',
        ),
        errors,
    )
    _require_contains(
        root,
        "app/ios/Runner/EngineSkills.swift",
        (
            '"contract-review-pro"',
            '"official-document"',
            '"web-design-studio"',
            '"wenwen-self-evolve"',
        ),
        errors,
    )
    _require_contains(
        root,
        "app/ohos/entry/src/main/ets/runtime/ManagedSkillCore.ets",
        (
            "'contract-review-pro'",
            "'official-document'",
            "'web-design-studio'",
            "'wenwen-self-evolve'",
        ),
        errors,
    )
    _require_contains(
        root,
        "app/lib/state/features_state.dart",
        ("newChatPresets(await client.listAgentPresets())",),
        errors,
    )
    _require_contains(
        root,
        "app/lib/state/engine_settings_state.dart",
        ("!hiddenNewChatPresets.contains(",),
        errors,
    )
    _require_contains(
        root,
        "app/lib/share_code/profile_export.dart",
        ("hiddenNewChatPresets.contains(",),
        errors,
    )
    composer = root / "app/lib/ui/chat/composer.dart"
    if composer.is_file():
        body = _strip_dart_comments(composer.read_text(encoding="utf-8"))
        field_match = re.search(r"\bfinal field\s*=.*?\bif \(fullscreen\)", body, re.DOTALL)
        wrapped_field = bool(field_match and "VoicePressTarget(" in field_match.group(0))
        if re.search(r"\bholdTarget\b", body) or body.count("VoicePressTarget(") > 1 or wrapped_field:
            errors.append(
                "app/lib/ui/chat/composer.dart: VoicePressTarget must not wrap TextField (blocks long-press paste)"
            )


def _check_arb(root: Path, errors: list[str]) -> None:
    parts_dir = root / "app/lib/l10n/parts"
    if not parts_dir.is_dir():
        return
    for path in sorted(parts_dir.glob("*.arb")):
        if path.name.startswith("._"):
            continue
        data = json.loads(path.read_text(encoding="utf-8"))
        for key, value in data.items():
            if key.startswith("@") or not isinstance(value, str):
                continue
            if key in ARB_ALLOWED_ENV_KEYS:
                continue
            rel = path.relative_to(root)
            match = ARB_LEAK_RE.search(value)
            if match:
                errors.append(f"{rel} [{key}]: brand leak {match.group(0)!r} in {value!r}")
            if key in NON_COMPANION_ARB_KEYS:
                if path.name.endswith("_zh.arb") and "伙伴" in value:
                    errors.append(f"{rel} [{key}]: companion leak '伙伴' in {value!r}")
                elif path.name.endswith("_en.arb") and re.search(r"\bcompanion\b", value, re.IGNORECASE):
                    errors.append(f"{rel} [{key}]: companion leak 'companion' in {value!r}")
            if key in NO_RETIRED_KW_ARB_KEYS:
                kw_match = RETIRED_KW_LEAK_RE.search(value)
                if kw_match:
                    errors.append(f"{rel} [{key}]: retired feature keyword {kw_match.group(0)!r} in {value!r}")


def _check_android_res(root: Path, errors: list[str]) -> None:
    res_dir = root / "app/android/app/src/main/res"
    if not res_dir.is_dir():
        return
    for values_dir in sorted(res_dir.glob("values*")):
        if not values_dir.is_dir():
            continue
        for xml_path in sorted(values_dir.glob("*.xml")):
            if xml_path.name.startswith("._"):
                continue
            tree = ET.parse(xml_path)
            for node in tree.getroot():
                if node.tag not in ("string", "plurals", "string-array"):
                    continue
                text = "".join(node.itertext())
                match = XML_LEAK_RE.search(text)
                if match:
                    rel = xml_path.relative_to(root)
                    name = node.attrib.get("name", "?")
                    errors.append(f"{rel} [{name}]: brand leak {match.group(0)!r}")


def _check_ios_strings(root: Path, errors: list[str]) -> None:
    runner_dir = root / "app/ios/Runner"
    if not runner_dir.is_dir():
        return
    strings_line = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
    en_keys: set[str] | None = None
    lproj_keys: dict[str, set[str]] = {}
    for lproj in sorted(runner_dir.glob("*.lproj")):
        loc_keys: set[str] = set()
        for s_path in sorted(lproj.glob("*.strings")):
            if s_path.name.startswith("._"):
                continue
            rel = s_path.relative_to(root)
            for line in s_path.read_text(encoding="utf-8").splitlines():
                m = strings_line.match(line)
                if not m:
                    continue
                lhs, rhs = m.groups()
                if s_path.name == "Localizable.strings":
                    loc_keys.add(lhs)
                match = IOS_LEAK_RE.search(rhs)
                if match:
                    errors.append(f"{rel} [{lhs}]: brand leak {match.group(0)!r} in {rhs!r}")
        if (lproj / "Localizable.strings").is_file():
            lproj_keys[lproj.name] = loc_keys
            if lproj.name == "en.lproj":
                en_keys = loc_keys

    # Verify Swift AppLocalizer.string("...") keys exist in Localizable.strings.
    if en_keys is not None:
        swift_key_re = re.compile(r'AppLocalizer\.string\(\s*"((?:[^"\\]|\\.)*)"')
        for swift_path in sorted(runner_dir.rglob("*.swift")):
            if swift_path.name.startswith("._"):
                continue
            text = swift_path.read_text(encoding="utf-8")
            for m in swift_key_re.finditer(text):
                key = m.group(1)
                if key not in en_keys:
                    rel = swift_path.relative_to(root)
                    errors.append(f"{rel}: AppLocalizer key {key!r} missing from en.lproj/Localizable.strings")
                elif "zh-Hans.lproj" in lproj_keys and key not in lproj_keys["zh-Hans.lproj"]:
                    rel = swift_path.relative_to(root)
                    errors.append(f"{rel}: AppLocalizer key {key!r} missing from zh-Hans.lproj/Localizable.strings")


def _check_ohos_strings(root: Path, errors: list[str]) -> None:
    ohos_res = root / "app/ohos/entry/src/main/resources"
    if not ohos_res.is_dir():
        return
    for sj_path in sorted(ohos_res.glob("*/element/string.json")):
        if sj_path.name.startswith("._"):
            continue
        rel = sj_path.relative_to(root)
        data = json.loads(sj_path.read_text(encoding="utf-8"))
        for item in data.get("string") or []:
            if not isinstance(item, dict) or not isinstance(item.get("value"), str):
                continue
            name = item.get("name", "?")
            val = item["value"]
            match = OHOS_LEAK_RE.search(val)
            if match:
                errors.append(f"{rel} [{name}]: brand leak {match.group(0)!r} in {val!r}")


def _strip_guide_tech_tokens(text: str) -> str:
    text = re.sub(r"\A---\r?\n[\s\S]*?\r?\n---\r?\n?", "", text)
    text = re.sub(r"```[\s\S]*?```", "", text)
    text = re.sub(r"`[^`\n]+`", "", text)
    text = re.sub(r"<!--\s*nav:[^>]*-->", "", text)
    lines = [
        line
        for line in text.splitlines()
        if not line.lstrip().startswith("# dsh-go:managed")
        and not line.startswith("name: dsh-go-guide")
        and not line.startswith("whenToUse:")
    ]
    return "\n".join(lines)


def _check_guides(root: Path, errors: list[str]) -> None:
    guide_dir = root / "docs/guide"
    if not guide_dir.is_dir():
        return
    for md_path in sorted(guide_dir.rglob("*.md")):
        if md_path.name.startswith("._"):
            continue
        cleaned = _strip_guide_tech_tokens(md_path.read_text(encoding="utf-8"))
        match = GUIDE_LEAK_RE.search(cleaned)
        if match:
            rel = md_path.relative_to(root)
            errors.append(f"{rel}: brand leak {match.group(0)!r}")


def _strip_dart_comments(text: str) -> str:
    # Strip line comments cleanly when not inside string literals on the same line.
    out: list[str] = []
    for line in text.splitlines():
        stripped = line.lstrip()
        if stripped.startswith("//"):
            continue
        out.append(line)
    return "\n".join(out)


def _check_ui_dart(root: Path, errors: list[str]) -> None:
    for rel_dir in ("app/lib/ui", "app/lib/desktop/ui"):
        ui_dir = root / rel_dir
        if not ui_dir.is_dir():
            continue
        for dart_path in sorted(ui_dir.rglob("*.dart")):
            if dart_path.name.startswith("._") or dart_path.name == "third_party_licenses.dart":
                continue
            body = _strip_dart_comments(dart_path.read_text(encoding="utf-8"))
            for m in DART_SINGLE_STRING_RE.finditer(body):
                lit = m.group(0)[1:-1]
                if lit in UI_ALLOWED_EXACT or any(sub in lit for sub in UI_ALLOWED_SUBSTR):
                    continue
                match = UI_LEAK_RE.search(lit)
                if match:
                    rel = dart_path.relative_to(root)
                    errors.append(f"{rel}: UI string brand leak {match.group(0)!r} in {m.group(0)!r}")


def check_repo(root: Path) -> list[str]:
    errors: list[str] = []
    _check_identity_and_redlines(root, errors)
    _check_arb(root, errors)
    _check_android_res(root, errors)
    _check_ios_strings(root, errors)
    _check_ohos_strings(root, errors)
    _check_guides(root, errors)
    _check_ui_dart(root, errors)
    return errors


def main() -> int:
    errors = check_repo(ROOT)
    if errors:
        for err in errors:
            print(f"brand-hygiene: {err}", file=sys.stderr)
        return 1
    print("brand hygiene OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
