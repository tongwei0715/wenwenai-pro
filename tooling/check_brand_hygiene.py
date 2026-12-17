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

ARB_LEAK_RE = re.compile(
    r"\bDSH\b|dsh-go|dshfind|dsh\.r2049\.cn|ccch1mneyyy|ccchimneyyy|liguobao|"
    r"go\.dshtui\.com|chimneys\.ai|Deepy|小鲸鱼|鲸娘|小粉鱼|Pink fish|(?<![A-Za-z])Muse(?![A-Za-z])"
)
XML_LEAK_RE = re.compile(
    r"\bDSH\b|dsh-go|dshfind|dsh\.r2049\.cn|ccch1mneyyy|Deepy|小鲸鱼|鲸娘|小粉鱼|(?<![A-Za-z])Muse(?![A-Za-z])"
)
GUIDE_LEAK_RE = re.compile(
    r"\bDSH\b|dsh-go|dshfind|dsh\.r2049\.cn|ccch1mneyyy|liguobao|Deepy|"
    r"小鲸鱼|鲸娘|小粉鱼|水墨黑|\bor Ink\.|(?<![A-Za-z])Muse(?![A-Za-z])"
)
UI_LEAK_RE = re.compile(
    r"\bDSH Go\b|\bDSH Remote\b|\bDSH Run\b|(?<![A-Za-z0-9_])DSH(?![A-Za-z0-9_])|"
    r"dsh_whale_island_|dshfind|ccch1mneyyy|liguobao"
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


def _check_arb(root: Path, errors: list[str]) -> None:
    parts_dir = root / "app/lib/l10n/parts"
    if not parts_dir.is_dir():
        return
    for path in sorted(parts_dir.glob("*.arb")):
        if path.name.startswith("._"):
            continue
        if not (path.name.endswith("_zh.arb") or path.name.endswith("_en.arb")):
            continue
        data = json.loads(path.read_text(encoding="utf-8"))
        for key, value in data.items():
            if key.startswith("@") or not isinstance(value, str):
                continue
            if key in ARB_ALLOWED_ENV_KEYS:
                continue
            match = ARB_LEAK_RE.search(value)
            if match:
                rel = path.relative_to(root)
                errors.append(f"{rel} [{key}]: brand leak {match.group(0)!r} in {value!r}")
            if key in NON_COMPANION_ARB_KEYS:
                rel = path.relative_to(root)
                if path.name.endswith("_zh.arb") and "伙伴" in value:
                    errors.append(f"{rel} [{key}]: companion leak '伙伴' in {value!r}")
                elif path.name.endswith("_en.arb") and re.search(r"\bcompanion\b", value, re.IGNORECASE):
                    errors.append(f"{rel} [{key}]: companion leak 'companion' in {value!r}")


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
            for node in tree.getroot().iter("string"):
                text = "".join(node.itertext())
                match = XML_LEAK_RE.search(text)
                if match:
                    rel = xml_path.relative_to(root)
                    name = node.attrib.get("name", "?")
                    errors.append(f"{rel} [{name}]: brand leak {match.group(0)!r}")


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
    ui_dir = root / "app/lib/ui"
    if not ui_dir.is_dir():
        return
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
