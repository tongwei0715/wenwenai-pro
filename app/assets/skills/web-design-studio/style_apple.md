# Apple · 留白叙事

摄影优先的"博物馆画廊"式界面：边到边产品大图在明暗两色画布上交替，SF Pro 标题带负字距，唯一一枚 Action Blue 交互色。chrome 退后，让产品说话——不做装饰渐变、不给 chrome 上阴影，只给产品图一条签名投影。

## colors

| Token | Hex | 用途 |
|---|---|---|
| primary | `#0066cc` | Action Blue——唯一交互色（按钮、链接、焦点） |
| primary-focus | `#0071e3` | 浅色焦点态 |
| primary-on-dark | `#2997ff` | 深色面上的主色 |
| ink | `#1d1d1f` | 标题与正文（近黑，非 `#000`） |
| body-muted | `#cccccc` | 深色面三级文字 |
| ink-muted-48 | `#7a7a7a` | 浅色三级说明 |
| ink-muted-80 | `#333333` | 浅色次级说明 |
| hairline | `#e0e0e0` | 描边 |
| canvas | `#ffffff` | 默认画布 |
| canvas-parchment | `#f5f5f7` | 羊皮纸分区底 |
| surface-pearl | `#fafafc` | 珍珠白按钮面 |
| surface-tile-1/2/3 | `#272729` / `#2a2a2c` / `#252527` | 深色产品砖块（明暗交替的暗面） |
| surface-black | `#000000` | 纯黑产品砖块 |
| on-primary | `#ffffff` | 主色上文字 |

## typography

- **SF Pro Display / SF Pro Text**（回退 `system-ui, -apple-system, sans-serif`）。
- Hero 标题 56px / 600 / 行高 1.07 / `-0.28px`；分区标题 40px / 600。
- 引导语 lead 用 300 细字重（24px），标题用 600，正文 17px / 400。
- 大字不靠粗，靠字号与留白分层；按钮 18px / 300。

## spacing / rounded

- 间距阶梯：4 / 8 / 12 / 17 / 24 / 32 / 48 / section 80。
- 圆角：主按钮 **胶囊 `9999px`**（padding `11px 22px`）；卡片 18px；小工具按钮 8px。
- 页面几乎零边框，靠留白与明暗交替分区，不靠描边。

## signature

- 边到边产品大图，明砖（canvas）/ 暗砖（surface-tile）交替排布，图块之间无缝。
- chrome 极简：无装饰渐变、无 chrome 阴影，唯一投影是产品图下那条柔和签名阴影。
- 一个动作蓝贯穿：链接、按钮、"了解更多"都走 `#0066cc`，其余全是黑白灰。
- 标题负字距 + 短句，副文案轻字重，呼吸感强。

## do

- 用明暗交替的边到边大图做主叙事。
- 标题 600 负字距、副文案 300。
- 只有 Action Blue 一个彩色。
- 大留白分区，不用描边切块。

## don't

- 不加氛围渐变、不给 chrome 上阴影。
- 不引入第二枚彩色。
- 不用粗黑体硬砸标题。
- 不用卡片边框把页面切碎。
- 不用 `#000` 替代 `#1d1d1f` 近黑正文。
