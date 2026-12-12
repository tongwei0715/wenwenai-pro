# 问问Ai Pro — 深度二开独立仓库

基于上游 `v1.8.2` 正式版同步并保留全套「问问Ai Pro」品牌重塑、内置技能与共存隔离设计的独立私有源码库。

## 核心隔离与共存设计

| 属性 | 主线自动同步版（问问Ai） | 本二开仓库（问问Ai Pro） |
| --- | --- | --- |
| **Android 包名 (`applicationId`)** | `cn.wenwenai.app` | **`cn.wenwenai.pro`**（可同机共存） |
| **桌面显示名称** | `问问Ai` | **`问问Ai Pro`** |
| **唤醒协议 (`scheme`)** | `wenwen://` / `dshgo://` | **`wenwenpro://`**（互不抢占） |
| **Provider Authorities** | `cn.wenwenai.app.*` | **`cn.wenwenai.pro.*`**（Shizuku / FileProvider 零冲突） |
| **签名证书** | 主线永久证书 | **独立永久 PKCS12 证书**（已写入本仓库 Actions Secrets） |

## 二开常用目录速查

- `app/lib/ui/` — Flutter 全部界面组件（聊天页、空状态问问双气泡 Logo、百宝箱、设置页、主题色与桌面图标选择器等）
- `app/lib/state/` — Riverpod 全局状态管理、终端状态、会话与插件管理
- `app/lib/l10n/parts/` — 中英文词条分片（修改后执行 `python3 app/tool/l10n_merge.py --no-gen` 即可合并校验）
- `docs/guide/` — 内置用户指南 Markdown（修改后执行 `python3 app/tool/guide_sync.py` 即可同步）
- `app/android/` — Android 原生层（无障碍操控、Shizuku 虚拟屏、悬浮窗桌宠、Proot 容器服务等 Kotlin 插件）
- `brand_assets/` — 问问仔像素桌宠原图与品牌视觉资源
- `.github/workflows/build-apk.yml` — 云端一键编译签名 APK 流水线（支持手动 `workflow_dispatch` 或推送 `v*` Tag 触发）

## 跨 AI 接力开发文档

- **[AI_DEV_HANDOFF.md](./AI_DEV_HANDOFF.md)** — **Grok Bot / Muse AI / Gemini Web 接力开发必读手册**（含二开提交演进、当前改动状态、合同审核/公文写作/DESIGN.md 实现说明、核心源码地图与构建约束）。
