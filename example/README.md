# Apptrace Cocos Creator 示例

用 Cocos Creator 3.8.2 打开 `example/`，在 Assets 面板加载 `ApptraceExample.scene`，点击预览可查看页面。示例已包含 Android 和 iOS 的 SDK、启动与唤醒桥接代码，以及 iOS 隐私清单。

## Android 真机

1. 在 **构建发布**面板选择 **Android** 和 `ApptraceExample` 场景，将包名设置为 Apptrace 平台登记的测试包名。
2. 编辑 [AndroidManifest.xml](native/engine/android/app/AndroidManifest.xml)，用该应用的实际 AppKey 和 Scheme 分别替换 `YOUR_APPTRACE_APP_KEY` 和 `YOUR_APPTRACE_SCHEME`。AppKey 在 `application` 的 `meta-data` 中，Scheme 在 `AppActivity` 的链接唤醒过滤器中。
3. 在 Cocos Creator 构建并编译，安装到真机。也可以用 Android Studio 打开生成的 `build/android/proj/` 编译。若遇到 SDK 或 NDK 路径问题，在 Cocos Creator 的偏好设置中配置本机 Android 开发环境。示例最低 Android API 为 23。

## iOS 模拟器或真机

1. 在 **构建发布**面板选择 **iOS** 和 `ApptraceExample` 场景，将 Bundle Identifier 设为 Apptrace 平台登记的值。
2. 编辑 [Info.plist](native/engine/ios/Info.plist)，把 `cn.apptrace.appKey` 对应的 `YOUR_APPTRACE_APP_KEY` 换成该应用的实际 AppKey。
3. 构建并打开生成的 Xcode 工程，然后选择模拟器或真机运行。Apple Silicon 模拟器需要匹配的 Cocos 引擎依赖。真机需要配置签名，验证 Universal Link 还需要为应用配置 Associated Domains。
4. 构建完成后，可在应用包中检查 `ApptracePrivacy.bundle/PrivacyInfo.xcprivacy`。

## 验证结果

打开应用，点击 **Get install parameters** 检查返回码和参数。使用 Apptrace 平台为该应用生成的推广链接启动示例，查看 **Wake-up** 回调。浏览器预览可检查按钮和界面，完整安装归因请在真机验证。

真实 AppKey、Scheme、签名和构建产物仅用于本机测试。提交示例改动前请将测试配置恢复为占位符。
