# Vercel · 锋利黑白

开发者平台的极简黑白双色：近白画布 + 近黑墨字，hero 尺度用一枚多色 mesh 渐变（cyan / 蓝 / 品红 / 琥珀）做**全部**装饰；标题用几何无衬线（Geist），技术标签走等宽。

## colors

| Token | Hex | 用途 |
|---|---|---|
| primary | `#171717` | 近黑——主 CTA、选中、选区 |
| on-primary | `#ffffff` | 主色上文字 |
| ink | `#171717` | 标题与强调正文 |
| body | `#4d4d4d` | 常规正文 |
| mute | `#888888` | 三级说明 |
| canvas | `#ffffff` | 默认画布 |
| canvas-soft | `#fafafa` | 次级分区底 |
| canvas-soft-2 | `#f5f5f5` | 三级分区底 |
| hairline | `#ebebeb` | 描边 |
| hairline-strong | `#a1a1a1` | 强描边 |
| link | `#0070f3` | 链接蓝（唯一彩色文字） |
| link-bg-soft | `#d3e5ff` | 链接强调底 |
| error | `#ee0000` | 错误（soft `#f7d4d6` / deep `#c50000`） |
| warning | `#f5a623` | 警告（soft `#ffefcf` / deep `#ab570a`） |
| violet | `#7928ca` | mesh / 图表点缀 |
| cyan | `#50e3c2` | mesh / 图表点缀 |
| highlight-pink | `#ff0080` | mesh 粉 |
| highlight-magenta | `#eb367f` | mesh 品红 |
| gradient-develop | `#007cf0 → #00dfd8` | mesh 渐变组 1 |
| gradient-preview | `#7928ca → #ff0080` | mesh 渐变组 2 |
| gradient-ship | `#ff4d4d → #f9cb28` | mesh 渐变组 3 |

## typography

- **Geist**（回退 `Inter, system-ui, -apple-system, sans-serif`），等宽 **Geist Mono**（回退 `ui-monospace, SFMono-Regular, Menlo, monospace`）。
- 显示字 600 强负字距：48px `-2.4px`、32px `-1.28px`、24px `-0.96px`、20px `-0.6px`。
- 正文 16px 行高 24px；caption 12px；技术标签/代码用 12–13px Geist Mono。

## spacing / rounded

- 间距阶梯：4 / 8 / 12 / 16 / 24 / 32 / 40 / 48 / 64 / 96 / 128 / section 192。
- 圆角：卡片 8–12px，主 CTA **6px 小圆角**（不是胶囊），头像/胶囊 `9999px`。

## signature

- 近白画布 + 近黑墨字，黑白两色撑起 90% 的页面。
- hero 尺度一枚多色 mesh 渐变（`gradient-develop/preview/ship` 三组轮换），仅此一处彩色装饰，其余区域回到黑白。
- 主 CTA 是近黑小圆角按钮，链接蓝是唯一彩色文字。
- 技术标签、版本号、代码片段走等宽，营造"开发者向"。

## do

- 用黑白灰三级（ink / body / mute）撑起文字层级。
- mesh 渐变只出现在 hero，其余区域黑白。
- 标题 600 + 强负字距。
- 主 CTA 用近黑 6px 圆角。

## don't

- 别把 mesh 彩色铺到正文/卡片背景。
- 别给普通卡片上彩色描边。
- 别用胶囊做主 CTA。
- 别引入第二种彩色文字（链接蓝除外）。
- 别用纯 `#000` 替代 `#171717` 近黑。
