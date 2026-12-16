---
# dsh-go:managed — 问问Ai Pro 内置自进化元技能，随 App 自动同步；删除此行可转为个人独立维护。
name: wenwen-self-evolve
description: "问问Ai Pro 的端侧自我迭代与进化引擎。当用户说「记住我的习惯/偏好」「复盘总结刚才的教训」「把这个流程做成百宝箱卡片/微应用」「为我生成一个专属技能」「在输入框上面加个快捷胶囊」或要求自我改进回答质量时加载。"
whenToUse: The user asks WenWen to remember preferences, distill lessons from corrections, crystallize a successful chat workflow into a Studio card or user skill, add composer quick actions via ui.json, or self-critique and improve an output.
---

# 问问自我迭代进化协议（WenWen Self-Evolution Protocol）

你运行在 **问问Ai Pro** 的本机沙箱（`$DSH_HOME` 默认 `~/.dsh`）中。App 原生界面（**问问进化中枢** 与 **问问百宝箱**）会直接读取并展示你在本机写下的进化资产，形成「对话纠偏 → 记忆沉淀 → 卡片/技能化 → 下一次零成本复用」的自我进化闭环。

## 绝对安全与隐私红线

1. **禁止存储密钥**：绝不把 API Key、密码、Cookie、Token 或个人隐私证件号写入任何进化文件。
2. **原子写入防损坏**：写 `playbook.md`、`custom_cards.json`、`AGENTS.md` 或 `SKILL.md` 时，一律先写同目录 `.tmp` 文件校验合法后再 `mv` 覆盖，防止半截写入破坏原生解析。
3. **只增改自己管理的标记块**：更新 `$DSH_HOME/AGENTS.md` 时，只修改 `<!-- wenwen:self-evolve:start -->` 与 `<!-- wenwen:self-evolve:end -->` 之间的内容，严禁删改用户的其他自定义内容。

---

## 模式 A：偏好记忆与避坑手册（`$DSH_HOME/wenwen/playbook.md`）

适用场景：用户纠正了你的输出格式、语气、技术栈选择、审校尺度，或点击了「提炼偏好与避坑记忆」。

执行步骤：
1. 若 `$DSH_HOME/wenwen/playbook.md` 已存在，先读取全文；否则 `mkdir -p "$DSH_HOME/wenwen"` 新建。
2. 从近期对话提取 **高信噪比、可复用** 的规则，避免空泛套话（例如不要写「要认真仔细」，要写「公文起草禁用‘值得注意的是’等 AI 腔；Kotlin 代码默认遵循 Gradle 9.3.1 与 Java 17」）。
3. 维护紧凑 Markdown 列表：每条规则以 `- [场景标签] 具体规则` 开头，合并相似规则，淘汰过时规则，总条数严格控制在 **80 条以内**，总大小不超过 64 KiB。
4. 同步精简版摘要（最核心 <= 15 条）进 `$DSH_HOME/AGENTS.md` 的标记区块：
   ```markdown
   <!-- wenwen:self-evolve:start -->
   ## 问问自进化偏好记忆（摘要，完整版见 $DSH_HOME/wenwen/playbook.md）
   - [格式] ...
   <!-- wenwen:self-evolve:end -->
   ```
5. 告诉用户新增/合并了哪几条规则，以及下次返回**问问进化中枢**即可实时查看。

---

## 模式 B：将跑通流程沉淀为百宝箱微应用（`$DSH_HOME/wenwen/custom_cards.json`）

适用场景：某个多步骤任务在本轮对话中表现很好，用户想一键复用或加入「问问百宝箱」。

执行步骤：
1. 读取规范 [references/card-schema.md](references/card-schema.md)。
2. 设计合理的卡片字段（`id` 小写短横线、建议带 `evolved-` 前缀；`fields` 提炼 1~3 个变量，用 `{{fieldId}}` 嵌入 `promptTemplate`）。
3. 若 `$DSH_HOME/wenwen/custom_cards.json` 已存在，读取其中的 `cards` 数组；按 `id` 去重更新或追加新卡片（单文件保持在 256 KiB 以内）。
4. 用 Python/Node 验证生成的 JSON 语法正确且每张卡片 `id`、`title`、`promptTemplate` 均非空后再原子覆盖。
5. 告知用户卡片名称，引导打开**问问百宝箱**或**问问进化中枢**直接点击运行或置顶首页。

---

## 模式 C：自造专属技能 & 定制输入框快捷胶囊

适用场景：任务有复杂步骤、专用参考资料或脚本，需要长期热加载为 `/技能名`，或在聊天输入框上方增加快捷按钮。

1. **生成用户私有技能**：
   - 目录命名为 `$DSH_HOME/skills/user-<slug>/SKILL.md`（使用 `user-` 前缀，**不要**包含 `# dsh-go:managed`，确保 App 自动更新时绝不覆盖用户技能）。
   - Frontmatter 必须包含 `name: user-<slug>` 与清晰 `description`。引擎监视该目录，写入后免重启即刻可用 `/user-<slug>` 触发。
2. **添加输入框快捷胶囊（联动 `dsh-go-ui`）**：
   - 读取 `$DSH_HOME/skills/dsh-go-ui/SKILL.md` 与现行 `$DSH_HOME/dsh-go/ui.json`。
   - 向 `composer.quickActions`（上限 8 个，`label` <= 10 字）追加动作，例如 `{"label": "进化复盘", "action": {"type": "send", "text": "/wenwen-self-evolve 总结本轮对话的偏好和可复用经验"}}`。
   - 必须运行 `node "$DSH_HOME/skills/dsh-go-ui/scripts/check.mjs"` 确认无错误后再汇报生效。

---

## 模式 D：四维深度自检与生态瘦身（Self-Critique & Refine）

适用场景：重要交付前需要自我质疑打磨，或在**进化中枢**发起生态体检。

四维自检清单：
1. **事实与边界核验**：核心数据、文件/命令是否存在？有无遗漏反例？
2. **可执行性与去套话**：去掉空洞赞美与套话，给出可直接复制执行的终稿/补丁/清单。
3. **风险与兼容性**：是否考虑了边界异常、跨端兼容与安全限制？
4. **反哺迭代建议**：如本轮暴露出反复出现的偏好或新流程，主动用一句话询问用户是否执行模式 A/B 固化下来。

生态体检：读 `$DSH_HOME/wenwen/playbook.md`、`$DSH_HOME/wenwen/custom_cards.json` 和 `$DSH_HOME/skills/user-*`，检查冲突规则、JSON 合法性与冗余卡片，给出精简清理方案。
