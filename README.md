# 滚动时钟原生 iOS App

实时滚动时钟 + 当前坐标天气 + WidgetKit 小组件（系统动态时钟，秒数实时走）。

## 为什么需要 Mac 打包
iOS App 必须用 Xcode（macOS）在真机 SDK 上编译签名，Linux 无法生成可安装 IPA。
本目录是完整 SwiftUI 工程源码，拿到 Mac 上：
1. 用 Xcode 打开，新建 App 工程 RollingClock，Bundle ID 自定
2. 把 RollingClock/ 下 .swift 拖入 App target，RollingClockWidget/ 拖入 Widget Extension target
3. 天气走 Open-Meteo 免费接口（`https://api.open-meteo.com/v1/forecast`，按当前坐标请求 `temperature_2m` 和 `weather_code`，WMO 天气码映射为中文），无需 Key
4. Archive 后用 SideStore/AltStore 侧载，或开发者账号上架

## 定位与坐标
点右上角的定位图标打开「定位与坐标」面板：

- **获取当前定位（动作触发）**：只有点面板里的「获取当前定位」才会请求 `NSLocationWhenInUseUsageDescription` 权限并调用 CoreLocation；启动时不会自动弹窗。定位成功会用 `CLGeocoder` 反查地名（市/区/省），解析失败时退回显示坐标。权限被拒绝或受限时会提示到「设置 > 隐私与安全性 > 定位服务」中开启。
- **手动添加坐标**：填写城市/名称（选填，留空则显示坐标）、纬度（-90 ~ 90）、经度（-180 ~ 180），点「保存并使用」即保存到 `UserDefaults`（已保存列表以 JSON 存 `savedLocations`）并立即刷新天气；输入不合法（非数字、超出范围）会给出中文提示。
- **已保存坐标管理**：列表里点一下切换到该坐标并刷新天气；左滑可删除。
- **默认坐标**：未做任何设置时为通辽 `43.6125, 122.26528`。
- 主界面点天气那一行（带 ↻ 图标）可手动刷新天气。

## 无 Mac 替代
GitHub Actions macOS runner 可云端编译未签名 IPA，再 SideStore 签名安装。
需要 GitHub 仓库 + workflow 文件（.github/workflows/build.yml 已附模板）。
