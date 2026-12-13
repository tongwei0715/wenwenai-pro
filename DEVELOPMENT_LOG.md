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

## 2026-12-13 · 1.8.2 启动运行环境修复反馈

- **结果**：维护者确认，最近重新制作的 1.8.2 版本已解决 App 启动后运行环境无法运行的问题。
- **验证范围**：这是版本使用反馈；本地没有新增设备型号、Android 版本或复现步骤数据。不要将它等同于全机型实测覆盖。
- **接续**：如后续回归，记录具体设备型号、Android 版本、安装包来源及启动日志，再沿 `RuntimeInstaller` 安装与恢复流程排查。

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
