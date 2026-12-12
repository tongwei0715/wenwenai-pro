---
version: alpha
name: wenwenai-pro-design
description: "问问Ai Pro 的视觉语言：Gemini 极简白昼/曜黑双印次 + 雾蓝玻璃材质 + 双气泡 BrandMark。页面是一条极淡的竖向渐变（浅色 #FFFFFF → #F8FAFD，深色 #131314），卡片与浮层用 GlassTier 四级玻璃而非投影撑起层次。强调色只出现在主按钮、发送键、选中态、链接与进度，≤5% 占比；中性色按 OKLCH 只换色相/彩度、明度不动，保证每套配色对比度一致。BrandMark 是一问一答的双气泡叙事（左上暖阳金提问 + 右下纯白解答 + 电光蓝问号），四芒星 ✦ 渐变 #1E40AF→#2F5BFF→#0EA5E9 是 AI 回复流的签名。本文档所有色值直接摘自 app/lib/ui/theme/ 与 app/lib/ui/shell/brand_mark.dart、app/lib/ui/wenwen/，是实现的唯一真相来源。"

colors:
  # ── Gemini 极简 · 白昼 ──
  light-canvas-top: "#FFFFFF"
  light-canvas-bottom: "#F8FAFD"
  light-surface-lowest: "#FFFFFF"
  light-surface-low: "#F8FAFD"
  light-surface: "#F0F4F9"
  light-surface-high: "#E9EEF6"
  light-surface-highest: "#DDE3EA"
  light-ink: "#1F1F1F"
  light-ink-muted: "#444746"
  light-ink-faint: "#5E5E5E"
  light-ink-ghost: "#9AA0A6"
  light-outline: "#747775"
  light-rule: "#E1E3E1"
  light-shadow: "#0B152D"
  # ── Gemini 极简 · 曜黑 ──
  dark-canvas-top: "#131314"
  dark-canvas-bottom: "#131314"
  dark-surface-lowest: "#0E0E0F"
  dark-surface-low: "#1E1F20"
  dark-surface: "#282A2C"
  dark-surface-high: "#333537"
  dark-surface-highest: "#3C4043"
  dark-ink: "#E3E3E3"
  dark-ink-muted: "#C4C7C5"
  dark-ink-faint: "#8E918F"
  dark-ink-ghost: "#5E5E5E"
  dark-outline: "#8E918F"
  dark-rule: "#2D2F31"
  dark-shadow: "#000000"
  # ── 中性辅助（共用语义角色）──
  slate: "#545E6F"
  slate-container: "#E2E6F0"
  slate-lift: "#B3BED2"
  on-slate-lift: "#1A2230"
  slate-container-dark: "#17FFFFFF"
  # ── 暮紫 tertiary（智能体在规划）──
  dusk: "#6B578F"
  dusk-container: "#ECE5FB"
  on-dusk-container: "#3B2C54"
  dusk-lift: "#BEAEDE"
  on-dusk-lift: "#251C36"
  dusk-container-dark: "#3E3451"
  on-dusk-container-dark: "#E4DDF3"
  # ── 错误（低饱和砖玫红）──
  danger: "#A54743"
  on-danger: "#FDF9F8"
  danger-container: "#FFE2E0"
  on-danger-container: "#642724"
  danger-lift: "#E69089"
  on-danger-lift: "#331513"
  danger-container-dark: "#542C29"
  on-danger-container-dark: "#F8D9D7"
  scrim: "#0B111F"
  # ── 默认强调（问问电光蓝，从 BrandMark #2F5BFF 校准）──
  primary: "#2554E8"
  primary-pressed: "#1D44C2"
  primary-container: "#DCE5FF"
  on-primary-container: "#061B5C"
  primary-dark: "#A6C2FF"
  primary-dark-pressed: "#8AB0FF"
  on-primary-dark: "#062166"
  primary-container-dark: "#1A3B9E"
  on-primary-container-dark: "#DCE5FF"
  # ── 品牌双气泡 Logo ──
  brand-bg-start: "#3B66FF"
  brand-bg-end: "#1E40AF"
  brand-question-start: "#FFD859"
  brand-question-end: "#F5B118"
  brand-question-line: "#14213D"
  brand-answer: "#FFFFFF"
  brand-questionmark: "#2F5BFF"
  # ── 四芒星渐变 ──
  sparkle-start: "#1E40AF"
  sparkle-mid: "#2F5BFF"
  sparkle-end: "#0EA5E9"

typography:
  display:
    fontFamily: "system-ui, -apple-system, 'Segoe UI', Roboto, 'PingFang SC', 'MiSans', 'HarmonyOS Sans', sans-serif"
    fontSize: 28px
    fontWeight: 300
    lineHeight: 1.25
    letterSpacing: 0
  headline:
    fontSize: 22px
    fontWeight: 600
    lineHeight: 1.3
    letterSpacing: 0
  title-large:
    fontSize: 18px
    fontWeight: 600
    lineHeight: 1.4
  title-medium:
    fontSize: 16px
    fontWeight: 600
    lineHeight: 1.45
  title-small:
    fontSize: 14px
    fontWeight: 600
    lineHeight: 1.45
  body-large:
    fontSize: 16px
    fontWeight: 400
    lineHeight: 1.65
  body-medium:
    fontSize: 14px
    fontWeight: 400
    lineHeight: 1.55
  body-small:
    fontSize: 12px
    fontWeight: 400
    lineHeight: 1.5
  label-large:
    fontSize: 14px
    fontWeight: 600
    lineHeight: 1.4
    letterSpacing: 0.1px
  label-medium:
    fontSize: 12px
    fontWeight: 600
    lineHeight: 1.35
    letterSpacing: 0.2px
  label-small:
    fontSize: 11px
    fontWeight: 400
    lineHeight: 1.35
    letterSpacing: 0.2px
  mono:
    fontFamily: "JetBrainsMono, ui-monospace, SFMono-Regular, Menlo, monospace"
    fontSize: 13px
    fontWeight: 400
    lineHeight: 1.55

rounded:
  xs: 6px
  sm: 10px
  md: 14px
  lg: 20px
  xl: 28px
  pill: "StadiumBorder（半径随高度）"

spacing:
  xxs: 2px
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 20px
  xxl: 24px
  xxxl: 32px
  gutter: 16px
  in-turn: 8px
  between-turns: 24px
  reading-width: 720px
  float-inset: 12px

components:
  glass-chrome:
    fill: "{colors.light-surface} @ 94%（浅） / smoke #1E1F20 @ 96%（深）"
    blurSigma: 14
    saturation: 1.05
    hairline: "ink @ 4%（浅） / white @ 4%（深）"
    rim: "white @ 50%（浅） / transparent（深）"
  glass-sheet:
    blurSigma: 20
    saturation: 1.1
    hairline: "ink @ 6%（浅） / white @ 6%（深）"
    rim: "white @ 80%（浅） / transparent（深）"
  glass-card:
    blurSigma: 0
    fill: "white @ 62%（浅） / white @ 5%（深）"
    hairline: "ink @ 6%（浅） / white @ 7%（深）"
  glass-pill:
    blurSigma: 0
    fill: "white @ 55%（浅） / white @ 6%（深）"
    hairline: "ink @ 7%（浅） / white @ 8%（深）"
---

## Overview

问问Ai Pro 的界面是一张「雾蓝玻璃 + Gemini 极简」的画布。**浅色**是晨雾蓝纸面：页面一条极淡竖向渐变（`{colors.light-canvas-top}` → `{colors.light-canvas-bottom}`），彩度 ≤ 0.019；**深色**是深海石板（`#131314`），不是纯黑科技风——纯黑底上的亮字久看会晕。两套印次都**不用**纯白/纯黑做大面积面色，纯白只出现在玻璃高光与主按钮文字上。

层次由 `GlassTier` 四级玻璃（chrome / sheet / card / pill）承担，不靠投影；只有 chrome 与 sheet 真正模糊（它们背后是滚动内容），card / pill 背后只是静态渐变，半透明白/白光即可读作磨砂，再上 `BackdropFilter` 只是白白烧 GPU。

**关键特征：**
- 70% 中性面（渐变 + 玻璃）、25% 文字与细线、≤5% 强调色；强调色只出现在主按钮、发送键、选中态、链接、进度。
- 中性色按 OKLCH 只换色相/彩度、**明度一点不动**——所以文字对比度、玻璃层次在每套配色里都一样。
- 默认强调色（`mist` / 问问蓝）取自 `BrandMark` 电光蓝 `#2F5BFF`，经对比度校准为浅色 `#2554E8`（白字对比 5.98）/ 深色 `#A6C2FF`（深墨字对比 8.31）；思考胶囊沿用电光蓝 `#2F5BFF`。
- 双气泡 BrandMark（一问一答）+ 四芒星 ✦ 渐变是品牌的视觉锚点；等待回复时双气泡配合思考光球呈现呼吸脉冲。

## Colors

> 源码：`app/lib/ui/theme/palette.dart`、`accent.dart`。中性色常量是默认配色（雾蓝）的；用户换配色后，页面、玻璃、文字走 `NeutralTones`（同明度、换色调），界面代码一律从主题取色，不直接用常量。暮紫 tertiary 与错误色是语义色，不随配色转。

### 白昼（Gemini 纯净白昼）

| Token | Hex | 用途 |
|---|---|---|
| canvas-top / canvas-bottom | `#FFFFFF` / `#F8FAFD` | 页面竖向渐变顶/底 |
| surface-lowest | `#FFFFFF` | 最亮面（surfaceBright） |
| surface-low | `#F8FAFD` | 次级面（sheet 玻璃底） |
| surface | `#F0F4F9` | 默认容器面（surfaceContainer） |
| surface-high | `#E9EEF6` | 高一档容器 |
| surface-highest | `#DDE3EA` | 最高容器（surfaceDim） |
| ink | `#1F1F1F` | 主文字（onSurface） |
| ink-muted | `#444746` | 次级文字（onSurfaceVariant） |
| ink-faint | `#5E5E5E` | 三级文字 |
| ink-ghost | `#9AA0A6` | 幽灵/占位文字 |
| outline | `#747775` | 描边 |
| rule | `#E1E3E1` | 细分隔线（outlineVariant） |
| shadow | `#0B152D` | 阴影基色 |

### 曜黑（Gemini 深邃曜黑）

| Token | Hex | 用途 |
|---|---|---|
| canvas-top / canvas-bottom | `#131314` / `#131314` | 页面底（深海石板，非纯黑） |
| surface-lowest | `#0E0E0F` | 最暗面 |
| surface-low | `#1E1F20` | 次级面（smoke / sheetDark 同值） |
| surface | `#282A2C` | 默认容器面 |
| surface-high | `#333537` | 高一档容器 |
| surface-highest | `#3C4043` | 最高容器 |
| ink | `#E3E3E3` | 主文字（paper） |
| ink-muted | `#C4C7C5` | 次级文字 |
| ink-faint | `#8E918F` | 三级文字（outlineDark 同值） |
| ink-ghost | `#5E5E5E` | 幽灵文字 |
| rule | `#2D2F31` | 细分隔线 |
| shadow | `#000000` | 阴影基色 |

### 中性辅助与语义色

| Token | Hex | 用途 |
|---|---|---|
| slate / slate-container | `#545E6F` / `#E2E6F0` | 浅色 secondary（次要按钮、未选中强调） |
| slate-lift / on-slate-lift | `#B3BED2` / `#1A2230` | 深色 secondary |
| slate-container-dark | `#17FFFFFF` | 深色 secondary 容器（玻璃上约 9% 白） |
| dusk / dusk-container | `#6B578F` / `#ECE5FB` | 暮紫 tertiary——「智能体在规划」的点缀（计划/目标/子代理） |
| dusk-lift / on-dusk-lift | `#BEAEDE` / `#251C36` | 深色 tertiary |
| danger / on-danger | `#A54743` / `#FDF9F8` | 错误（低饱和砖玫红） |
| danger-container / on-danger-container | `#FFE2E0` / `#642724` | 浅色错误容器 |
| danger-lift / on-danger-lift | `#E69089` / `#331513` | 深色错误 |
| scrim | `#0B111F`（浅）/ `#000000`（深） | 抽屉/模态遮罩 |

### 强调色（AppAccent）

默认 **mist（问问蓝 / 问问电光）**：`seed #2554E8`、`pressed #1D44C2`、`container #DCE5FF`、`onContainer #061B5C`、`seedDark #A6C2FF`、`onSeedDark #062166`、`containerDark #1A3B9E`、`onContainerDark #DCE5FF`。深色主色是提亮版，配同色相深墨字（对比 ≥ 7）。

六套预设（`AppAccent.presets`）只换色相与彩度，明度沿用：**mist**（266°）、**daiqing 黛青**（238°，`seed #236185`）、**dusk 暮紫**（295°，`seed #726291`）、**turquoise 松石**（186°，`seed #34766F`）、**amber 琥珀**（70°，`seed #8D6636`）、**graphite 石墨**（近灰，`seed #2C2E32` / `seedDark #E5E8ED`）。

## Typography

### Font Family

- **无衬线**：系统默认（Android 用 Roboto + 系统中文字体；国产 ROM 用 MiSans / OPPO Sans / vivo Sans / HarmonyOS Sans），**不打包中文字体、不用衬线标题**——国产 ROM 普遍没有 Noto Serif CJK，衬线标题会变成"拉丁衬线 + 中文黑体"的拼盘。
- **等宽**：JetBrains Mono（OFL，打包约 0.8 MB），`fontFeatures` 关掉 `calt` / `liga` 编程连字，注释中文回退 `Noto Sans CJK SC`。缺失时回退系统等宽。

### 字重与层级

字重只用两档：**400 / 600**（AOSP/Pixel 只带 Noto Sans CJK Regular，w500 会被映射回 Regular，w600+ 走合成加粗；层级靠字号 + 颜色，不靠 500/700）。大号展示字用 **300**（多字重系统更轻盈，没有时退回 400 不影响阅读）。

| Token | 字号 / 行高 / 字重 | 用途 |
|---|---|---|
| display | 28 / 1.25 / w300 | 欢迎语、安装完成大字 |
| headline | 22 / 1.3 / w600 | 页面标题（设置、引擎） |
| titleLarge | 18 / 1.4 / w600 | 弹层标题、顶栏会话名 |
| titleMedium | 16 / 1.45 / w600 | 卡片/列表标题 |
| titleSmall | 14 / 1.45 / w600 | 工具行名、分组名 |
| bodyLarge | 16 / 1.65 / w400 | 聊天正文 |
| bodyMedium | 14 / 1.55 / w400 | 界面正文 |
| bodySmall | 12 / 1.5 / w400 | 说明、元信息 |
| labelLarge | 14 / 1.4 / w600 | 按钮 |
| labelMedium | 12 / 1.35 / w600 | Chip、胶囊 |
| labelSmall | 11 / 1.35 / w400 | 时间戳、角标 |
| mono | 13 / 1.55 / w400 | 代码正文 |

## Layout

### Spacing System

间距阶梯（`AppSpace`）以 4 的倍数为主，2/6 用于紧凑行内：`xxs 2` · `xs 4` · `sm 8` · `md 12` · `lg 16` · `xl 20` · `xxl 24` · `xxxl 32`。约定：页面左右留白 `gutter 16`（手机），同一轮内部竖向间距 `inTurn 8`，换轮 `betweenTurns 24`，卡片内边距 14–16；正文最大阅读宽度 `readingWidth 720`（与 DSH 官方 `--dsh-chat-content-width: 748px` 同档）。

### 留白哲学

留白是主材质，不是负空间。空状态（`WenWenEmptyDeck`）用 28px 水平留白 + 460px 最大宽度居中，问候语与建议胶囊之间 28px 呼吸；胶囊建议 10px 间距 Wrap 排列，最多 4 个 + 一枚「场景百宝箱」入口。

## Elevation & Depth（GlassTier 材质层级）

> 源码：`app/lib/ui/theme/surfaces.dart`。只有 chrome / sheet 真模糊；card / pill 不模糊。

| Tier | 用在 | 模糊 | 填充（浅 / 深） |
|---|---|---|---|
| chrome | 顶栏胶囊、圆钮、输入条、底栏 | blur σ=14 | surface @94% / smoke @96% |
| sheet | 底部弹层、菜单、抽屉 | blur σ=20 | surface-low @96% / sheetDark @96% |
| card | 设置卡、审批卡、工具组 | 无 | white @62% / white @5% |
| pill | 思考胶囊、模型胶囊、状态 chip | 无 | white @55% / white @6% |

- **发丝描边（hairline）**：界定玻璃边缘。浅色是冷墨 8%（chrome 4%），深色是白 9%（chrome 4%）。
- **顶边高光（rim）**：光从上方打在玻璃边上，向下 45% 渐隐。浅色 chrome `white @50%`、sheet `white @80%`；深色 chrome/sheet 为 transparent。
- **饱和度增益（saturation）**：iOS 式「透色」，chrome 1.05、sheet 1.1。
- **投影只画在形状外部**：深色 sheet 带 `black @45% blur 28` 一条；浅色 sheet 带 `shadow @8% blur 28`。
- **总开关 `blurEnabled`**：关掉后所有 tier 走 `fallbackFill`（接近不透明），不再创建 `BackdropFilter`——由「减少透明效果」或性能探测决定。

## Shapes

### Border Radius Scale

五档 + 胶囊，全部连续曲率，相邻档约 1.4 倍（`AppShape`）：

| Token | Radius | 用途 |
|---|---|---|
| xs | 6 | 行内代码、角标、进度条端头 |
| sm | 10 | Chip、工具图标块、小按钮、菜单项高亮 |
| md | 14 | 卡片、代码井、输入框、菜单、主按钮 |
| lg | 20 | 用户气泡、审批卡、设置分组卡 |
| xl | 28 | 输入条（composer）、底部弹层、对话框 |
| pill | StadiumBorder | 顶栏胶囊、模型胶囊、发送键、思考胶囊 |

`AppShape.card` = Squircle md、`bubble` = lg、`dialog` = xl、`sheet` = 只有顶部两角 xl、`pill` = StadiumBorder。

## Brand

### 双气泡 BrandMark（一问一答·对称叙事版）

> 源码：`app/lib/ui/shell/brand_mark.dart`。1:1 比例，绘制画布 120×120。

- **背景**：`#3B66FF → #1E40AF` 线性渐变（左上→右下），圆角 28 的圆角矩形。
- **左上提问气泡**：暖阳金渐变 `#FFD859 → #F5B118`，矩形 (24,24,50,38) 圆角 13 + 圆润尾巴；气泡内两条短线 `#14213D`（描边 4.5，圆端）。
- **右下解答气泡**：纯白 `#FFFFFF`，矩形 (46,43,50,40) 圆角 13 + 圆润尾巴。
- **解答气泡内问号**：电光蓝 `#2F5BFF`（描边 5，圆端）+ 下方圆点。
- **单色/瓷片态**：`mono` 只画两个气泡（颜色可指定，右气泡 88% 透明度），`tile` 无背景。`BrandLockup` 把 BrandMark 与字标并排（glyph 放大 1.25 倍、间距 0.36 倍字号）。

### 四芒星 ✦（WenWenSparkle）

`#1E40AF → #2F5BFF → #0EA5E9` 三停渐变四芒星，生成中自带柔和流光脉动（scale 0.90–1.10 + 轻微旋转）；`WenWenGradientText` 用同一渐变做首屏问候与 AI 回复流起首的渐变文字。

## Signature Skins（4 套签名皮肤）

> 源码：`app/lib/ui/wenwen/wenwen_skin_switcher.dart`。切「赤金战甲」时自动联动 Mark-W 机甲形态。

| id | 名称 | bgTop → bgBottom | accent | 备注 |
|---|---|---|---|---|
| null | 问问电光 | `#FFFFFF` → `#F0F4F9` | `#2F5BFF` | 默认旗舰玻璃主题，专业幕僚语态 |
| wenwen-crimson-markw | 赤金战甲 | `#991B1B` → `#1C1012` | `#FBBF24` | Mark-W 机甲联动（linkedPetId） · 机甲 HUD 语态 |
| wenwen-obsidian-gold | 黑金指挥舱 | `#18181B` → `#09090B` | `#EAB308` | OLED 纯黑 · 流金 · 机甲 HUD 语态 |
| wenwen-oriental-paper | 温润宣纸 | `#F7F1E5` → `#EDE2CE` | `#B83B2A` | 人文衬线 · 护眼阅读 · 温润幕僚语态 |

皮肤卡 138px 宽、94px 高，`radiusLg` 圆角，选中态 1.8px accent 描边；浅色皮肤标题用暖墨 `#231B15`、深色用白。

### 人格语态分层与品牌 Hook 隔离

> 源码：`app/lib/ui/wenwen/wenwen_brand_hooks.dart`。

- **人格分层（`WenWenBrand.isMechaPersona`）**：默认「问问电光」与「温润宣纸」采用笃定、克制的专业幕僚语态（如百宝箱 CTA「交由问问Ai 办理」）；仅当切到「赤金战甲」或「黑金指挥舱」或机甲桌宠时，才开启顶栏机甲状态词与「装填至问问机甲开跑」热血语态。
- **上游同步隔离**：`chat_header.dart`、`assistant_message.dart`、`sessions_drawer.dart`、`runtime_setup_page.dart` 等上游高频文件仅通过 `wenwen_brand_hooks.dart` 以 1～3 行调用挂载，专属双语文案独立存放在 `app/lib/l10n/parts/wenwen_{zh,en}.arb`。

### 问问签章分享长图（`ShareTemplate.wenwen`）

> 源码：`app/lib/ui/share/share_card.dart`。

- 电光蓝渐变画布（`#2F5BFF → #17318F`）托起纯白内容卡，提问气泡采用与 BrandMark 左上气泡呼应的暖阳金淡底 `#FFF6DB`（配 `#1F1F1F` 深墨字），标题上方带暖阳金短横线签章 `#F5B118`，底栏以双气泡 `BrandLockup` 与纯文本等宽域名 `· wenwenai.cn` 落款。

## Components

### 玻璃表面（GlassSurface）

用 `GlassTier` 指定材质；卡片/横幅常叠加 `RoundedSuperellipseBorder`（`radiusLg` + 0.5px 发丝描边）与 `InkWell`。典型组合见 `WenWenTreasureBanner`：`GlassSurface(tier: card)` + `Material(transparency)` + `InkWell`，右侧 `AppIcons.disclosure` 收尾。

### 胶囊建议（Gemini Suggestion Chip）

浅色填充 `#F0F4F9`、深色 `#1E1F20`，`StadiumBorder`，内边距 `15px × 10px`，图标 16px + 文字 13.5px/w500；「场景百宝箱」入口带 `accented` 主色高亮。

### 主按钮（FilledButton）

`radiusMd` 圆角，主色底 + 白字；图标用 `AppIcons.running`（闪电）。百宝箱表单底部「装填至问问机甲开跑」即此态。

## Do's and Don'ts

### Do

- 强调色只出现在主按钮、发送键、选中态、链接、进度；铺多了就不「静」。
- 层次靠玻璃（GlassTier）与细线，不靠给面染主色——`surfaceTint: transparent`。
- 中性色整条转 `tintHue` / `tintChroma`，明度不动，保证每套配色对比度一致。
- 深色用 `#131314` 石板而非纯黑；浅色用 `#FFFFFF → #F8FAFD` 渐变而非纯白块。
- 字重只用 400 / 600 两档，大号展示字 300；层级靠字号 + 颜色。
- 图标用 Phosphor Regular（1.5 描边、圆端），选中/点亮用同骨架 Fill。
- 数字（计时器、token 计数、百分比）用 `tabular` 等宽数字防抖。

### Don't

- 不要用纯白 / 纯黑做大面积面色；纯白只在玻璃高光与主按钮字上。
- 不要给 card / pill 上 `BackdropFilter`——背后是静态渐变，模糊白烧 GPU。
- 不要指望 500 与 400 在中文上看出区别。
- 不要打包中文字体或用衬线标题（国产 ROM 无 Noto Serif CJK）。
- 不要直接用 `DshPalette` 常量取色——界面一律从主题取色，换配色才生效。
- 不要引入 AI 紫蓝渐变（`#6366f1 → #a855f7` 之类）；品牌渐变是 `#3B66FF → #1E40AF` 与四芒星 `#1E40AF → #2F5BFF → #0EA5E9`。

## Responsive Behavior

- 正文阅读宽度 720px，浮层控件（输入条、斜杠面板、建议胶囊）两边各让出 12px，最大宽度 696px。
- 手机左右留白 16px；平板/横屏/折叠屏展开时内容居中到 `readingWidth`。
- 触屏目标：胶囊建议 ≥ 40px 高，图标 16px 与文字同行居中。
- 深浅两套印次由 `Theme.brightness` 自动切换，玻璃、文字、细线全部成对提供。

## Iteration Guide

1. 改色只改 `accent.dart` 的预设或 `palette.dart` 的常量，业务代码从主题取色。
2. 新增玻璃用途先选对 `GlassTier`（滚动内容上 = chrome/sheet，静态面上 = card/pill）。
3. 新增图标在 `app_icons.dart` 加一行 `static const x = DshGlyphs.y;`，再跑 `tool/make_icon_font.py`。
4. 换配色后跑 `test/theme/palette_contrast_test.dart`，逐条验对比度。
5. 圆角走 `AppShape` 五档，间距走 `AppSpace` 阶梯，不拍零头。

## Known Gaps

- 默认配色（mist）下 `glowPrimary` / `glowSecondary` 透明度为 0（雾蓝静默），非默认配色才显示主色光晕。
- 中文字体依赖系统（MiSans / OPPO Sans / HarmonyOS Sans），不打包，故字重只有 400/600 两档可靠。
- 深色 `slate-container-dark` 用 `#17FFFFFF` 作为约 9% 白，依赖玻璃底透色，属有意为之的叠色。
