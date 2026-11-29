# Editorial · 杂志编辑风（奢华）

衬线标题 + 大留白 + 发丝分隔线 + 克制的单枚强调色。像一本高端杂志：正文近黑墨字落在暖纸色上，眉题全大写拉开字距，区块靠编号与 hairline 分隔，图片全出血排布。气质来自"少"，不来自"炫"。

## colors

| Token | Hex | 用途 |
|---|---|---|
| paper | `#FAF7F2` | 暖纸色画布（米白，非纯白） |
| paper-soft | `#F3EEE4` | 次级分区底 |
| ink | `#1A1A18` | 标题与正文（暖近黑） |
| ink-muted | `#5E5C55` | 次级正文 |
| ink-faint | `#8A877E` | 三级说明 / 图片题注 |
| hairline | `#E4DFD3` | 发丝分隔线（细，1px） |
| hairline-strong | `#C9C2B2` | 强调分隔线 |
| accent | `#8C2F2F` | 克制强调色（酒红/牛血红）——只用于链接、眉题小标、选中态 |
| accent-deep | `#6E2323` | 强调色 hover |
| gold | `#B08D57` | 可选第二点缀（金铜，仅用于极少量装饰线/页码） |
| on-dark | `#F5F1E8` | 深色段文字 |
| surface-dark | `#17150F` | 深色全出血段底（少量使用） |

深色变体：`paper → #13110C`、`ink → #ECE7DA`、`ink-muted → #A8A294`、`hairline → #2A2720`、`accent → #B76E6E`。

## typography

- 显示族：衬线（`Playfair Display, Georgia, "Times New Roman", serif`；优雅可选 Cormorant / Libre Caslon）。正文族：无衬线或同样衬线（`system-ui, -apple-system, sans-serif`，或正文也走衬线做纯杂志感）。
- 标题字号大而重：Hero 64–96px / 600 / 行高 1.05–1.15 / 字距 `-0.5~-1px`（衬线可稍松）。
- 眉题（eyebrow）全大写 / 11–12px / 600 / 字距 `+2px`，配一枚 accent 色小标或编号。
- 正文 17–18px / 行高 1.6–1.75 / 段落宽 60–72 字符；题注 12px / 斜体可选。
- 大段文字可上首字下沉（drop cap），一个段落最多一处。

## spacing / rounded

- 间距阶梯：8 / 12 / 16 / 24 / 32 / 48 / 64 / section 96–128（留白是灵魂，宁多勿挤）。
- 区块之间用 hairline 分隔线 + 编号/眉题，而非彩色底。
- 圆角：**几乎直角**（0–2px），极少数按钮用 2px；不做大圆角卡片，保持印刷感。

## signature

- 暖纸底 + 近黑衬线标题 + 全大写正字距眉题。
- 发丝分隔线（hairline）与编号（01 / 02 / 03）组织版面。
- 图片全出血（edge-to-edge）排布，正文绕图或与图交替。
- 单一 accent 酒红做链接与点缀，可选金铜做页码/装饰线，绝不泛滥。

## do

- 用衬线标题 + 大留白建立杂志感。
- 眉题全大写 + 正字距 + 编号。
- 分隔用 hairline，不靠彩色底切块。
- 强调色只给链接/眉题/选中态。

## don't

- 别上大圆角、玻璃拟态、投影堆叠——印刷感靠留白与线条。
- 别用渐变背景。
- 别让 accent 酒红铺成大面积。
- 别挤：正文行高 < 1.6、区块间距 < 48px 就重排。
- 别混多套彩色，一页最多 accent + gold 两枚点缀。
