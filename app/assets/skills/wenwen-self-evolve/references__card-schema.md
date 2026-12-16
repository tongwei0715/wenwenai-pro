# 问问百宝箱自进化卡片 Schema（`$DSH_HOME/wenwen/custom_cards.json`）

App 的 `WenWenEvolutionController` 会读取 `$DSH_HOME/wenwen/custom_cards.json`（上限 256 KiB）并解析 `cards` 数组，自动合入 **问问百宝箱** 与 **问问进化中枢**。

## 字段约束

- 根对象：`{ "version": 1, "cards": [ ... ] }`
- 单张卡片必填：`id`（唯一，推荐 `evolved-<slug>`）、`title`、`promptTemplate`（支持 `{{fieldId}}` 占位符）
- 可选字段：`category`（默认 `我的进化`）、`subtitle`、`icon`（支持 `phone` / `table` / `alarm` / `web` / `code` / `todo` / `write` / `shield` / `contract` / `document` / `design` / `travel` / `chart` / `featured`）、`tint`（`0..7`）、`badge`（推荐 `自进化`）、`fields`（若空可直接触发；每个 field 含 `id`、`label`，可选 `hint`、`options`、`defaultValue`、`multiline`）

## 标准示例

```json
{
  "version": 1,
  "cards": [
    {
      "id": "evolved-weekly-sync",
      "category": "我的进化",
      "title": "周报高亮提炼官",
      "subtitle": "按个人偏好自动去掉套话，输出老板爱看的三段式周报",
      "icon": "write",
      "tint": 2,
      "badge": "自进化",
      "fields": [
        {
          "id": "audience",
          "label": "汇报对象",
          "options": ["直属主管", "跨部门同步", "客户项目周报"],
          "defaultValue": "直属主管"
        },
        {
          "id": "notes",
          "label": "本周零散记录",
          "hint": "粘贴完成事项、数据或遇到的问题",
          "multiline": true
        }
      ],
      "promptTemplate": "请结合我的 $DSH_HOME/wenwen/playbook.md 偏好，将以下零散记录整理为面向「{{audience}}」的三段式高密度周报：\n\n{{notes}}"
    }
  ]
}
```
