# Stripe · 精致商务

深海军蓝墨字 + 靛蓝主 CTA + 上三分之一渐变网格的金融基础设施气质。细字重（300）负字距做编辑感显示标题，钱和数字走等宽数字，按钮是紧凑胶囊，仪表盘轨道翻成深色 app 壳。

## colors

| Token | Hex | 用途 |
|---|---|---|
| primary | `#533afd` | 品牌靛蓝——唯一实心 CTA 色，每屏最多一枚 |
| primary-deep | `#4434d4` | 渐变中段 / 深一档靛蓝 |
| primary-press | `#2e2b8c` | CTA 按下态 |
| primary-soft | `#665efd` | 产品 UI 内图表高亮 |
| primary-bg-subdued-hover | `#b9b9f9` | 柔和标签底 |
| brand-dark-900 | `#1c1e54` | 深海军蓝——精选定价档、仪表盘 chrome、暗色面 |
| ink | `#0d253d` | 默认正文（深海军蓝，永不纯黑） |
| ink-secondary | `#273951` | 白底次级文字 |
| ink-mute | `#64748d` | 辅助说明、表格标签 |
| canvas | `#ffffff` | 默认画布 |
| canvas-soft | `#f6f9fc` | 冷调浅白特性带 |
| canvas-cream | `#f5e9d4` | 暖米白特性带（色彩间奏） |
| hairline | `#e3e8ee` | 卡片 / 表格 1px 描边 |
| hairline-input | `#a8c3de` | 表单描边 |
| ruby | `#ea2261` | 渐变网格点缀 / 图表高亮（永不当按钮） |
| magenta | `#f96bee` | 渐变网格粉 |
| lemon | `#9b6829` | 渐变网格暖黄 |
| on-primary | `#ffffff` | 主色上文字 |

## typography

- **Sohne**（回退 `SF Pro Display`；开源替代 **Inter** 300 字重 + `ss01` + 负字距）。
- 显示字一律 **300 细字重**：56px `-1.4px`、48px `-0.96px`、32px `-0.64px`、26px `-0.26px`；上 400 就失去编辑气质。
- 正文 15px 字距 0；按钮 16px / 400。
- **金额、计数、交易数值**一律 `font-feature-settings: "tnum"` + 收紧字距 `-0.36~-0.42px`——这是金融 DNA 的静默信号。
- 全局 `font-feature-settings: "ss01"`（单层 a 等字形替换）。

## spacing / rounded

- 间距阶梯：2 / 4 / 8 / 12 / 16 / 24 / 32 / 64（base 8px）。
- 区块段距 64–96px；卡内 padding 32px；仪表盘 mock 24px。
- 圆角：表单 `6px`，卡片 `12px`，仪表盘 chrome `16px`，**按钮一律胶囊 `9999px`**。

## signature

- 渐变网格（cream / 橙 / 薰衣草 / 靛蓝 / ruby 水平晕染）只铺满 hero 上三分之一，用 SVG 或大图实现，不做 CSS 平铺。
- 单一靛蓝实心胶囊 CTA 层级：每屏只有一枚实心按钮。
- 深海军蓝产品 UI mock 叠在白色画布上，内含代码或表格。
- 米白/奶油色特性带在蓝白节奏里做暖色间奏。

## do

- 把渐变网格铺到每个营销 hero，光秃 hero 会掉品牌感。
- 显示层级永远 300 字重 + 负字距。
- 金额单元格全部 `tnum`。
- 特性说明配产品 UI mock。

## don't

- 显示字重别上 400。
- 别在渐变停靠色之外新增彩色。
- 别把靛蓝 `primary` 当正文色。
- 按钮 padding 别小于 `8px 16px`。
- 金额别漏 `tnum`。
- 别把按钮从胶囊改成圆角矩形。
