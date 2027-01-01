# TailBrowser (Android)

参考 NovaScale 架构的 Android App（Kotlin + Jetpack Compose + Material 3）：**内置用户态 Tailscale（Go `tsnet` 编译为 `tsbridge.aar`）**，打开 App 自动连接 Tailscale，首页即内置浏览器。

## 核心特点

1. **真·内置 Tailscale，不冲突系统 VPN**：在 App 进程内通过 `tsnet` 启动节点，无需申请 Android `VpnService` 权限，不会顶掉手机上已有的 VPN。
2. **启动自动连接**：`MainActivity` 启动与切回前台时自动调用 `TailscaleManager.autoConnectIfNeeded()` / `ensureConnectedOnForeground()`。
3. **首页即浏览器**：打开即进入内置浏览器（默认展示快捷书签与在线 Tailnet 设备卡片，可在设置中填入自定义默认首页 URL）。
4. **WebView 流量直通 Tailnet**：Go 桥接层在 `127.0.0.1:<随机端口>` 启动本地 HTTP/CONNECT 代理，`TailscaleManager` 通过 `androidx.webkit.ProxyController`（`WebViewFeature.PROXY_OVERRIDE`）将 WebView 请求转发进 Tailnet。
5. **支持 Headscale 与 Auth Key**：留空 Auth Key 时支持在内置浏览器内完成 Tailscale 网页授权登录。

## 目录结构

```
TailBrowser-Android/
├── app/
│   ├── build.gradle.kts
│   ├── libs/                           # 存放编译后的 tsbridge.aar
│   └── src/main/
│       ├── AndroidManifest.xml
│       └── java/com/example/tailbrowser/
│           ├── MainActivity.kt         # 入口，自动连接 Tailscale
│           ├── model/Models.kt         # 状态、节点、书签模型
│           ├── tailscale/
│           │   └── TailscaleManager.kt # 调用 tsbridge.aar + ProxyController
│           ├── browser/
│           │   └── BrowserStateHolder.kt # 地址解析、导航、书签持久化
│           └── ui/
│               ├── BrowserHomeScreen.kt  # 首页浏览器（地址栏、状态胶囊、WebView、底栏）
│               ├── TailscaleStatusSheet.kt # 节点状态与设备列表弹窗
│               └── SettingsSheet.kt      # Hostname、Auth Key、Control URL、默认首页
├── tsbridge/
│   ├── go.mod
│   └── bridge.go                       # Go tsnet + 本地 HTTP/CONNECT 代理桥接
└── Makefile
```

## 快速构建

1. 先安装环境：JDK 17+、Android Studio（含 SDK/NDK）、Go 1.24+、`gomobile`：
   ```bash
   go install golang.org/x/mobile/cmd/gomobile@latest
   gomobile init
   ```
2. 编译内置 Tailscale 的 `tsbridge.aar`：
   ```bash
   make aar
   ```
   产物会自动输出到 `app/libs/tsbridge.aar`。
3. 用 Android Studio 打开本目录，同步 Gradle 后直接运行到真机或模拟器。
   - **提示**：即使暂未编译放入 `tsbridge.aar`，项目也能直接编译运行并进入**演示模式**预览完整 UI 与交互。

## 注意事项

- 已在 `AndroidManifest.xml` 中启用 `android:usesCleartextTraffic="true"`，方便访问 Tailnet 内无 HTTPS 证书的设备（如 `http://100.64.x.x:port`）。
- 正式发布时建议在 `TailscaleManager.kt` 中将 Auth Key 存储改为 `EncryptedSharedPreferences` 或 Android Keystore 加密存储。
