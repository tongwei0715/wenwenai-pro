# AGENTS.md

dsh-Go / wenwenai-pro：Flutter UI + Dart 客户端 + 补丁 DSH 引擎；Android(PRoot/Kotlin) · iOS(NodeMobile/Swift) · 鸿蒙(Node/ArkTS)。
**入口**：交接 [AI_DEV_HANDOFF.md](AI_DEV_HANDOFF.md) · 日志 [DEVELOPMENT_LOG.md](DEVELOPMENT_LOG.md) · 设计 [DESIGN.md](DESIGN.md) · 架构 [`docs/architecture.md`](docs/architecture.md) · 检查 [`CONTRIBUTING.md`](CONTRIBUTING.md) · 平台 [`app/ios/README.md`](app/ios/README.md) / [`app/ohos/README.md`](app/ohos/README.md)。

## 协作六条铁律（小白开发必守）

1. **全程白话沟通**：解释方案用通俗中文，遇到专业术语顺带用一句话说明它是干嘛的。
2. **先讨论确认、再动手**：改任何代码或写正式文档前，先给方案与 2~3 个选项（标出推荐项），等用户明确批准再执行。
3. **高危操作红线**：严禁未经确认执行 `git reset --hard`、`git push -f`、删库/大范围删文件、覆盖 `.env` 或签名配置。
4. **小步快跑，一次一件事**：每次只改明确的一小块，验完就存档，禁止一次大面积乱改。
5. **省 Token 与多 Agent 协同**：先读 `AI_DEV_HANDOFF.md` 与 `DEVELOPMENT_LOG.md`（最近 3 条），不盲目全仓乱扫；开始前先说明建议由 Antigravity 亲做还是拆给 Claude / Pi / Codex。
6. **明确完成度与停手提示**：每当一个需求解决完毕，末尾必须注明“✅ 已完成（1~3 条）”和“🚦 状态判断（已闭环可停手，或还差哪 1 个确认点）”，避免无谓多轮追问。

## 冷启动口令（开新对话或 `/compact` 后复制发给 Agent）

> `先读取 AGENTS.md、AI_DEV_HANDOFF.md 和 DEVELOPMENT_LOG.md 最新 3 条，了解当前进度与规范后，用白话向我汇报现在处于哪一步，等我确认下一步再动手。`

## 标准开发闭环（SOP）

1. **需求对齐**：Antigravity 读交接手册与最新日志，用白话给方案并确认分工。
2. **Git 备份建分支**：确保当前工作区干净或已确认，从 `main` 建隔离分支 `git switch -c feat/<主题>`（或 `fix/<主题>`）。
3. **派单 / 小步编码**：按下方分工表执行，严格控制改动文件范围。
4. **分级自动检查 + 本地编包真机实测（三位尾号递增 + `--side` 双开防签名冲突）**：跑通对应检查命令；涉及界面或原生改动时，日常编包加 `--side`（独立包名 `cn.wenwenai.pro.test`「问问Ai Pro 测试」，与手机正式版并存双开免卸载）并将三位尾号递增（如 `2.1.001` → `2.1.002`，输出独立文件名 `dist/wenwen-ai-pro-<版本>-side-arm64.apk` 防混装），附验收清单**先让用户手机实测通过，暂不合并与推送**。
5. **发前强制对抗式代码审查门禁（每次新版本必走）**：无论是手动发版还是每 4 小时全自动上游同步，新版本在执行 `git commit` / `git push` / 触发云端正式包与官网发布前，**必须**先执行独立纯只读代码审查（`/互审` / [review](.agents/skills/review/SKILL.md)，对照五轴与全部红线），将真实缺陷全部修清并重新跑绿全部门禁、`flutter analyze` 与单测后才允许推送发布。
6. **更新日志**：按 `DEVELOPMENT_LOG.md` 模板在顶部追加记录（保留最近 10 条，更早移入 `DEVELOPMENT_LOG_ARCHIVE.md`）。
7. **Git 存档合入推送**：仅在完成发前代码审查修复清零（手工改动经用户确认/真机验收）后，显式逐路径 `git add`、`git commit`、合入 `main` 并按需 `git push`，按需触发云端构建并写清下一棒接力指引。

## 多 Agent 分工与防冲突约束

- **Antigravity（主力大管家）**：架构设计、跨多文件复杂改动、三层隔离挂载、上游 `dsh-Go` 合并冲突处理、疑难排查、最终代码审查。
- **Claude / Pi / Codex（辅助执行员）**：只做**单文件或小范围文案/配置修改、按模板整理日志、机械替换、补写简单单测/注释、跑固定检查脚本并汇总结果**。
- **辅助模型绝对禁区**：禁止做架构设计；禁止触碰 `packages/`、`runtime/`、原生通道、安全边界（`SafetyGate`）与核心协议；禁止处理上游合并冲突；禁止执行 `git commit` / `push` / `reset`。
- **防冲突铁律**：**串行接力为主**（同一时间只让一个 Agent 动代码，验收后再交下一棒）；仅当修改文件**完全不重叠**时才允许并行，严禁两个 Agent 同时改同一文件。

### 标准派单卡片（Sub-Task Ticket，复制给 Claude / Pi / Codex）

```markdown
【派单任务】<一句话目标>
1. 参考真源：先读 AGENTS.md 与 <需要参考的 1~2 个文件路径>
2. 白名单（只允许修改这些文件）：
   - <精确文件路径 1>
3. 绝对红线（禁止触碰）：
   - 不得修改白名单外的任何文件；不得改动 /dsh-go/v1/*、# dsh-go:managed、Android namespace
   - 不得执行 git commit / push / reset --hard
4. 完工必跑检查：
   - <列出对应检查命令>
   - git status --short && git diff --stat
5. 回报要求：只汇报改了哪几个文件、每处改了什么、检查命令真实输出，以及是否需要人工验收。
```

## 分级验证与高频检查（CI 看 `.github/workflows/ci.yml` `CI OK`，不代真机）

- **日常每小步**：按改动面只跑对应快速检查 + `git diff --stat` + `git diff --check`。
- **合入 `main` / 发版前**：跑全量 Android JVM 单测（`(cd app/android && ./gradlew :app:testArm64DebugUnitTest --continue)`）、对应包/桥单测与云端 CI。

| 改动面 | 命令 |
|---|---|
| Flutter | `(cd app && flutter analyze --no-pub && flutter test)` |
| Dart 包 | `(cd packages/<dsh_client\|dsh_remote\|dsh_tavern> && dart analyze && dart test)` |
| 桥/补丁 | `node --test runtime/tests/*.test.mjs` · `python3 -I runtime/tests/test_patch_dsh.py` |
| 插件 SDK | `(cd sdk/plugin-kit && npm test)` |
| 生成/门禁 | `python3 app/tool/l10n_merge.py --check && python3 app/tool/guide_sync.py --check && python3 app/tool/make_replay_viewer.py --check && node sdk/plugin-kit/scripts/sync-skill.mjs --check && python3 tooling/check_docs_hygiene.py && python3 tooling/check_brand_hygiene.py` |
| iOS 通道 | `python3 -B tooling/ios/test-channel-contract.py` |
| 鸿蒙 | `tooling/ohos/check-arkts.sh --sdk <SDK> --hms-stubs` · `bash tooling/ohos/run-gates.sh --config <in.json> --out <dir>` |

> **macOS 本地跑 Flutter Widget 界面测试**：需带 `DSH_TEST_FONT_DIR="$HOME/.local/share/fonts/noto-cjk"`（NotoSansCJK 字体已装在本机，不入库）；不带会因中文渲染成方块而出现大量假失败。

## 版本只进不退（Git 安全速查）

- **开分支干活**：`git switch -c feat/<主题>`
- **还没 commit 想撤回某文件**：`git restore <文件路径>`
- **已经 commit 想安全反悔**：`git revert HEAD`（保留历史，绝不用 `git reset --hard`）
- **报错求助复制模板**：贴出「刚跑的命令/手机操作步骤 + 红色报错前后 30 行 + 刚才在改什么」，先问原因与方案再动手。

## 速查决策表（小白参考）

- **开新对话 vs `/compact`**：完成一个小需求已存档、要换新话题 → 开新对话 + 发冷启动口令；同一任务聊太长（近 15 万 Token / 15 轮+）→ 发 `/compact`。
- **`/plan` + `/grill-me` vs 直接做**：需求模糊、跨 3 个以上文件或拿不准影响 → 用 `/grill-me` / `/plan`；明确只改一处文案/小修/记日志 → 确认后直接做。
- **Antigravity 内置模型与双池三号轮换（Google AI Pro × 3）**：
  - **规划编排**：跨多文件、大改或需拆解任务时，先用 **Orchestrator（`Carbon` / `Neon` / `Claude`）** 做规划编排。
  - **复杂规划与攻坚（约 20%）**：`Gemini 4 Neon` / `Gemini 4 Carbon` / `Claude Opus 5.5` → 架构设计、上游 `dsh-Go` 合并冲突、疑难排错、原生与协议层改动。
  - **日常修改与常规开发（约 80%）**：`Gemini 4 Hydrogen` / `Claude Sonnet 5.5` → 常规功能开发、单文件微调、文案与配置修改、补单测、记日志。
  - **双配额池与 `/usage`、`/model`**：Gemini 池与 Claude 池**互不占用配额**；随时用 `/usage` 查剩余额度、`/model` 切模型。一侧额度紧张就切去另一侧，两池都快见底再轮换下一个 Pro 账号。
  - **省额度提醒**：尽量在**新开对话时就用 `/model` 选好模型**，同一长对话做到一半尽量不中途反复切模型（避免打断缓存多扣额度）。

## Agent 开工流

1. **查图再读码**：看 `docs/architecture.md` §3 垂线表直达 UI/State/Client/Bridge/原生入口，只读目标源码与测试；**源码与测试为真源**，不翻旧稿。
2. **定 Non-goals**：最小改动；不重构无关代码、不手改生成物、不加无触发条件防御。
3. **联动验真**：跑垂线验证；改目录、通道、协议或生成链同步 `docs/architecture.md`，跑 `python3 tooling/check_docs_hygiene.py`。

## 硬红线

- **禁外部 PR（最高）**：不收/不合外部 PR，关闭并引导开 Issue（详见 `CONTRIBUTING.md`）；未要求不建 PR。
- **源码与生成物**：禁手改 `app/build/`、`.dart_tool/`、`app/lib/l10n/gen/`、`app/assets/skills/*`、`sdk/plugin-kit/types/`、`replay_viewer.g.dart`；改 `app/lib/l10n/parts/*_zh.arb` 与 `*_en.arb`、`docs/guide/`（含 `harmony/`）、`sdk/plugin-kit/skill/` 跑生成器；`runtime/patches/` 同步 `pins.json`（含 `targetSets`）；`README`/`CONTRIBUTING`/`SECURITY` 中英同步。
- **协议与危险操作**：改客户端/桥/插件查对端兼容；删会话/权限/凭据以 Host 为准，失败给稳定错误码不吞错。
- **三端与真机**：Android 操控/PRoot/直启/更新须真机，缺引擎写「未运行」；iOS 通道核 `tooling/ios/CHANNEL_COVERAGE.md`；鸿蒙同 UI 优先，专属判 `operatingSystemProvider == 'ohos'`（非 `androidSystemFeaturesProvider`），不改 Android 字节，严写 ArkTS，HMS/后台/语音/卡片须真机。
- **凭据隐私**：禁录/显/入库密钥/token/cookie/`DSH_OHOS_SIGN`、`.env`、`app/android/key.properties`、`*.jks`/`*.p12`；诊断包外发人工复核。
- **Git 安全**：快进 `origin/main` 建隔离分支，不动他人改动；只暂存明确路径（禁 `git add .`/`-A`）；未要求不 commit/push/tag/发版或 force push `main`；合后清工作树/分支并快进主树。

## 工程品味与防腐烂

- **严禁过度防御与伪严谨**：类型或上层已保证的内部路径直接信任，不层层加空值兜底、假 fallback、重试或多余状态机；**不脑补需求外的严苛条件校验、硬范围截断或“以防万一”的健壮性护栏**，只在真实外部边界（用户输入/网络/原生通道/I/O/安全边界）做最小明确处理；状态标记写清置位/清除。
- **严防文件膨胀，写短直代码**：新逻辑不往已有巨型大文件里硬塞，按职责自然拆小（也禁造无意义空壳抽象）；先做最短能跑通的直路，不加需求外开关、不造台账/清单/报告、不建并行目录；读真实输出定根因（冲突从红线）。
- **文档准入**：废除单补丁建 `docs/maintenance/` 合同（写测试头注释 + Commit/PR）；禁交过程报告/日记/波次笔记（草稿放 `.harness-tmp/` 或合前删）；`docs/design/` 长期稿登记进 `docs/architecture.md`（鸿蒙进 `docs/design/harmonyos/README.md`）。
- **注释**：只写 Why/不变量/坑点；禁 What 复述、波次号（`Pro`/`W17`/`STAGE*`/`Phase`/`CR-*`）与死链。

## 技能

[pr](.agents/skills/pr/SKILL.md) · [review](.agents/skills/review/SKILL.md) · [flutter-motion](.agents/skills/flutter-motion/SKILL.md) · [bug](.agents/skills/bug/SKILL.md) · [audit](.agents/skills/audit/SKILL.md) · [vuln-check](.agents/skills/vuln-check/SKILL.md)（`CLAUDE.md` 软链指向此文件）
