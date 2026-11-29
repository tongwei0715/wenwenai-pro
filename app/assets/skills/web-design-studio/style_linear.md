# Linear · 暗黑极简

近黑画布 + 单一薰衣草蓝点缀的"软件工程手册"气质。表面靠四层炭黑面板逐级抬升，不靠阴影；密集的产品截图是页面主角，营销 chrome 只是给产品做框。

## colors

| Token | Hex | 用途 |
|---|---|---|
| canvas | `#010102` | 页面底色（近纯黑带一丝蓝，非 `#000`） |
| surface-1 | `#0f1011` | 卡片 / 定价卡 / 产品截图面板 |
| surface-2 | `#141516` | 精选卡、hover 卡 |
| surface-3 | `#18191a` | 子导航、下拉 |
| surface-4 | `#191a1b` | 最深处抬升面 |
| primary | `#5e6ad2` | 品牌薰衣草蓝——只用于品牌标、主 CTA、焦点环、链接 |
| primary-hover | `#828fff` | 主 CTA hover |
| primary-focus | `#5e69d1` | 焦点态 |
| ink | `#f7f8f8` | 标题与强调正文 |
| ink-muted | `#d0d6e0` | 次级正文 |
| ink-subtle | `#8a8f98` | 三级说明 |
| ink-tertiary | `#62666d` | 禁用 / 脚注 |
| hairline | `#23252a` | 卡片 1px 描边 |
| hairline-strong | `#34343a` | 输入焦点描边 |
| success | `#27a644` | 状态胶囊 / 成功指示（唯一语义色） |

浅色变体（少数反白段落用）：inverse-canvas `#ffffff`、inverse-ink `#000000`。

## typography

- 显示族 Linear Display（回退 `SF Pro Display, -apple-system, system-ui, Segoe UI, Roboto`；跨平台用 **Inter** 500/600/700 替代），正文族 Linear Text，等宽 Linear Mono（回退 `JetBrains Mono`）。
- 显示字重 500–600，**强负字距**：80px 约 `-3px`、56px `-1.8px`、40px `-1px`、28px `-0.6px`、22px `-0.4px`；正文 16px 字距 `-0.05px`。
- 标题只用 600，正文 400；**不要上 700+**。
- 眉题（eyebrow）13px / 500 / `+0.4px` 正字距，和负字距的显示字形成反差。

## spacing / rounded

- 间距阶梯：4 / 8 / 12 / 16 / 24 / 32 / 48 / section 96（base 4px）。
- 卡内 padding 24px；主 CTA padding `8px 14px`；表单 `8px 12px`。
- 圆角：按钮/输入 `8px`，卡片 `12px`，产品截图面板 `16px`，胶囊 `9999px`（仅 status 胶囊，不用在 CTA）。

## signature

- 近黑画布 + 四层炭黑表面逐级抬升（每层配 1px hairline，几乎无投影）。
- 产品 UI 截图用 `16px` 圆角深色面板框住，是每一屏的主角。
- 薰衣草蓝**极稀缺**：品牌标、主 CTA、焦点环、链接强调，仅此四处。
- 顶部边缘给抬升面板一条极淡的白边高光，做出"像素感"。

## do

- 用四层 surface 阶梯表达层级，不跳级。
- 显示 600 + 正文 400 一档到底，负字距拉满。
- 每屏以产品截图开场。
- CTA 圆角 8px，不胶囊。

## don't

- 不做浅色营销页。
- 不用薰衣草蓝做分区背景或卡片填充。
- 不引入第二种彩色点缀（橙/粉/绿营销色全禁）。
- 不加氛围渐变 / 聚光灯卡片。
- 不用 `#000000` 真黑当画布。
