# 问问Ai Pro — 单仓架构与跨 AI 接力开发手册 (`AI_DEV_HANDOFF.md`)

> **写给后续接棒的 AI 开发者（Claude Code / Codex / Antigravity / Cursor / Gemini / Grok）与人类维护者：**
> 请先按顺序通读 [AGENTS.md](./AGENTS.md)（`CLAUDE.md` 软链指向此文件）与本文档，再结合 [DESIGN.md](./DESIGN.md) 与 [docs/architecture.md](./docs/architecture.md) 开展开发，即可在零历史包袱下接续工作。
> **文档真源原则**：源码、测试与本地门禁脚本永远是最终事实来源；不要从旧提交消息里猜测文件结构。
> **开发日志**：每次工作完成后将做法、改动与验证结果记入 [DEVELOPMENT_LOG.md](./DEVELOPMENT_LOG.md)，后续 Agent 从最新条目接续。

---

## 1. 单仓合仓结论与项目身份

2026-12-13 起，团队确认**合仓并长期只维护 `tongwei0715/wenwenai-pro` 这一个仓库**，产品身份与包名统一为 **「问问Ai Pro」**。

- **历史双仓关系与现状**：
  - 历史仓库 `tongwei0715/wenwenai-plus`（旧包名 `cn.wenwenai.app`，停留在 `v1.7.1`，依赖 3,707 行正则脚本 `scripts/rebrand_wenwenai.py` 每次重置重塑，已在同步上游 `v1.8.x` 时因 `whaleIslandTitle` 等新词条持续报错）**不再作为功能开发仓**；
  - 原 `wenwenai-plus` 中的全部品牌与功能亮点（`UsageBuild.active = false` 零遥测、双气泡开屏动画 `whale_painter.dart`、网页工作台品牌注入 `dsh_web_sidebar.js` / `dsh_web_phone.js`、`brand_assets/` 图标与桌宠素材）**已全部整合进 `wenwenai-pro` `1.8.2`**。
  - 若旧设备曾安装过 `cn.wenwenai.app` 或调试签名包，更换正式签名 `cn.wenwenai.pro` 前需先卸载旧包（包名与签名不同，不可直接覆盖升级）。

| 属性 | 当前统一事实 | 真源位置 |
| --- | --- | --- |
| **唯一主仓** | `https://github.com/tongwei0715/wenwenai-pro`（Public，默认分支 `main`，`gh-pages` 托管 `wenwenai.cn`） | `git remote origin` |
| **上游追踪源** | `https://github.com/ccch1mneyyy/dsh-Go.git` | `git remote upstream` |
| **当前基线版本** | `2.4.0`（上游容器底包 `RUNTIME_BASE_TAG: v2.4.0`，`build-apk.yml` 自动同步发布至 `wenwenai.cn`） | `app/pubspec.yaml` · `app/lib/state/app_info.dart` · `.github/workflows/build-apk.yml` |
| **应用名称 / 词标** | `问问Ai Pro` | `app/lib/state/app_info.dart` · `app/android/app/build.gradle.kts` |
| **Android `applicationId`** | `cn.wenwenai.pro`（`.run` 变体 `.run`，`.test` 变体 `.test`） | `app/android/app/build.gradle.kts` · `app/android/app/src/main/res/xml/shortcuts.xml` |
| **Android `namespace`** | `io.github.ccch1mneyyy.dsh_app`（**严禁修改**） | `app/android/app/build.gradle.kts` |
| **Deep Link Scheme** | `wenwenpro://`（`LinksPlugin.kt` 同时兼容 `wenwen://` 与 `dshgo://`） | `app/android/app/src/main/AndroidManifest.xml` · `LinksPlugin.kt` |
| **分享码扩展名 / MIME** | `.wenwen` / `application/vnd.wenwenpro+json`（兼容 `application/vnd.dshgo+json`） | `ShareNames.kt` · `app/lib/share_code/share_codec.dart` · `AndroidManifest.xml` |
| **应用内更新与官网** | `updateRepo = 'tongwei0715/wenwenai-pro'`；Release 构建通过 `--dart-define=DSH_UPDATE_FEED=https://wenwenai.cn/dsh-go/update.json` 指向官网 OTA | `app/lib/update/update_config.dart` · `.github/workflows/build-apk.yml` |
| **统计遥测** | `UsageBuild.active = false`（Release 默认彻底关闭） | `app/lib/usage/usage_net.dart` |
| **工具链基准** | `Flutter 3.47.7` · `Dart ^3.13.3` · `Java 17` · `Gradle 9.3.1` | `.github/workflows/ci.yml` · `.github/workflows/build-apk.yml` |
| **开源协议** | `AGPL-3.0` | [LICENSE](./LICENSE) · [NOTICE_DERIVATIVE.md](./NOTICE_DERIVATIVE.md) |

---

## 2. 三层隔离架构与核心源码地图

为彻底告别 `wenwenai-plus` 单文件正则重塑在跨大版本时的脆弱性，`wenwenai-pro` 采用 **三层隔离架构**：

### Layer 1：独立增量资产层（与上游源码零文件冲突）

所有可独立新增的品牌逻辑、词条、技能与桌宠均放进专属目录/分片，未来 `git merge upstream/vX.Y.Z` 时这些文件几乎不会发生三方冲突：

- **专属 UI 与品牌总控（`app/lib/ui/wenwen/`，共 10 个现役文件）**：
  - `wenwen_brand_hooks.dart` — 品牌中枢：`WenWenBrand`（电光蓝 `#2F5BFF` / 思考态提亮、`isMechaPersona` 主题+桌宠驱动人格分层、`headerStatus` 顶栏词映射）、`WenWenWaitingIndicator`（等待首字双气泡呼吸脉冲）、`WenWenReplyHeader`（AI 回复抬头）、`WenWenDrawerGems`（抽屉高频入口）、`WenWenSetupSpotlight`（首次解压等待轮播）。
  - `wenwen_update_dialog.dart` — 新版本雾蓝毛玻璃居中升级弹窗（`WenWenUpdateDialog` / `showWenWenUpdateDialog` / `extractReleaseHighlights`：双气泡标 + 四芒星呼吸流光 + 金属版本号胶囊 + 精选 3 条亮点 + 无损数据提示 + 「稍后 / 立即升级」闭环，支持关于页效果预览）。
  - `wenwen_empty_deck.dart` — 极简空白对话首屏（`WenWenEmptyDeck`，含 `BrandMark`、渐变问候、动态读取 `DshSurfaces` 的建议胶囊、`WenWenEvolutionController` 自动晋升的高频自适应智能胶囊与百宝箱入口）。
  - `wenwen_sparkle.dart` — 问候语渐变动效与电光蓝渐变色板（`WenWenGradientText` 等）。
  - `wenwen_treasure_box.dart` — 「问问百宝箱」可视化微应用表单页（`WenWenTreasureBoxPage`、`WenWenWorkflowCardIcon`，整合 `contract-review-pro` / `official-document` / `web-design-studio` 等预置工作流、支持关键词搜索/「常用与进化」智能分类、本机自定义卡片、首页置顶与可选 `cards.json` 离线防锁死拉取）。
  - `wenwen_evolution_page.dart` — 「问问进化中枢」（`WenWenEvolutionPage`、`showWenWenCreateWorkflowSheet`，展示经验规则/自造微应用/常用频次等端侧进化指标，支持一键触发四维进化任务、手写创建/删除/置顶微应用卡片及同步扫描容器进化资产）。
  - `wenwen_skin_switcher.dart` — 4 套问问官方签名皮肤选择器（`WenWenOfficialSkinStrip`：默认「问问电光 · 问问电光玻璃」、`wenwen-crimson-markw`、`wenwen-obsidian-gold`、`wenwen-oriental-paper`）。
  - `wenwen_mecha_avatar.dart` — 双形态机甲动态头像与 HUD 指示器。
  - `wenwen_provider_guide_card.dart` — 「模型与渠道」顶部接入引导卡（`WenWenProviderGuideCard`）。
  - `wenwen_tab_state.dart` — `composeInWenWenChat()` 跨页回填对话草稿助手（注：早期 4-Tab 架构的 5 个废弃遗留文件已删除）。
- **专属纯状态层**：
  - `app/lib/state/wenwen_evolution_state.dart` — `WenWenWorkflowField`、`WenWenWorkflowCard`、`WenWenEvolutionController`、`wenwenRootfsResolverProvider`（无 `ui/` 依赖，持久化高频次数/置顶与用户微应用，并读写本机 `$DSH_HOME/wenwen/{playbook.md,custom_cards.json}` 与 `$DSH_HOME/skills/user-*`）。
- **独立双语词库分片**：
  - `app/lib/l10n/parts/wenwen_zh.arb` 与 `app/lib/l10n/parts/wenwen_en.arb`。
  - **规则**：新增 Pro 专属文案一律放进这两个分片，不要混入上游原有分片；仅当需要清洗上游新增/残留品牌词时，才在对应 `*_zh.arb` / `*_en.arb` 最小修改后重跑 `l10n_merge.py`。
- **5 套内置托管技能（`app/assets/skills/`）**：
  - `contract-review-pro/`、`official-document/`、`web-design-studio/`、`wenwen-self-evolve/`（4 套 Pro 技能）+ `dsh-go-visual/`（上游 `v2.1.0` 新增视觉设计技能）
  - 挂载位置：`app/pubspec.yaml`（assets 声明）、`app/lib/ui_config/ui_skill.dart`（四项 Pro 常量 + `visualSkillName` 及 `extraSkillLoadersProvider`）、Android 原生预安装器 `ManagedSkillInstaller.kt` 与单测 `ManagedSkillInstallerTest.kt`、iOS `EngineSkills.swift` 及鸿蒙 `ManagedSkillCore.ets`。
- **内置桌宠配置与改名「问问」（`app/assets/pets/`）**：
  - 界面仅展示 `wenwen-muse/` 一款内置宠物，中文显示名统一为 **「问问」**（英文 `WenWen`，已清除所有可见 `Muse` 字样以规避侵权风险；内部目录名与 `defaultPetId = 'wenwen-muse'` 保留用于兼容老存档）。
  - `wenwen-mecha/`、`wenwen-markw/` 与原版 `deepy-whale`、`whale-girl`、`pink-fish` 资产仍保留在 `builtInPets`（`app/lib/pets/pet_prefs.dart`）与 `pubspec.yaml` 中防止上游合并冲突，通过 `pet_picker.dart` 的 `_wenwenBuiltInPets` / `_retiredBuiltInPets` 对用户隐藏，且皮肤切换已解除机甲联动。
- **视觉与设计资产**：
  - [DESIGN.md](./DESIGN.md)：颜色、字体、玻璃材质、圆角、`BrandMark` 与电光蓝 Token 唯一真源。
  - `brand_assets/`：图标源图与原生问问桌宠序列帧原图；Android 桌面自适应图标落地于 `app/android/app/src/main/res/mipmap-*/` 与 `values/ic_launcher_background.xml`。

### Layer 2：上游文件极薄挂载点清单（升级上游时逐行核对）

上游UI文件尽量只保留 1～2 行导出/开关调用，具体落点如下：

| 类别 | 文件路径 | 挂载符号 / 改造内容 |
| --- | --- | --- |
| 对话顶栏 | `app/lib/ui/chat/chat_header.dart` | `WenWenBrand.headerStatus(...)`、`AppInfo.wordmark` |
| 首屏空状态 | `app/lib/ui/chat/empty_state.dart` | `if (packId == null || packId.startsWith('wenwen-')) return WenWenEmptyDeck(...)` |
| AI 回复流 | `app/lib/ui/chat/widgets/assistant_message.dart` | `WenWenWaitingIndicator()` 与 `WenWenReplyHeader()` |
| `+` 扩展面板 | `app/lib/ui/chat/widgets/plus_panel.dart` | 打开 `WenWenTreasureBoxPage()` 行入口 |
| 思考胶囊 | `app/lib/ui/chat/widgets/thinking_pill.dart` | 使用 `WenWenBrand.thinkingColor(theme.brightness)` 替换原版硬编码蓝 |
| 首次解压页 | `app/lib/ui/onboarding/runtime_setup_page.dart` | 安装/等待态展示 `WenWenSetupSpotlight()` |
| 模型渠道页 | `app/lib/ui/providers/providers_page.dart` | 顶部插入 `const WenWenProviderGuideCard()` |
| 外观主题页 | `app/lib/ui/settings/appearance/appearance_page.dart` | 顶部插入 `const WenWenOfficialSkinStrip()` |
| 侧边抽屉 | `app/lib/ui/shell/sessions_drawer.dart` | 顶部插入 `WenWenDrawerGems(...)` |
| 分享长图 | `app/lib/ui/share/share_card.dart` | `ShareTemplate.wenwen` 问问签章版模板与纯文本域名落款 |
| 桌宠选择器 | `app/lib/ui/pets/pet_picker.dart` | `_wenwenBuiltInPets` 仅展示「问问」（`wenwen-muse`），`_retiredBuiltInPets` 隐藏机甲与 Mark-W |
| 聊天输入框手势 | `app/lib/ui/chat/composer.dart` | 移除空 `TextField` 外层 `VoicePressTarget` 长按抢语音拦截，恢复空框长按粘贴，仅保留右侧麦克风点按/长按说话 |
| 精简与去噪挂载 | `slim_mode_state.dart`、`ask_ai.dart`、`root_gate.dart`、`pet_settings_page.dart`、`overlay_settings_tile.dart`、`workshop_browse.dart`、`workshop_catalog_state.dart`、`workshop_publish_form.dart` | 退役 `whaleIsland`、向导完成前锁定「问 AI」、跳过官方下载渠道页、隐藏宠物伴侣落款/悬浮伴侣项及工坊「伙伴」 |
| 品牌基础件 | `app/lib/ui/shell/brand_mark.dart` | 原创双气泡问答 Logo（`BrandMark` / `BrandLockup`） |
| 启动动画 | `app/lib/ui/launch/whale_painter.dart` | `// WENWEN_LAUNCH_LOGO_ANIMATION` 双气泡开屏动效 |
| 主题与配色 | `app/lib/ui/theme/accent.dart`、`palette.dart`、`app/lib/themes/theme_pack.dart` | 问问电光蓝（`#2554E8` / `#A6C2FF`）、白昼/曜黑基调、3 套 Pro `ThemePack` |
| 网页工作台 | `app/assets/web/dsh_web_sidebar.js`、`dsh_web_phone.js` | `// WENWEN_WEB_BRAND_PATCH` |
| 去痕微调页 | `app/lib/ui/whale_island/whale_island_poster.dart`、`app/lib/ui/settings/voxel_badge.dart`、`market_tab.dart`、`remote_screen.dart`、`network_details_sheet.dart`、`engine_screen.dart`、`conversation_overview.dart`、`settings_screen.dart`、`diagnostics_page.dart`、`about_page.dart`、`welcome_page.dart`、`share_panel.dart`、`share_export.dart` | 清理面向用户的 `DSH` / `DSH Remote` / `dshfind` / `dsh.r2049.cn` / 上游作者及旧海报字样，或抽改为问问词条 |

### Layer 3：自动化品牌与协议门禁

- **[tooling/check_brand_hygiene.py](./tooling/check_brand_hygiene.py)** + **[tooling/test_check_brand_hygiene.py](./tooling/test_check_brand_hygiene.py)**：
  - 强断言 Pro 身份隔离（`cn.wenwenai.pro`、`问问Ai Pro`、`wenwenpro://`、`updateRepo = 'tongwei0715/wenwenai-pro'`、`updateDownloadOrigin = ''`、`updateMirrorOrigin = ''`）；
  - 强断言底层协议与 4 大 Pro 技能未被误删（`/dsh-go/v1/inventory`、`dsh-go/view`、`dsh-go:plugins`、`# dsh-go:managed`、`contract-review-pro` / `official-document` / `web-design-studio` / `wenwen-self-evolve`，并强制校验 Dart/Android/iOS/OHOS 四端白名单一致）；
  - 全量扫描 `app/lib/l10n/parts/*.arb`、`app/android/app/src/main/res/values*/*.xml`、`docs/guide/**/*.md`、`app/lib/ui/**/*.dart` 中的用户可见上游品牌词残留。
- 已接入 [.github/workflows/ci.yml](./.github/workflows/ci.yml) 与 [.github/workflows/build-apk.yml](./.github/workflows/build-apk.yml)。

---

## 3. 不可逾越的工程与协议红线

1. **底层引擎与协议 100% 保持原版兼容**：
   - `packages/` 与 `runtime/` **原则上零修改**，容器能力与通信行为完全跟随上游 Release 运行时。
   - **绝对不要替换内部协议标识符**：
     - `/dsh-go/v1/*`（插件清单/状态路由）
     - `dsh-go/view`（插件视图协议）
     - `dsh-go:plugins`（聊天内插件胶囊 ID）
     - `# dsh-go:managed`（内置技能托管标记，`ui_skill.dart` 强校验）
     - Android `namespace = "io.github.ccch1mneyyy.dsh_app"`（避免全仓 Kotlin/JNI 包名大重构，Java/JNI 与上游运行时直接兼容）
     - `PhoneNotificationMarker.PREFIX = "[DSH]"`（无障碍归属过滤前缀，见 `app/android/.../phone/PhoneNotificationMarker.kt`）
     - `LinksPlugin.kt` 内将 `wenwenpro://` / `wenwen://` 重写为内部路由 `dshgo://` 的逻辑
     - `AppInfo.remoteConsole` / 默认中继连接底层宿主配置（仅在 UI 显示层面隐藏上游域名，不要破坏真实中继连接）。
2. **禁止手改任何生成产物**：
   - 改 `app/lib/l10n/parts/*_{zh,en}.arb` → 必须跑 `python3 app/tool/l10n_merge.py`（检查模式 `--check`）和 `(cd app && flutter gen-l10n)`；禁止手改 `app/lib/l10n/app_{zh,en}.arb` 与 `app/lib/l10n/gen/`。
   - 改 `docs/guide/**/*.md`（Android 与 `harmony/` 的中英共 4 套目录需同步）→ 必须跑 `python3 app/tool/guide_sync.py`。
   - 改 `sdk/plugin-kit/skill/` → 必须跑 `node sdk/plugin-kit/scripts/sync-skill.mjs`。
3. **凭据与 Git 安全红线**：
   - 严禁把 `.p12` / `.jks`、`key.properties`、密钥、Token 写入仓库或提交进 Git。
   - 严禁使用 `git add .` 或 `git add -A`，必须显式逐路径暂存；未经用户明确要求不执行 `commit`、`push`、`tag` 或触发发版。

---

## 4. 同步上游 `dsh-Go` 新版本标准作业流程（Upstream Sync SOP）

当上游 `ccch1mneyyy/dsh-Go` 发布新 Release（假设目标标签 `vX.Y.Z`）时，优先通过 [tooling/upstream_sync_helper.py](./tooling/upstream_sync_helper.py) 与 Orca 每 4 小时自动化流水线增量同步（**禁止 `git fetch upstream --tags` 以防与 Pro 自身标签冲突**）：

1. **零 Token 预检与隔离工作树**：
   ```bash
   python3 tooling/upstream_sync_helper.py check --quiet
   # 若退出 0 表示上游已有含 arm64.apk 的新 Release，由 Orca 开设独立 child worktree 后执行三方合流：
   python3 tooling/upstream_sync_helper.py apply-merge --base-tag <旧RUNTIME_BASE_TAG> --target-tag vX.Y.Z
   ```
   - 重点排查上述 **§2 Layer 2** 中的 UI 挂载点 + `build.gradle.kts` / `AndroidManifest.xml` / `update_config.dart` / `usage_net.dart`、`app/lib/ui/remote/channels/*` 及新增多语言 ARB/iOS `.strings`；
   - `packages/`、`runtime/` 直接采用上游新版本。
2. **多语言脱敏与严格递增版本号同步**：
   ```bash
   python3 tooling/upstream_sync_helper.py desensitize-l10n
   python3 tooling/upstream_sync_helper.py bump-version --pro-version <NEXT_PRO_VER> --runtime-tag vX.Y.Z --runtime-sha256 <ARM64_SHA256>
   ```
   - 自动按 `l10n_merge.py` `LANGS`（当前为 `zh/en/ja/ru/es/ko`）补全 `wenwen_<lang>.arb`、清洗 ARB/Android XML/iOS `.strings` 并保护 ICU `{placeholder}`，同时同步 `app/pubspec.yaml`、`app_info.dart`、`docs/guide/{,harmony/}README.md`、`README*.md`、`AI_DEV_HANDOFF.md` 与 `.github/workflows/build-apk.yml`。
3. **运行生成链、门禁与 Flutter 回归**：
   ```bash
   (cd app && flutter pub get)
   python3 app/tool/l10n_merge.py && python3 app/tool/guide_sync.py
   python3 tooling/check_brand_hygiene.py && python3 tooling/check_docs_hygiene.py
   python3 -m unittest tooling/test_check_brand_hygiene.py tooling/test_upstream_sync_helper.py
   (cd app && flutter analyze --no-pub)
   ```
   - 确认保留 Pro 本地入口裁减策略（通过 `SlimMode` 屏蔽“伙伴 / 酒馆 / 鲸屿 / Agent 伙伴预设”），并核对 `.gitignore` 凭据拦截未被上游覆盖。
4. **发前强制代码审查门禁（Pre-Push Code Review Gate）**：
   - 在任何 `git commit`、`git push origin main` 或触发 `build-apk.yml` 前，必须独立执行只读代码审查（对照 `.agents/skills/review/SKILL.md` 五轴与全部红线）；
   - 将真实 P0/P1/P2 缺陷修清后重新跑绿全套门禁、`flutter analyze` 与单测，才允许合并推送并发布到 GitHub Release 与 `wenwenai.cn`。
5. **Orca 自动化熔断与推送发版**：
   - Orca 定时任务（`0 */4 * * *`，`Asia/Shanghai`）先以 shell precheck 轮询 `upstream_sync_helper.py check --quiet`（无新版本退出 `1` 即跳过、消耗 0 LLM Token）；有新版本时自动走完第 1~4 步并触发 `.github/workflows/build-apk.yml` 推向用户端（若冲突/测试/审查失败则立即熔断并通知 `bot:stark`，绝不带病推送）。

---

## 5. 构建、签名、CI 与本地 macOS 踩坑实录

### 5.1 云端 CI 与正式签名发版（主要交付通道）

- **[.github/workflows/ci.yml](./.github/workflows/ci.yml)**（Push/PR 自动运行，`CI OK`）：
  - 执行 `l10n_merge.py --check`、`guide_sync.py --check`、`make_replay_viewer.py --check`、`sync-skill.mjs --check`、`check_docs_hygiene.py`、`check_brand_hygiene.py`、`test_check_brand_hygiene.py`、`ios/test-channel-contract.py`、`test_patch_dsh.py`、`(cd app && flutter analyze --no-pub)` 与 Flutter Pro & 架构回归测试。
- **[.github/workflows/build-apk.yml](./.github/workflows/build-apk.yml)**（手动 `workflow_dispatch` 或推送 `v*` Tag 触发）：
  - 自动从上游 `ccch1mneyyy/dsh-Go` Release `RUNTIME_BASE_TAG` 下载 `dsh-go-<VER>-arm64.apk`，提取 `assets/runtime/*` 与 PRoot / `libtawcroot.so` / `libdsh-pty.so` 原生库（跳过耗时 NDK 编译）；
  - 跑完本地化、指南、文档与品牌门禁后，使用仓库 Secrets（`KEYSTORE_BASE64`、`KEYSTORE_PASSWORD`、`KEY_PASSWORD`、`KEY_ALIAS`）正式签名编译 `arm64` APK；
  - 通过 `tooling/release_assets.py --delta-from 0` 生成 `dsh-go-<VER>-arm64.apk`、`wenwen-ai-pro-<VER>-arm64.apk`、`update.json` 与 `SHA256SUMS`，直接创建/更新 GitHub Release 并自动同步 `gh-pages` 分支官网与 `wenwenai.cn/dsh-go/update.json`。
  - **注意**：`build-apk.yml` 已刻意移除 `actions/upload-artifact@v4`，原因是 270MB APK 极易撞上 GitHub 免费账号 500MB Actions Artifact 存储上限导致发 Release 步骤被中断。

### 5.2 本地 macOS 调试版 APK 构建说明

本地宿主机无 Android NDK，也未存放正式签名私钥（仅在 GitHub Secrets），本地编译只能打出 `CN=Android Debug` 签名包。**日常真机验收请默认加 `--side` 参数**，会生成独立包名 `cn.wenwenai.pro.test`（桌面名称「问问Ai Pro 测试」），可直接与手机上云端 `.p12` 正式版 `cn.wenwenai.pro`（「问问Ai Pro」）**双开并存**、免卸载也不影响正式版 OTA 签名（仅当刻意测试主包名覆盖或冷安装时才省略 `--side` 并先卸载正式版）：

1. 从上游 `ccch1mneyyy/dsh-Go` 对应 Release 下载同版本 `dsh-go-<VER>-arm64.apk`，解压 `assets/runtime/*`、`lib/arm64-v8a/libproot*.so`、`libtalloc.so`、`libandroid-shmem.so` 到 `runtime/out/arm64-v8a/`，解压 `libtawcroot.so` 到 `runtime/out-tawcroot/jniLibs/arm64-v8a/` 并写入 `runtime/out-tawcroot/manifest.json`（`{"schema":2,"artifacts":[{"abi":"arm64-v8a","path":"jniLibs/arm64-v8a/libtawcroot.so"}]}`），解压 `libdsh-pty.so` 到 `runtime/out-root-pty/jniLibs/arm64-v8a/` 并写入 `runtime/out-root-pty/manifest.json`（`{"schema":1,"artifacts":[{"abi":"arm64-v8a","path":"jniLibs/arm64-v8a/libdsh-pty.so"}]}`），随后跑 `python3 -I tooling/check_runtime_bundle.py arm64` 校验。
2. 构建命令（按当前维护机 JDK 17 路径调整 `JAVA_HOME`）：
   ```bash
   env JAVA_HOME=/Users/stark-tw/dev/jdk-17/Contents/Home DSH_MAVEN_MIRRORS=0 \
     bash tooling/build-apk.sh -f arm64 --side --build-name 2.1.001 --keep-daemon --no-companion --no-star -- \
     --dart-define=DSH_UPDATE_MIRROR= --dart-define=DSH_UPDATE_FEED=https://wenwenai.cn/dsh-go/update.json
   ```
   （本地 Gradle 9.3.1 压缩包如从官方源已缓存于 `~/.gradle/wrapper/dists/gradle-9.3.1-all/`，关闭代理镜像环境变量 `DSH_MAVEN_MIRRORS=0` 可避开截断或超时。）

### 5.3 已踩实并固化的 10 个技术坑点

1. **禁止在仓库根目录执行 `flutter analyze`**：根目录扫描会误撞 `tooling/ohos/tests/fixtures/framework/text_selection.dart`（上游刻意制造语法错误的鸿蒙固件测试夹具）并报 79,000+ 假错；必须只在 `app/` 下执行 `flutter analyze --no-pub`。
2. **macOS 默认 Python 为 `3.9.6`**：任何在本地执行的 `tooling/*.py` 脚本顶部必须保留 `from __future__ import annotations`，否则会因 `str | None` 联合类型语法报错（`tooling/build_number.py`、`tooling/release_assets.py`、`tooling/check_brand_hygiene.py` 均已补齐）。
3. **macOS 本地运行 Widget 测试需指定 CJK 字体目录**：`app/test/flutter_test_config.dart` 与 `app/test/support/test_fonts.dart` 默认查找 Ubuntu 的 `/usr/share/fonts/noto-cjk/NotoSansCJK-Light.ttc`；本机已在 `~/.local/share/fonts/noto-cjk/` 放置 NotoSansCJK 字体（不入库），macOS 跑 `flutter test` 时须加 `DSH_TEST_FONT_DIR="$HOME/.local/share/fonts/noto-cjk"`，否则中文渲染成方块会触发大量假失败（跨平台黄金截图仍以 CI Linux 为准，界面实测靠签名 APK 上真机验证）。
4. **`guide_sync.py` 粗体标签强校验**：`docs/guide/` 及其 `harmony/` 子目录中所有 `**加粗**` 词组必须与对应语言 `app_*.arb` 或 Android XML 字符串逐字匹配（例如将 ARB 改为 `社区精选源` / `问问` 时，必须同步修改 4 套 guide 文档中的对应粗体字）。
5. **内置 Skill 仅允许纯文本 + 必须注册目录**：`app/lib/ui_config/ui_skill.dart` 通过 `rootBundle.loadString` 加载 `manifest.json` 列出的所有文件，禁止打入图片/Word 等二进制文件；`SKILL.md` Frontmatter 必须包含 `# dsh-go:managed`，且每个有文件的子目录都要列在 `app/pubspec.yaml`。
6. **`build.gradle.kts` `VariantResources` 硬断言包名**：构建任务要求 `app/android/app/src/main/res/xml/shortcuts.xml` 中的 `android:targetPackage` 必须等于 `"cn.wenwenai.pro"`；若改动包名，须同步修改 `build.gradle.kts`、`shortcuts.xml`、`tooling/release_assets.py`、`tooling/check_brand_hygiene.py` 与 `AndroidManifest.xml`。
7. **禁止并发执行多个 `flutter` 命令**：同时运行 `flutter analyze` 与 `flutter test`（或多个并发 `flutter test` 进程）会触发 `app/build/native_assets/macos/libsqlite3.dylib` 锁竞争假报错；macOS 多套件联跑应合并为单条命令并加 `-j 4` 防动画超时，同时用 `--name '^(?!.*golden|.*diagnostics_export_|.*app_icon_picker \()'` 跳过 Linux 字体黄金图对比（避免在 `app/test/**/failures/` 留下失败截图）。
8. **云端 Gradle 堆内存与参数覆写须走 `$HOME/.gradle/gradle.properties`**：280MB+ APK 混淆压缩签名需大内存，但不要修改上游高频共享的 `app/android/gradle.properties`（防合并冲突），也不要把 `-Xmx6144m` 放进 `GRADLE_OPTS`（`gradlew` 会将其同时传给 wrapper 客户端 JVM 造成双倍占内存）；统一在 `.github/workflows/build-apk.yml` 构建前写入 `$HOME/.gradle/gradle.properties`（优先级高于项目级 properties，Public 16GB Runner 配 `-Xmx6144m`、关 daemon 与 `vfs.watch`、限 `workers.max=2`、开 `stacktrace=all`；若仓库切 Private 7GB Runner 则下调至 `-Xmx4096m`）。
9. **上游新增预编译 `.so`、新目录品牌词与桌面大产物 Workflow 拦截**：本机与云端发版不跑 NDK 28 全量编译，凡上游新增 `runtime/out-*` 原生库（如 `libtawcroot.so`、`libdsh-pty.so`），必须同步在 `build-apk.yml` 从上游底包预解压并在 `tooling/build-apk.sh` 走预编译复用分支；上游新增的 Android Kotlin 模块（如 `phone/skydive/`）与 `app/lib/desktop/` 须同步检查硬编码品牌词/默认域名；自动触发且上传大产物的 `.github/workflows/desktop-{linux,macos}.yml` 由 `upstream_sync_helper.py apply-merge` 自动剔除（如上游文档引用导致 `check_docs_hygiene.py` 告警，同步对齐文档说明即可）。
10. **macOS (BSD) 与 Ubuntu CI (GNU) 双端 Shell 参数兼容**：`tooling/*.sh` 双端共用脚本读取文件权限或属性时，注意 BSD 与 GNU 参数含义冲突（例如 `stat -f %Lp` 在 Linux GNU `stat` 下代表 `--file-system`，会把文件系统信息输出到 stdout 污染变量），必须写成 `stat -c %a "$file" 2>/dev/null || stat -f %Lp "$file"` 先试 GNU 再回退 BSD。

---

## 6. 当前状态快照（2026-12-17）与退场 / 切流清单

### 6.1 当前工作区快照与平台切流状态（2026-12-17）

1. **v1.8.x 品牌二开收口与去痕**：清理 `whale_island_poster.dart`、`voxel_badge.dart`、市场/远程/小屋 ARB 分片与 4 套用户指南中最后残余的上游名称/作者链接，对齐 3 处单元测试期望。
2. **品牌与协议自动化门禁**：新增 `tooling/check_brand_hygiene.py` 与单测 `tooling/test_check_brand_hygiene.py`，阻断未来同步上游时出现品牌泄漏或误删核心协议/3 大 Pro 技能。
3. **单仓 CI / Release / 官网全自动流水线**：
   - 修复 `build-apk.yml`（接入标准 `release_assets.py` 生成 `update.json` 与 `SHA256SUMS`，移除触发 500MB Actions 存储上限报错的 `upload-artifact` 步骤，并接入 `gh-pages` 自动同步与 `https://wenwenai.cn/dsh-go/update.json` OTA Feed）；
   - 将上游失效的 733 行 `ci.yml` 精简替换为可直接跑绿的 `CI OK` 门禁。
4. **单仓合仓与切流完成清单（已全部落地）**：
   - `tongwei0715/wenwenai-pro` 已切换为 **Public**，并已发布正式签名 **`v1.8.2`** GitHub Release（`wenwen-ai-pro-1.8.2-arm64.apk`、`dsh-go-1.8.2-arm64.apk`、`update.json`、`SHA256SUMS`）；
   - 官网 `gh-pages` 已迁移至 `tongwei0715/wenwenai-pro` 并绑定自定义域名 **`wenwenai.cn`**（`assets/features/*`、`index.html`、`dsh-go/update.json` 已切至 `v1.8.2`）；
   - 旧仓库 `tongwei0715/wenwenai-plus` 已解绑自定义域名、停用定时同步工作流（`415430412`）并正式 **Archive**（归档只读）。
   - *小提示*：`v1.8.2` 首个云端 Release 构建时未注入 `DSH_UPDATE_FEED`，自下个版本发版起将自动携带 `https://wenwenai.cn/dsh-go/update.json`（GitHub Releases API 兜底检查在 `v1.8.2` 上依然正常指向 `tongwei0715/wenwenai-pro`）。
5. **“伙伴 / 酒馆”入口彻底隐藏（已合入 `main`）**：复用上游 `SlimMode`，新增 `SlimModeState.retiredFeatures` / `visibleFeatures` 使 `companion`、`tavern` 恒不显示，并覆盖引导页、侧边抽屉、模式面板、设置开关、小技巧与 `dshgo://open/{companion,tavern}` 深链；底层 `app/lib/companion/`、`packages/dsh_tavern/` 与 `CompanionVoicePage(shared: true)` 完整保留以保证上游同步零冲突。
6. **`1.8.301` 体验精简与宠物改名「问问」（`fix/pro-ui-cleanup`，真机验收通过并已在本分支 commit 存档，尚未合入 `main`）**：
   - 完成 7 项真机体验调整：① 退役并隐藏「鲸屿 · 专属 3D 小屋」（`SlimFeature.whaleIsland`）；② 通过 `onboardingInProgressProvider` 在向导完成前全局移除「不确定？问 AI」；③ 欢迎页后跳过「认准官方下载渠道」；④ 仅保留 1 只内置桌宠并把所有可见 `Muse` 改为「问问」（`WenWen`）规避侵权，隐藏钛金电光机甲与 Mark-W 并解除皮肤联动；⑤ 移除宠物页「问问Ai 原创伴侣」与「App 外显示」里的伴侣悬浮/取景项；⑥ 隐藏创意工坊「伙伴」分类、条目过滤与投稿文案；⑦ 应用版本改为三位尾号递增 `1.8.301`，并将「先本地编译真机实测再合入推送 + 三位尾号递增（`1.8.301` → `1.8.302`）」SOP 写入 `AGENTS.md`。
   - **验证与现况**：全部门禁、`flutter analyze`（0 issues）与 270 条定向测试通过；本地 `dist/wenwen-ai-pro-1.8.301-arm64.apk` 已获用户真机实测确认通过；已在隔离分支 `fix/pro-ui-cleanup` 完成本地 commit 存档（尚未合入 `main` / push），并已生成本地未入库排查包 `高配排查.md`（含 5 项 P0、10 项 P1、5 项 P2）。
   - **同步上游时注意**：不要物理删除底层文件或恢复 `retiredFeatures` 白名单；不要重命名内部宠物目录/ID `wenwen-muse`（界面已不可见，保留以防破坏旧配置）。
   - **待办清单（下一棒接力）**：
     1. 优先按本地 `高配排查.md` 第 1 波次修清 5 项 P0（`LinksPlugin.kt` 私有文件读取风险、百宝箱提交不回对话页、Android Deep Link/MIME 断链、CI 脚本注入与上游校验、版权与 MIT/AGPL 声明补全），并酌情清理 P1 核心项（如 `star_zh.arb` 残留 9 处 `Muse`、三端原生小组件/语音助手入口等）。
     2. 补跑全量 Android JVM 单测并在本地编 `1.8.302` 复验通过后，再合入 `main`、`git push` 并触发 `.github/workflows/build-apk.yml`（`v1.8.302`）发布正式 `.p12` 签名版 APK 同步官网 `wenwenai.cn`。
     3. 未来若在 CI Linux 开启黄金图测试，再在 Linux 环境重刷 `parallel_setup_golden_test.dart` 对应的 `setup_slim_pick` PNG 基线图。
7. **`1.8.302~1.8.304` 安全合规加固、代码审查与「问问自我进化中心」深度二开（`fix/pro-p0-hardening`，已拆为 2 个本地 Commit 存档，待真机实测通过后再合并/推送）**：
   - 审查并修复四端技能白名单一致（补齐 Android/iOS/OHOS 及品牌门禁强校验）、macOS Bash 3.2/Python 3.9 兼容、`SlimModeState` 可测性、网页工作台 JS 安全作用域、引导期防“问 AI”首帧闪烁、`plus_panel.dart` 入口、双语词条收口与 CI/非截图行为单测全面对齐；
   - 在 Layer 1 零冲突隔离层新增「问问自我进化闭环」（`wenwen-self-evolve` 托管技能 + `WenWenEvolutionController` + `WenWenEvolutionPage` + 百宝箱搜索/智能分类/自建卡片 + 首屏智能常驻胶囊）；
   - 已编出 `dist/wenwen-ai-pro-1.8.304-arm64.apk`（`versionCode='12160431'`、`235,407,196` 字节、SHA-256 `712b0d3d11cfae1b6c033279fa44a318594f2024954ce19e0805ac2cf76aa49a`），所有 12 项门禁、`flutter analyze`（0 issues）、25 组非 golden Flutter 回归（333/333）与 Android 定向 5 类 JVM 单测（49/49）全绿，并已完成 `.gitignore` 与本文档避坑条目的同步迭代。
   - **待办**：待用户手机安装 `dist/wenwen-ai-pro-1.8.304-arm64.apk` 验收通过并确认后，补跑全量 Android JVM 单测、合入 `main` 并 `git push` / 按需触发云端正式构建。
8. **上游 `v2.1.0` 全量同步与 `v2.1.0~v2.1.2` 体验精简/弹窗 OTA 发布（已合入 `main`）**：
   - 完成 `v1.8.2` → `v2.1.0` 三方合流，全量脱敏新增 ARB 词条、4 套使用指南与新建 UI 文件；`v2.1.1` 在数据源头彻底清除 `Agent 预设` / 插件清单 / 分享配置「伙伴」残留并固化防回潮门禁；`v2.1.2` 在 Layer 1 隔离层新增雾蓝毛玻璃居中更新弹窗、15 分钟前台 OTA 静默检测（24h 同版本冷却）及侧边栏设置小蓝点，上线 GitHub Release 与 `wenwenai.cn`。
9. **`v2.1.3` 上游 `v2.1.1` 首轮全量同步、4 小时 Orca 自动同步流水线与发前强制审查门禁**：
   - 建立 `tooling/upstream_sync_helper.py`、扩展 6 语言 ARB 与 iOS `.strings` 品牌门禁，将上游 `v2.1.1`（含新增日/俄/西/韩 4 国语言界面与渠道筛选升级）同步为 **问问Ai Pro `v2.1.3`**，接入 Orca 每 4 小时自动同步发版任务并将“每次发版前必须完成独立代码审查与修复复验”固化进 `AGENTS.md` 与流水线。
10. **`v2.1.4` 修复聊天空输入框长按粘贴被语音转写截胡**：
    - 移除 `app/lib/ui/chat/composer.dart` 中 `TextField` 外层透明长按拦截罩 `VoicePressTarget`，恢复空框与聚焦态长按原生「粘贴 / 选字」（保留右侧麦克风圆钮点按/长按说话），同步 4 套使用指南、CI 回归单测与 `check_brand_hygiene.py` 防回潮断言。
11. **`v2.1.5` 同步上游 `dsh-Go v2.1.2`（自动同步 + 发前审查闭环）**：
    - 在隔离工作树完成 `v2.1.1` → `v2.1.2` 增量合流（`RUNTIME_BASE_TAG: v2.1.2`，同步桌面向导/自动更新、蜂巢单环轮盘优化、SSH 仅 Agent 模式及 `agent-host` 非 DSH 解耦），完成 6 国语言脱敏、将 `app/lib/desktop/ui` 纳入 `check_brand_hygiene.py` 并通过独立只读审查清零全部 P0/P1/P2 发现后发布云端 `.p12` 正式版与官网 OTA。
12. **`v2.2.0` 同步上游 `dsh-Go v2.2.0`（跨网盲中继/P2P、NA v1.5 插件插槽与多后端 MCP）**：
    - 在隔离工作树完成 `v2.1.2` → `v2.2.0` 增量合流（`RUNTIME_BASE_TAG: v2.2.0`，同步免登录盲中继与 P2P 升级、桌面内置远控、SSH 蜂巢、NA v1.5 全接缝插槽与多后端 MCP 共享）；发前独立只读审查检出并修清 2 P0 / 2 P1 / 2 P2（补齐 `build-apk.yml`/`build-apk.sh` 对 `libdsh-pty.so` 的预解压复用、修复 `WenWenEmptyDeck` 完整支持插件 starter 与 `onTap`、隐藏桌面端默认 `dsh.r2049.cn` 并将上游域名纳入 `UI_LEAK_RE` 防回潮、对齐 5 组单测与发版说明）后发布云端 `.p12` 正式版与官网 OTA。
13. **`v2.3.0` 同步上游 `dsh-Go v2.3.0`（Android Skydive 实验室、蜂巢多实例与桌面三端齐发）**：
    - 在隔离工作树完成 `v2.2.0` → `v2.3.0` 增量合流（`RUNTIME_BASE_TAG: v2.3.0`，同步 Android Skydive 实时看屏/语音/批注/控屏实验室、macOS & Linux x64 桌面端源码、蜂巢同后端多实例/逐席位配置/群聊双排版以及千问/智谱/MiniMax/xAI 媒体渠道），移除上游新增自动触发的 `desktop-{linux,macos}.yml` 工作流防撞 Actions 500MB 配额并保持 `WenWenAi` 桌面下载目录、`(?:wenwen-ai-pro|dsh-go)` 双前缀资产匹配及 6 国语言全量脱敏，经独立只读发前审查清零后发布云端 `.p12` 正式版与官网 OTA。
14. **`v2.3.2` 同步上游 `dsh-Go v2.3.2`（Android Skydive UID 2000 后台屏修复与 APK 插件注册门禁）**：
    - 在隔离工作树完成 `v2.3.0` → `v2.3.2` 增量合流（`RUNTIME_BASE_TAG: v2.3.2`，同步 `SkydiveShellSettings.kt` 与 `SkydiveStreamSession.kt` 修复部分设备在 Shizuku / 自连 ADB 下 UID 2000 调用包名不匹配导致的「后台屏」启动失败，并同步 `tooling/check_apk_jni.py` 新增 `GeneratedPluginRegistrant` 校验防正式包启动闪退），保持全部二开红线与 6 国语言一致，经独立只读发前审查清零后发布云端 `.p12` 正式版与官网 OTA。
15. **`v2.3.3` 同步上游 `dsh-Go v2.3.3`（Skydive 后台屏实时悬浮/页内预览、五项操控权限与连接状态优化）**：
    - 在隔离工作树完成 `v2.3.2` → `v2.3.3` 增量合流（`RUNTIME_BASE_TAG: v2.3.3`，同步 Skydive 后台屏应用搜索选择与悬浮窗/页内实时预览、首页五项操控权限统一管理与自动持久化、默认主屏+语音体验、无障碍/Shizuku 连接状态实时刷新及移除硬编码版本请求头/细化 403 提示），完成 `SkydiveSafetyGuard.kt` 与 6 国语言全量脱敏，经独立只读发前审查清零后发布云端 `.p12` 正式版与官网 OTA。
16. **`v2.4.0` 同步上游 `dsh-Go v2.4.0`（毛玻璃弹窗提示条焕新、文件整页预览、文案精简与引擎稳定升级）**：
    - 在隔离工作树完成 `v2.3.3` → `v2.4.0` 增量合流（`RUNTIME_BASE_TAG: v2.4.0`，同步毛玻璃弹窗与不挡输入的提示条、Android 原生卡片、宽表格横滑防误触侧栏、对话与蜂巢文件整页预览、全 App 文案精简、引擎防误重启与自动补连、蜂巢跨设备识别与 Agent 发现），剔除上游重新带入的 11 个非 Pro 工作流，完成 6 国语言与 `HomeBackup.kt` 全量脱敏及 `AppIconArt.paint` 问问专属图标统一，经独立只读发前审查清零后发布云端 `.p12` 正式版与官网 OTA。

---

## 7. 新接手 AI Agent 快速上手指南

- **标准读码顺序**：[AGENTS.md](./AGENTS.md)（含 6 步 SOP、多 Agent 派单模板、分级验收与速查卡）→ [AI_DEV_HANDOFF.md](./AI_DEV_HANDOFF.md) → [DEVELOPMENT_LOG.md](./DEVELOPMENT_LOG.md)（最新 3 条，总容量不超过 10 条，超限归档至 `DEVELOPMENT_LOG_ARCHIVE.md`）→ [DESIGN.md](./DESIGN.md) → [docs/architecture.md](./docs/architecture.md) §3 垂线定位表 → 直接读取目标源码与对应测试。
- **按能力挑选工具**：
  - 本地 CLI / IDE 类 Agent（Claude Code / Codex / Antigravity / Cursor）：按本手册第 4、5 节直接修改并执行本地 `python3` 门禁与 `(cd app && flutter analyze --no-pub)`。
  - 若使用带仓库文件数量限制的网页端工具（如部分 Web 导入工具限制单次 5,000 文件以内），注意本仓受完整测试夹具与指南影响文件数较多，建议仅打包导入 `app/lib/`、`app/android/app/src/`、`app/assets/skills/`、`tooling/`、`AGENTS.md`、`DESIGN.md`、`AI_DEV_HANDOFF.md`。
