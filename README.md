# WorkFit · Flutter 健身课程 App

WorkFit 是一个可在 Android 运行的健身课程发现与预约界面。项目通过 Pixso 桌面 MCP 读取设计稿，覆盖启动与账户、健身课程探索、场馆搜索、课程预约和个人中心。

## 主要界面

下图来自已有 Android 模拟器中实际运行的 Flutter 应用。全量索引收录浅色和深色两套截图，并列出对应的 Pixso 画板 ID。见[全部界面截图](docs/SCREENS.md)。

| 首页 | 探索 | 搜索与筛选 |
| :---: | :---: | :---: |
| <img src="docs/screenshots/light/home.png" width="210" alt="WorkFit 首页"> | <img src="docs/screenshots/light/discover.png" width="210" alt="探索直播和训练"> | <img src="docs/screenshots/light/search-filters.png" width="210" alt="场馆筛选"> |
| 课程详情 | 预约结算 | 个人中心 |
| <img src="docs/screenshots/dark/class-detail.png" width="210" alt="深色课程详情"> | <img src="docs/screenshots/light/checkout.png" width="210" alt="预约结算"> | <img src="docs/screenshots/dark/profile.png" width="210" alt="深色个人中心"> |

## 体验流程

| 功能 | 操作 |
| --- | --- |
| 账户 | 引导、登录、注册、四位验证码和密码重设 |
| 探索 | 浏览热门训练、教练、直播预览和课程详情 |
| 搜索 | 按关键词查找活动和场馆，切换日期与线上类别，按时段、积分和距离筛选 |
| 预约 | 选择场馆和课程，切换付款方式，使用优惠码并确认演示预约 |
| 个人中心 | 编辑资料、收藏课程、查看预约记录、切换主题和保存偏好 |
| 通知与消息 | 清除示例通知、查看会话、发送本地演示消息 |

登录可使用 `demo@workfit.app` 和任意至少 6 个字符的密码。验证码为 `2108`，优惠码为 `GYMTODAY`。在 **Profile → Settings → Dark Mode** 切换外观。

账户、付款、直播、地图和消息采用本地演示流程。语言、国家和货币选择会保存为偏好。界面文案与示例价格沿用英语和 IDR。

## 运行与验证

已使用 Flutter 3.47.7、Dart 3.13.5 和已有 Android 11 x64 模拟器验证。将设备 ID 替换为 `flutter devices` 列出的目标即可运行。

```powershell
flutter pub get
flutter devices
flutter run -d 127.0.0.1:5555
flutter analyze
flutter test --concurrency=1
powershell -ExecutionPolicy Bypass -File tool/capture.ps1
```

截图脚本复用现有设备，临时使用 375 × 812 逻辑像素、2 倍像素密度，生成全部截图后恢复设备原来的显示配置。传入 `-Device` 可选择其他已连接设备。

## 项目结构

```text
Workfit/
├─ lib/
│  ├─ main.dart                 # 启动和本地偏好加载
│  ├─ app.dart                  # MaterialApp、主题、路由和页面参数
│  ├─ core/                     # 共享状态、导航、主题和 UI 组件
│  ├─ data/catalog.dart         # 场馆、课程、教练和联系人示例
│  └─ features/                # 账户、首页、搜索、详情、预约、个人中心、收件箱
├─ assets/images/               # 从 Pixso 独立导出的 WebP 素材
├─ android/                     # Android 工程和应用入口
├─ test/                        # 启动和本机偏好验证
├─ integration_test/            # Android 交互验证和逐界面截图
├─ test_driver/                 # 将设备截图写入文档目录
├─ tool/capture.ps1              # 复用已有设备的截图脚本
└─ docs/
   ├─ ARCHITECTURE.md            # 模块、路由、状态和验证说明
   ├─ SCREENS.md                 # 各主题截图与原画板索引
   └─ screenshots/             # 浅色和深色实际运行截图
```

详见[架构说明](docs/ARCHITECTURE.md)。截图排版参考 [StreameroStreaming README](https://github.com/282207134/StreameroStreaming/blob/main/README.md)。

