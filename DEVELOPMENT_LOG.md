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

## 2027-01-02 · v2.4.0 同步上游 dsh-Go v2.4.0（毛玻璃弹窗提示条焕新、文件整页预览、文案精简与引擎稳定升级）

- **执行 Agent / 分支与节点**：Antigravity（主力自动化同步专员） · 分支 `sync/upstream-v2.4.0` → 合入 `main`（基线 `83bb98a8a`）
- **解决了什么问题**：在隔离子工作树完成上游 `ccch1mneyyy/dsh-Go` `v2.3.3` → `v2.4.0`（`RUNTIME_BASE_TAG: v2.4.0`）增量三方合流，同步引入全 App 毛玻璃弹窗/提示条与 Android 圆角原生卡片、弹窗外点按取消与桌面 Esc 逐层返回、提示条悬浮输入框上方防遮挡、宽表格横滑防误触侧栏、对话文件卡片与蜂巢产出整页预览（含网页/大文件/Word/PPT 正文）、全 App 文案精简与更新/诊断页重排、本机引擎防误重启/iOS 内存自适应/自动补连及蜂巢跨设备识别与 Agent 发现；解决全量冲突并完成 6 国语言脱敏、剔除上游新增/回潮的 11 个非 Pro 工作流，保持全部问问Ai Pro 二开红线，经独立只读发前审查清零后升级至 **`v2.4.0`** 发布云端 `.p12` 正式版与官网 OTA。
- **新发现了什么问题**：① 上游 `v2.4.0` 进行了大范围文案精简与弹窗重构，产生 48 处源码/测试/文档冲突与 339 处多语言/指南冲突，且上游修改重新带入了 11 个非 Pro `.github/workflows/*.yml`（含新增 `desktop-windows.yml`/`linux-box.yml`/`local-mac.yml`），已全部移除并在 `app/{ios,ohos}/README.md` 与 `docs/architecture.md` 同步去除失效路径引用；② 上游新增 `AppMode.bots` 模式（对应 `SlimFeature.botMode`，非 Pro 退役项），已对齐 `slim_mode_test.dart`；③ 修复新增 Kotlin `HomeBackup.kt:31` 备份文件名（`DSH-Go-*.zip` → `WenWenAi-*.zip`）及 `PetOverlayFrameRenderer.swift:160` iOS `.strings` LHS 键对齐，并将 `app_icon_picker.dart` 的 `AppIconArt.paint` 统一切换为问问Ai 4 款专属图标绘制（消除缺失的 `BrandGlyph` 并同步修复固定快捷方式图标）。
- **解决思路与修改文件**：
  - 冲突解决、品牌脱敏与红线守护：`app/android/app/build.gradle.kts`、`app/android/app/src/main/kotlin/io/github/ccch1mneyyy/dsh_app/{phone/PhoneCore.kt,phone/a11y/MainScreenDriver.kt,runtime/RuntimeInstaller.kt,files/saf/HomeBackup.kt}`、`app/ios/Runner/{IOSPhoneCoreActions.swift,PetOverlay/IOSPetOverlay.swift,PetOverlay/PetOverlayFrameRenderer.swift}`、`app/lib/{desktop/ui/remote_account_card.dart,pets/pet_prefs.dart,state/{app_info,artifacts,engine_settings_state,features_state,github_stars_state}.dart,ui/{chat/{chat_header,composer,empty_state,widgets/assistant_message,widgets/plus_panel}.dart,engine/engine_screen.dart,pets/overlay_settings_tile.dart,plugins/islands/island_handle.dart,settings/{about_page,appearance/app_icon_picker,diagnostics_page,index/spots}.dart,share_code/share_out.dart,shell/{root_gate,system_entry_host,drawer/remote_attention}.dart,speech/call/call_backdrop.dart,web/web_view_page.dart}}`、`tooling/build-apk.sh`（合并 `--remote-only` 与 `libtawcroot.so`/`libdsh-pty.so` 预编译复用）、`tooling/test_release_assets.py`。
  - 多语言、指南与文档：`app/lib/l10n/parts/*`（265 份 ARB 键级三方合流并保留全部 Pro 定制键与 6 国脱敏，及 `l10n_merge.py` 生成产物）、`app/android/app/src/main/res/values*/*.xml`、`app/ios/Runner/*.lproj/*.strings`、`docs/guide/`（及 `guide_sync.py` 生成产物）、`docs/architecture.md`、`app/{ios,ohos}/README.md`、`.github/workflows/build-apk.yml`（更新 `RUNTIME_BASE_TAG: v2.4.0`、`RUNTIME_BASE_SHA256` 与 `v2.4.0` 中英发版亮点）、`README.md`、`README.en.md`、`AI_DEV_HANDOFF.md`、`DEVELOPMENT_LOG.md`、`DEVELOPMENT_LOG_ARCHIVE.md`（滚动维持最近 10 条）。
  - 测试对齐：`app/android/app/src/test/.../GuestAgentsModeTest.kt`、`app/test/{access/phone_mode_test,chat/composer_voice_test,desktop/devices_ssh_and_relay_test,modes/slim_mode_test,onboarding/{local_optional_test,official_channels_test,parallel_setup_test},pets/{overlay/overlay_settings_tile_test,pet_import_test},remote/{mobile_ssh_and_relay_edit_test,ssh_attach_form_test},settings/{about_page_test,index/index_sync_test},speech/voice_call_page_test,state/github_stars_state_test,ui/workshop/workshop_publish_test,update/{mirror_config_test,update_state_test},usage/usage_stats_test}.dart`。
- **具体实现与验证结果**：
  - 静态门禁与脚本单测（终改后复跑全绿）：`l10n_merge.py --check`（115 parts, 12724 keys）、`guide_sync.py --check`（40 files）、`make_replay_viewer.py --check`、`sync-skill.mjs --check`、`check_docs_hygiene.py`、`check_brand_hygiene.py`、`unittest test_check_brand_hygiene.py test_upstream_sync_helper.py test_check_apk_jni.py test_build_apk_runtime.py test_release_assets.py`（66/66 OK）、`ios/test-channel-contract.py`（21/21 OK）、`test_patch_dsh.py`（隔离 git config 下 40 ran / 1 skipped OK；宿主机全局 `core.autocrlf=input` 影响其 CRLF 子用例，CI 无此配置）。
  - Flutter 验证（终改后复跑全绿）：`(cd app && flutter analyze --no-pub)`（0 issues）；11 组发版必跑核心回归套件 **174/174 全部通过**（含 `.github/workflows/ci.yml` 10 路径 157/157），另 14 组本轮合流涉及的非 golden 套件 **300/300 全部通过**。
  - 发前独立只读代码审查（`research` 子代理，对照 `.agents/skills/review/SKILL.md` 五轴与 `AGENTS.md` 红线）：检出 1 P0（`git checkout` 暂存区残留 76 个原始上游 blob，已 `git reset HEAD` 清净后显式重暂存） / 2 P1（`tooling/test_release_assets.py:94` 校验包名改 `cn.wenwenai.pro`、`MainScreenDriver.kt:185/187` 引导名改 `问问Ai 手机操控`） / 2 P2（清理 4 份 Android XML 尾随空格、对齐日志与 `AI_DEV_HANDOFF.md` `Dart ^3.13.3`），全部修清并重跑全套门禁、`flutter analyze` 与回归测试复验通过。
  - 未运行项：Android JVM 单测（隔离工作树未内置 `gradlew` 且本机无全局 `gradle`）、Android 真机实测（待云端正式包发布后 OTA 验收）。
- **下一棒 Agent 接力指引**：
  - 未完成事项：云端 `CI`、`Build WenWenAi Pro APK`（`2.4.0`）与 `pages-build-deployment` 全部通过后，真机可在 App 内通过 OTA 升级至 `v2.4.0`。
  - 严禁触碰的逻辑：保持 `SlimModeState.retiredFeatures`、`hiddenNewChatPresets`、`UsageBuild.active = false`、`updateRepo = tongwei0715/wenwenai-pro`、`composer.dart` 空框粘贴保护、`build-apk.yml`/`build-apk.sh` 对 `libtawcroot.so` 与 `libdsh-pty.so` 的预编译复用、`/dsh-go/v1/*`、`# dsh-go:managed`、Android `namespace` 及 iOS `.strings` LHS 键一致。
  - 注意事项：维持 `DEVELOPMENT_LOG.md` 最近 10 条滚动上限；云端正式包发布前必须完成独立只读代码审查清零。

## 2026-12-24 · v2.3.3 同步上游 dsh-Go v2.3.3（Skydive 后台屏悬浮/页内预览、五项操控权限与连接状态升级）

- **执行 Agent / 分支与节点**：Antigravity（主力自动化同步专员） · 分支 `sync/upstream-v2.3.3` → 合入 `main`（基线 `5b8d1cead`）
- **解决了什么问题**：在隔离子工作树完成上游 `ccch1mneyyy/dsh-Go` `v2.3.2` → `v2.3.3`（`RUNTIME_BASE_TAG: v2.3.3`）增量三方合流，同步引入 Android Skydive 后台屏应用搜索选择与可拖动/调大小/最小化悬浮预览窗（及页内回退预览与启动失败提示）、Skydive 首页五项操控权限统一管理与自动持久化、首次使用默认主屏+语音、无障碍/Shizuku 连接状态实时刷新及移除硬编码客户端版本请求头/细化 403 提示；解决 3 处文本冲突并完成 `SkydiveSafetyGuard.kt` 与 6 国语言全量脱敏，保持全部问问Ai Pro 二开红线，经独立只读发前审查清零后升级至 **`v2.3.3`** 发布云端 `.p12` 正式版与官网 OTA。
- **新发现了什么问题**：`apply-merge` 仅在 `SkydiveSafetyGuard.kt`（上游新增「操控权限」引导语含 `DSH Go`）及 `docs/guide/{,harmony/}README.md`（版本号行）产生 3 处冲突，无新增上游 workflow 或预编译原生 `.so`；已将 `SkydiveSafetyGuard.kt` 引导语脱敏为「问问Ai」并全量脱敏 6 国 `skydive_*.arb`（`skydivePermissionsHint`）。
- **解决思路与修改文件**：
  - 冲突解决与品牌脱敏：`app/android/app/src/main/kotlin/io/github/ccch1mneyyy/dsh_app/phone/skydive/SkydiveSafetyGuard.kt`、`app/lib/l10n/parts/skydive_{en,es,ja,ko,ru,zh}.arb`（及 `l10n_merge.py` 生成产物）、`docs/guide/{,harmony/}README.md`（及 `guide_sync.py` 产物）。
  - 上游同步内容：`app/android/app/src/main/kotlin/io/github/ccch1mneyyy/dsh_app/phone/{a11y,background,skydive}/`（含新增 `SkydivePreview.kt`、`SkydivePreviewWindow.kt`）、`app/android/app/src/test/kotlin/io/github/ccch1mneyyy/dsh_app/phone/{background,skydive}/`、`app/assets/engine/auth/siwc/provider.mjs`、`app/lib/{phone/skydive,state/skydive_state.dart,ui/chat/step_detail_page.dart,ui/phone/skydive}/`（含新增 `skydive_background.dart`、`skydive_permissions.dart`）、`app/test/{chat/run_info_golden_test.dart,phone/}`、`app/tool/engine_auth/siwc-provider.test.mjs`、`runtime/{agent-host,bridge,tests}/`、`docs/{architecture,changelog}.md`。
  - 版本、发版说明与文档：`app/pubspec.yaml`、`app/lib/state/app_info.dart`、`.github/workflows/build-apk.yml`（更新 `RUNTIME_BASE_TAG: v2.3.3`、`RUNTIME_BASE_SHA256` 与 `v2.3.3` 中英发版亮点）、`README.md`、`README.en.md`、`AI_DEV_HANDOFF.md`、`DEVELOPMENT_LOG.md`、`DEVELOPMENT_LOG_ARCHIVE.md`（滚动维持最近 10 条）。
- **具体实现与验证结果**：
  - 发前独立只读代码审查（`research` 子代理，对照 `.agents/skills/review/SKILL.md` 五轴与 `AGENTS.md` 红线）：结论 **`GO`**（0 P0 / 0 P1 / 1 P2：补记本行发前审查结论，已修清）。
  - 10 项静态门禁与脚本单测：`l10n_merge.py --check`（115 parts, 12082 keys）、`guide_sync.py --check`（40 files）、`make_replay_viewer.py --check`、`sync-skill.mjs --check`、`check_docs_hygiene.py`、`check_brand_hygiene.py`、`unittest test_check_brand_hygiene.py test_upstream_sync_helper.py test_check_apk_jni.py test_build_apk_runtime.py`（35/35 OK）、`ios/test-channel-contract.py`（12/12 OK）、`test_patch_dsh.py`（40 ran, 1 skipped, OK）、上游网关单测 `agent-host-gateway-{server,translate}.test.mjs`（30/30 OK）、YAML 解析（`build-apk.yml`）与 `git diff --check` 全部通过。
  - Flutter 验证：`(cd app && flutter analyze --no-pub)`（0 issues）；13 组回归套件（11 组标准核心套件 + `skydive_channel_test` + `skydive_lab_page_test`）共 **171/171 全部通过**。
  - 未运行项：`app/tool/engine_auth/siwc-provider.test.mjs`（依赖本地锁定的 `@deepseek-ai/dsh` 引擎目录 `DSH_PREFIX`）、Android JVM 单测（隔离工作树未内置 `gradlew` 且本机无全局 `gradle`）、Android 真机 Skydive 后台屏悬浮预览实测（待云端正式包发布后 OTA 验收）。
- **下一棒 Agent 接力指引**：
  - 未完成事项：云端 `CI`、`Build WenWenAi Pro APK`（`2.3.3`）与 `pages-build-deployment` 全部通过后，真机可在 App 内通过 OTA 升级至 `v2.3.3`。
  - 严禁触碰的逻辑：保持 `SlimModeState.retiredFeatures`、`hiddenNewChatPresets`、`UsageBuild.active = false`、`updateRepo = tongwei0715/wenwenai-pro`、`composer.dart` 空框粘贴保护、`build-apk.yml`/`build-apk.sh` 对 `libtawcroot.so` 与 `libdsh-pty.so` 的预编译复用、`/dsh-go/v1/*`、`# dsh-go:managed`、Android `namespace` 及 iOS `.strings` LHS 键一致。
  - 注意事项：维持 `DEVELOPMENT_LOG.md` 最近 10 条滚动上限；云端正式包发布前必须完成独立只读代码审查清零。

## 2026-12-23 · 复盘固化 v2.1.3~v2.3.2 同步经验并根治 apply-merge 暂存区脏索引与桌面 workflow 回潮

- **执行 Agent / 分支与节点**：Antigravity（主力） · 分支 `chore/sync-retrospective-hardening` → 合入 `main`（基线 `9f103c634`）
- **解决了什么问题**：复盘 `v2.1.3~v2.3.2` 六轮同步踩坑，在 `tooling/upstream_sync_helper.py` 的 `apply_merge()` 中增加 `git reset HEAD`（彻底根治 `read-tree` 预暂存冲突标记脏索引问题）及自动剔除 `.github/workflows/desktop-{linux,macos}.yml`（防撞 500MB 配额），补充端到端单测，并在 `AI_DEV_HANDOFF.md` §5.1–§5.3 补齐 `libdsh-pty.so` 与 3 条实战坑点；同步在宿主机升级跨项目口令 `sync-upstream/SKILL.md`（修正旧 `--tags` 与 `git merge` 描述）、`stark/SOUL.md`、`evolution-log.md` 与 4 小时自动同步任务提示词。本次不涉及 Dart/原生运行时改动，不重发 APK。
- **新发现了什么问题**：`v2.1.3` / `v2.1.5` / `v2.3.0` 连续 3 次出现的暂存区脏索引均源于 `apply_merge()` 未在 `read-tree --reset -u` 后执行混合 reset；另经发前只读审查发现 `sync-upstream/SKILL.md` 原 §1 仍残留旧 `git fetch upstream --tags` 与 `git merge` 描述，以及 `AI_DEV_HANDOFF.md` §5.2 漏写 `libdsh-pty.so` 预解压步骤（均已同步修清）。
- **解决思路与修改文件**：
  - 脚本与单测：`tooling/upstream_sync_helper.py`（新增 `UPSTREAM_ONLY_WORKFLOWS`，`git rm` 同步移除，显式检查 `git grep` 错误码，并在检测冲突后执行 `git reset HEAD`）、`tooling/test_upstream_sync_helper.py`（新增 `test_apply_merge_resets_index_and_strips_upstream_only_files`，覆盖冲突下 `PRO_OWNED_PATHS` 保留、已跟踪工作流移除与 `ls-files -u` 归零）。
  - 文档与日志：`AI_DEV_HANDOFF.md`（§5.1/§5.2 补齐 `libdsh-pty.so`、§5.3 扩充为 10 条技术坑点）、`DEVELOPMENT_LOG.md`、`DEVELOPMENT_LOG_ARCHIVE.md`（移出 `2026-12-17` CI 字体与官网酒馆卡条目，维持 10 条上限）。
- **具体实现与验证结果**：
  - 本地全套门禁与单测（终改后复跑全绿）：`l10n_merge.py --check`（115 parts, 12065 keys）、`guide_sync.py --check`（40 files）、`make_replay_viewer.py --check`（up to date）、`sync-skill.mjs --check`、`check_docs_hygiene.py`（OK）、`check_brand_hygiene.py`（OK）、`unittest test_check_brand_hygiene.py test_upstream_sync_helper.py test_check_apk_jni.py test_build_apk_runtime.py`（35/35 OK）、`git diff --check` 与 `DEVELOPMENT_LOG.md` 条数 = 10。
  - 发前独立只读代码审查（`research` 子代理，对照 `.agents/skills/review/SKILL.md`）：检出 0 P0 / 1 P1（`sync-upstream/SKILL.md` 原 §1.1–1.2 残留旧 `--tags`/`git merge` 自相矛盾）/ 5 P2（日志 §1 措辞、§5.2 漏写 `libdsh-pty.so`、`git grep` 错误码检查与显式暂存提醒、单测加强冲突覆盖、台账回滚说明），已全部修清并重跑全套门禁。
- **下一棒 Agent 接力指引**：
  - 未完成事项：合入推送 `main` 后观察下次 4 小时自动同步任务 `5b5a9ed9-1480-481a-90fc-14dd21a8ce6e` 生效情况（无需重发 `v2.3.2` APK）。
  - 严禁触碰的逻辑：不要移除 `apply_merge()` 中的 `git reset HEAD` 或把 `git fetch upstream --tags` 改回来；不要把 `-Xmx6144m` 写入 `GRADLE_OPTS`。
  - 注意事项：后续同步上游时仍需留意是否新增其它自动传大包的 workflow、新的 `runtime/out-*` 预编译 `.so` 或新原生/桌面模块品牌词。

## 2026-12-23 · v2.3.2 同步上游 dsh-Go v2.3.2（Skydive UID 2000 后台屏修复与 APK 插件注册门禁）

- **执行 Agent / 分支与节点**：Antigravity（主力自动化同步专员） · 分支 `sync/upstream-v2.3.2` → 合入 `main`（基线 `ff0ed084f`）
- **解决了什么问题**：在隔离子工作树完成上游 `ccch1mneyyy/dsh-Go` `v2.3.0` → `v2.3.2`（`RUNTIME_BASE_TAG: v2.3.2`）增量三方合流，同步引入 Android Skydive 实验室修复（`SkydiveShellSettings.kt` 与 `SkydiveStreamSession.kt`，解决部分设备在 Shizuku 或自连 ADB 下 UID 2000 调用包名不匹配导致「后台屏」无法启动）以及 `tooling/check_apk_jni.py` 新增 `Lio/flutter/plugins/GeneratedPluginRegistrant;` 强校验（防止正式包缺少 Flutter 插件注册导致启动闪退）；保持全部问问Ai Pro 二开红线与 6 国语言一致，经独立只读发前代码审查清零后升级至 **`v2.3.2`** 发布云端 `.p12` 正式版与官网 OTA。
- **新发现了什么问题**：① 独立只读发前代码审查结论 `GO`（0 P0 / 0 P1 / 2 P2，均已修清）：将 `tooling/test_check_apk_jni.py` 与 `tooling/test_build_apk_runtime.py` 纳入 `.github/workflows/{ci,build-apk}.yml` 常驻门禁，清理 `README.md`/`README.en.md` 首段残留的旧 `v2.1.1` 文案漂移，并注明本机工作树无 `gradlew` 未跑 Android JVM 单测；② 接入云端 Ubuntu 24.04 后暴露并根治了 Pro 早期引入的 `tooling/build-apk.sh:124` 跨平台缺陷（`stat -f %Lp` 在 GNU `stat` 下会将文件系统信息输出到 stdout 污染权限值），调换为 `stat -c %a "$beta_file" 2>/dev/null || stat -f %Lp "$beta_file"` 实现 Linux/macOS 双端通过。另外 `apply-merge` 仅在 `docs/guide/{,harmony/}README.md` 产生版本号冲突，无新增 ARB 词条。
- **解决思路与修改文件**：
  - 上游同步与冲突解决：`app/android/app/src/main/kotlin/io/github/ccch1mneyyy/dsh_app/phone/background/{SkydiveShellSettings,SkydiveStreamSession}.kt`、`app/android/app/src/test/kotlin/io/github/ccch1mneyyy/dsh_app/phone/background/SkydiveStreamSessionTest.kt`、`tooling/{build-apk.sh,check_apk_jni.py,test_check_apk_jni.py}`（`build-apk.sh:124` 顺并修复 GNU/BSD `stat` 顺序）、`docs/changelog.md`、`docs/guide/{,harmony/}README.md`（及 `guide_sync.py` 产物 `app/assets/skills/dsh-go-guide/{,harmony-}README.md`）。
  - 版本、CI 门禁与发版同步：`app/pubspec.yaml`、`app/lib/state/app_info.dart`、`.github/workflows/ci.yml`（补挂 `test_check_apk_jni.py` 与 `test_build_apk_runtime.py`）、`.github/workflows/build-apk.yml`（更新 `RUNTIME_BASE_TAG: v2.3.2`、`RUNTIME_BASE_SHA256`、`v2.3.2` 发版亮点与 4 组工具单测门禁）、`README.md`、`README.en.md`、`AI_DEV_HANDOFF.md`、`DEVELOPMENT_LOG.md`、`DEVELOPMENT_LOG_ARCHIVE.md`（滚动维持最近 10 条）。
- **具体实现与验证结果**：
  - 发前独立只读代码审查（`research` 子代理，对照 `.agents/skills/review/SKILL.md` 五轴与 `AGENTS.md` 红线）：首轮 `GO`（0 P0 / 0 P1 / 2 P2）；修复云端 `stat` 回归时经同一只读审查员二次复核精准定界为 Pro 补丁并采纳 1 行根治方案。
  - 10 项静态门禁与脚本单测：`l10n_merge.py --check`（115 parts, 12065 keys）、`guide_sync.py --check`（40 files）、`make_replay_viewer.py --check`、`sync-skill.mjs --check`、`check_docs_hygiene.py`、`check_brand_hygiene.py`、`unittest test_check_brand_hygiene.py test_upstream_sync_helper.py test_check_apk_jni.py test_build_apk_runtime.py`（34/34 OK）、`ios/test-channel-contract.py`（12/12 OK）、`test_patch_dsh.py`（40 ran, 1 skipped, OK）、YAML 解析（`ci.yml` & `build-apk.yml`）与 `git diff --check` 全部通过。
  - Flutter 终验：`(cd app && flutter analyze --no-pub)`（0 issues）；11 组标准核心回归套件共 **133/133 全部通过**。
  - 未运行项：Android JVM 单测 `SkydiveStreamSessionTest`（隔离工作树未内置 `gradlew` 且本机无全局 `gradle`）、Android 真机 Skydive 后台屏实测（待云端正式包发布后 OTA 验收）。
- **下一棒 Agent 接力指引**：
  - 未完成事项：云端 `CI`、`Build WenWenAi Pro APK`（`2.3.2`）与 `pages-build-deployment` 全部通过后，真机可在 App 内通过 OTA 升级至 `v2.3.2`。
  - 严禁触碰的逻辑：保持 `SlimModeState.retiredFeatures`、`hiddenNewChatPresets`、`UsageBuild.active = false`、`updateRepo = tongwei0715/wenwenai-pro`、`composer.dart` 空框粘贴保护、`build-apk.yml`/`build-apk.sh` 对 `libtawcroot.so` 与 `libdsh-pty.so` 的预编译复用、`/dsh-go/v1/*`、`# dsh-go:managed`、Android `namespace` 及 iOS `.strings` LHS 键一致。
  - 注意事项：`check_apk_jni.py` 现已同时强校验 `GeneratedPluginRegistrant` 与 ONNX JNI 类，本地或云端发布 `arm64` 正式包前需先跑 `flutter pub get`。

## 2026-12-23 · v2.3.0 同步上游 dsh-Go v2.3.0（Android Skydive 实验室、蜂巢多实例与多渠道生图拓展）

- **执行 Agent / 分支与节点**：Antigravity（主力自动化同步专员） · 分支 `sync/upstream-v2.3.0` → 合入 `main`（基线 `cdb5d3cdd`）
- **解决了什么问题**：在隔离子工作树完成上游 `ccch1mneyyy/dsh-Go` `v2.2.0` → `v2.3.0`（`RUNTIME_BASE_TAG: v2.3.0`）增量三方合流，同步引入 Android Skydive 实时看屏/语音对话/画屏批注/控屏实验室与全新居中展开灵动悬浮岛、蜂巢同后端多实例成员/逐席位精细配置/群聊双排版与网页工作台互通、macOS & Linux x64 桌面端基建以及千问/智谱/MiniMax/xAI 媒体渠道拓展；保持问问Ai Pro 二开红线与 6 国语言全量脱敏，经独立只读发前代码审查清零全部 P0/P1/P2 缺陷后升级至 **`v2.3.0`** 发布云端 `.p12` 正式版与官网 OTA。
- **新发现了什么问题**：① 上游 `v2.3.0` 新增了会在 `push main` 自动触发并上传大体积产物的 `.github/workflows/desktop-{linux,macos}.yml`（易撞 GitHub 免费账号 500 MB Actions 产物配额并空耗 macOS Runner），已删除并清理文档引用；② 独立只读发前审查精准检出 1 项 P0、2 项 P1、3 项 P2（已全部修清）：清空 `apply-merge` `read-tree` 遗留的 6 处暂存区冲突脏索引、修复 Android Skydive 原生 Kotlin 2 处品牌与错误无障碍服务名引导（`SkydiveController.kt:925`、`SkydiveSafetyGuard.kt:54`）、清理 `.github/workflows/build-apk.yml` 发版说明中的 `WebDSH`、对齐 `docs/architecture.md` 与 `docs/design/desktop.md` 桌面工作流说明，并将 `app/lib/desktop/macos_menu.dart` 与 `app/lib/desktop/window.dart` 的 `'DSH Go'` 统一为 `'问问Ai Pro'`（同步单测）。
- **解决思路与修改文件**：
  - 冲突解决、审查修复与版本同步：`app/lib/desktop/native/files_channel.dart`、`app/lib/desktop/{macos_menu,window}.dart`、`app/test/desktop/{linux,macos}_desktop_test.dart`、`app/lib/update/release.dart`、`app/android/app/src/main/kotlin/io/github/ccch1mneyyy/dsh_app/phone/skydive/{SkydiveController,SkydiveSafetyGuard}.kt`、`docs/architecture.md`、`docs/design/desktop.md`、`docs/guide/{,harmony/}README.md`、`CONTRIBUTING.md`、`CONTRIBUTING.en.md`、移除 `.github/workflows/desktop-{linux,macos}.yml`、`.github/workflows/build-apk.yml`（更新 `RUNTIME_BASE_TAG: v2.3.0`、`RUNTIME_BASE_SHA256` 与 `v2.3.0` 发版亮点）、`README.md`、`README.en.md`、`AI_DEV_HANDOFF.md`、`DEVELOPMENT_LOG.md`、`DEVELOPMENT_LOG_ARCHIVE.md`（滚动维持最近 10 条）。
  - 上游同步与 6 国脱敏：`app/android/`（含 `phone/skydive/`、WebRTC Android 依赖与 `skydive_hud_strings.xml`）、`app/lib/{desktop,phone,state,ui/hive,ui/phone/skydive}/`、`app/lib/l10n/parts/*`（12 份 ARB 脱敏及 `l10n_merge.py` 生成产物）、`app/assets/skills/dsh-go-guide/`、`packages/`、`runtime/`、`tooling/`、`docs/`。
- **具体实现与验证结果**：
  - 发前独立只读代码审查（`research` 子代理，对照 `.agents/skills/review/SKILL.md` 五轴与 `AGENTS.md` 红线）：检出 1 P0 / 2 P1 / 3 P2，全部修清后重跑复验通过。
  - 9 项静态门禁与脚本单测：`l10n_merge.py --check`（115 parts, 12065 keys）、`guide_sync.py --check`（40 files）、`make_replay_viewer.py --check`、`sync-skill.mjs --check`、`check_docs_hygiene.py`、`check_brand_hygiene.py`、`unittest test_check_brand_hygiene.py test_upstream_sync_helper.py test_build_apk_runtime.py`（27/27 OK）、`ios/test-channel-contract.py`（12/12 OK）、`test_patch_dsh.py`（40 ran, 1 skipped, OK）全部通过。
  - Flutter 终验：`(cd app && flutter analyze --no-pub)`（0 issues）；17 组扩展回归测试（11 组标准核心套件 + `release_test`、`macos_update_test`、`linux_desktop_test`、`macos_desktop_test`、`skydive_channel_test`、`skydive_lab_page_test`）共 **220/220 全部通过**。
- **下一棒 Agent 接力指引**：
  - 未完成事项：云端 `CI`、`Build WenWenAi Pro APK`（`2.3.0`）与 `pages-build-deployment` 全部通过后，真机可在 App 内通过 OTA 升级至 `v2.3.0`。
  - 严禁触碰的逻辑：保持 `SlimModeState.retiredFeatures`、`hiddenNewChatPresets`、`UsageBuild.active = false`、`updateRepo = tongwei0715/wenwenai-pro`、`composer.dart` 空框粘贴保护、`build-apk.yml`/`build-apk.sh` 对 `libtawcroot.so` 与 `libdsh-pty.so` 的预编译复用、`/dsh-go/v1/*`、`# dsh-go:managed`、Android `namespace` 及 iOS `.strings` LHS 键一致。
  - 注意事项：后续同步上游时留意不要误引入会自动在 `push main` 上传大体积产物的上游桌面/平台 workflow。

## 2026-12-22 · 修复 v2.2.0 云端 APK 打包 Gradle 内存/VFS 配置并完成正式版与官网 OTA 发布

- **执行 Agent / 分支与节点**：Antigravity（主力） · 分支 `fix/apk-build-v220` → 合入 `main`（基线 `8d2f7a555`）
- **解决了什么问题**：核实上游 `dsh-Go` 最新正式版仍为 `v2.2.0`（无更新稳定版），并修复 `Build WenWenAi Pro APK`（`50649468102`）在 `:app:packageArm64Release` 打包签名阶段失败的问题；不改动上游共享 `app/android/gradle.properties`，仅在云端工作流 `.github/workflows/build-apk.yml` 写入 `$HOME/.gradle/gradle.properties`（6 GB 堆、禁用 daemon/VFS watch、限 2 worker、开启全栈报错 `stacktrace=all`），随后推进 `v2.2.0` 正式包与官网 OTA 发布。
- **新发现了什么问题**：原 `app/android/gradle.properties` 的 `-Xmx2560m` 面向共享自托管 Runner，且云端未关 VFS watch / 未开 `--stacktrace`；合入 `v2.2.0`（新增 `root/` Kotlin 代码、`werift-dc.mjs` 1 MB 与 `libdsh-pty.so`）后日志出现 `Already watching path` 与 3 个残留 `java` 进程，并在 `:app:packageArm64Release` 失败且隐藏底层异常栈。经查 Gradle 9.3.1 源码 `LayoutToPropertiesConverter.java` 与 `LoggingConfigurationBuildOptions.java`，`GRADLE_USER_HOME/gradle.properties` 优先级高于项目 `gradle.properties`，可零冲突覆盖。
- **解决思路与修改文件**：
  - 工作流：`.github/workflows/build-apk.yml`（新增顶层 `GRADLE_OPTS` 与步骤 6 的 `$HOME/.gradle/gradle.properties` 覆写，不改密钥解码、`RUNTIME_BASE_TAG` 或 Release 文案）。
  - 日志：`DEVELOPMENT_LOG.md`、`DEVELOPMENT_LOG_ARCHIVE.md`（移出 `1.8.301` 记录，维持最近 10 条）。
- **具体实现与验证结果**：
  - 本地门禁与单测（全部 exit 0）：PyYAML 解析 `.github/workflows/build-apk.yml` OK、`DEVELOPMENT_LOG.md` 条数 = 10、`l10n_merge.py --check`（113 parts, 11802 keys）、`guide_sync.py --check`（40 files）、`make_replay_viewer.py --check`（up to date）、`sync-skill.mjs --check`、`check_docs_hygiene.py`、`check_brand_hygiene.py`、`python3 -m unittest tooling/test_check_brand_hygiene.py tooling/test_upstream_sync_helper.py tooling/test_build_apk_runtime.py`（27/27 OK）与 `git diff --check`。
  - 独立纯只读代码审查（`/互审`，`Gemini.app`）：**0 P0 / 1 P1（核实 Runner RAM，已实查 `tongwei0715/wenwenai-pro` 为 `PUBLIC`，`ubuntu-24.04` 为 16 GB RAM 余量充足）/ 3 P2（占位回填已处理；`GRADLE_OPTS` 与 properties 双端一致无冲突；省略 `-XX:+HeapDumpOnOutOfMemoryError` 防 CI 爆盘；`libdsh-pty.so` 复用与 `keepDebugSymbols` 无风险）**，结论 `GO`。
- **下一棒 Agent 接力指引**：
  - 未完成事项：合入推送 `main` 后手动触发 `build-apk.yml`（`2.2.0`）并核验 `CI`、`Build WenWenAi Pro APK`、`pages-build-deployment`、GitHub Release `v2.2.0` 与 `https://wenwenai.cn/dsh-go/update.json` 上线；若仍失败则凭新增 `stacktrace=all` 完整 `Caused by:` 栈精准定位根因。
  - 严禁触碰的逻辑：不要把 `-Xmx6144m` 写进 `GRADLE_OPTS`（避免空转 wrapper 客户端 JVM 抢占大内存）；不要修改 `app/android/gradle.properties` 或破坏二开红线与 `libtawcroot.so`/`libdsh-pty.so` 预编译复用。
  - 注意事项：维持 `DEVELOPMENT_LOG.md` 最近 10 条滚动上限；云端正式包发布前必须完成独立只读代码审查清零。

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
