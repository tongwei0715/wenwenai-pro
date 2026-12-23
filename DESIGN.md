# DESIGN.md — 问问Ai Pro (`wenwenai.cn`) W15 视觉与动效规范

## 1. 艺术媒介与 5 屏骨架定位
- 视觉锚点锁定 `W15 · 纯冷白纸张等高线浮雕与单道问问蓝细带`，与 App 端 Gemini 晨雾蓝白昼画布（`#F0F4F9` / `#F8FAFD`）同源统一。
- 5 屏不撞版骨架顺序：`M1 (H3 首屏)` → `M2 (M2 能力深潜 46:54 + 3×2 细线能力网)` → `M3 (M13 全幅 100vw 暗色破版点题带)` → `M4 (M11 竖幅纸板静物 + 无框 1px 规格表 + 更新账本 + FAQ)` → `M5 (C1 圆角深蓝纸雕收尾下载卡 + 开放无框页脚)`。
- 浅色为默认主视觉：纯冷白画廊纸面 `#F4F6FA` / `#F0F4F9`（与净板边缘实测 RGB 完全一致）配单道电光问问蓝 `#2F5BFF`（小字校准 `#2554E8`）。
- 深色为午夜靛蓝纸雕：`#070D1D` / `#010A1F` 配暖阳金主按钮 `#FFC93C`（呼应双气泡 BrandMark 暖阳金提问气泡与 App「黑金指挥舱」皮肤）与电光蓝边光 `#4D73FF`。

## 2. 净板与三层透明前景视差
- **Layer 0 (`z-index: 0`)**：`assets/art/hero-w15-light.webp`（`2048×1152`，51 KB）/ 暗色 `assets/art/m3-w15-dark.webp`（`2048×1152`，134 KB）。
- **Layer 2 (`z-index: 2`)**：左侧文案与右侧真实手机舞台（`04-voice-input.webp`）。
- **Layer 3 (`z-index: 3`, `pointer-events: none`)**：真透明纸雕前景层 `assets/art/fg-w15-light.webp`（RGBA 88.6% 透明，23 KB）与 `assets/art/fg-w15-dark.webp`（RGBA 84.1% 透明，38 KB），贴靠右下角轻柔压过手机边缘；平板端缩小降透明、手机端（`<=44rem`）隐藏保零遮挡。
- 中段与收尾净板：`m2-w15-aerial.webp`（90° 俯视等高线，51 KB）、`m3-w15-dark.webp`（100vw 深午夜破版）、`m4-w15-slab.webp`（`1024×1536` 竖幅纸板静物，65 KB）、`m5-w15-closing.webp`（深蓝纸雕收尾卡，127 KB）。

## 3. 真机资产与暗色护眼滤镜
- 全站 8 张 `1080×2400` `v2.1.2` 浅色真机截图（`assets/features/01..08-*.webp`）跨区块零撞图：`04` 驻首屏、`01/02/03/08/07` 驻 M2 双槽交互舞台、`05/06` 驻 M3 暗色破版双机舞台。
- 暗色主题与 M3 暗色破版带上的浅色真机图统一施加柔光护眼滤镜（`brightness(0.84) contrast(1.02) saturate(0.95)`，悬停柔升至 `brightness(0.92)`，灯箱放大 `filter: none !important` 还原原彩）。

## 4. 动效与无障碍红线（oil-motion-effect v0.38.0）
- 全站原生 CSS + `--ease-gallery: cubic-bezier(0.22, 1, 0.36, 1)`，零运行时框架税。
- M2 文字 Tab 使用 1px 细下划线导轨与双槽交叉滑入滑出，零空白断层；灯箱通过 `transitionend` 收尾、可随时打断、支持 `Escape` 与焦点归还；`@media (prefers-reduced-motion: reduce)` 使用 `scale: none; transform: none;` 剥离位移缩放并保留 `150ms` 原位淡入淡出。
