# 问问Ai Pro — 跨 AI 接力开发与架构交接手册 (`AI_DEV_HANDOFF.md`)

> **写给接棒的 AI 开发者（Grok Bot / Muse AI / Gemini Web / 其他 Coding Agent）与人类维护者：**
> 本文档用于在新对话或外部 AI 平台绑定本仓库后，**零上下文损耗**地恢复全部二次开发历史、未提交变更、未完成任务、核心源码定位、构建流水线与工程红线。请先通读本文件与根目录 [AGENTS.md](./AGENTS.md)，再开始分析或改代码。

---

## 1. 项目身份与基线信息

| 属性 | 说明 |
| --- | --- |
| **GitHub 仓库** | `https://github.com/tongwei0715/wenwenai-pro`（默认分支 `main`，私有库） |
| **上游基线** | `https://github.com/ccch1mneyyy/dsh-Go`（`v1.4.1` baseline，local remote `upstream`） |
| **产品名称 / 词标** | `问问Ai Pro`（定义于 `app/lib/state/app_info.dart`） |
| **Android 包名 (`applicationId`)** | `cn.wenwenai.pro`（`app/android/app/build.gradle.kts:75`，可与 `cn.wenwenai.app` 共存） |
| **Android Namespace** | `io.github.ccch1mneyyy.dsh_app`（`app/android/app/build.gradle.kts:61`） |
| **Deep Link Scheme** | `wenwenpro://`，MIME `application/vnd.wenwenpro+json`（`app/android/app/src/main/AndroidManifest.xml:181-188`） |
| **Provider Authorities** | `${applicationId}.shizuku`、`${applicationId}.files`、`${applicationId}.mlkitinitprovider` |
| **品牌/预留域名** | `https://wenwenai.cn`、`https://api.wenwenai.cn/v1`、`https://wenwenai.cn/pro/cards.json` |
| **Flutter 版本要求** | `FLUTTER_VERSION: 3.47.7`（CI），Dart SDK `^3.13.4`，Java `17` |

### 架构本质一句话概括
Flutter 原生 UI（`app/lib/`）+ 纯 Dart 客户端（`packages/dsh_client/`、`packages/dsh_remote/`）+ 跑在 Android PRoot Ubuntu 24.04 / Node.js 24 容器内的 DSH 引擎运行时（`runtime/`）。Android 版原生桥接与手机无障碍/Shizuku 操控在 `app/android/`，鸿蒙宿主在 `app/ohos/`。

---

## 2. 二次开发提交历史与设计演进（`origin/main`）

截至交接时，`origin/main` 共有 8 个提交（从旧到新）：

1. `51d5e65` — `feat: initialize WenWenAi Pro (v1.4.1 rebranded standalone baseline)`：基于上游 `v1.4.1` 初始化独立库与共存包名隔离。
2. `0bfd5ef` — `feat(ui): implement WenWenAi Pro 4-tab super-assistant shell, brand header, bento empty deck & quick strip`：初版 4 Tab 底部导航与 Bento 卡片首屏。
3. `e2593bd` — `fix(ui): align GlassSurface border, PhoneBackgroundStatus.effectiveReady, UpdateBadge & ChatEmptyState.idle`：修复交互与状态对齐。
4. `fed86af` — `ci: free 25GB runner disk space before NDK & arm64 APK packaging`：优化 `.github/workflows/build-apk.yml` Runner 磁盘空间。
5. `4c21929` — `feat(wenwen): scrub residual upstream branding, add dual mecha mascots & creative suite 1-6`：
   - 清理 79 个 ARB 分片与文档中的残留上游品牌词；
   - 新增双形态机甲桌宠包 `app/assets/pets/wenwen-mecha/` 与 `app/assets/pets/wenwen-markw/`；
   - 新增「问问百宝箱」微应用工坊 `app/lib/ui/wenwen/wenwen_treasure_box.dart`（内置 10 张卡片 + `https://wenwenai.cn/pro/cards.json` 热更）；
   - 新增 4 套官方签名皮肤切换器 `wenwen_skin_switcher.dart` 与 `app/lib/themes/theme_pack.dart` 联动；
   - 新增模型渠道极速引导卡 `wenwen_provider_guide_card.dart`；
   - 重绘第 4 套桌面图标 `ic_launcher_ink`（赤金甲）。
6. `23d5532` — `fix(wenwen): import readListLiveConnectionProvider & lock non-null WenWenMechaVariant type`：修复编译导入与空安全。
7. `2807b52` — `feat(ui): redesign WenWenAi Pro in pure Gemini minimalist style`（**关键架构转折点**）：
   - 将主界面从“4 Tab 底部栏 + 卡片堆叠”重构为 **纯 Gemini 极简大留白单画布对话壳**；
   - `app/lib/ui/theme/palette.dart`（`DshPalette`）切换为纯净白昼（`#FFFFFF` / `#F8FAFD` / `#F0F4F9`）与曜黑（`#131314` / `#1E1F20`）；
   - 移除首屏 4 Tab 底部栏与快捷条，将「场景百宝箱」「手机屏幕操控」「技能与全部功能」收口到侧边抽屉 `_WenWenDrawerGems`（`app/lib/ui/shell/sessions_drawer.dart:1180-1273`）、首屏胶囊与 `+` 面板（`app/lib/ui/chat/widgets/plus_panel.dart`）；
   - 悬浮桌宠默认保持关闭（`app/lib/pets/pet_prefs.dart`）。
8. `53e8f4c` — `fix(ui): use ChatSuggestion.label & icon in Gemini empty deck`：修复建议胶囊字段引用。

---

## 3. 当前本地未提交改动（务必先了解再继续）

在工作区本地（尚未 `commit` / `push` 到 `origin/main`），已有 **14 个已修改文件**（已完成一轮**找回问问Ai 原创双气泡 Logo** 与**清理安卓通知栏残留文案**，并通过 `flutter analyze --no-pub` 0 Error 校验）：

1. **品牌视觉锚点全部切回原创 `BrandMark` / `BrandLockup`**（替换了 `2807b52` 临时使用的 `WenWenSparkle` 四芒星）：
   - `app/lib/ui/shell/brand_mark.dart`：1:1 双气泡问答 Logo（左上暖阳金提问气泡 + 右下纯白解答气泡 + 电光蓝问号）。
   - `app/lib/ui/wenwen/wenwen_empty_deck.dart`：首屏问候语上方改为 `BrandMark(size: 40)`。
   - `app/lib/ui/wenwen/wenwen_sparkle.dart`：将问候语渐变色板 `wenwenSparkleColors` 调整为与 Logo 呼应的电光蓝系（`0xFF1E40AF`、`0xFF2F5BFF`、`0xFF0EA5E9`）。
   - `app/lib/ui/chat/chat_header.dart`：顶栏品牌位使用 `BrandMark` / `BrandLockup`。
   - `app/lib/ui/shell/sessions_drawer.dart`：左侧抽屉顶栏恢复 `BrandLockup(height: 19)`。
   - `app/lib/ui/chat/widgets/assistant_message.dart`：AI 回复抬头改为 `BrandMark(size: 20)` + `'问问Ai'`。
2. **Android 原生通知栏与开源许可文案去 DSH 化**：
   - `app/android/app/src/main/res/values-zh/i18n_strings.xml` & `values/i18n_strings.xml`：`本地 DSH` → `问问智能引擎` / `Wenwen Engine`。
   - `app/lib/l10n/parts/shell_zh.arb` & `shell_en.arb`（以及同步生成的 `app_zh.arb`、`app_en.arb`、`app/lib/l10n/gen/app_localizations*.dart`）：更新 `shellUsageTermsBody` 描述。

### 当前静态分析实测状态
最近一次运行 `cd app && flutter analyze --no-pub` **退出码 0（无 Error）**，存在 20 条 warning/info 待顺手清理，主要集中在二开文件：
- `app/lib/ui/wenwen/wenwen_empty_deck.dart:62`：`chatClock` 为 `@visibleForTesting` 成员（`invalid_use_of_visible_for_testing_member`）。
- `app/lib/ui/shell/brand_mark.dart:3,7`：未使用的 `package:flutter/rendering.dart` 与 `brand_glyph.g.dart`。
- `app/lib/ui/wenwen/wenwen_provider_guide_card.dart:3,9,11,25`：未使用的导入与可选参数 `api`。
- `app/lib/ui/wenwen/wenwen_companion_tab.dart:11`：多余导入 `segmented_pill.dart`。

---

## 4. 尚未完成的开发任务与精准实现蓝图

上一轮会话因模型配额耗尽中断，正准备把用户指定的 **3 个外部 GitHub Skill / 设计仓库**深度集成进问问Ai Pro。接棒 AI 请按以下蓝图继续推进：

### 任务 1：底层内置 + 前端百宝箱双层植入「合同审核」与「公文写作」Skill

#### 目标来源仓库
1. **合同审核**：`https://github.com/CSlawyer1985/contract-review-pro`
   - V4.0 自包含专业合同审核 Skill：7 步工作流（客户识别+立场声明 → review-state → 框架审阅 → 类型路由 → 5 类通用门禁+16 个专项门禁 → 终稿三件套+HTML 可视化报告 → 8 维度风险评分与修订 5 分类路由）。
   - 核心文件：`SKILL.md`、`references/`、`data/`、`scripts/ooxml_lite.py`、`main.py`、`skill.json`、`assets/`。
2. **公文写作**：`https://github.com/Liuxiangjian-ai/official-document-skill`
   - 中文公文起草、润色、去 AI 味（anti-AI pass + humanizer pass）与质量评分 Rubric，含 `SKILL.md`、`examples/`、`tests.md`（纯文本 Markdown）。

#### 本项目内置 Skill 挂载机制（关键源码：`app/lib/ui_config/ui_skill.dart`）
1. **资源存放目录**：`app/assets/skills/<skill-name>/`
   - 每个内置 Skill 必须包含 `manifest.json`（参考 `app/assets/skills/pet-theme/manifest.json`）：
     ```json
     {
       "name": "<skill-name>",
       "files": {
         "扁平或相对资源键": "写入容器技能目录后的相对路径"
       }
     }
     ```
   - `SKILL.md` 的 YAML Frontmatter 中**必须包含托管标记行**：`# dsh-go:managed`（见 `ui_skill.dart:60,111-115`），App 每次启动本地引擎时会自动比对文本并原子写入容器 `$DSH_HOME/skills/<skill-name>/`；用户删掉该标记行后 App 将不再覆盖。
   - **重要技术坑点（必读！）**：`loadUiSkillBundle()`（`ui_skill.dart:90-108`）通过 `rootBundle.loadString(key, cache: false)` 加载 `manifest.json` 中列出的每一个文件！**这意味着 `manifest.json` 只能映射纯 UTF-8 文本文件**（`.md` / `.py` / `.json` / `.txt` / `.yaml` / `.html` 等）。导入 `contract-review-pro` 时，**务必排查并剔除二进制文件**（如 `.png` / `.docx` / `.ttf` 等），否则运行时 `loadString` 会抛异常并被 `extraSkillLoadersProvider` 静默跳过！
2. **注册到 Flutter 资源清单**：`app/pubspec.yaml` 的 `flutter.assets:`（目前第 196–201 行已注册 `dsh-go-ui`、`dsh-go-plugin`、`dsh-go-guide`、`dsh-go-support`、`companion-adapt`、`pet-theme`），补充：
   - `- assets/skills/contract-review-pro/`（及必要的子目录声明，Flutter 不会自动递归子目录，**每个含文件的子目录都要在 `pubspec.yaml` 单独列一行或保持文件扁平映射**！）
   - `- assets/skills/official-document/`
3. **注册到自动安装列表**：`app/lib/ui_config/ui_skill.dart` 第 177–186 行的 `extraSkillLoadersProvider` 中追加两项 `() => loadUiSkillBundle(null, '<skill-name>')`。
4. **前端「场景百宝箱」与首屏联动**：
   - 修改 `app/lib/ui/wenwen/wenwen_treasure_box.dart` 中的 `builtInWenWenWorkflows`：
     - 将原有通用 `contract-shield`（第 326 行）升级为直连 `contract-review-pro` 满血技能流（含甲方/乙方/中立立场、交易类型、重点条款、审查口径等参数，并在 `promptTemplate` 中明确指示智能体读取 `$DSH_HOME/skills/contract-review-pro/SKILL.md` 按 7 步流程执行）；
     - 新增「公文写作与润色」置顶卡片（文种选择：通知/请示/报告/函/纪要/讲话稿，风格/去 AI 味强度，核心事实要点输入框），在 `promptTemplate` 中引导调用 `$DSH_HOME/skills/official-document/SKILL.md`。
   - 可选：在 `app/lib/ui/wenwen/wenwen_empty_deck.dart` 首屏建议胶囊区增加高频入口或保留「场景百宝箱」入口并在百宝箱内将这两张置顶。

### 任务 2：学习并融合 `VoltAgent/awesome-design-md` 网页设计规范
- 仓库：`https://github.com/VoltAgent/awesome-design-md`（收录 84 套 `design-md/<brand>/DESIGN.md` 设计系统规范）。
- 建议落地方向（可二选一或并行）：
  1. **能力输出**：挑选代表性高水准 `DESIGN.md`（如极简文档/SaaS/移动端风格），封装进「网页与 UI 设计工坊」百宝箱卡片或内置 Skill，让用户在手机端生成 HTML/网页/卡片时直接具备大厂设计规范与 Token；
  2. **自身规范化**：在项目根目录编写一套属于问问Ai Pro 的 `DESIGN.md`（沉淀当前的 Gemini 极简白昼/曜黑 Token + `BrandMark` 电光蓝金 + 4 套签名皮肤规范），方便后续 AI 写前端零跑偏。

### 任务 3：代码质量收尾与云端 APK 构建
1. 清理 `flutter analyze` 的 20 条 warning/info。
2. 若修改了 ARB 文案或用户指南，执行生成与校验脚本（见第 6 节）。
3. 推送 `main` 后，可在 GitHub Actions 手动触发 `.github/workflows/build-apk.yml`（`workflow_dispatch`）或打 `v*` tag 构建签名的 `arm64` APK（注意检查 `NOTICE_DERIVATIVE.md`、`THIRD_PARTY_NOTICES.md` 与签名 Secret 无需改动）。

---

## 5. 核心源码地图（二次开发高频目录）

```text
app/lib/ui/wenwen/                  # 问问Ai Pro 专属二开 UI 模块
├── wenwen_empty_deck.dart          # [现役] Gemini 极简风首屏（BrandMark + 渐变问候 + 胶囊）
├── wenwen_sparkle.dart             # [现役] 渐变文字组件 WenWenGradientText 与电光蓝渐变色板
├── wenwen_treasure_box.dart        # [现役] 问问百宝箱（10+ 微应用参数表单 & cards.json 热更）
├── wenwen_skin_switcher.dart       # [现役] 4 套问问官方签名皮肤选择器（联动机甲形态）
├── wenwen_mecha_avatar.dart        # [现役] 双形态机甲动态头像与流式 HUD 指示器
├── wenwen_provider_guide_card.dart # [现役] 模型渠道一键预填引导卡（含 api.wenwenai.cn 预留）
├── wenwen_tab_state.dart           # [现役] composeInWenWenChat() 跨页填入提示词工具函数
├── wenwen_bottom_dock.dart         # [历史] 2807b52 改版前 4-Tab 架构遗留文件（当前主壳未挂载）
├── wenwen_quick_strip.dart         # [历史] 改版前快捷条遗留
├── wenwen_skills_tab.dart          # [历史] 改版前技能 Tab 遗留
├── wenwen_companion_tab.dart       # [历史] 改版前伴侣 Tab 遗留
└── wenwen_studio_tab.dart          # [历史] 改版前工作台 Tab 遗留

app/lib/ui/shell/
├── brand_mark.dart                 # 问问Ai 原创双气泡问号 Logo（BrandMark / BrandLockup）
├── home_shell.dart                 # 主壳（单画布 + 左侧滑抽屉 + 右侧快捷面板）
└── sessions_drawer.dart            # 侧边栏（含 _WenWenDrawerGems 百宝箱/控屏/功能入口）

app/lib/ui/chat/
├── chat_header.dart                # 悬浮玻璃顶栏 + 模型胶囊 + BrandMark
├── chat_screen.dart                # 对话主屏幕与输入底座编排
└── widgets/
    ├── assistant_message.dart      # AI 回复气泡抬头（BrandMark + '问问Ai'）
    └── plus_panel.dart             # '+' 拓展面板（含百宝箱/控屏快捷入口）

app/lib/ui/theme/
├── palette.dart                    # DshPalette（白昼 #FFFFFF/#F0F4F9 与曜黑 #131314/#1E1F20）
├── surfaces.dart                   # GlassTier (chrome / sheet / card / pill)
└── accent.dart                     # 强调色与中性色阶

app/lib/ui_config/
└── ui_skill.dart                   # 内置 Skill 自动解压写入 $DSH_HOME/skills/ 的核心引擎

app/assets/skills/                  # 内置 Skill 资源目录（受 pubspec.yaml 管理）
app/lib/l10n/parts/                 # 中英文文案分片（*.arb 与 *_en.arb）
.github/workflows/build-apk.yml     # arm64 Release APK 云端签名打包流水线
```

---

## 6. 关键工程约束与验证命令（改完必跑）

1. **禁止手改生成物**：
   - 修改 `app/lib/l10n/parts/*.arb`（中英文需同步）后，执行：`python3 app/tool/l10n_merge.py`（检查模式用 `--check`），再在 `app/` 下跑 `flutter gen-l10n`；禁止直接手改 `app/lib/l10n/gen/*`。
   - 修改 `docs/guide/` 后，执行：`python3 app/tool/guide_sync.py`（检查模式用 `--check`）。
   - 修改 `sdk/plugin-kit/skill/` 后，执行：`node sdk/plugin-kit/scripts/sync-skill.mjs`。
2. **代码与测试验证命令**：
   ```bash
   python3 app/tool/l10n_merge.py --check
   python3 app/tool/guide_sync.py --check
   (cd app && flutter pub get && flutter analyze && flutter test)
   ```
3. **GitHub Actions 打包原理**：
   - `.github/workflows/build-apk.yml` 会自动从上游 `ccch1mneyyy/dsh-Go` Release `v1.4.1` 提取 `assets/runtime/*` 与 PRoot/tawcroot 原生 `.so`，再使用仓库 Secrets（`KEYSTORE_BASE64`、`KEYSTORE_PASSWORD`、`KEY_PASSWORD`、`KEY_ALIAS`）签名输出 `wenwen-ai-pro-<ver>-arm64.apk`。
   - **因此无需把 `runtime/out/` 等大体积二进制提交进 Git 仓库**，保持仓库源码轻量即可。
4. **安全与隐私红线**：
   - 严禁将任何 keystore（`.p12`）、密码、API Key、Token 写入仓库文件。
   - 不提交 `git add .` / `git add -A`，只暂存明确文件路径。

---

## 7. 给 Gemini Web / Grok Bot / Muse AI 绑定本仓库的特别提示

- **仓库体量提醒（Gemini Web 必看）**：本仓库因包含完整桌面/资源/测试文档，总追踪文件数为 **10,427 个**（不含 `.git` 约 600 MB，其中 `app/` 约 392 MB、`runtime/` 约 169 MB）。
  - **Gemini Web** 的「Import code」单次导入上限为 **5,000 个文件 / 100 MB**，直接导入整个仓库 URL 大概率会触发超限报错；建议使用 **方案 A（只传核心源码包）** 或 **方案 B（在仓库开一个仅保留 `app/lib/`、`app/assets/skills/`、`AI_DEV_HANDOFF.md`、`AGENTS.md` 等的轻量分支供 Gemini Web 导入）**。
  - **Grok Bot（GitHub 连接器）** 与 **Muse AI（Meta Muse AI GitHub App / MCP）** 按需通过 GitHub API 或云端克隆读取文件，可直接绑定 `https://github.com/tongwei0715/wenwenai-pro` 并配合本文档作为索引入口。
