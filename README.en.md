<p align="center">
  <a href="README.md">简体中文</a> · <b>English</b>
</p>

# WenWenAi Pro (`tongwei0715/wenwenai-pro`)

**WenWenAi Pro** is the sole actively maintained repository after consolidating from the earlier `wenwenai-plus` pipeline. Built on top of the upstream `dsh-Go` `v1.8.2` core, it uses a **three-layer isolation architecture** (isolated brand assets + thin single-line hooks + automated hygiene gates) to preserve 100% functional parity with upstream while maintaining an exclusive user-facing brand identity and low-friction upstream updates.

## Identity & Baseline

| Item | Configuration |
| --- | --- |
| **Primary Repository** | `https://github.com/tongwei0715/wenwenai-pro` (branch `main`) |
| **App Name / Wordmark** | `问问Ai Pro` |
| **Android `applicationId`** | `cn.wenwenai.pro` |
| **Deep Link Scheme** | `wenwenpro://` (backward-compatible with `wenwen://` and `dshgo://`) |
| **Share File Extension** | `.wenwen` |
| **Upstream Baseline** | `1.8.2` (`RUNTIME_BASE_TAG: v1.8.2`) |
| **Telemetry** | Disabled by default (`UsageBuild.active = false`) |
| **License** | [AGPL-3.0](./LICENSE) · See [NOTICE_DERIVATIVE.md](./NOTICE_DERIVATIVE.md) |

## Three-Layer Architecture

1. **Isolated Brand Assets**: [app/lib/ui/wenwen/](./app/lib/ui/wenwen/), standalone l10n parts ([wenwen_zh.arb](./app/lib/l10n/parts/wenwen_zh.arb), [wenwen_en.arb](./app/lib/l10n/parts/wenwen_en.arb)), bundled Pro skills (`contract-review-pro`, `official-document`, `web-design-studio`), Pro pet packs (`wenwen-muse`, `wenwen-mecha`, `wenwen-markw`), [DESIGN.md](./DESIGN.md), and [brand_assets/](./brand_assets/).
2. **Thin Single-Line Hooks**: Upstream UI files keep only 1–2 line dispatches routed through [wenwen_brand_hooks.dart](./app/lib/ui/wenwen/wenwen_brand_hooks.dart); `packages/` and `runtime/` remain untouched.
3. **Automated Hygiene & Release Gates**: [check_brand_hygiene.py](./tooling/check_brand_hygiene.py), [ci.yml](./.github/workflows/ci.yml), and [build-apk.yml](./.github/workflows/build-apk.yml) enforce brand isolation and protocol redlines before building signed `arm64` APKs and `update.json`.

## Documentation & Agent Handoff

- **[AI_DEV_HANDOFF.md](./AI_DEV_HANDOFF.md)** — Canonical engineering handoff manual for continuing AI agents and maintainers (architecture, hook map, upstream sync SOP, build pitfalls, and cutover checklist).
- **[DESIGN.md](./DESIGN.md)** — Visual design token source of truth (Electric Blue `#2554E8`/`#2F5BFF`, Warm Gold `#F5B118`, `BrandMark`, 4 signature skins, persona tones).
- **[AGENTS.md](./AGENTS.md)** — Repository rules and verification commands (symlinked by `CLAUDE.md`).
- **[docs/architecture.md](./docs/architecture.md)** — Underlying runtime/client/bridge architecture map.

## Local Verification

```bash
python3 app/tool/l10n_merge.py --check
python3 app/tool/guide_sync.py --check
python3 tooling/check_brand_hygiene.py
python3 -m unittest tooling/test_check_brand_hygiene.py
python3 tooling/check_docs_hygiene.py
(cd app && flutter analyze --no-pub)
```
