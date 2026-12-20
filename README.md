<p align="center">
  <b>简体中文</b> · <a href="README.en.md">English</a>
</p>

# 问问Ai Pro（`tongwei0715/wenwenai-pro`）

**问问Ai Pro** 已合仓为唯一长期维护的主仓库（原独立同步仓 `wenwenai-plus` 停止功能演进）。持续增量同步上游 `dsh-Go` 最新底座（已合入 `v2.1.1` 及 `packages/` / `runtime/`），采用**独立增量资产 + 极薄单行挂载点 + 自动化品牌与协议门禁**三层架构：在保持底层引擎与 6 国语言全端能力 100% 与上游对齐的同时，实现全界面「问问Ai」专属品牌化并支持每 4 小时自动追踪同步。

## 产品身份与核心配置

| 属性 | 当前统一配置 |
| --- | --- |
| **唯一主仓** | `https://github.com/tongwei0715/wenwenai-pro`（默认分支 `main`） |
| **应用名称 / 词标** | `问问Ai Pro` |
| **Android 包名 (`applicationId`)** | `cn.wenwenai.pro` |
| **唤醒协议 (`scheme`)** | `wenwenpro://`（同时兼容 `wenwen://` 与 `dshgo://`） |
| **分享文件扩展名** | `.wenwen` |
| **当前基线版本** | `2.2.0`（`RUNTIME_BASE_TAG: v2.2.0`） |
| **遥测上报** | 默认彻底关闭（`UsageBuild.active = false`） |
| **开源许可** | [AGPL-3.0](./LICENSE) · 衍生说明见 [NOTICE_DERIVATIVE.md](./NOTICE_DERIVATIVE.md) |

## 三层二开架构一览

1. **独立增量资产层**：[app/lib/ui/wenwen/](./app/lib/ui/wenwen/)、独立词库（[wenwen_zh.arb](./app/lib/l10n/parts/wenwen_zh.arb) / [wenwen_en.arb](./app/lib/l10n/parts/wenwen_en.arb) 及 `ja/ru/es/ko` 分片）、5 套内置托管技能（`contract-review-pro`、`official-document`、`web-design-studio`、`wenwen-self-evolve`、`dsh-go-visual`）、原生桌宠「问问」（`wenwen-muse`）、[DESIGN.md](./DESIGN.md) 与 [brand_assets/](./brand_assets/)。
2. **极薄挂载点层**：在核心上游 UI 文件中仅保留精简导出调用（集中通过 [wenwen_brand_hooks.dart](./app/lib/ui/wenwen/wenwen_brand_hooks.dart) 分派），协议层 `packages/` 与 `runtime/` 直接继承上游。
3. **自动化门禁与发版层**：[check_brand_hygiene.py](./tooling/check_brand_hygiene.py)、[upstream_sync_helper.py](./tooling/upstream_sync_helper.py)、[ci.yml](./.github/workflows/ci.yml) 与 [build-apk.yml](./.github/workflows/build-apk.yml) 自动校验 6 国语言品牌隔离与协议红线并产出签名 `arm64` APK 与 `update.json`。

## 开发者与跨 AI 接力文档

- **[AI_DEV_HANDOFF.md](./AI_DEV_HANDOFF.md)** — **唯一完整交接手册**（合仓架构、11 处挂载点清单、协议红线、上游同步 SOP、CI/本地构建与踩坑实录、切流清单）。
- **[DESIGN.md](./DESIGN.md)** — **视觉与设计系统真源**（问问电光蓝/暖阳金、`BrandMark`、4 套官方签名皮肤与人格语态分层）。
- **[AGENTS.md](./AGENTS.md)** — **仓库硬红线与高频验证命令**（`CLAUDE.md` 软链指向此文件）。
- **[docs/architecture.md](./docs/architecture.md)** — **底层底座架构总图与源码导航**。

## 常用本地校验命令

```bash
python3 app/tool/l10n_merge.py --check
python3 app/tool/guide_sync.py --check
python3 tooling/check_brand_hygiene.py
python3 -m unittest tooling/test_check_brand_hygiene.py
python3 tooling/check_docs_hygiene.py
(cd app && flutter analyze --no-pub)
```
