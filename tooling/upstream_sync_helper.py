#!/usr/bin/env python3
"""Deterministic upstream check, 3-way merge, 6-locale desensitization, and version-bump helper.

Subcommands:
  check          Zero-side-effect check for a newer upstream Release with ready arm64 APK.
  apply-merge    Fetch upstream tags safely and materialize 3-way merge into current worktree.
  desensitize-l10n Backfill wenwen_<lang>.arb and scrub upstream brand leaks across ARB/XML/Strings.
  bump-version   Sync Pro version, upstream runtime base tag/SHA-256 across manifests and docs.
"""
from __future__ import annotations

import argparse
from collections import OrderedDict
import json
from pathlib import Path
import re
import subprocess
import sys
import urllib.request
import xml.etree.ElementTree as ET

DEFAULT_UPSTREAM = "ccch1mneyyy/dsh-Go"
DEFAULT_PRO_REPO = "tongwei0715/wenwenai-pro"
ARB_ALLOWED_ENV_KEYS = frozenset({"shellSkillInstallDirectory"})
PRO_OWNED_PATHS = (
    "README.md",
    "README.en.md",
    "AGENTS.md",
    "AI_DEV_HANDOFF.md",
    "DESIGN.md",
    "DEVELOPMENT_LOG.md",
    "DEVELOPMENT_LOG_ARCHIVE.md",
    ".github/workflows/ci.yml",
    ".github/workflows/build-apk.yml",
    "tooling/check_brand_hygiene.py",
    "tooling/test_check_brand_hygiene.py",
    "tooling/upstream_sync_helper.py",
    "tooling/test_upstream_sync_helper.py",
)
UPSTREAM_ONLY_ROOT_READMES = (
    "README.es.md",
    "README.ja.md",
    "README.ko.md",
    "README.ru.md",
    "README.zh.md",
)
UPSTREAM_ONLY_WORKFLOWS = (
    ".github/workflows/desktop-linux.yml",
    ".github/workflows/desktop-macos.yml",
)
GENERATED_RESET_PATHS = (
    "app/lib/l10n/app_zh.arb",
    "app/lib/l10n/app_en.arb",
    "app/lib/l10n/app_ja.arb",
    "app/lib/l10n/app_ru.arb",
    "app/lib/l10n/app_es.arb",
    "app/lib/l10n/app_ko.arb",
    "app/lib/l10n/gen",
    "app/assets/skills/dsh-go-guide",
    "app/assets/replay_viewer.html",
    "app/lib/ui/replay/replay_viewer.g.dart",
    "sdk/plugin-kit/types",
)
ICU_SIMPLE_PLACEHOLDER_RE = re.compile(r"\{([A-Za-z_][A-Za-z0-9_]*)\}")
LANGS_LINE_RE = re.compile(r"LANGS\s*=\s*\(([^)]+)\)")
TAG_SEMVER_RE = re.compile(r"^[vV]?(\d+)\.(\d+)(?:\.(\d+))?(?:-([0-9A-Za-z.-]+))?(?:\+[0-9A-Za-z.-]+)?$")
# Bounded to ASCII [A-Za-z0-9_] so CJK/Hangul/Cyrillic particles adjacent to tokens stay matchable.
_AB = r"(?<![A-Za-z0-9_])"
_AE = r"(?![A-Za-z0-9_])"

# Localized upstream strings that Pro intentionally overrides across all non-zh/en UI languages.
UPSTREAM_ARB_OVERRIDES: dict[str, dict[str, dict[str, str]]] = {
    "state": {
        "es": {
            "stateAppDisclaimer": "¡Si tienes dudas, pregúntale a Wenwen.ai! (https://wenwenai.cn)",
            "appSlogan": "¡Si tienes dudas, pregúntale a Wenwen.ai!",
        },
        "ja": {
            "stateAppDisclaimer": "迷ったら、Wenwen.ai！（https://wenwenai.cn）",
            "appSlogan": "迷ったら、Wenwen.ai！",
        },
        "ko": {
            "stateAppDisclaimer": "고민될 땐 Wenwen.ai! (https://wenwenai.cn)",
            "appSlogan": "고민될 땐 Wenwen.ai!",
        },
        "ru": {
            "stateAppDisclaimer": "Если сомневаетесь — спросите Wenwen.ai! (https://wenwenai.cn)",
            "appSlogan": "Если сомневаетесь — спросите Wenwen.ai!",
        },
    },
    "shell": {
        "es": {
            "shellUsageTermsBody": "Wenwen.ai es una estación de trabajo móvil todo en uno para agentes de IA (https://wenwenai.cn). Los modelos, hosts remotos y plugins que elijas se rigen por sus propios términos.",
        },
        "ja": {
            "shellUsageTermsBody": "Wenwen.ai はオールインワンのモバイル AI エージェントワークステーションです（https://wenwenai.cn）。選択したモデル、リモートホスト、プラグインにはそれぞれの規約が適用されます。",
        },
        "ko": {
            "shellUsageTermsBody": "Wenwen.ai는 올인원 모바일 AI 에이전트 워크스테이션입니다 (https://wenwenai.cn). 선택한 모델, 원격 호스트 및 플러그인에는 각자의 약관이 적용됩니다.",
        },
        "ru": {
            "shellUsageTermsBody": "Wenwen.ai — универсальная мобильная рабочая станция для ИИ-агентов (https://wenwenai.cn). Выбранные вами модели, удалённые хосты и плагины регулируются их собственными условиями.",
        },
    },
    "bots": {
        "es": {
            "botsPetDeepy": "WenWen",
            "botsPetWhaleGirl": "WenWen · Vivaz",
            "botsPetPinkFish": "WenWen · Dulce",
        },
        "ja": {
            "botsPetDeepy": "WenWen",
            "botsPetWhaleGirl": "WenWen・活発",
            "botsPetPinkFish": "WenWen・甘えんぼ",
        },
        "ko": {
            "botsPetDeepy": "WenWen",
            "botsPetWhaleGirl": "WenWen · 활기참",
            "botsPetPinkFish": "WenWen · 다정함",
        },
        "ru": {
            "botsPetDeepy": "WenWen",
            "botsPetWhaleGirl": "WenWen · Живая",
            "botsPetPinkFish": "WenWen · Нежная",
        },
    },
    "hub": {
        "es": {"whaleIslandCamWhale": "WenWen"},
        "ja": {"whaleIslandCamWhale": "WenWen"},
        "ko": {"whaleIslandCamWhale": "WenWen"},
        "ru": {"whaleIslandCamWhale": "WenWen"},
    },
    "search": {
        "es": {
            "searchKwPets": "mascota,mascotas,wenwen,ventana flotante,superposición",
            "searchKwPetOverlayShows": "mascota flotante,mascota pixelada",
            "searchKwWorkshop": "taller,descargar mascotas,compartir mascotas,enviar",
            "searchKwSlimMode": "simple,simplificar,ocultar,reducir,demasiadas funciones,mascota,comunidad,foro",
        },
        "ja": {
            "searchKwPets": "ペット,wenwen,デスクトップペット,オーバーレイ",
            "searchKwPetOverlayShows": "フローティングペット,ドットペット",
            "searchKwWorkshop": "ワークショップ,ペットダウンロード,共有,投稿",
            "searchKwSlimMode": "シンプル,簡潔,非表示,機能が多い,デスクトップペット,コミュニティ,フォーラム",
        },
        "ko": {
            "searchKwPets": "펫,wenwen,데스크톱 펫,플로팅,pet,overlay",
            "searchKwPetOverlayShows": "플로팅 펫,픽셀 펫,overlay",
            "searchKwWorkshop": "워크숍,펫 다운로드,펫 공유,게시,workshop",
            "searchKwSlimMode": "간편,간단히,숨기기,정리,기능 많음,데스크톱 펫,펫,커뮤니티,포럼,simple mode",
        },
        "ru": {
            "searchKwPets": "питомец,питомцы,wenwen,поверх окон",
            "searchKwPetOverlayShows": "плавающий питомец,пиксельный питомец",
            "searchKwWorkshop": "мастерская,скачать питомцев,поделиться,публикация",
            "searchKwSlimMode": "простой,упростить,скрыть,лишнее,питомец,сообщество,форум",
        },
    },
    "harmony": {
        "en": {"harmonyKwPets": "pet,wenwen,mascot"},
        "es": {"harmonyKwPets": "mascota,mascotas,wenwen"},
        "ja": {"harmonyKwPets": "ペット,wenwen,デスクトップペット"},
        "ko": {"harmonyKwPets": "펫,데스크톱 펫,wenwen"},
        "ru": {"harmonyKwPets": "питомец,питомцы,wenwen,настольный питомец"},
    },
}


def parse_semver(raw: str) -> tuple[int, int, int, tuple[int, tuple[tuple[int, str | int], ...]]] | None:
    match = TAG_SEMVER_RE.match(raw.strip())
    if not match:
        return None
    major = int(match.group(1))
    minor = int(match.group(2))
    patch = int(match.group(3) or "0")
    pre = match.group(4)
    if pre:
        parts: list[tuple[int, str | int]] = []
        for seg in pre.split("."):
            if not seg:
                return None
            if seg.isdigit():
                parts.append((0, int(seg)))
            else:
                parts.append((1, seg))
        pre_key: tuple[int, tuple[tuple[int, str | int], ...]] = (0, tuple(parts))
    else:
        pre_key = (1, ())
    return (major, minor, patch, pre_key)


def compare_semver(a: str, b: str) -> int:
    pa = parse_semver(a)
    pb = parse_semver(b)
    if pa is None or pb is None:
        raise ValueError(f"Invalid semver: {a!r} vs {b!r}")
    if pa == pb:
        return 0
    return 1 if pa > pb else -1


def normalize_version_name(raw: str) -> str:
    match = TAG_SEMVER_RE.match(raw.strip())
    if not match:
        raise ValueError(f"Invalid version: {raw!r}")
    major = int(match.group(1))
    minor = int(match.group(2))
    patch = int(match.group(3) or "0")
    pre = match.group(4)
    base = f"{major}.{minor}.{patch}"
    return f"{base}-{pre}" if pre else base


def compute_next_pro_version(current_pro: str, upstream_tag: str) -> str:
    """Strictly monotonic next Pro version: max(upstream, current + 1 patch)."""
    up_name = normalize_version_name(upstream_tag)
    cur_name = normalize_version_name(current_pro)
    if compare_semver(up_name, cur_name) > 0:
        return up_name
    cur_parsed = parse_semver(cur_name)
    assert cur_parsed is not None
    major, minor, patch, _ = cur_parsed
    return f"{major}.{minor}.{patch + 1}"


def normalize_sha256(raw: object) -> str | None:
    if not isinstance(raw, str):
        return None
    val = raw.strip().lower()
    if val.startswith("sha256:"):
        val = val[7:]
    return val if re.fullmatch(r"[0-9a-f]{64}", val) else None


def read_local_state(repo_root: Path) -> tuple[str, str]:
    workflow = (repo_root / ".github/workflows/build-apk.yml").read_text(encoding="utf-8")
    tag_match = re.search(r"^\s*RUNTIME_BASE_TAG:\s*(\S+)", workflow, re.MULTILINE)
    if not tag_match:
        raise RuntimeError("RUNTIME_BASE_TAG not found in .github/workflows/build-apk.yml")
    pubspec = (repo_root / "app/pubspec.yaml").read_text(encoding="utf-8")
    ver_match = re.search(r"^version:\s*([0-9]+\.[0-9]+\.[0-9]+(?:-[0-9A-Za-z.-]+)?)", pubspec, re.MULTILINE)
    if not ver_match:
        raise RuntimeError("version not found in app/pubspec.yaml")
    return tag_match.group(1).strip(), ver_match.group(1).strip()


def _fetch_sha256_from_sums(sums_url: str, asset_name: str) -> str | None:
    req = urllib.request.Request(sums_url, headers={"User-Agent": "wenwenai-pro-sync/1.0"})
    with urllib.request.urlopen(req, timeout=20) as resp:
        text = resp.read().decode("utf-8", errors="replace")
    for line in text.splitlines():
        m = re.match(r"^\s*([0-9a-fA-F]{64})\s+\*?(.+?)\s*$", line)
        if m and m.group(2).strip() == asset_name:
            return m.group(1).lower()
    return None


def inspect_upstream_release(repo_root: Path, upstream_repo: str) -> dict[str, object]:
    current_runtime_tag, current_pro_version = read_local_state(repo_root)
    proc = subprocess.run(
        ["gh", "api", f"repos/{upstream_repo}/releases/latest"],
        capture_output=True,
        text=True,
        timeout=25,
        check=False,
    )
    if proc.returncode != 0:
        raise RuntimeError(f"gh api failed ({proc.returncode}): {proc.stderr.strip()}")
    rel = json.loads(proc.stdout)
    if rel.get("draft") or rel.get("prerelease"):
        return {
            "is_new": False,
            "reason": "latest release is draft/prerelease",
            "current_runtime_tag": current_runtime_tag,
            "current_pro_version": current_pro_version,
        }
    up_tag = str(rel.get("tag_name") or "").strip()
    if parse_semver(up_tag) is None:
        return {
            "is_new": False,
            "reason": f"unparseable upstream tag: {up_tag!r}",
            "current_runtime_tag": current_runtime_tag,
            "current_pro_version": current_pro_version,
        }
    up_ver = normalize_version_name(up_tag)
    expected_apk = f"dsh-go-{up_ver}-arm64.apk"
    arm64_sha: str | None = None
    sums_url: str | None = None
    apk_ready = False
    for asset in rel.get("assets") or []:
        name = asset.get("name")
        if name == expected_apk and asset.get("state") == "uploaded":
            apk_ready = True
            arm64_sha = normalize_sha256(asset.get("digest"))
        elif name == "SHA256SUMS" and asset.get("state") == "uploaded":
            sums_url = asset.get("browser_download_url")
    if apk_ready and not arm64_sha and isinstance(sums_url, str) and sums_url:
        arm64_sha = _fetch_sha256_from_sums(sums_url, expected_apk)
    newer_than_runtime = compare_semver(up_tag, current_runtime_tag) > 0
    ready = bool(newer_than_runtime and apk_ready and arm64_sha)
    reason = (
        "new upstream release ready"
        if ready
        else "already up to date with RUNTIME_BASE_TAG"
        if not newer_than_runtime
        else f"waiting for {expected_apk} and SHA-256 digest"
    )
    return {
        "is_new": ready,
        "reason": reason,
        "upstream_repo": upstream_repo,
        "upstream_tag": up_tag,
        "upstream_version": up_ver,
        "published_at": rel.get("published_at"),
        "expected_apk": expected_apk,
        "arm64_sha256": arm64_sha,
        "current_runtime_tag": current_runtime_tag,
        "current_pro_version": current_pro_version,
        "next_pro_version": compute_next_pro_version(current_pro_version, up_tag),
    }


def _git(repo_root: Path, args: list[str], *, check: bool = True) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        ["git", "-C", str(repo_root), *args],
        capture_output=True,
        text=True,
        check=check,
    )


def apply_merge(repo_root: Path, base_tag: str, target_tag: str) -> int:
    _git(repo_root, ["fetch", "upstream", "refs/tags/*:refs/upstream-tags/*", "--no-tags"])
    # Preserve uncommitted local tooling edits (if any) and Pro-owned root files before read-tree --reset.
    preserved: dict[str, bytes] = {}
    for rel in PRO_OWNED_PATHS:
        disk_path = repo_root / rel
        if rel.startswith("tooling/") and disk_path.is_file():
            preserved[rel] = disk_path.read_bytes()
            continue
        blob = subprocess.run(
            ["git", "-C", str(repo_root), "show", f"HEAD:{rel}"],
            capture_output=True,
            check=False,
        )
        if blob.returncode == 0:
            preserved[rel] = blob.stdout

    base_ref = f"refs/upstream-tags/{base_tag}"
    target_ref = f"refs/upstream-tags/{target_tag}"
    mt = _git(
        repo_root,
        ["merge-tree", "--write-tree", "--name-only", f"--merge-base={base_ref}", "HEAD", target_ref],
        check=False,
    )
    if mt.returncode not in (0, 1):
        print(mt.stderr, file=sys.stderr)
        return mt.returncode or 1
    lines = [line for line in mt.stdout.splitlines() if line.strip()]
    if not lines:
        print("git merge-tree produced no tree OID", file=sys.stderr)
        return 1
    tree_oid = lines[0].strip()
    conflicts = [line.strip() for line in lines[1:] if not line.startswith(("Auto-merging ", "CONFLICT "))]

    _git(repo_root, ["read-tree", "--reset", "-u", tree_oid])

    for rel, content in preserved.items():
        target = repo_root / rel
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(content)

    # Remove upstream multi-language root READMEs and auto-triggered heavy-artifact workflows.
    _git(
        repo_root,
        ["rm", "-f", "--ignore-unmatch", *UPSTREAM_ONLY_ROOT_READMES, *UPSTREAM_ONLY_WORKFLOWS],
        check=False,
    )
    _sub_once(repo_root / "CONTRIBUTING.md", r"\(README\.zh\.md\)", "(README.md)")
    _sub_once(repo_root / "CONTRIBUTING.en.md", r"\(README\.(?:md|zh\.md)\)", "(README.en.md)")
    for rel in GENERATED_RESET_PATHS:
        check_ref = _git(repo_root, ["cat-file", "-e", f"{target_ref}:{rel}"], check=False)
        if check_ref.returncode == 0:
            _git(repo_root, ["checkout", target_ref, "--", rel], check=False)

    unresolved: list[str] = []
    grep = _git(repo_root, ["grep", "-l", "^<<<<<<<"], check=False)
    if grep.returncode == 0:
        unresolved = [line.strip() for line in grep.stdout.splitlines() if line.strip()]
    elif grep.returncode not in (0, 1):
        print(grep.stderr, file=sys.stderr)
        return grep.returncode

    # Mixed-reset index to HEAD so conflict-markered blobs from read-tree are never left pre-staged.
    # Callers must stage explicit paths (including untracked upstream additions and unstaged deletions).
    _git(repo_root, ["reset", "HEAD"])

    print(json.dumps({
        "tree_oid": tree_oid,
        "merge_tree_conflicts": conflicts,
        "remaining_conflict_markers": unresolved,
    }, ensure_ascii=False, indent=2))
    return 0


def scrub_text(text: str, *, zh: bool) -> str:
    """Scrub upstream brand and mascot words while preserving ICU {placeholder} tokens."""
    placeholders: list[str] = []

    def _hold(match: re.Match[str]) -> str:
        idx = len(placeholders)
        placeholders.append(match.group(0))
        return f"\uE000PH{idx}\uE001"

    out = ICU_SIMPLE_PLACEHOLDER_RE.sub(_hold, text)

    out = re.sub(r"ccch1mneyyy/dsh-go", DEFAULT_PRO_REPO, out, flags=re.IGNORECASE)
    out = re.sub(rf"https?://dsh\.r2049\.cn{_AE}", "https://wenwenai.cn", out, flags=re.IGNORECASE)
    out = re.sub(rf"{_AB}dsh\.r2049\.cn{_AE}", "wenwenai.cn", out, flags=re.IGNORECASE)
    out = re.sub(rf"{_AB}go\.dshtui\.com{_AE}", "wenwenai.cn", out, flags=re.IGNORECASE)
    out = re.sub(rf"{_AB}(?:[a-z0-9-]+\.)*chimneys\.ai(?![A-Za-z0-9_.-])", "wenwenai.cn", out, flags=re.IGNORECASE)
    out = re.sub(r"ccch1mneyyy|ccchimneyyy|liguobao|dshfind", "wenwenai", out, flags=re.IGNORECASE)

    if zh:
        out = re.sub(rf"{_AB}(?:DSH|WenWenAi)\s+Go{_AE}", "问问Ai Pro", out)
        out = re.sub(rf"{_AB}(?:DSH|WenWenAi)\s+Remote{_AE}", "问问远控", out)
        out = re.sub(rf"{_AB}(?:DSH|WenWenAi)\s+Web{_AE}", "问问网页版", out)
        out = re.sub(rf"{_AB}DSH\s+Run{_AE}", "问问Ai Run", out)
        out = re.sub(rf"{_AB}DeepSeek\s+Harness{_AE}", "问问Ai Core", out)
        out = re.sub(r"(?<![A-Za-z0-9_-])dsh-go(?![A-Za-z0-9_-])", "wenwen-ai", out, flags=re.IGNORECASE)
        out = re.sub(rf"{_AB}DSH{_AE}", "问问Ai", out)
        out = re.sub(r"小鲸鱼|鲸娘|小粉鱼", "问问", out)
        out = re.sub(r"Deepy|Pink fish|(?<![A-Za-z])Muse(?![A-Za-z])", "问问", out)
    else:
        out = re.sub(rf"{_AB}(?:DSH|WenWenAi|Wenwen\.ai)\s+Go{_AE}", "WenWenAi Pro", out)
        out = re.sub(rf"{_AB}(?:DSH|WenWenAi)\s+Remote{_AE}", "WenWen Remote", out)
        out = re.sub(rf"{_AB}(?:DSH|WenWenAi)\s+Web{_AE}", "WenWen Web", out)
        out = re.sub(rf"{_AB}DSH\s+Run{_AE}", "WenWenAi Run", out)
        out = re.sub(rf"{_AB}DeepSeek\s+Harness{_AE}", "Wenwen.ai Agent Engine", out)
        out = re.sub(r"(?<![A-Za-z0-9_-])dsh-go(?![A-Za-z0-9_-])", "wenwen-ai", out, flags=re.IGNORECASE)
        out = re.sub(rf"{_AB}DSH{_AE}", "WenWenAi", out)
        out = re.sub(
            r"小鲸鱼|鲸娘|小粉鱼|[Ee]sta ballenita|Chica ballena|Pez rosa|このクジラ|クジラ娘|クジラちゃん|ピンクの魚|고래 소녀|작은 고래|분홍 물고기|Девушка-кит|Девочка-кит|Розовая рыбка|Китёнок WenWen|[Кк]итён(?:ок|ка|ку|ком|ке)",
            "WenWen",
            out,
        )
        out = re.sub(r"Deepy|Pink fish|(?<![A-Za-z])Muse(?![A-Za-z])", "WenWen", out)

    for idx, original in enumerate(placeholders):
        out = out.replace(f"\uE000PH{idx}\uE001", original)
    return out


def _detect_langs(repo_root: Path) -> tuple[str, ...]:
    merge_py = repo_root / "app/tool/l10n_merge.py"
    if merge_py.is_file():
        m = LANGS_LINE_RE.search(merge_py.read_text(encoding="utf-8"))
        if m:
            found = tuple(re.findall(r"['\"]([a-zA-Z_]+)['\"]", m.group(1)))
            if found:
                return found
    return ("zh", "en", "ja", "ru", "es", "ko")


def _scrub_xml_elem(elem: ET.Element, *, zh: bool) -> bool:
    changed = False
    for node in elem.iter():
        if node.tag in ("string", "item"):
            if node.text:
                cleaned = scrub_text(node.text, zh=zh)
                if cleaned != node.text:
                    node.text = cleaned
                    changed = True
            for child in node:
                if child.tail:
                    cleaned_tail = scrub_text(child.tail, zh=zh)
                    if cleaned_tail != child.tail:
                        child.tail = cleaned_tail
                        changed = True
    return changed


def desensitize_l10n(repo_root: Path) -> dict[str, int]:
    langs = _detect_langs(repo_root)
    parts_dir = repo_root / "app/lib/l10n/parts"
    arb_updated_paths: set[Path] = set()
    arb_created_paths: set[Path] = set()

    # Backfill missing wenwen_<lang>.arb keys from wenwen_en.arb so l10n_merge covers all locales.
    en_path = parts_dir / "wenwen_en.arb"
    if en_path.is_file():
        en_data = json.loads(en_path.read_text(encoding="utf-8"), object_pairs_hook=OrderedDict)
        for lang in langs:
            if lang in ("zh", "en"):
                continue
            target = parts_dir / f"wenwen_{lang}.arb"
            existed = target.is_file()
            cur = json.loads(target.read_text(encoding="utf-8"), object_pairs_hook=OrderedDict) if existed else OrderedDict()
            changed = not existed
            merged = OrderedDict()
            for key, val in en_data.items():
                if key == "@@locale":
                    merged[key] = lang
                elif key in cur:
                    merged[key] = cur[key]
                else:
                    merged[key] = val
                    changed = True
            for key, val in cur.items():
                if key not in merged:
                    merged[key] = val
            if changed:
                target.write_text(json.dumps(merged, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
                if not existed:
                    arb_created_paths.add(target)
                else:
                    arb_updated_paths.add(target)

    # Apply Pro overrides & scrub upstream brand words across all ARB parts.
    for path in sorted(parts_dir.glob("*.arb")):
        if path.name.startswith("._"):
            continue
        is_zh = path.name.endswith("_zh.arb")
        data = json.loads(path.read_text(encoding="utf-8"), object_pairs_hook=OrderedDict)
        changed = False
        stem_parts = path.stem.rsplit("_", 1)
        area, lang = (stem_parts[0], stem_parts[1]) if len(stem_parts) == 2 else ("", "")
        overrides = UPSTREAM_ARB_OVERRIDES.get(area, {}).get(lang, {})
        for key, new_val in overrides.items():
            if key in data and data[key] != new_val:
                data[key] = new_val
                changed = True
        for key, val in list(data.items()):
            if key.startswith("@") or not isinstance(val, str) or key in ARB_ALLOWED_ENV_KEYS or key in overrides:
                continue
            cleaned = scrub_text(val, zh=is_zh)
            if cleaned != val:
                data[key] = cleaned
                changed = True
        if changed:
            path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
            if path not in arb_created_paths:
                arb_updated_paths.add(path)

    # Scrub Android XML string/plurals/string-array resources (fail loud on parse errors).
    xml_updated = 0
    res_dir = repo_root / "app/android/app/src/main/res"
    if res_dir.is_dir():
        for values_dir in sorted(res_dir.glob("values*")):
            if not values_dir.is_dir():
                continue
            is_zh = values_dir.name.startswith("values-zh")
            for xml_path in sorted(values_dir.glob("*.xml")):
                if xml_path.name.startswith("._"):
                    continue
                text = xml_path.read_text(encoding="utf-8")
                root = ET.fromstring(text)
                if _scrub_xml_elem(root, zh=is_zh):
                    raw = ET.tostring(root, encoding="unicode")
                    if text.lstrip().startswith("<?xml"):
                        decl = text.splitlines()[0]
                        raw = f"{decl}\n{raw}"
                    xml_path.write_text(raw + ("\n" if not raw.endswith("\n") else ""), encoding="utf-8")
                    xml_updated += 1

    # Scrub iOS .strings RHS values only (never mutate LHS keys or Swift AppLocalizer lookups break).
    ios_updated = 0
    runner_dir = repo_root / "app/ios/Runner"
    if runner_dir.is_dir():
        strings_line = re.compile(r'^(\s*)"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;(.*)$')
        for lproj in sorted(runner_dir.glob("*.lproj")):
            is_zh = lproj.name.startswith("zh")
            for s_path in sorted(lproj.glob("*.strings")):
                if s_path.name.startswith("._"):
                    continue
                orig = s_path.read_text(encoding="utf-8")
                out_lines: list[str] = []
                changed = False
                for line in orig.splitlines():
                    m = strings_line.match(line)
                    if not m:
                        out_lines.append(line)
                        continue
                    indent, lhs, rhs, tail = m.groups()
                    if is_zh:
                        new_rhs = re.sub(rf"{_AB}(?:DSH|Wenwen\.ai)\s+Go{_AE}", "问问Ai", rhs)
                        new_rhs = re.sub(rf"{_AB}DSH{_AE}", "问问Ai", new_rhs)
                    else:
                        new_rhs = re.sub(rf"{_AB}(?:DSH|Wenwen\.ai|WenWenAi)\s+Go{_AE}", "Wenwen.ai", rhs)
                        new_rhs = re.sub(
                            rf"{_AB}DSH{_AE}",
                            "Wenwen.ai Pro" if s_path.name == "InfoPlist.strings" else "Wenwen.ai",
                            new_rhs,
                        )
                    new_rhs = scrub_text(new_rhs, zh=is_zh)
                    rebuilt = f'{indent}"{lhs}" = "{new_rhs}";{tail}'
                    if rebuilt != line:
                        changed = True
                    out_lines.append(rebuilt)
                if changed:
                    s_path.write_text("\n".join(out_lines) + "\n", encoding="utf-8")
                    ios_updated += 1

    # Scrub HarmonyOS resource string.json values (without mutating "name" keys).
    ohos_updated = 0
    ohos_res = repo_root / "app/ohos/entry/src/main/resources"
    if ohos_res.is_dir():
        for sj_path in sorted(ohos_res.glob("*/element/string.json")):
            if sj_path.name.startswith("._"):
                continue
            lang_dir = sj_path.parent.parent.name
            is_zh = lang_dir.startswith("zh")
            data = json.loads(sj_path.read_text(encoding="utf-8"), object_pairs_hook=OrderedDict)
            changed = False
            for item in data.get("string") or []:
                if not isinstance(item, dict) or not isinstance(item.get("value"), str):
                    continue
                name = item.get("name")
                val = item["value"]
                if name == "EntryAbility_label":
                    new_val = "问问Ai" if is_zh else "Wenwen.ai"
                elif name == "companion_widget_name":
                    new_val = "问问" if is_zh else "WenWen"
                else:
                    new_val = re.sub(rf"{_AB}DSH\s+Go{_AE}", "问问Ai" if is_zh else "Wenwen.ai", val)
                    new_val = scrub_text(new_val, zh=is_zh)
                if new_val != val:
                    item["value"] = new_val
                    changed = True
            if changed:
                sj_path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
                ohos_updated += 1

    return {
        "arb_created": len(arb_created_paths),
        "arb_updated": len(arb_updated_paths),
        "xml_updated": xml_updated,
        "ios_updated": ios_updated,
        "ohos_updated": ohos_updated,
    }


def _sub_once(path: Path, pattern: str, repl: str) -> bool:
    if not path.is_file():
        return False
    orig = path.read_text(encoding="utf-8")
    updated = re.sub(pattern, repl, orig, flags=re.MULTILINE)
    if updated == orig:
        return False
    path.write_text(updated, encoding="utf-8")
    return True


def bump_version(repo_root: Path, pro_version: str, runtime_tag: str, runtime_sha256: str) -> list[str]:
    ver = normalize_version_name(pro_version)
    rt = runtime_tag if runtime_tag.startswith("v") else f"v{runtime_tag}"
    sha = normalize_sha256(runtime_sha256)
    if sha is None:
        raise ValueError(f"Invalid SHA-256: {runtime_sha256!r}")

    changed: list[str] = []
    if _sub_once(repo_root / "app/pubspec.yaml", r"^version:\s*\S+", f"version: {ver}+1"):
        changed.append("app/pubspec.yaml")
    if _sub_once(
        repo_root / "app/lib/state/app_info.dart",
        r"(static const version = String\.fromEnvironment\('DSH_APP_VERSION',\s*defaultValue:\s*')[^']+('\);)",
        rf"\g<1>{ver}+1\g<2>",
    ):
        changed.append("app/lib/state/app_info.dart")
    for guide in ("docs/guide/README.md", "docs/guide/harmony/README.md"):
        if _sub_once(repo_root / guide, r"^> Wenwen\.ai\s+\S+", f"> Wenwen.ai {ver}"):
            changed.append(guide)
    tag_changed = _sub_once(
        repo_root / ".github/workflows/build-apk.yml",
        r"^(\s*RUNTIME_BASE_TAG:\s*)\S+",
        rf"\g<1>{rt}",
    )
    sha_changed = _sub_once(
        repo_root / ".github/workflows/build-apk.yml",
        r"^(\s*RUNTIME_BASE_SHA256:\s*)'[^']+'",
        rf"\g<1>'{sha}'",
    )
    if tag_changed or sha_changed:
        changed.append(".github/workflows/build-apk.yml")
    if _sub_once(
        repo_root / "README.md",
        r"(\*\*当前基线版本\*\*\s*\|\s*`)[^`]+(`（`RUNTIME_BASE_TAG:\s*)[^`]+(`）)",
        rf"\g<1>{ver}\g<2>{rt}\g<3>",
    ):
        changed.append("README.md")
    if _sub_once(
        repo_root / "README.en.md",
        r"(\*\*Upstream Baseline\*\*\s*\|\s*`)[^`]+(`\s*\(`RUNTIME_BASE_TAG:\s*)[^`]+(`\))",
        rf"\g<1>{ver}\g<2>{rt}\g<3>",
    ):
        changed.append("README.en.md")
    if _sub_once(
        repo_root / "AI_DEV_HANDOFF.md",
        r"(\*\*当前基线版本\*\*\s*\|\s*`)[^`]+(`（上游容器底包 `RUNTIME_BASE_TAG:\s*)[^`]+(`)",
        rf"\g<1>{ver}\g<2>{rt}\g<3>",
    ):
        changed.append("AI_DEV_HANDOFF.md")
    return changed


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="WenWenAi Pro upstream sync helper")
    sub = parser.add_subparsers(dest="cmd", required=True)

    p_check = sub.add_parser("check")
    p_check.add_argument("--repo-root", type=Path, default=Path(__file__).resolve().parent.parent)
    p_check.add_argument("--upstream", default=DEFAULT_UPSTREAM)
    p_check.add_argument("--json", action="store_true")
    p_check.add_argument("--quiet", action="store_true")

    p_merge = sub.add_parser("apply-merge")
    p_merge.add_argument("--repo-root", type=Path, default=Path(__file__).resolve().parent.parent)
    p_merge.add_argument("--base-tag", required=True)
    p_merge.add_argument("--target-tag", required=True)

    p_desens = sub.add_parser("desensitize-l10n")
    p_desens.add_argument("--repo-root", type=Path, default=Path(__file__).resolve().parent.parent)

    p_bump = sub.add_parser("bump-version")
    p_bump.add_argument("--repo-root", type=Path, default=Path(__file__).resolve().parent.parent)
    p_bump.add_argument("--pro-version", required=True)
    p_bump.add_argument("--runtime-tag", required=True)
    p_bump.add_argument("--runtime-sha256", required=True)

    args = parser.parse_args(argv)
    if args.cmd == "check":
        try:
            info = inspect_upstream_release(args.repo_root.resolve(), args.upstream)
        except Exception as exc:
            if not args.quiet:
                print(f"upstream check error: {exc}", file=sys.stderr)
            return 2
        if args.json and not args.quiet:
            print(json.dumps(info, ensure_ascii=False, indent=2))
        elif not args.quiet:
            print(
                f"is_new={info['is_new']} upstream={info.get('upstream_tag')} "
                f"runtime={info.get('current_runtime_tag')} next_pro={info.get('next_pro_version')} ({info['reason']})"
            )
        return 0 if info["is_new"] else 1
    if args.cmd == "apply-merge":
        return apply_merge(args.repo_root.resolve(), args.base_tag, args.target_tag)
    if args.cmd == "desensitize-l10n":
        stats = desensitize_l10n(args.repo_root.resolve())
        print(json.dumps(stats, ensure_ascii=False))
        return 0
    if args.cmd == "bump-version":
        files = bump_version(args.repo_root.resolve(), args.pro_version, args.runtime_tag, args.runtime_sha256)
        print(json.dumps({"updated": files}, ensure_ascii=False))
        return 0
    return 2


if __name__ == "__main__":
    raise SystemExit(main())
