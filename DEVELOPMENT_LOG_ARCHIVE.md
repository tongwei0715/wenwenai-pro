# 开发日志归档

存放从 [DEVELOPMENT_LOG.md](DEVELOPMENT_LOG.md) 滚动移出的早期记录（`DEVELOPMENT_LOG.md` 只保留最近 10 条）。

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
