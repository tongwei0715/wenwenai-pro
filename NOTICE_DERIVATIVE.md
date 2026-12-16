# 问问Ai Pro (`tongwei0715/wenwenai-pro`) — 衍生作品与修改声明（AGPL-3.0 §5(a)）

本软件「问问Ai Pro」是基于上游开源项目 **`ccch1mneyyy/dsh-Go`**（[https://github.com/ccch1mneyyy/dsh-Go](https://github.com/ccch1mneyyy/dsh-Go)，以 GNU AGPL-3.0 授权发布）制作的衍生修改版本，依然遵循 [GNU AGPL-3.0](./LICENSE) 开源发布。

- **官方网站**：https://wenwenai.cn
- **衍生发布仓库**：https://github.com/tongwei0715/wenwenai-pro
- **衍生修改日期**：2026-12-13 起持续维护

## 主要修改摘要

1. 品牌与包身份重塑：将产品名称、包名（`cn.wenwenai.pro`）、唤醒协议（`wenwenpro://`）、默认桌面图标与主题皮肤替换/扩展为「问问Ai Pro」专属品牌与设计体系（保留底层协议、运行时接口与工具链兼容）。
2. 默认关闭匿名遥测上报（`UsageBuild.active = false`），并将应用内更新源指向 `tongwei0715/wenwenai-pro` 及 `wenwenai.cn`。
3. 新增问问百宝箱工作流与内置专业技能（`contract-review-pro`、`official-document`、`web-design-studio`），并按产品定位隐藏伙伴小屋、酒馆与鲸屿 3D 小屋等模块入口。
