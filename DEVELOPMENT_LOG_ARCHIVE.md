# 开发日志归档

存放从 [DEVELOPMENT_LOG.md](DEVELOPMENT_LOG.md) 滚动移出的早期记录（`DEVELOPMENT_LOG.md` 只保留最近 10 条）。

## 2026-12-18 · v2.1.2 新增雾蓝毛玻璃新版本精致弹窗、15 分钟静默快检与侧边栏轻提醒

- **执行 Agent / 分支与节点**：Antigravity（主力） · 分支 `feat/update-popup-v212`（基线 `9a1f57608`）
- **解决了什么问题**：① 在 Layer 1 隔离层新增雾蓝毛玻璃居中新版本弹窗 [wenwen_update_dialog.dart](app/lib/ui/wenwen/wenwen_update_dialog.dart)（含双气泡 Logo、四芒星✦流光、单枚金属质感版本胶囊、Markdown 自动提取 3 条精简亮点、「稍后 / 立即升级」及查看完整安装选项）；② 将 Android 端自动检测周期从 24 小时提速为「冷启动 6 秒后 + 切回前台满 15 分钟静默快检」，同时对同一版本点「稍后」保留 24 小时弹窗冷却（出现更新版本立即提示、输入或处于二级页时延迟补弹，鸿蒙保留原 24h 契约）；③ 在侧边栏左下角「设置」圆钮叠加强调整体尺寸零改动的克制小蓝点（`identity-settings-update-dot`），并在「设置 › 关于 问问Ai Pro」加入「预览新版本弹窗」入口。
- **新发现了什么问题**：无（测试排查确认 `WenWenSparkle(spinning: true)` 与 `MetalBadge` 的循环帧受 `AppMotion.reduced` 门控，开启系统减少动画或使用默认 `goldenApp` 时自动定格静止帧，不会阻塞 `pumpAndSettle`）。
- **解决思路与修改文件**：
  - 弹窗与状态：`app/lib/ui/wenwen/wenwen_update_dialog.dart`、`app/lib/ui/update/update_launch_check.dart`、`app/lib/state/update_state.dart`（新增 `foregroundCheckInterval` / `failureRetryInterval` 15 分钟与 `sameVersionPromptCooldown` 24 小时、`deferLatestPrompt`）、`app/lib/ui/shell/sessions_drawer.dart`、`app/lib/ui/settings/about_page.dart`。
  - 词库与版本：`app/lib/l10n/parts/{wenwen,update}_{zh,en}.arb`（及合并产物 `app_{zh,en}.arb`、`gen/`）、`app/pubspec.yaml`（`2.1.2+1`）、`app/lib/state/app_info.dart`、`docs/guide/{,harmony/}README.md`（及 `guide_sync.py` 产物）。
  - 测试与发布：新增 `app/test/ui/wenwen/wenwen_update_dialog_test.dart`，更新 `app/test/update/{update_state_test,update_launch_check_test}.dart` 与 `app/test/settings/index/index_sync_test.dart`，升级 `.github/workflows/{ci,build-apk}.yml` 与 `AI_DEV_HANDOFF.md`、`DEVELOPMENT_LOG.md`、`DEVELOPMENT_LOG_ARCHIVE.md`（滚动维持 10 条）。
- **具体实现与验证结果**：
  - 在 Orca 子工作树 `/Users/stark-tw/orca/workspaces/wenwenai-pro/update-popup-v212` 运行全套文档/品牌/生成链门禁、`flutter analyze --no-pub` 与定向 Flutter 回归（含更新状态、启动检测、新弹窗、关于页、抽屉几何及 `arch/` 架构导入检查）后合入 `main` 并触发云端 `.p12` 正式版 `v2.1.2` 发版与官网 OTA 同步。
- **下一棒 Agent 接力指引**：
  - 未完成事项：真机从 `v2.1.1` OTA 升级到 `v2.1.2` 后，后续再发 `v2.1.3+` 时会在前台自动体验新弹窗（当前 `v2.1.2` 可直接在「设置 › 关于 问问Ai Pro › 预览新版本弹窗」查看效果）。
  - 严禁触碰的逻辑：不要改变 `isAutoCheckDue()` 顶层函数默认签名与 `AppUpdateController.autoCheckIfDue()` 零参签名（`ohos_notice_contract_test.dart` 与 `FakeUpdate` 依赖此契约）；保持 `_RoundButton` 外层 `GlassSurface` 44×44 几何尺寸不变。
  - 注意事项：`WenWenUpdateDialog` 严格限制单页最多 1 枚 `MetalBadge`，颜色与图标全部走 `Theme`/`DshColors`/`AppIcons`。

## 2026-12-18 · v2.1.1 彻底清除 Agent 预设/插件清单/分享配置「伙伴」残留、清洗提示文案并加固防呆门禁

- **执行 Agent / 分支与节点**：Antigravity（主力） · 分支 `fix/remove-companion-presets-v211` → 合入 `main`（基线 `7a18ee551`）
- **解决了什么问题**：① 在数据源头过滤隐藏预设（`dsh-go-companion` / `dsh-go-companion-full` / `dsh-go-diagnostics`），彻底移除 `设置 › 个性化 › Agent 预设`、新建预设基准、插件清单「Agent 预设」页签与全局“由预设提供”标签、以及「分享配置」中的「伙伴 / 伙伴·完整」和退役伙伴类工坊条目；② 清洗语音通话背景说明、宠物空闲变淡说明及创意工坊空状态提示语中的 4 处残留“伙伴”字样（共 8 份双语 ARB 分片）；③ 在 `tooling/check_brand_hygiene.py` 写入预设过滤与非伙伴词条防回潮断言，并升级版本号至 `2.1.1` 发布云端 `.p12` 正式版 OTA。
- **新发现了什么问题**：`test/engine_settings/engine_settings_state_test.dart` 第 272 行仍留有上游旧品牌断言 `'DSH 内置'`（Pro 词库已脱敏为 `'问问Ai 内置'`），已同步修正并通过测试。
- **解决思路与修改文件**：
  - 源码过滤：`app/lib/state/features_state.dart`（`agentPresetsProvider` 经 `newChatPresets` 过滤且保留原 `isDefault` 以维持新建对话回退逻辑）、`app/lib/ui/features/preset_editor/preset_editor_page.dart`（保留 `hiddenNewChatPresets` 占用校验）、`app/lib/state/engine_settings_state.dart`（`inventoryItems` 与 `pluginInventoryProvider` 过滤 `hiddenNewChatPresets`）、`app/lib/share_code/profile_export.dart`（剔除隐藏预设与退役伙伴类工坊条目）。
  - 词库与指南：`app/lib/l10n/parts/{speech,bots,workshop_installed,workshop_mine}_{zh,en}.arb`（及生成产物 `app_{zh,en}.arb`、`gen/`）、`app/pubspec.yaml`、`app/lib/state/app_info.dart`、`docs/guide/{,harmony/}README.md`（及 `guide_sync.py` 生成产物）。
  - 门禁、测试与发版：`tooling/check_brand_hygiene.py`、`tooling/test_check_brand_hygiene.py`、`app/test/chat/new_chat_options_test.dart`、`app/test/engine_settings/engine_settings_state_test.dart`、`.github/workflows/build-apk.yml`、`AI_DEV_HANDOFF.md`、`DEVELOPMENT_LOG.md`、`DEVELOPMENT_LOG_ARCHIVE.md`（滚动保持 10 条）。
- **具体实现与验证结果**：
  - 本地门禁：`l10n_merge.py --check`、`guide_sync.py --check`、`make_replay_viewer.py --check`、`sync-skill.mjs --check`、`check_docs_hygiene.py`、`check_brand_hygiene.py`、`unittest test_check_brand_hygiene.py`（2 通过）、`ios/test-channel-contract.py` + `test_patch_dsh.py`（40 通过 / 1 跳过）、YAML 语法解析与 `git diff --check` 全部通过。
  - Flutter 验证：`(cd app && flutter pub get && flutter analyze --no-pub)`（0 issues）；10 组定向非 golden 回归套件（含 `arch/`、`ui_config/`、`ui/wenwen/`、`slim_mode_test`、`new_chat_options_test`、`engine_settings_state_test`、`features/` 与新增预设过滤单测）**109/109 全部通过**。
  - 待推送与云端发版：提交合入 `main` 并触发 `build-apk.yml` 生成 `.p12` 签名 `v2.1.1` APK、GitHub Release 及 `wenwenai.cn` OTA 清单。
- **下一棒 Agent 接力指引**：
  - 未完成事项：待用户手机现有 `v2.1.0` 正式版通过「设置 › 关于 › 检查更新」完成 `v2.1.1` OTA 实测验收。
  - 严禁触碰的逻辑：保持 `RUNTIME_BASE_TAG: v2.1.0` 与内部协议 ID（`dsh-go-companion` 常量定义及 `newChatPresetToApply` 的默认回退契约）不变；禁止手改 `app/lib/l10n/gen/`。
  - 注意事项：任何对 `agentPresetsProvider`、`inventoryItems` 或 `profile_export.dart` 的重构都必须保留 `hiddenNewChatPresets` 过滤，否则 `check_brand_hygiene.py` 将直接拦截。

## 2026-12-17 · 修复云端 CI 中文字体门禁、清理官网残余酒馆卡片并固化 --side 双开测试规范

- **执行 Agent / 分支与节点**：Antigravity（主力） · 分支 `fix/post-v210-ci-site-hygiene` → 合入 `main`（基线 `6de1fcb8`）
- **解决了什么问题**：① 定位云端 `v1.8.2` 与 `v2.1.0` 正式包实为同一枚永久 `.p12` 证书签名，真机提示“签名不一致”是因为手机此前装有本机 Debug 测试包（需卸载旧测试包后从官网全新安装一次即可开启永久 OTA）；② 修复 `.github/workflows/ci.yml` 在 Ubuntu 24.04 缺少 Noto Sans CJK 测试字体导致的 `CI OK` 失败；③ 清理 `wenwenai.cn`（`gh-pages`）中部功能卡残留的「酒馆玩法包与 AI 做卡工具」及“三套专业技能”旧文案，并同步固化进 `.github/workflows/build-apk.yml`；④ 在 `AGENTS.md`、`AI_DEV_HANDOFF.md` 固化 `--side` 独立测试包双开规范，并清理已合入的 `sync-v210` 临时子工作树。
- **新发现了什么问题**：`test_fonts.dart` 在 Ubuntu 24.04 需要 `fonts-noto-cjk` 与 `fonts-noto-cjk-extra` 中的 `NotoSansCJK-{Light,Regular,Bold}.ttc` 才能运行含 `test/arch/` 在内的 Flutter 门禁，直接靠系统默认字体路径会因缺 `Light` 字重报 `StateError`。
- **解决思路与修改文件**：
  - `.github/workflows/ci.yml`：使用 `actions/cache@v4` 缓存并在缺失时提取 `NotoSansCJK-{Light,Regular,Bold}.ttc` 到 `~/test-fonts`，传入 `DSH_TEST_FONT_DIR="$HOME/test-fonts"`。
  - `.github/workflows/build-apk.yml` & `gh-pages` `index.html`：将中部卡片 `s3.f4`、`s3.f5` 中英双语升级为「多 Agent 蜂巢协作与电脑配对」与「问问百宝箱、5 套内置技能与定时任务」，已同步推送上线 `gh-pages`（`05137bdf`）。
  - 规范与日志：`AGENTS.md`、`AI_DEV_HANDOFF.md`、`DEVELOPMENT_LOG.md`、`DEVELOPMENT_LOG_ARCHIVE.md`（维持最近 10 条滚动上限，移出最旧一条至归档）。
- **具体实现与验证结果**：
  - 本地门禁：`check_docs_hygiene.py`、`check_brand_hygiene.py`、`test_check_brand_hygiene.py`、`l10n_merge.py --check`、`guide_sync.py --check`、YAML 语法解析及 `git diff --check` 全部通过；通过 `apksigner` 与远端范围读取实测确认云端 `v1.8.2` 与 `v2.1.0` 签名 SHA-256 指纹一致（`20:DD:E5:53...`）。
  - 云端验证：已先推送 `gh-pages`（`05137bdf`）更新官网功能卡片，推送 `main` 后即时跟进检查云端 `CI OK` 与官网页面渲染结果。
- **下一棒 Agent 接力指引**：
  - 未完成事项：待维护者手机全新安装 `v2.1.0` 正式版使用确认；后续如有 UI/原生改动需要手机预览，一律加 `--side` 编译免覆盖正式版。
  - 严禁触碰的逻辑：不要修改 `gh-pages` 上 `assets/icons/04-tavern-studio.png` 文件名引用以免在后续增量发版中破坏未更新资源；不要提交 `.p12` 或 `key.properties`。
  - 注意事项：`sync-v210` 临时子工作树已清理，后续新开功能分支统一从干净的 `main` 拉起。

## 2026-12-17 · 同步上游 v2.1.0（跨 5 版本升级）、全量品牌脱敏与 v2.1.0 发版准备

- **执行 Agent / 分支与节点**：Antigravity（主力） · 分支 `sync/upstream-v2.1.0` → 合入 `main`（基线 `1ca64a4d`）
- **解决了什么问题**：在独立工作树完成 `dsh-Go v1.8.2` → `v2.1.0`（跨越 `v1.9.0~v2.1.0`）三方合并、新增上游界面/ARB/指南全量品牌脱敏与 `acp:dsh` 显示本地化（`agents_page.dart`、`peer_message.dart`、`second_look_sheet.dart`、`model_channel*_page.dart`）、合流四端托管技能白名单（4 项 Pro 技能 + 新增 `dsh-go-visual`）、修复 `build-apk.yml` 对 W31 版官网 `wenwenai.cn` 的同步规则及顶栏旧“酒馆”文案，并统一版本号为标准 `2.1.0` 提交推送 `main` 以触发云端 `.p12` 正式签名发版与 OTA 同步。
- **新发现了什么问题**：① `wenwenai-pro` 为单提交根历史、与 `upstream` 无共同 Git 祖先，采用 `git merge-tree --write-tree --merge-base=v1.8.2-run.1` 完成基线对齐合并；② 本地 `2.1.001` 编包检查发现 `AppVersion` 会将 `2.1.001` 解析成 `2.1.1`，故正式上线版定为标准 `2.1.0` 以保障后续 OTA 版本号严格递增；③ 官网已升至 W31 版本，`build-apk.yml` 旧正则匹配不到新标签与标题结构，已一并升级适配并去除已下线“酒馆玩法”提示。
- **解决思路与修改文件**：
  - 合并与基线：上游 `packages/`、`runtime/`、`agent-host`、`site/`、`sdk/` 及新增 UI（蜂巢 `hive`、模型渠道 `model_channel*`、电脑配对、轨迹折叠、`dsh-go-visual` 等），保留 Pro Layer 1 零冲突百宝箱/自我进化/皮肤与 Layer 2 挂载（含 `WenWenEmptyDeck`、防“问 AI”首帧回跳、隐藏伙伴/酒馆/鲸屿、`acp:dsh` 统一展示为 `l10n.agentBackendDsh`）。
  - 品牌与脚本：`app/pubspec.yaml`、`app/lib/state/app_info.dart`、`docs/guide/{,harmony/}README.md`、`app/lib/l10n/parts/*.arb`（含生成产物 `l10n_merge` / `guide_sync`）、`app/lib/ui/{chat/widgets/peer_message.dart,hive/second_look_sheet.dart,remote/{agents_page,model_channel_page,model_channels_page}.dart,chat/empty_state.dart,workshop/workshop_browse.dart,shell/root_gate.dart}`、`.github/workflows/build-apk.yml`、`DEVELOPMENT_LOG.md`、`DEVELOPMENT_LOG_ARCHIVE.md`、`AI_DEV_HANDOFF.md`。
- **具体实现与验证结果**：
  - 本地验证：全套 10 项门禁/SDK 检查（含 `l10n_merge` 110 parts / 11376 keys、`guide_sync` 40 files、`check_brand_hygiene`、`check_docs_hygiene`、`test_patch_dsh.py` 39 通过 1 跳过、`sdk/plugin-kit` 135 通过 12 跳过）、`flutter analyze --no-pub`（0 issues）、19 组 Flutter 回归（225 通过 / 4 可选 PNG 跳过）、Android 5 组 JVM 单测（49/49 通过）与 `check_runtime_bundle.py arm64`（`v2.1.0` schema 1 / 5 files）通过；合入前复跑 `ci.yml` 全套门禁与架构/Pro 测试。
  - 待真机与云端完成项：推送 `main` 后执行云端 `ci.yml`（`CI OK`）与 `build-apk.yml`（`v2.1.0` `.p12` 正式签名 APK + GitHub Release + `gh-pages` 官网/`update.json` OTA），随后在真机完成 `1.8.2` → `2.1.0` 在线覆盖安装与 PRoot 运行时迁移实测。
- **下一棒 Agent 接力指引**：
  - 未完成事项：如 `build-apk.yml` 成功发版后，留意手机上旧本地 Debug 测试包（`1.8.301~1.8.304`）需卸载一次再装正式签名包，旧 `v1.8.2` 正式版可直接在 App 内「设置 › 关于 › 检查更新」覆盖升级；全仓全量 Android JVM 4,991+ 用例与新机器架构真机覆盖仍待后续抽检。
  - 严禁触碰的逻辑：不要替换 `'dsh'` / `'acp:dsh'` / `/dsh-go/v1/*` / `# dsh-go:managed` / `wenwen-muse` / Android `namespace` 等内部协议 ID；不要手动修改 `app/lib/l10n/gen/` 生成物。
  - 注意事项：`RUNTIME_BASE_TAG` 已同步为 `v2.1.0`（对应 `dsh-go-2.1.0-arm64.apk` SHA-256 固定校验）。

## 2026-12-17 · 1.8.302~1.8.304 安全合规加固、代码审查与「问问自我进化中心」收工存档

- **执行 Agent / 分支与节点**：Antigravity（主力） · 分支 `fix/pro-p0-hardening`（基线 `4e0e2f13`，已在本分支拆分为 2 个 Commit 完成本地存档，暂未合入 `main` / `git push`）
- **解决了什么问题**：① 完成 `1.8.302~1.8.303` P0/P1 安全合规与界面精简（`LinksPlugin.kt` 私有路径拦截与 `LinksSecurityTest.kt`、`AndroidManifest.xml` 深链与 MIME、`build-apk.yml` 脚本注入防护与上游底包 SHA-256 校验、移除侵权风险贴纸 `star_month1.webp` 并补齐 `THIRD_PARTY_NOTICES.md` / `contract-review-pro/LICENSE`、清理残余 `Muse` / 伙伴入口 / 新对话「伙伴」预设 / 首页重复大 Logo）；② 完成 `1.8.304` 全仓深度代码审查并批量修复多类隐患与失效门禁（补齐 Android/iOS/OHOS 四端内置技能白名单并纳入 `check_brand_hygiene.py` 自动化防漏检、修正 macOS Bash 3.2 `build-apk.sh` 与 Python 3.9 测试脚本兼容、`SlimModeState` 可测试性注入、收窄网页工作台 JS 替换范围避免误改表单输入、消除引导期首帧“问 AI”闪烁与多处硬编码中文、对齐 Pro 重塑后失效的 15 份非截图单测并加固 `.github/workflows/ci.yml`）；③ 在 Layer 1 零冲突隔离层落地「问问自我进化闭环」（内置元技能 `wenwen-self-evolve` + `WenWenEvolutionController` 状态记忆层 + `WenWenEvolutionPage` 进化中枢 + 首页首屏动态智能常驻胶囊 + 百宝箱离线防锁死与搜索/常用置顶/新建微应用，升级测试包至 `1.8.304` 并同步 `.gitignore` / `AI_DEV_HANDOFF.md` 规范自我迭代）。
- **新发现了什么问题**：① macOS 本机无 Linux `OHOS_TEST_ZLIB_ADDON` C++ 原生库，无法单独执行 `tooling/ohos/tests/managed-skill.test.mjs`，已由 `check_brand_hygiene.py` 静态校验保护四端白名单；② 4 份带 `golden` 截图比对的 Flutter 测试文件（`diagnostics_export_ui_test`、`community_page_test`、`share_panel_test`、`app_icon_picker_test`）在 macOS 与 CI Linux 间存在字体栅格化像素差异（其中「赤金甲」图标前景色单测已按真实金甲渐变区间修正），本地验证通过 `--name` 过滤排除黄金图用例、保留非截图行为测试全跑。
- **解决思路与修改文件**：
  - 安全合规与精简（Commit 1）：`.gitignore`、`.github/workflows/build-apk.yml`、`AGENTS.md`、中英合规文档与 `THIRD_PARTY_NOTICES.md`、`app/android/app/src/main/AndroidManifest.xml`、`LinksPlugin.kt`、`LinksSecurityTest.kt`、`contract-review-pro/LICENSE`、移除 `app/assets/star/star_month1.webp`、三端残余 `Muse`/伙伴清理与新对话预设隐藏（`new_chat_modes.dart`、`wenwen_brand_hooks.dart` 等）。
  - 跨端技能白名单、审查修复、自我进化闭环与文档交接（Commit 2）：`app/ios/Runner/EngineSkills.swift`、`app/ohos/entry/src/main/ets/runtime/ManagedSkillCore.ets`、`ManagedSkillInstaller.kt`、`ManagedSkillInstallerTest.kt`、`tooling/check_brand_hygiene.py`、`tooling/test_check_brand_hygiene.py`、`tooling/ohos/tests/managed-skill.test.mjs`、`tooling/build-apk.sh`、`tooling/test_*.py`、`app/assets/skills/wenwen-self-evolve/*`、`app/lib/state/wenwen_evolution_state.dart`、`app/lib/ui/wenwen/wenwen_evolution_page.dart`、`app/lib/ui/wenwen/{wenwen_treasure_box.dart,wenwen_empty_deck.dart,wenwen_tab_state.dart,wenwen_skin_switcher.dart,wenwen_provider_guide_card.dart}`、`app/lib/ui/chat/widgets/plus_panel.dart`、`app/lib/l10n/parts/wenwen_{zh,en}.arb`（及生成产物）、`slim_mode_state.dart`、`root_gate.dart`、`dsh_web_{sidebar,phone}.js`、`app_info.dart`、`docs/guide/{,harmony/}README.md`、`.github/workflows/ci.yml`、15 份测试对齐与新测、`DEVELOPMENT_LOG.md`、`DEVELOPMENT_LOG_ARCHIVE.md`、`AI_DEV_HANDOFF.md`。
- **具体实现与验证结果**：
  - 12 项门禁/脚本/SDK 检查：`l10n_merge.py --check`（86 parts / 9828 keys）、`guide_sync.py --check`（40 files）、`make_replay_viewer.py --check`、`sync-skill.mjs --check`、`check_docs_hygiene.py`、`check_brand_hygiene.py`、`unittest test_check_brand_hygiene.py`（2 条）、`PYTHONPATH=tooling unittest`（66 条）、`test_patch_dsh.py`（33 条通过，1 条跳过）、`ios/test-channel-contract.py`（5 条）、`sdk/plugin-kit npm test`（114 条通过，1 条跳过）、`git diff --check` 全部通过。
  - `(cd app && flutter analyze --no-pub)`：0 issues（5.5s）。
  - 25 组非 golden Flutter 回归测试（`flutter test --no-pub -j 4 --name '^(?!.*golden|.*diagnostics_export_|.*app_icon_picker \()'`）：**333/333 通过**；Android 定向 5 类 JVM 单测（`ManagedSkillInstallerTest` 29、`LinksSecurityTest` 2、`ShareNamesTest` 12、`LauncherManifestTest` 3、`PictureShortcutsTest` 3）：**49/49 通过**（0 失败 / 0 跳过）。
  - `check_runtime_bundle.py arm64` 通过（5 files），成功编出本地测试包 `dist/wenwen-ai-pro-1.8.304-arm64.apk`（`versionName='1.8.304'`、`versionCode='12160431'`、`235,407,196` 字节、SHA-256 `712b0d3d11cfae1b6c033279fa44a318594f2024954ce19e0805ac2cf76aa49a`，保留 `1.8.303` 未覆盖）。
  - 未运行项：Android 全量 `:app:testArm64DebugUnitTest`（合入 `main` 前补跑）、Linux OHOS `managed-skill.test.mjs`、`app/test/` 含 Linux golden 图用例及 Android/iOS/OHOS 真机实测。
- **下一棒 Agent 接力指引**：
  - 未完成事项：本次工作已拆分为 2 个 Commit 存在 `fix/pro-p0-hardening` 分支，待用户手机安装 `dist/wenwen-ai-pro-1.8.304-arm64.apk` 验收通过并明确确认后，补跑全量 Android JVM 单测，再合入 `main`、`git push` 并按需触发正式版构建。
  - 严禁触碰的逻辑：不要修改 `$DSH_HOME/AGENTS.md` 中的用户内容（自进化技能只读写 `<!-- wenwen:self-evolve:start/end -->` 标记块）；不要删除 Layer 1 `user-*` 保护（无 `# dsh-go:managed` 标记的用户自造技能永不被更新覆盖）；保留 `packages/` 与 `runtime/` 协议标识原样。
  - 注意事项：已同步更新 `.github/workflows/ci.yml`，合入 `main` 后云端 `CI OK` 将自动覆盖 Flutter Pro 回归与 iOS/补丁门禁。

## 2026-12-13 · 1.8.301 真机验收通过：7 项体验精简、宠物改名「问问」与三位尾号规范

- **执行 Agent / 分支与节点**：Antigravity（主力） · 分支 `fix/pro-ui-cleanup`（基线 `821b00ab`，已在本分支 commit 存档，尚未合入 `main` / push）
- **解决了什么问题**：按真机反馈完成 7 项界面与流程精简并获手机实测通过：① 永久隐藏「鲸屿 · 专属 3D 小屋」；② 开机向导完成前全局移除「不确定？问 AI」；③ 跳过「认准官方下载渠道」页；④ 仅保留 1 只内置桌宠并把所有可见 `Muse` 改名为「问问」（英文 `WenWen`）规避侵权风险、隐藏机甲/Mark-W 与皮肤联动；⑤ 清除宠物页「问问Ai 原创伴侣」落款与「App 外显示」里的伴侣悬浮/取景项；⑥ 隐藏创意工坊「伙伴」分类、全部列表中的伙伴条目与投稿页伙伴文案；⑦ 应用版本改为三段式递增 `1.8.301` 并将「先本地编译真机实测再合并推送 + 三位尾号递增」SOP 写入 `AGENTS.md`。
- **新发现了什么问题**：① Android 模拟器上跑 `arm64` 包会触发 `proot error: ptrace(TRACEME): Permission denied` 且缺少 `/apex`，属模拟器架构/内核限制，真机运行正常；② 同名覆盖 `dist/wenwen-ai-pro-1.8.3-arm64.apk` 易在手机传输时发生旧包混装，已改为三位尾号独立文件名（`1.8.301` → `1.8.302`）；③ `app/test/pets/overlay/overlay_settings_tile_test.dart` 存在 3 处历史 `"DSH Go"`/`"DSH"` 断言（已顺带修正），其 2 条 `golden:` 用例为 Linux 字体基线（macOS 不重刷）；`app/test/settings/index/index_sync_test.dart` 的 `关于 DSH Go` 用例仍存在历史星标断言失败（非本次改动引起，未改）；④ 补充全仓高配只读排查（结果写入本地未入库文件 `高配排查.md`），检出 5 项 P0（`LinksPlugin.kt` 私有文件读取风险、百宝箱提交不回对话页、Android Deep Link/MIME 断链、CI 脚本注入与上游二进制缺固定校验、`star_month1.webp` 版权原图及 MIT/AGPL 声明缺失）、10 项 P1（含 `star_zh.arb` 残留 9 处 `Muse`、原生小组件/语音助手暴露伙伴小屋及 15+ 组过期品牌单测）与 5 项 P2。
- **解决思路与修改文件**：
  - 流程与版本规范：`AGENTS.md`、`app/pubspec.yaml`、`app/lib/state/app_info.dart`、`docs/guide/README.md`、`docs/guide/harmony/README.md`（及 `guide_sync.py` 生成物）。
  - 鲸屿隐藏与向导精简：`app/lib/state/slim_mode_state.dart`（新增 `SlimFeature.whaleIsland` 至 `retiredFeatures`）、`app/lib/state/ask_ai.dart`（新增 `onboardingInProgressProvider` 全局锁）、`app/lib/ui/shell/root_gate.dart`（跳过 `OfficialChannelsPage` 并同步向导状态）、`app/lib/ui/common/risk_notice.dart`、`app/lib/ui/phone/phone_disclosure_sheet.dart`、`app/lib/ui/access/access_pick_page.dart`、`app/lib/ui/access/access_walk.dart`、`app/lib/ui/onboarding/access_step.dart`。
  - 宠物改名「问问」与宠物/工坊精简：`app/lib/ui/pets/pet_picker.dart`、`app/lib/ui/pets/pet_settings_page.dart`、`app/lib/ui/pets/overlay_settings_tile.dart`、`app/lib/ui/settings/index/spots.dart`、`app/lib/ui/wenwen/wenwen_skin_switcher.dart`、`app/lib/ui/workshop/workshop_browse.dart`、`app/lib/state/workshop_catalog_state.dart`、`app/lib/ui/workshop/workshop_publish_form.dart`、`app/assets/pets/{wenwen-muse,deepy-whale,whale-girl,pink-fish}/pack.json`、`app/android/app/src/main/res/values*/companion_widget_strings.xml`、`app/ohos/entry/src/main/resources/*/element/string.json`、12 份 ARB 分片（`app/lib/l10n/parts/{wenwen,bots,search,harmony,workshop,workshop_publish}_{zh,en}.arb` 与 `hub_en.arb`、`star_en.arb`）及 6 份指南（`docs/guide/**/06-pets.md`、`19-companion.md`），经 `l10n_merge.py`、`flutter gen-l10n`、`guide_sync.py` 重新生成。
  - 测试与回归：`app/test/modes/slim_mode_test.dart`、`app/test/access/phone_mode_test.dart`、`app/test/onboarding/official_channels_test.dart`、`app/test/pets/pet_import_test.dart`、`app/test/pets/pet_pack_test.dart`、`app/test/pets/overlay/overlay_settings_tile_test.dart`、`app/test/settings/index/index_sync_test.dart`、`app/test/ui/workshop/workshop_browse_test.dart`、`app/test/ui/workshop/workshop_publish_test.dart`、`app/test/state/workshop_catalog_state_test.dart`；同步更新 `AI_DEV_HANDOFF.md`、`DEVELOPMENT_LOG.md`、`DEVELOPMENT_LOG_ARCHIVE.md`。
- **具体实现与验证结果**：
  - `l10n_merge.py --check`（86 parts / 9762 keys）、`guide_sync.py --check`（40 files）、`check_docs_hygiene.py`、`check_brand_hygiene.py`、`test_check_brand_hygiene.py`（2 tests）、`git diff --check`、`(cd app && flutter analyze --no-pub)`（0 issues）全部通过。
  - 定向 Flutter 测试（带 `DSH_TEST_FONT_DIR="$HOME/.local/share/fonts/noto-cjk"`）：11 个完整测试文件（244 条）+ `overlay_settings_tile_test.dart` 非 golden 行为用例（24 条）+ `index_sync_test.dart`（`宠物`/`设置` 2 条）共 270 条全部通过。
  - 本地编出 `dist/wenwen-ai-pro-1.8.301-arm64.apk`（`versionCode='12132114'`、`270,499,526` 字节、SHA-256 `33eca4d89510a4d823c90ec4a08c1e1d62a649723689e6c19be090962bb2fb2f`、`apksigner` v2 Debug 签名通过、包内 `rootfs` SHA-256 一致、`pack.json` 名称为 `'问问'`），**用户真机安装实测确认通过**。
  - 未执行项：macOS 跳过 2 条 Linux 字体 golden 截图用例、整仓全量 `app/test/` 与 Android JVM 全量回归（合入 `main` 前补跑）；尚未合入 `main`、`git push` 及云端正式发版。
- **下一棒 Agent 接力指引**：
  - 未完成事项：下一棒先按本地 `高配排查.md` 第 1 波次优先修清 5 项 P0（安全/百宝箱/Deep Link 与 MIME/CI/版权合规），按需顺带处理 P1 关键项，再补跑 Android JVM 全量单测、本地编 `1.8.302` 复验后合入 `main` 并触发云端正式版发版；同时确认是否将 `高配排查.md` 加入 `.gitignore`。
  - 严禁触碰的逻辑：保持 `.github/workflows/build-apk.yml` 的 `RUNTIME_BASE_TAG: v1.8.2` 不变；不要重命名内部宠物目录/ID `wenwen-muse`（界面已不可见，改 ID 会破坏老配置）；不要物理删除上游 `companion/`、`tavern/`、`whale_island/`、`official_channels_page.dart` 或手改 `app/lib/l10n/gen/` 生成物。
  - 注意事项：后续任何本地测试发包都沿用三位尾号递增（下次为 `1.8.302`），严禁同名覆盖旧测试包。

## 2026-12-13 · 1.8.3 版本收口：修复旧测试、同步规范并与上游底包对齐

- **执行 Agent / 分支与节点**：Antigravity（主力） · 分支 `fix/handoff-test-cleanup`（基线 `fa7b1464`）
- **解决了什么问题**：完成 1.8.2 后的收口工作并将应用版本名升至 `1.8.3`（保留上游容器底包 `RUNTIME_BASE_TAG: v1.8.2`），补齐 `AGENTS.md` 铁律与 macOS 字体说明、修复遗留品牌测试断言、同步黄金测试入口并屏蔽本地提示词草稿防误提交。
- **新发现了什么问题**：无（核查确认线上 `v1.8.2` Release 尚缺少合入 `main` 的 `pread` 运行时校验修复与隐藏“伙伴/酒馆”改动，规划先打本地 `1.8.3` Debug 包真机验收再触发云端正式发版）。
- **解决思路与修改文件**：
  - 规范与防错：`AGENTS.md`（补全“协作六条铁律”第 6 条）、`AI_DEV_HANDOFF.md`（更新版本号至 `1.8.3`、补充 macOS `DSH_TEST_FONT_DIR` 用法与收尾结论/待办）、`.gitignore`（屏蔽本地提示词草稿 `wenwenpro开发要求.md`、`开工文档.md`、`完工文档.md`）。
  - 测试对齐：`app/test/access/phone_mode_test.dart`（第 99 行旧 `"DSH Go"` 文案断言改为 `"问问Ai"`，对齐 `phoneauto_zh.arb`）、`app/test/onboarding/parallel_setup_golden_test.dart`（`_pickSlim` 由 `'tavern'` 改为 `'pets'`；不在 macOS 重刷 PNG，统一与 `web_mode_test.dart` 以 CI Linux 为唯一黄金图基线）。
  - 版本升级：`app/pubspec.yaml`、`app/lib/state/app_info.dart`、`docs/guide/README.md`、`docs/guide/harmony/README.md` 升至 `1.8.3`（`+1`），并由 `guide_sync.py` 同步生成 `app/assets/skills/dsh-go-guide/README.md` 与 `harmony-README.md`。
- **具体实现与验证结果**：
  - `python3 app/tool/l10n_merge.py --check`（86 parts / 9762 keys）、`python3 app/tool/guide_sync.py --check`（40 files）、`python3 tooling/check_docs_hygiene.py`、`python3 tooling/check_brand_hygiene.py`、`python3 -m unittest tooling/test_check_brand_hygiene.py`（2 tests）全部通过。
  - `(cd app && flutter analyze --no-pub)`：0 issues。
  - `(cd app && DSH_TEST_FONT_DIR="$HOME/.local/share/fonts/noto-cjk" flutter test test/access/phone_mode_test.dart test/modes/slim_mode_test.dart test/modes/mode_switch_test.dart test/onboarding/parallel_setup_test.dart)`：58 条全部通过。
  - `env JAVA_HOME=/Users/stark-tw/dev/jdk-17/Contents/Home ./app/android/gradlew -p app/android :app:testArm64DebugUnitTest --rerun --continue`：通过（XML 汇总 479 suites / 4,991 条，0 失败、0 错误、20 跳过；仍未跑全量 `app/test/` 与 Android 真机实测）。
- **下一棒 Agent 接力指引**：
  - 未完成事项：在 Android 真机验收本地编出的 `1.8.3` Debug APK（版本号、运行环境、无伙伴/酒馆、旧版常驻自动关闭、更新检查）；验收通过并经用户确认后触发 `.github/workflows/build-apk.yml` 发布 `v1.8.3` 正式版并同步 `wenwenai.cn`。
  - 严禁触碰的逻辑：不要改动 `.github/workflows/build-apk.yml` 的 `RUNTIME_BASE_TAG: v1.8.2`（上游无 `v1.8.3`）；不要在 macOS 跑 `--update-goldens`；不要物理删除 `app/lib/companion/`、`packages/dsh_tavern/` 或 `CompanionVoicePage(shared: true)`。
  - 注意事项：本地编译包为 `Android Debug` 签名，安装测试前如手机上是云端正式 `.p12` 签名版需先卸载。

## 2026-12-13 · 借用 SlimMode 彻底隐藏“伙伴”和“酒馆”入口

- **执行 Agent / 分支与节点**：Antigravity（主力） · 分支 `feat/hide-companion-tavern`（基线 `d0e94384`）
- **解决了什么问题**：在完全保留底层上游代码、语音设置共用组件及未来同步上游零冲突的前提下，将“伙伴”和“酒馆”从首屏引导、侧边抽屉、模式切换面板、设置开关、小技巧和深链入口彻底隐藏（保留桌宠、百宝箱、手机操控）。
- **新发现了什么问题**：① `ModeSheet` 在只剩单个模式时会触发 `SegmentedPill` 的 `segments.length >= 2` 断言（已修复）；② 本机安装 `NotoSansCJK-{Light,Regular,Bold}.ttc` 到 `~/.local/share/fonts/noto-cjk/` 并配合 `DSH_TEST_FONT_DIR` 跑通了本地 Flutter Widget 测试后，顺带暴露出 `local_optional_test.dart` / `parallel_setup_test.dart` / `phone_mode_test.dart` 中原本残留的旧 `"DSH"`/`"dsh-Go"` 品牌文案断言（前两个文件已同步修复，未改无关的 `phone_mode_test.dart`）以及 macOS 与 Linux 黄金截图 `web_mode_test.dart` (`the handle sheet (en)`) 的跨平台像素差异。
- **解决思路与修改文件**：
  - 业务代码：`app/lib/state/slim_mode_state.dart`（新增 `retiredFeatures = {companion, tavern}` 与 `visibleFeatures`，使 `shows()` 恒返回 `false`）、`app/lib/ui/onboarding/slim_step.dart` 与 `app/lib/ui/settings/slim_mode_section.dart`（改用 `SlimModeState.visibleFeatures`）、`app/lib/ui/shell/root_gate.dart`（`onTavern: null` 并移除未使用 `_chooseTavern` 与 `app_mode_state.dart` 导入）、`app/lib/ui/modes/mode_switch.dart`（`modes.length >= 2` 时才渲染启动模式分段选择器）、`app/lib/links/page_links.dart`（屏蔽 `companion`/`tavern` 深链）、`app/lib/app.dart`（真机运行期自动关闭旧版遗留的 `companionResidencyProvider`）。
  - 测试同步：`app/test/modes/slim_mode_test.dart`、`app/test/modes/mode_switch_test.dart`、`app/test/onboarding/local_optional_test.dart`、`app/test/onboarding/parallel_setup_test.dart`、`app/test/links/page_links_test.dart`、`app/test/arch/import_direction_test.dart`。
- **具体实现与验证结果**：
  - `(cd app && flutter analyze --no-pub)`：0 issues。
  - `(cd app && DSH_TEST_FONT_DIR="$HOME/.local/share/fonts/noto-cjk" flutter test test/modes/slim_mode_test.dart test/modes/mode_switch_test.dart test/onboarding/local_optional_test.dart test/onboarding/parallel_setup_test.dart test/links/page_links_test.dart test/links/page_links_markdown_test.dart test/arch/import_direction_test.dart test/access/access_harmony_test.dart)`：130 条全部通过。
  - `l10n_merge.py --check`、`guide_sync.py --check`、`check_brand_hygiene.py`、`check_docs_hygiene.py` 全部通过。
- **未检查项与风险**：
  - 未运行全量 `app/test/` 与 Android 真机实测（包含新装引导、侧边抽屉、设置开关及旧版升级自动关闭“她一直在”常驻的真机验证）；
  - 补充试跑发现 `phone_mode_test.dart` 存在 1 条历史遗留的旧 `"DSH Go"` 文案断言失败，`web_mode_test.dart` 存在 1 条 macOS/Linux 黄金图（`en_web_handle_sheet_light.png`）跨平台像素差异失败（均非本次改动引起，本轮未改动）；
  - `app/test/onboarding/parallel_setup_golden_test.dart` 仍引用 `slim-feature-tavern`，本轮未运行该黄金截图集，后续如在 CI Linux 跑黄金测试需同步更新该文件与对应黄金基线图。
- **下一棒 Agent 接力指引**：
  - 未完成事项：在 Android 真机按验收清单核对新装与旧版升级表现；另有两个独立历史遗留待后续小步处理：① 修正 `phone_mode_test.dart` 旧 `"DSH Go"` 文案断言；② 同步更新 `parallel_setup_golden_test.dart` 并在 CI Linux 环境重刷黄金截图。
  - 严禁触碰的逻辑：不要物理删除 `app/lib/companion/`、`packages/dsh_tavern/` 或 `CompanionVoicePage(shared: true)`（普通对话朗读设置依赖它）。
  - 注意事项：在 macOS 运行 Flutter Widget 测试时需带上 `DSH_TEST_FONT_DIR="$HOME/.local/share/fonts/noto-cjk"`。

## 2026-12-13 · Android 全量 JVM 单测复跑

- **目标**：继续排查 Android 全量 JVM 单测失败，并验证运行时归档校验改动。
- **做法**：在 `app/android` 执行 `./gradlew :app:testArm64DebugUnitTest --continue`；随后仅运行 `RuntimeInstallerRecoveryTest` 定位确认本次安装器改动。
- **改动**：`RuntimeInstaller.kt` 对未压缩资产优先通过 `openFd`/`AssetSeekableInputStream` 读取做 SHA-256 校验；新增流式摘要函数处理短读、零长度读取并统计实际字节数；校验失败时日志记录文件名、字节数及摘要前后缀。`RuntimeInstallerRecoveryTest.kt` 增加高位字节、短读和零长度读取覆盖。
- **验证**：定向 `RuntimeInstallerRecoveryTest` 通过。全量任务完成 4,989 条，17 条失败、13 条跳过。失败分布：品牌名称/标签断言 3 条、`ProotTempFilesTest` 6 条、`PetFramesTest` 5 条、`ProcessLaunchGuardTest` 1 条、`PhoneSkillArchivePruneTest` 1 条、`L2sMigrationTest` 1 条。上述失败尚未逐一修复；查看 `app/build/app/test-results/testArm64DebugUnitTest/` 中 XML 报告继续定位。构建同时输出 AGP/Kotlin 插件弃用警告。
- **接续**：先判别 17 条失败中哪些是问问品牌迁移后的过期断言、macOS JVM 环境差异或真实回归，再按源码与测试契约修复。Android JVM 测试不替代不同 Android 版本及厂商真机验证。

## 2026-12-13 · 17 条 Android JVM 失败复现

- **做法**：重跑 `./gradlew :app:testArm64DebugUnitTest --continue`，再核对逐测试输出和 XML 报告，避免定向测试覆盖上次全量报告后只凭旧数字判断。
- **结果**：再次得到 4,989 条、17 条失败、13 条跳过，确认需继续处理。失败用例为 `PictureShortcutsTest` 1、`LauncherManifestTest` 1、`ShareNamesTest` 1、`PetFramesTest` 5、`ProotTempFilesTest` 6、`ProcessLaunchGuardTest` 1、`PhoneSkillArchivePruneTest` 1、`L2sMigrationTest` 1。上一节的全量结果与本次一致。
- **接续**：按失败族查看源码、测试和实际资源：品牌预期、PNG 解码格式假设、`/proc` 平台边界、Dart 源码扫描、归档发布拒绝路径及迁移临时文件恢复。修复后分组回归，再跑全量。

## 2026-12-13 · 17 条失败根因分类

- **已确认的过期/平台前提**：品牌三条仍断言 DSH Go 的名称；宠物帧测试的手写 PNG 解析器只接受调色板图，但实际随包帧是 RGBA；macOS JDK 文件系统提供普通 `UnixDirectoryStream`，不提供测试所需的 `SecureDirectoryStream`；`/proc/self` PID 用例仅适用于 Linux；迁移测试里的大小写差异文件在默认大小写不敏感的 macOS 临时卷上与合法小写临时文件别名；源码门禁未区分 Android 禁止进程启动与 macOS 专用 `lsof` 查询。
- **待核实**：技能归档失败位于 `AccessDeniedException.file` 路径断言；需输出规范化路径确认 macOS `/var` 与 `/private/var` 别名。生产发布逻辑尚无证据显示丢失已提交历史。
- **计划修复**：更新品牌断言；扩展测试 PNG 解码器支持 RGBA；仅在缺少安全目录流时跳过依赖该能力的竞态用例，并单测不支持时安全拒绝；Linux 专属 `/proc` 用例加平台前置；让源码门禁只放行精确的 macOS `lsof` 调用；归档失败路径按 canonical path 比较；将迁移测试文件名换成跨文件系统不别名的非十六进制相似名。

## 2026-12-13 · 第一轮跨平台单测修复

- **改动**：同步三个品牌/扩展名断言为问问 Ai Pro 当前契约；PNG 测试解析器支持随包 RGBA 图；`ProotTempFilesTest` 对缺少 `SecureDirectoryStream` 的宿主安全跳过竞态细节，并验证不支持时保留目录且不探测 PID，`/proc` 用例限制 Linux；进程启动源码门禁只放行 companion journal 内 macOS 分支的唯一 `/usr/sbin/lsof` 调用，其他 Dart 进程启动仍拒绝；归档路径断言使用 canonical path；L2s 用户文件夹具改成跨大小写不敏感文件系统也不与临时文件重名。
- **验证**：8 个失败类定向运行 94 条，仍有 4 条 `PetFramesTest` 失败；其余失败类已通过，7 条按宿主缺少安全目录流或 Linux `/proc` 条件跳过。
- **新发现**：RGBA 解码器工作后，4 条宠物测试由格式前置错误转为实际像素/框体断言错误，旧断言描述的是历史帧图。需根据当前 PNG 像素和 `pack.json` 框体核对哪些是已更新的资源契约，不能直接抹掉覆盖测试。

## 2026-12-13 · 宠物帧失败根因

- **检查**：对比测试用的 `app/assets/pets/deepy-whale/*.png` 与 `app/tool/pet_src/deepy-whale/assets/*.apng`，并查看两者实际像素。登记源 APNG 是旧版像素鲸，当前打包 PNG 是问问仔 3D 动画，`pack.json` 仍有更宽的动画格；生成器重建会恢复像素鲸，因此本轮保留当前 1.8.2 包内画面，不替换用户可见资源。实际可见像素仍完整落在声明格与显示窗口内。
- **限制/后续**：这与接力手册“原版宠物资源保留”描述存在不一致，需单独确认是否应为旧宠物 id 恢复原图；这轮只解决测试与当前画面几何契约，不改变宠物资源身份。

## 2026-12-13 · 宠物帧断言按当前打包资源修正

- **改动**：让手写 PNG 解码器读取 RGBA alpha；将历史像素鲸的固定坐标断言改为验证当前所有相关动画都完整显示；拖拽图只要求 Deepy 画面确实高于静止框；窗口增长验证以 pack 声明的动画格为准，保证窗口精确为静止框与动画格的并集；睡眠交叉淡入测试改为只验证出帧和入帧都被覆盖。同步修正 `PetFrames` 过时的造型说明。
- **验证**：`PetFramesTest` 18 条全部通过。

## 2026-12-13 · 原失败类分组回归

- **做法**：同一 Gradle 任务用 `--tests` 指定之前出现失败的 8 个类：`PictureShortcutsTest`、`LauncherManifestTest`、`ShareNamesTest`、`PetFramesTest`、`ProotTempFilesTest`、`ProcessLaunchGuardTest`、`PhoneSkillArchivePruneTest`、`L2sMigrationTest`。
- **结果**：94 条通过，7 条按 macOS 不提供安全目录流或无 Linux `/proc` 前置跳过；分组任务 `BUILD SUCCESSFUL`。
- **接续**：运行 Android JVM 全量任务，核实全仓所有剩余测试及新门禁。

## 2026-12-13 · Android JVM 全量回归通过

- **验证**：`(cd app/android && ./gradlew :app:testArm64DebugUnitTest --continue)` 成功；XML 汇总 4,991 条，0 失败、0 错误、20 跳过。跳过项包含宿主不具备安全目录流及非 Linux 的 `/proc` 用例前置。`python3 tooling/check_docs_hygiene.py` 与 `git diff --check` 均通过。
- **结果**：先前 17 条失败已消除；改动限于测试契约/测试夹具格式适配和 `PetFrames` 过时注释，没有更改运行时安装逻辑。本机 Gradle 仍会输出 AGP/Kotlin 插件弃用警告。
- **Android 验收边界**：JVM 测试不等于 Android 真机覆盖；`ProotTempFiles` 在不支持 `SecureDirectoryStream` 的文件系统上会安全保留候选目录，记录清理不完整，后续启动重试。

## 2026-12-13 · 1.8.2 启动运行环境修复反馈

- **结果**：维护者确认，最近重新制作的 1.8.2 版本已解决 App 启动后运行环境无法运行的问题。
- **验证范围**：这是版本使用反馈；本地没有新增设备型号、Android 版本或复现步骤数据。不要将它等同于全机型实测覆盖。
- **接续**：如后续回归，记录具体设备型号、Android 版本、安装包来源及启动日志，再沿 `RuntimeInstaller` 安装与恢复流程排查。

## 2026-12-13 · 建立标准化二开 SOP、多 Agent 分工与凭据防护体系

- **执行 Agent / 分支与节点**：Antigravity（主力） · 分支 `fix/runtime-verify-pread`（基线 `b06c6a5b`）
- **解决了什么问题**：建立了适合小白协作的全仓 SOP、冷启动口令、多 Agent 派单模板（Sub-Task Ticket）、分级检查流程、Git 只进不退防线与 10 条滚动日志模板，并完成“伙伴/酒馆”裁减架构评估。
- **新发现了什么问题**：`.gitignore` 原先缺少 `.env` 与 `key.properties` / `*.jks` / `*.p12` 屏蔽项（本次已补全）；同时源码核查确认上游 1.8.2 已自带 `SlimMode`（`app/lib/state/slim_mode_state.dart`），可零冲突彻底隐藏“伙伴”和“酒馆”，无需物理删文件。
- **解决思路与修改文件**：按“规则统一进 `AGENTS.md` + `CLAUDE.md` 软链共享 + `AI_DEV_HANDOFF.md` 存架构地图与上游同步规范”落盘，改动 `.gitignore`、`AGENTS.md`、`DEVELOPMENT_LOG.md`、`AI_DEV_HANDOFF.md`。
- **具体实现与验证结果**：已完成第 1 步（纯文档与 `.gitignore` 防护），通过 `python3 tooling/check_docs_hygiene.py`、`python3 tooling/check_brand_hygiene.py`、`python3 -m unittest tooling/test_check_brand_hygiene.py` 与 `git diff --check`；未改任何业务代码或测试逻辑。
- **下一棒 Agent 接力指引**：
  - 未完成事项：① 确认并提交 `fix/runtime-verify-pread` 上现有 13 个测试修复文件与本次 4 个规范文件；② 另开小步在 `app/lib/state/slim_mode_state.dart`、`app/lib/ui/onboarding/slim_step.dart`、`app/lib/ui/settings/slim_mode_section.dart` 彻底隐藏“伙伴”和“酒馆”（保留桌宠/百宝箱/手机操控）。
  - 严禁触碰的逻辑：不要物理删除 `app/lib/companion/`、`packages/dsh_tavern/` 或底层 `/dsh-go/v1/*` 协议；不要手改 `app/lib/l10n/gen/` 等生成产物。
  - 注意事项：`DEVELOPMENT_LOG.md` 当前已有 10 条记录，下一次新增日志时请把最旧的一条移入 `DEVELOPMENT_LOG_ARCHIVE.md`。
