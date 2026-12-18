# DESIGN.md — 问问Ai (`wenwenai.cn`) W31 视觉与动效规范

## 1. 艺术媒介与定位
- 视觉锚点锁定 `W31 · 象牙白建筑百叶光影与问问蓝细光缝`，采用全出血 `H6` 建筑画廊骨架（用户确认）。
- 浅色主题为默认主视觉，以静谧象牙暖棉纸与竖向建筑石百叶承载高留白编辑排版，单道问问蓝细光缝承担光学焦点（用户确认）。
- 深色主题呼应原站曜石暖金气质，以深曜石午夜石百叶搭配暖金主光缝与克制光学蓝边光（用户确认）。

## 2. 双主题色板与对比度规则
- 浅色底面定义于 `tokens.css`：`--color-paper`（`#F6F4EE`）、`--color-paper-2`（`#EBE7DD`）、`--color-surface`（`#FCFBF8`）、正文 `--color-ink`（`#141824`）、次文 `--color-ink-2`（`#343B4E`）（用户确认）。
- 浅色主强调色为 `--color-accent`（`#2F5BFF`），14px 以下小字号序号与链接统一使用 `--color-accent-text`（`#1D40CC`，对比度 `> 6.5:1`）确保无障碍达标（Agent 推断）。
- 深色底面定义于 `tokens.css`：`--color-paper`（`#0B0F19`）、`--color-paper-2`（`#121826`）、`--color-surface`（`#141B2B`）、骨白正文 `--color-ink`（`#F4F5F8`）（用户确认）。
- 深色主强调色为 `--color-accent`（`#FFC93C`）与 `--color-accent-ink`（`#0B0F19`），辅以 `--color-optical-blue`（`#4D73FF`）光学微光（用户确认）。
- 全站禁止引入无关红/绿状态色块与多色霓虹渐变；全站 8 张 `问问Ai Pro v2.1.2` 真机截图统一采用 `1080×2400`（`0.4500` 比例）浅色纯净界面实拍，暗色主题及 `#download` 暗夜下载区统一施加柔光护眼压暗（`brightness(0.92) contrast(0.985) saturate(0.98)`，悬停/聚焦柔升至 `brightness(0.97)`，灯箱放大还原 `filter: none` 原彩）并配低对比微金细边与深曜石阴影，6 枚透明图标使用径向微光托底防贴纸感（用户确认）。

## 3. 字体分轨与排版节奏
- 大标题与章节名使用编辑衬线 `--font-display`（`Newsreader` / `Noto Serif SC` / `Songti SC`），正文使用无衬线 `--font-body`（`Plus Jakarta Sans` / `PingFang SC`）（用户确认）。
- 版本号、日期、安装包体积与代码标签统一使用 `--font-mono` 并开启 `tabular-nums`（用户确认）。
- 英文与中文标题均结合 `text-wrap: balance` 与语义短语 `.nowrap`（放宽中文 `h2` 宽度上限），杜绝桌面、平板与手机端出现单字孤行（用户确认）。
- 宽容器上限 `--container`（`1280px`），首屏左下读数采用无胶囊建筑发丝线标尺，更新账本通过左缘强调线容器与原理解析区拉开节奏（用户确认）。

## 4. 三层前景视差与净板资产规范
- 首屏采用三层纵深栈：`--z-art-bg`（`0`，建筑百叶净板 `assets/art/hero-w31.webp` / `assets/art/finale-nocturne.webp`）→ `--z-stage`（`2`，左侧标题与右侧真机舞台）→ `--z-art-fg`（`3`，`pointer-events: none` 透明竖向建筑前景百叶 `assets/art/fg-louver-vertical.png` / `assets/art/fg-louver-vertical-dark.png`）（用户确认）。
- 透明前景层在桌面端贴靠视口右缘、与背景百叶保持 90° 竖向一致；平板端（`<=64rem`）收窄为 `32–48px` 超窄低不透明度边饰、手机端（`<=44rem`）隐藏并右移背景光缝，确保三端零遮挡（用户确认）。
- 首屏底缘通过 `.hero-section::after` 漫融渐变衔接 `--color-paper`；中段浅色用 `assets/art/mid-louver-macro.webp`，暗色切为同源曜石夜色百叶 `assets/art/finale-nocturne.webp`，全站 8 张 `1080×2400` 统一浅色真机截图（`assets/features/01..08-*.webp`）跨区块零撞图（用户确认）。

## 5. 成套透明能力图标构造规则
- 3×2 核心能力网格采用 6 枚统一风格透明 PNG 图标：`assets/icons/01-multi-model.png`、`assets/icons/02-linux-engine.png`、`assets/icons/03-live-voice.png`、`assets/icons/04-tavern-studio.png`、`assets/icons/05-plugins-skills.png`、`assets/icons/06-local-privacy.png`（用户确认）。
- 图标锁定统一微缩 3/4 等轴视角与材质配方：象牙暖白陶石（`#F6F4EE`）+ 透光钴蓝玻璃细缝（`#2F5BFF`）+ 微量暖金铜钉（`#FFC93C`），严禁黑坨填充（用户确认）。
- 每次新增或替换图标须在纯灰 `#808080` 底上成套生成、用 `rembg` 切分并通过洋红 `#FF00FF` 底板品控，确认零邻格残片与零灰边（Agent 推断）。

## 6. 物理手感动效与无障碍红线
- 全站统一采用画廊指数减速曲线 `--ease-gallery`（`cubic-bezier(0.22, 1, 0.36, 1)`），退场曲线 `--ease-exit` 比进场短 30–40%（用户确认）。
- 5 屏功能画廊采用双槽交叉滑入滑出，严禁先淡出至空白断层；灯箱弹窗通过 `transitionend` 可打断收尾，打开时锁背景滚动并记录触发焦点，按 `Escape` 或关闭后归还焦点（用户确认）。
- `@media (prefers-reduced-motion: reduce)` 剥离全部位移、视差与缩放（写 `scale: none; transform: none;`，不写 `scale: 1`），仅保留 `150ms` 原位柔和 `opacity` 过渡（用户确认）。

## 7. 样板页面与源码指针
- 主入口与交互脚本：`index.html`（含 `update.json` 实时拉取、中英双语切换、深浅主题 ViewTransition、灯箱与可折叠 ASCII 字符印版）。
- 设计令牌与样式表：`tokens.css`、`base.css`、`styles.css`。
- 动态版本源与域名：`update.json`、`dsh-go/update.json`、`CNAME`。
