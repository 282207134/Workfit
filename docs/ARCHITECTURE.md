# WorkFit 项目架构

## 设计稿覆盖

Pixso 文件有 `xd page` 和 `Components` 两个页面分类。`xd page` 包含 60 个尺寸为 375 × 812 的应用画板，另有封面、色彩、排版、图标、组件规范和分类标签。`Components` 中读取到 163 个组件定义。应用画板合并为 30 个界面和状态，每个支持浅色与深色。完整对应关系见[截图索引](SCREENS.md)。

Flutter 实现沿用设计稿的照片、色板、文案和页面层级。使用可伸缩布局修复 Pixso 导出中出现的输入框、按钮和卡片错位。标题和正文使用 Flutter 在 Android 上的默认字体。设计稿的 `Primary` 等组件标签替换成实际动作名称，系统状态栏与底部系统导航由 Android 绘制。

## 模块与数据流

| 文件 | 职责 |
| --- | --- |
| `lib/main.dart` | 加载 SharedPreferences 并创建应用状态 |
| `lib/app.dart` | 建立 Material 主题、构造命名路由并传递课程或场馆参数 |
| `lib/core/workfit_state.dart` | 用 ChangeNotifier 通知依赖视图并保存本机偏好 |
| `lib/core/ui.dart` | 集中维护色板、安全区、顶部栏、底部导航、输入框、按钮和弹层 |
| `lib/data/catalog.dart` | 定义本地场馆、课程、直播和联系人样例 |
| `lib/features/account.dart` | 启动、引导、表单校验、验证码和密码重设 |
| `lib/features/home.dart` | 首页分类、热门训练、直播入口、教练和训练卡片 |
| `lib/features/search.dart` | 关键词建议、场馆结果、日期、线上类别和筛选 |
| `lib/features/details.dart` | 场馆、直播、课程详情和课程列表 |
| `lib/features/booking.dart` | 付款方式、优惠券和演示预约确认 |
| `lib/features/profile.dart` | 个人中心、资料编辑、偏好、语言、FAQ |
| `lib/features/inbox.dart` | 通知、会话列表和本地聊天 |

主要预约流程为首页 → 搜索 → 场馆 → 课程列表 → 课程详情 → 结算。底部导航保留首页作为返回入口。付款方式、优惠券和筛选属于当前页面的弹层。输入态由实际编辑表单生成。

资料、主题、收藏、记住登录和应用偏好由 SharedPreferences 保存。预约、聊天、筛选和通知清除状态保存在当前进程，密码和银行卡字段没有持久化。验证、支付、流媒体和消息传输使用演示数据。地图使用设计稿中的静态预览。

## 依赖与资源

Flutter SDK 提供组件、布局和渲染，SharedPreferences 提供本机持久化。运行时只引入该第三方依赖。项目内的 30 个 WebP 素材从独立 Pixso 图层导出，合计约 0.9 MB。截图留在文档目录，只有 `assets/images/` 会打包到应用中。

Android 构建使用本机已缓存的 Gradle 8.14、AGP 8.11.1 和 Kotlin 2.2.20。Flutter SDK 的 Gradle 9.3.1 默认模板在此开发机上出现插件脚本编译错误，因此使用已在本机通过构建的版本组合。

## 验证方式

测试覆盖启动导航、表单校验、筛选、场馆到课程的导航、支付方式选择、优惠码、预约确认、主题切换和本机偏好读取。Android 集成测试逐一呈现 30 个界面和状态并在两种主题下截图。运行命令见[项目首页](../README.md)。

