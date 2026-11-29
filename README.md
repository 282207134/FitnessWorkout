# Fitness Workout

基于 Pixso「Fitness App」的 Flutter 瑜伽和健身应用。本地 Pixso MCP 读取了 4 个页面分类，`3. Screen Design` 的 27 个画板都对应应用界面或交互状态。封面和素材库提供了照片、图标、字体规格和色板。

## 主要界面

| 引导 | 课程首页 | 课程详情 |
| :---: | :---: | :---: |
| <img src="docs/screenshots/onboarding.png" alt="引导页" width="225"> | <img src="docs/screenshots/course.png" alt="课程首页和推荐卡片" width="225"> | <img src="docs/screenshots/courseDetails.png" alt="瑜伽课程详情和动作列表" width="225"> |

| 训练首页 | 训练详情 | 个人中心 |
| :---: | :---: | :---: |
| <img src="docs/screenshots/training.png" alt="训练首页和本周重点" width="225"> | <img src="docs/screenshots/trainingDetails.png" alt="训练难度和动作明细" width="225"> | <img src="docs/screenshots/profile.png" alt="个人中心和每周进度图" width="225"> |

见[全部 27 个界面与 Pixso 节点索引](docs/SCREENS.md)。截图排版参考 [StreameroStreaming README](https://github.com/282207134/StreameroStreaming/blob/main/README.md)。

## 可以体验的流程

- **账户**　引导、表单校验、登录、注册、个人资料和找回密码界面。可用 `demo@example.com` 和任意至少 6 位密码登录。
- **课程**　查找和筛选课程、关注、收藏动作、切换演示计划、标记完成，并在个人中心查看课程状态。
- **训练**　浏览身体部位和难度，打开动作预览，操作播放计时、进度和收藏。
- **个人中心**　切换周视图和统计单位、添加活动、调整身高体重、切换通知开关或退出。

应用使用本地样例数据。修改保留在当前进程内。登录和重设密码使用本地表单校验，Face ID 为界面演示，Premium 只切换本地计划，训练播放器用原稿封面展示计时控制。邮件发送、第三方登录、订阅扣费和训练视频流需要接入相应服务。

## 项目结构与架构

```text
FitnessWorkout/
├── lib/
│   ├── main.dart                  # Flutter 启动入口
│   ├── app.dart                   # Material 主题、路由和三栏导航
│   ├── core/
│   │   ├── session.dart           # 本地会话状态和路由枚举
│   │   └── ui.dart                # 色板、字体、卡片、动作列表和导航组件
│   ├── data/
│   │   └── catalog.dart           # 课程、动作和训练的样例数据
│   └── features/
│       ├── auth.dart              # 引导、登录、注册、资料和密码流程
│       ├── discovery.dart         # 课程/训练首页、课程详情、搜索和筛选
│       ├── training.dart          # 训练详情和动作预览
│       └── profile.dart           # 周进度、收藏、计划和设置
├── assets/
│   ├── images/                    # Pixso 照片与图标
│   └── fonts/                     # Lato、Source Serif 4 和 OFL 许可
├── android/                       # Android 宿主
├── web/                           # Web 宿主
├── test/                          # 交互回归
├── integration_test/              # 在 Android 中渲染 27 个画板状态
├── test_driver/                   # 将设备截图写入项目
└── docs/
    ├── SCREENS.md                 # 画板、节点和截图索引
    └── screenshots/               # Flutter 应用截图
```

`app.dart` 将路由参数传给各功能页，`SessionScope` 用 `InheritedNotifier` 共享同一个 `Session`。设置、收藏、关注与完成状态通过 `ChangeNotifier` 通知依赖界面。字段编辑、分类筛选和播放器进度由各页面持有。课程卡片、动作列表、账户表单和页面容器复用 Flutter 组件，项目没有第三方运行时依赖。

Pixso 标题字体是 Source Serif Pro，App 使用同一字体家族的 Source Serif 4 Semibold，正文使用 Lato。照片来自独立图层。系统栏与输入法由运行平台提供，较长的画板在 App 中可滚动。

## 运行与验证

项目使用 Flutter 3.41.6 / Dart 3.11.4，FVM 版本记录在 `.fvmrc`。通过 FVM 运行时，把下面命令中的 `flutter` 改为 `fvm flutter`。

```sh
flutter pub get
flutter devices
flutter run -d <Android设备ID>
flutter analyze
flutter test
```

也可通过 `flutter run -d chrome` 运行 Web 版本。下列命令使用指定的现有 Android 设备生成截图。

```sh
flutter drive -d <Android设备ID> --driver=test_driver/screens.dart --target=integration_test/screens_test.dart
```

本项目已通过静态检查、5 项交互回归和 Android API 35 模拟器中的 27 个界面渲染验证。测试复用了机器上已有的系统镜像。

截图对应 375 × 812 dp 的手机视口（2× 像素密度）。引导、欢迎和登录截图来自 Android 模拟器上的正常启动流程，其他截图由 Flutter 集成测试导出。Android 在运行时绘制系统栏和输入法。长页面截图展示首屏，截图测试用样例状态复现了已填登录、Face ID 弹层、Premium 个人中心和空收藏。
