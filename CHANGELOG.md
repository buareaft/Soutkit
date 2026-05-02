# Soutkit 更新日志

## [Unreleased]
### Added
- **首页 (HomeView)**: 新增独立的工具集主页视图，包含“快捷工具区”（金刚区）、“最近使用/推荐卡片”（横向滚动）以及“全部分类列表”（纵向）。
- **动态问候语**: 首页顶部引入了根据系统时间自动更新的问候语功能（早上、上午、中午、下午、晚上、深夜）。
- **浅色模式沉浸式设计**: 深度整合 HarmonyOS NEXT API 23 (HDS) 设计规范。采用浅色玻璃拟态 (Glassmorphism)、弥散阴影和背景线性渐变，大幅提升了应用视觉的空间感与高级质感。
- **自定义顶部栏**: 脱离 `HdsNavigation` 默认苛刻的对象接口校验，通过 Stack 与原生布局组合的方式安全且完美地重构了常驻沉浸式标题栏。引入了菜单按钮与全局搜索入口。

### Changed
- **底层 UI 架构重构**: 移除了旧版的阻挡视野的白色圆形指示器。重新配置了 `HdsNavigation` 和 `HdsTabs`，支持全屏安全区沉浸 (`ignoreLayoutSafeArea`)，且滚动时提供真实的动态材质模糊 (`backdropBlur`)。
- **ArkTS 严格模式适配**: 引入 `QuickToolItemData` 等显式数据接口，彻底清除了编译器针对对象字面量 (`arkts-no-untyped-obj-literals`) 及推断类型失败的全部报错。

### Fixed
- 修复了 `UIDesignKit` 在 API 23 版本下内部接口 (`HdsNavigationBadgeIconOptions`、`HdsNavigationTitleBarOptions` 等) 的复杂结构校验冲突，消除了编译期异常。