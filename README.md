# 滚动时钟原生 iOS App

通辽天气 + 实时滚动时钟 + WidgetKit 小组件（系统动态时钟，秒数实时走）。

## 为什么需要 Mac 打包
iOS App 必须用 Xcode（macOS）在真机 SDK 上编译签名，Linux 无法生成可安装 IPA。
本目录是完整 SwiftUI 工程源码，拿到 Mac 上：
1. 用 Xcode 打开，新建 App 工程 RollingClock，Bundle ID 自定
2. 把 RollingClock/ 下 .swift 拖入 App target，RollingClockWidget/ 拖入 Widget Extension target
3. 天气走 Open-Meteo 免费接口（通辽坐标 43.6125,122.26528），无需 Key
4. Archive 后用 SideStore/AltStore 侧载，或开发者账号上架

## 无 Mac 替代
GitHub Actions macOS runner 可云端编译未签名 IPA，再 SideStore 签名安装。
需要 GitHub 仓库 + workflow 文件（.github/workflows/build.yml 已附模板）。
