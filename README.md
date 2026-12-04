# Apptrace Cocos Creator SDK

Apptrace 是一个移动应用推广追踪平台，支持免填写邀请码、安装渠道归因和推广效果统计，也可通过推广链接唤醒 App 并传递业务参数。[访问 Apptrace 官网](https://www.apptrace.cn/)

## 1.2.1

Android 和 iOS 原生 SDK 均为 1.2.1。Android 最低为 API 23。桥接使用 Cocos Creator 的 JsbBridgeWrapper 接口。

## 接入 Android

1. 将 Package/CocosCreator/Apptrace 放进项目的 assets 目录。将 Package/Android/ApptraceModule 下的 libs 和 src 合并到 Cocos 生成的 Android 应用模块。升级时删除旧版 Apptrace JAR，并确认应用模块的 Gradle 已将新版 JAR 加入依赖。
2. 在宿主 AndroidManifest.xml 的 application 节点下增加 AppKey。将示例占位值替换为 Apptrace 控制台中与应用包名匹配的 AppKey。

       <meta-data android:name="cn.apptrace.APP_KEY"
                  android:value="YOUR_APPTRACE_APP_KEY" />

3. 测试 Scheme 唤醒时，在宿主 Activity 的独立 intent-filter 中配置 VIEW、DEFAULT、BROWSABLE，并把下面的占位值换成实际 Scheme。

       <data android:scheme="YOUR_APPTRACE_SCHEME" />

4. 在宿主 AppActivity.onCreate 中保留 Cocos 初始化代码，并在主线程调用以下两行。在已有的 onNewIntent 中，也将收到的 Intent 传给 ApptraceBridge.getWakeUp(intent)。

       ApptraceBridge.initSDK(this, true);
       ApptraceBridge.getWakeUp(getIntent());

   ApptraceBridge 的 Java 包名为 cn.apptrace.cocos。传入 false 可关闭剪贴板读取。

## 接入 iOS

1. 将 Package/iOS/ApptraceModule 复制到 Cocos 项目的 native/engine/ios 目录。请从 Cocos 生成一次 iOS 工程，再把改动保存在项目的 native 目录中。
2. 使用 CMake 3.22 或更高版本。在 iOS CMakeLists.txt 的 cc_ios_after_target 调用之后添加：

       include("${CMAKE_CURRENT_LIST_DIR}/ApptraceModule/Apptrace.cmake")
       apptrace_add_to_target("${EXECUTABLE_NAME}")

   此配置按 CMake 的目标 SDK 选择真机或模拟器的静态库。真机和模拟器应分别配置和生成 Xcode 工程。升级时移除原先手动添加的 ApptraceBridge.m、旧静态库链接项及重复的 Apptrace SDK。
3. 在应用 Info.plist 中增加字符串键 cn.apptrace.appKey，填入 Apptrace 控制台为该 Bundle ID 分配的 AppKey。在宿主 AppDelegate 启动回调中引用 ApptraceModule/ApptraceBridge.h 并调用 [ApptraceBridge startInit]。如需关闭剪贴板，请在初始化前调用 [ApptraceBridge disableClipboard]。
4. 测试 Universal Link 时，在宿主应用中配置 Associated Domains，并将收到的 NSUserActivity 传给 [ApptraceBridge handleUniversalLink:userActivity]。保留宿主已有的路由。
5. 构建后，确认应用包中存在 ApptracePrivacy.bundle/PrivacyInfo.xcprivacy。它声明 SDK 使用的 UserDefaults API，宿主应用可继续维护自己的隐私清单。

## 运行示例

使用 Cocos Creator 3.8.2 打开 [example](example/)，加载 ApptraceExample.scene 后预览测试页面。示例已接入 Android 和 iOS SDK。测试原生回调前，请按平台填写自己的应用标识和 Apptrace 配置。[示例运行指南](example/README.md)

## 验证安装参数和唤醒

在 Cocos 脚本中引用 Apptrace，根据实际目录调整路径。进入原生应用后注册唤醒回调，在测试按钮点击时获取安装参数：

    import Apptrace from './Apptrace/Apptrace';

    Apptrace.registerWakeUp((result) => console.log('wake up', result));

    // 将这行放到「获取安装参数」按钮的处理函数中。
    Apptrace.getInstall((result) => console.log('install', result));

返回的 JSON 字符串包含 code、msg 和 paramsData。请使用已在 Apptrace 平台登记的应用，在 Android 或 iOS 真机测试。公开仓库中的 AppKey 和 Scheme 仅使用占位符。

[完整接入文档](https://www.apptrace.cn/docs/integration/cocoscreator)
