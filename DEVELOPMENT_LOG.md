# 开发日志

> **维护规则**：每次开发完成后按下方模板在**最新位置**追加一条记录；本文件只保留**最近 10 条**以节省新对话读取 Token，第 11 条起的最旧记录移入 `DEVELOPMENT_LOG_ARCHIVE.md`。源码与测试仍是唯一事实源。

## 记录模板（复制使用）

```markdown
## YYYY-MM-DD · 简明任务标题

- **执行 Agent / 分支与节点**：`<Antigravity / Claude / Pi / Codex>` · 分支 `<branch>`（基线 `<short-sha>`）
- **解决了什么问题**：用 1~2 句白话写明本次达成的结果。
- **新发现了什么问题**：没有写“无”；有则写明现象与影响范围。
- **解决思路与修改文件**：说明为什么这样改，并列出改动文件路径清单。
- **具体实现与验证结果**：写明实跑命令与真实通过/跳过/未执行项（严禁虚构）。
- **下一棒 Agent 接力指引**：
  - 未完成事项：...
  - 严禁触碰的逻辑：...
  - 注意事项：...
```

---

## 2026-12-21 · v2.2.0 同步上游 dsh-Go v2.2.0（跨网盲中继/P2P、NA v1.5 插件插槽与多后端 MCP）

- **执行 Agent / 分支与节点**：Antigravity（主力自动化同步专员） · 分支 `sync/upstream-v2.2.0` → 合入 `main`（基线 `360a38a3c`）
- **解决了什么问题**：在隔离子工作树完成上游 `ccch1mneyyy/dsh-Go` `v2.1.2` → `v2.2.0`（`RUNTIME_BASE_TAG: v2.2.0`）增量三方合流，同步引入跨网自建盲中继（`services/gateway-relay`）与 WebRTC P2P 直连升级、桌面内置远控接入（免装核心引擎）、同公钥多路径智能路由与单码统一扫描、桌面与移动端 SSH「仅 Agent」蜂巢接入、原生插件 NA v1.5 全接缝 UI 插槽与外部 Agent 平权、多后端 MCP 共享及插件门控 Root 底层基建；全量保持问问Ai Pro 二开红线与 6 国语言脱敏，经独立只读发前代码审查修清全部 P0/P1/P2 缺陷后升级至 **`v2.2.0`** 发布云端 `.p12` 正式版与官网 OTA。
- **新发现了什么问题**：独立只读发前代码审查精准检出 2 项 P0、2 项 P1、2 项 P2（已全部修清）：① 上游新增 UID 0 终端原生库 `libdsh-pty.so` 并在 `tooling/build-apk.sh` 强制 `--release` 编译，若不从上游 APK 预解压并复用会炸无 NDK 28 的本地/云端构建（已比照 `libtawcroot.so` 补齐 `build-apk.yml` 解压校验与 `build-apk.sh` 复用分支）；② `WenWenEmptyDeck` 原 `.take(4)` 截断且忽略 `ChatSuggestion.onTap` 会令 `v2.2.0` 插件 `emptyState.starters` 与 `ui.json` 建议在默认/问问主题失效（已移除截断并优先执行 `s.onTap`）；③ 桌面端新增 `RemoteAccountCard` 暴露默认上游域名 `dsh.r2049.cn`（已抽 `defaultRelayHost` 并在桌面/移动端 UI 隐藏默认域名，同时把 `dsh.r2049.cn|chimneys.ai` 写入 `check_brand_hygiene.py` `UI_LEAK_RE` 防回潮）；④ 修复 `pairing_page.dart` 与 `ssh_hosts_card.dart` 2 处 UI 品牌泄漏，同步对齐 5 个受影响单测并更新 `build-apk.yml` Release Notes 模板。
- **解决思路与修改文件**：
  - 冲突解决与版本同步：`app/lib/app.dart`、`app/lib/state/{app_info,hosts_state}.dart`、`app/pubspec.yaml`、`app/lib/ui/chat/{chat_header,empty_state,widgets/plus_panel}.dart`、`app/lib/ui/wenwen/wenwen_empty_deck.dart`、`app/lib/ui/remote/{remote_screen,ssh_host_form,pairing_page}.dart`、`app/lib/desktop/ui/{ssh_hosts_card,remote_account_card}.dart`、`app/lib/ui/settings/appearance/theme_packs_section.dart`、`app/lib/ui/shell/sessions_drawer.dart`、`app/lib/l10n/parts/{computer,remote}_{en,es,ja,ko,ru,zh}.arb`（含 24 个 ARB / 6 个 Android XML 脱敏及 `l10n_merge.py` 生成物）、`docs/guide/{,harmony/}{README,zh/03-engine-hosts,en/03-engine-hosts}.md`（及 `guide_sync.py` 产物）、`.github/workflows/build-apk.yml`、`tooling/build-apk.sh`、`README*.md`、`AI_DEV_HANDOFF.md`。
  - 上游同步内容：`packages/{dsh_client,dsh_remote}/`、`runtime/{agent-host,bridge,root-pty}/`、`services/gateway-relay/`、`sdk/plugin-kit/`、`market/`、`app/android/`（含 `root/` 与 `root_strings.xml`）、`app/lib/{desktop,plugins,remote,state,ui}/`、`docs/`、`tooling/`。
  - 门禁与测试：`tooling/check_brand_hygiene.py`、`tooling/test_check_brand_hygiene.py`、`app/test/{desktop/devices_remote_account_test,desktop/devices_ssh_and_relay_test,remote/mobile_ssh_and_relay_edit_test,remote/remote_widgets_test,remote/relay_credit_test}.dart`、`DEVELOPMENT_LOG.md`、`DEVELOPMENT_LOG_ARCHIVE.md`（滚动维持最近 10 条）。
- **具体实现与验证结果**：
  - 全套 9 项门禁与脚本单测：`l10n_merge.py --check`（113 parts, 11802 keys）、`guide_sync.py --check`（40 files）、`make_replay_viewer.py --check`、`sync-skill.mjs --check`、`check_docs_hygiene.py`、`check_brand_hygiene.py`（含 `dsh.r2049.cn|chimneys.ai` UI 拦截）、`unittest test_check_brand_hygiene.py test_upstream_sync_helper.py`（6/6 OK）、`ios/test-channel-contract.py`（12/12 OK）、`test_patch_dsh.py`（40 ran, 1 skipped, OK）全部通过。
  - Flutter 终验：`(cd app && flutter analyze --no-pub)`（0 issues）；11 组标准核心回归与 5 组本轮新增/审查对齐套件（含 `native_v15_chat_seams_test`、`devices_remote_account_test`、`devices_ssh_and_relay_test`、`mobile_ssh_and_relay_edit_test`、`remote_widgets_test`）共 16 组全部通过（零 `failures/` 残留；`relay_credit_test.dart` 因 Pro 刻意隐藏 `RelayCredit` 未纳入现役回归）。
- **下一棒 Agent 接力指引**：
  - 未完成事项：云端 `CI`、`Build WenWenAi Pro APK`（`2.2.0`）与 `pages-build-deployment` 通过后，真机可在 App 内通过 OTA 升级至 `v2.2.0`。
  - 严禁触碰的逻辑：保持 `SlimModeState.retiredFeatures`、`hiddenNewChatPresets`、`UsageBuild.active = false`、`updateRepo = tongwei0715/wenwenai-pro`、`composer.dart` 空框粘贴保护、`build-apk.yml`/`build-apk.sh` 对 `libtawcroot.so` 与 `libdsh-pty.so` 的预编译复用、`/dsh-go/v1/*`、`# dsh-go:managed`、Android `namespace` 及 iOS `.strings` LHS 键一致。
  - 注意事项：若未来上游新增更多预编译 `.so`（如 `runtime/out-*`），需比照 `libtawcroot.so` / `libdsh-pty.so` 同步补齐 `build-apk.yml` 解压与 `build-apk.sh` 复用。

## 2026-12-20 · v2.1.5 同步上游 dsh-Go v2.1.2（桌面安装器/自动更新、蜂巢轮盘与非 DSH 解耦）

- **执行 Agent / 分支与节点**：Antigravity（主力自动化同步专员） · 分支 `sync/upstream-v2.1.2` → 合入 `main`（基线 `8c1318fc7`）
- **解决了什么问题**：在隔离工作树完成上游 `ccch1mneyyy/dsh-Go` `v2.1.1` → `v2.1.2`（`RUNTIME_BASE_TAG: v2.1.2`）增量三方合流，同步引入上游 4 步桌面向导与自动更新能力、蜂巢单环轮盘与 120fps 优化、SSH「仅 Agent」模式及 `agent-host` 非 DSH 路径解耦；全量保持问问Ai Pro 二开红线与 6 国语言脱敏，并通过独立只读代码审查清零全部 P0/P1/P2 发现，升级至 **`v2.1.5`** 发布云端 `.p12` 正式版与官网 OTA。
- **新发现了什么问题**：独立只读发前代码审查检出 1 项 P0 与 5 项 P1/P2：① `apply-merge` 使用 `read-tree` 导致暂存区残留 19 个冲突标记文件与旧版 `dsh-go-guide`（提交前 `git reset` 后逐顶层路径显式 `git add` 彻底清零）；② 上游新增/触及的 5 个单测文件存在旧品牌断言（`windows_update_test.dart`、`desktop_setup_wizard_test.dart`、`windows_native_test.dart`、`ssh_attach_form_test.dart`、`seats_pages_test.dart`），已全部对齐为问问Ai Pro 现役文案；③ `check_brand_hygiene.py` 扩展纳入 `app/lib/desktop/ui/` 防桌面端 UI 品牌回潮。
- **解决思路与修改文件**：
  - 冲突解决与版本同步：`app/lib/ui/shell/root_gate.dart`（保留跳过官方渠道、`onTavern: null`、`onboardingInProgressProvider` 与 `askAiAvailableProvider` 锁，合入桌面端 `!isDesktop` 隔离）、`app/lib/ui/remote/ssh_host_form.dart`、`app/lib/ui/update/update_sheet.dart`、`app/lib/update/release.dart`、`app/lib/state/app_info.dart`、`app/pubspec.yaml`、`app/lib/l10n/parts/{desktop_window,remote}_{en,es,ja,ko,ru,zh}.arb`（及 6 语脱敏与 `l10n_merge.py` 生成产物）、`docs/guide/{,harmony/}README.md`（及 `guide_sync.py` 产物）、`.github/workflows/build-apk.yml`、`README*.md`、`AI_DEV_HANDOFF.md`。
  - 上游同步内容：`packages/dsh_client/`、`runtime/agent-host/`、`runtime/bridge/`、`app/lib/desktop/`、`app/lib/remote/`、`app/lib/state/`、`app/lib/ui/hive/`、`app/lib/ui/remote/`、`app/lib/ui/features/`、`app/windows/`、`tooling/`、`docs/`。
  - 审查修复与门禁：`tooling/check_brand_hygiene.py`（纳管 `app/lib/desktop/ui/`）、`app/test/{update/windows_update_test,desktop/desktop_setup_wizard_test,desktop/windows_native_test,remote/ssh_attach_form_test,plugins/seats/seats_pages_test}.dart`、`DEVELOPMENT_LOG.md`、`DEVELOPMENT_LOG_ARCHIVE.md`（维持最近 10 条）。
- **具体实现与验证结果**：
  - 全套 9 项门禁与脚本单测：`l10n_merge.py --check`（111 parts, 11594 keys）、`guide_sync.py --check`（40 files）、`make_replay_viewer.py --check`、`sync-skill.mjs --check`、`check_docs_hygiene.py`、`check_brand_hygiene.py`（含 `app/lib/desktop/ui`）、`unittest test_check_brand_hygiene.py test_upstream_sync_helper.py`（6/6 OK）、`ios/test-channel-contract.py`（12/12 OK）、`test_patch_dsh.py`（40 ran, 1 skipped, OK）全部通过。
  - Flutter 终验：`(cd app && flutter analyze --no-pub)`（0 issues）；11 组标准核心回归套件（133/133 通过）与含本轮 6 个审查对齐文件的 17 组非 golden 回归套件（192/192 通过，零 `failures/` 残留）。
- **下一棒 Agent 接力指引**：
  - 未完成事项：云端 `CI`、`Build WenWenAi Pro APK`（`2.1.5`）与 `pages-build-deployment` 通过后，真机可在 App 内通过 OTA 升级至 `v2.1.5`。
  - 严禁触碰的逻辑：保持 `SlimModeState.retiredFeatures`、`hiddenNewChatPresets`、`UsageBuild.active = false`、`updateRepo = tongwei0715/wenwenai-pro`、`composer.dart` 空框粘贴保护、`/dsh-go/v1/*`、`# dsh-go:managed`、Android `namespace` 及 iOS `.strings` LHS 键一致；提交前务必 `git reset` 防 `read-tree` 脏索引。
  - 注意事项：若未来开启 Windows 桌面端正式发版，需一并对 `tooling/desktop/installer.iss` 与 `app/windows/runner/` 做品牌重塑。

## 2026-12-19 · v2.1.4 修复聊天空输入框长按被语音转写截胡、恢复原生「粘贴」菜单

- **执行 Agent / 分支与节点**：Antigravity（主力） · 分支 `fix/composer-longpress-paste-v214` → 合入 `main`（基线 `d080d0a36`）
- **解决了什么问题**：移除聊天输入框 `TextField` 外层透明长按拦截罩 `VoicePressTarget`，解决空输入框（含已聚焦弹出键盘后）长按误触发「正在转写…」导致无法弹出系统「粘贴」气泡的问题；完整保留右侧麦克风圆钮的点按与长按说话能力，并同步 4 套内置使用指南、防回潮品牌门禁断言与回归单测，升至 **`v2.1.4`** 发布云端 `.p12` 正式版 OTA。
- **新发现了什么问题**：无（上游原设计在空框状态下用透明 `VoicePressTarget` 优先截获触摸长按，与移动端高频「空框长按粘贴」冲突；同步在 `check_brand_hygiene.py` 锁死防回潮，避免后续每 4 小时自动同步上游时误恢复）。
- **解决思路与修改文件**：
  - 源码与门禁：`app/lib/ui/chat/composer.dart`（移除 `holdTarget` 及 `TextField` 外层 `VoicePressTarget`、修正注释与缩进，保留麦克风圆钮 `VoicePressTarget`）、`app/lib/ui/chat/voice/voice_widgets.dart`（更新注释）、`tooling/check_brand_hygiene.py`（剔除注释并强校验 `final field` 块无 `VoicePressTarget(`）、`tooling/test_check_brand_hygiene.py`。
  - 指南与版本：`docs/guide/{,harmony/}{zh,en}/01-chat.md`（及 `guide_sync.py` 产物）、`app/pubspec.yaml`、`app/lib/state/app_info.dart`、`docs/guide/{,harmony/}README.md`、`README.md`、`README.en.md`、`.github/workflows/build-apk.yml`、`AI_DEV_HANDOFF.md`、`DEVELOPMENT_LOG.md`、`DEVELOPMENT_LOG_ARCHIVE.md`（维持最近 10 条）。
  - 测试：`app/test/chat/composer_voice_test.dart`（新增空框/聚焦态长按粘贴测试，将按住说话与 `running`/`busy` 禁用用例切到右侧动作键）、新增 `app/test/ui/wenwen/wenwen_composer_paste_test.dart`（覆盖未聚焦/聚焦空框长按粘贴并纳入 CI `test/ui/wenwen/` 常驻守护）。
- **具体实现与验证结果**：
  - 独立只读发前代码审查（`/互审`，`research` 子代理）：检出 0 P0、3 P1（`running`/`busy` 断言、`check_brand_hygiene.py` 注释与单包裹漏检、日志占位）、5 P2（过时注释、2 空格缩进、重复用例与聚焦空框 CI 覆盖、单测夹具、`AI_DEV_HANDOFF.md` 拆条），已全部修清。
  - 门禁与单测：`l10n_merge.py --check`（111 parts, 11551 keys）、`guide_sync.py --check`（40 files）、`make_replay_viewer.py --check`、`sync-skill.mjs --check`、`check_docs_hygiene.py`、`check_brand_hygiene.py`、`unittest test_check_brand_hygiene.py test_upstream_sync_helper.py`（6/6 OK）、`ios/test-channel-contract.py`（12/12 OK）、`test_patch_dsh.py`（40 ran, 1 skipped, OK）、YAML 解析与 `git diff --check` 全部通过。
  - Flutter 验证：`(cd app && flutter analyze --no-pub)`（0 issues）；13 组定向回归套件（非 golden `composer_voice_test` + `wenwen_composer_paste_test` 26/26 复验通过，全量 13 组共计 **178/178 通过**、零 `failures/` 截图残留）。
- **下一棒 Agent 接力指引**：
  - 未完成事项：推送 `v2.1.4` 触发云端构建与 `wenwenai.cn` OTA 后，等待今晚 `00:00` 自动任务 `5b5a9ed9-1480-481a-90fc-14dd21a8ce6e` 同步上游 `v2.1.2` → `2.1.5`。
  - 严禁触碰的逻辑：不要在 `app/lib/ui/chat/composer.dart` 的 `TextField` 外重新套回 `VoicePressTarget`（`check_brand_hygiene.py` 会拦截）；保留右侧麦克风圆钮的点按与长按语音功能。
  - 注意事项：版本递增保持 `RUNTIME_BASE_TAG: v2.1.1` 不变（本轮仅修输入框手势，不夹带上游 `v2.1.2` 合并）。

## 2026-12-19 · v2.1.3 建立每 4 小时全自动上游同步与发前必审机制、并完成 dsh-Go v2.1.1 → 问问Ai Pro v2.1.3 首轮同步

- **执行 Agent / 分支与节点**：Antigravity（主力） · 分支 `sync/upstream-v2.1.1` → 合入 `main`（基线 `7f6df4929`）
- **解决了什么问题**：① 构建可无交互复用的 [upstream_sync_helper.py](tooling/upstream_sync_helper.py)（零 Token 预检、跨无共同祖先的 3-way 树合并防 Tag 碰撞、6 国语言 ARB/Android XML/iOS `.strings`/鸿蒙 `string.json` 脱敏及单调递增版本升级），并将 [check_brand_hygiene.py](tooling/check_brand_hygiene.py) 扩展至全部 6 国 ARB、Android `<plurals>`/`<string-array>`、iOS `.strings`（含 Swift `AppLocalizer` 键对齐）与鸿蒙 `element/string.json`；② 在隔离工作树 `sync-v211` 完成上游 `v2.1.1`（`RUNTIME_BASE_TAG: v2.1.1`）→ **问问Ai Pro `v2.1.3`** 全量同步，补齐 `wenwen_{es,ja,ko,ru}.arb` 完整 104 词条翻译及渠道/设置/关于页/桌面端脱敏；③ 将**发前强制对抗式代码审查门禁**固化进 [AGENTS.md](AGENTS.md) 与 [AI_DEV_HANDOFF.md](AI_DEV_HANDOFF.md)，完成发前只读审查清零后合入推送并配置每 4 小时 Orca 自动同步发布任务。
- **新发现了什么问题**：发前独立只读审查与扩面门禁共检出并修复 7 项核心缺陷：① `read-tree` 暂存旧冲突索引（提交前全量显式 `git add` 覆盖并复核零标记）；② `parse_semver` 预发布 tuple 类型混用会触发 `TypeError`；③ `scrub_text` 原 `\b` 边界无法匹配韩/日文粘连后缀（如 `DSH에`/`WenWenAi Go가`/`chimneys.ai를`）且遗漏 4 国本地化鲸鱼词/免责声明/关键词及鸿蒙 `string.json`、`NotifyPlugin.ets` 回落名、`CONTRIBUTING*.md` 首页链接、桌面下载目录与 `about_page_test.dart` 反 `DeepSeek` 断言（已全部修清并通过门禁）；④ 上游新增 `ja/ru/es/ko` 与 `AppLocalizer` 机制已由门禁长期锁死防回潮。
- **解决思路与修改文件**：
  - 自动化与门禁：`tooling/upstream_sync_helper.py`、`tooling/test_upstream_sync_helper.py`、`tooling/check_brand_hygiene.py`、`tooling/test_check_brand_hygiene.py`、`.github/workflows/{ci,build-apk}.yml`。
  - 合并、六语与三端脱敏：`app/pubspec.yaml`、`app/lib/state/app_info.dart`、`app/lib/desktop/native/files_channel.dart`、`app/lib/ui/remote/{agents_page.dart,model_channel_page.dart,channels/channel_form_users.dart,channels/channel_overview.dart}`、`app/lib/ui/shell/sessions_drawer.dart`、`app/ios/Runner/PetOverlay/{IOSPetOverlay,PetOverlayFrameRenderer}.swift`、`app/ios/Runner/*.lproj/*.strings`、`app/android/app/src/main/res/values*/*.xml`、`app/ohos/entry/src/main/ets/plugins/NotifyPlugin.ets`、`app/ohos/entry/src/main/resources/*/element/string.json`、`app/lib/l10n/parts/*`（含新建 `wenwen_{es,ja,ko,ru}.arb` 及 `gen/` 产物）、`docs/guide/`、`packages/`、`runtime/`、`app/test/{settings/about_page_test,ui/wenwen/wenwen_update_dialog_test}.dart`。
  - 规范与日志：`AGENTS.md`、`AI_DEV_HANDOFF.md`、`README.md`、`README.en.md`、`CONTRIBUTING.md`、`CONTRIBUTING.en.md`、`DEVELOPMENT_LOG.md`、`DEVELOPMENT_LOG_ARCHIVE.md`（维持最近 10 条）。
- **具体实现与验证结果**：
  - 门禁与单测（终改后全部重跑通过）：`l10n_merge.py --check`（111 parts, 11551 keys）、`guide_sync.py --check`（40 files）、`make_replay_viewer.py --check`、`sync-skill.mjs --check`、`check_docs_hygiene.py`、`check_brand_hygiene.py`、`unittest test_check_brand_hygiene.py test_upstream_sync_helper.py`（5/5 OK）、`test_l10n_merge.py` + `test_l10n_identifiers.py`（37/37 OK）、`ios/test-channel-contract.py`（12/12 OK）、`test_patch_dsh.py`（39 pass / 1 skip）、`sdk/plugin-kit npm test`（136 pass / 12 skip）与 YAML 解析。
  - Flutter 验证：`(cd app && flutter analyze --no-pub)`（0 issues）；11 组定向回归套件（`test/arch/`、`schema_sync_test`、`wenwen_self_evolve_skill_test`、`test/ui/wenwen/` 含 6 语言弹窗、`slim_mode_test`、`new_chat_options_test`、`update_{state,launch_check}_test`、`about_page_test` 6 语言含反 DeepSeek 断言、`drawer_geometry_test`、`model_channels_ui_test`）**132/132 全部通过**。
- **下一棒 Agent 接力指引**：
  - 未完成事项：由本轮流水线合并 `main`、挂载 4 小时 Orca 自动任务、触发 `build-apk.yml`（`2.1.3`）并校验 `v2.1.3` Release 与 `wenwenai.cn/dsh-go/update.json` 上线。
  - 严禁触碰的逻辑：禁止使用 `git fetch upstream --tags` 污染本仓 Tag；禁止物理删 `app/lib/companion/`、`packages/dsh_tavern/`；保持 iOS `.strings` LHS 键与 Swift `AppLocalizer.string` 完全一致。
  - 注意事项：每次手动或自动同步发布新版本，**必须先执行独立只读代码审查并清零所有 P0/P1/P2 问题**再合入推送。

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
