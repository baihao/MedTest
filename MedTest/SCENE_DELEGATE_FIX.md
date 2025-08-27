# SceneDelegate 修复说明

## 问题描述

应用启动后出现黑屏，`viewDidLoad` 方法没有被调用，`LoginViewController` 没有显示。

## 问题原因

这是一个典型的 iOS 13+ Scene-based 生命周期配置问题：

1. **Info.plist 配置了 Scene-based 架构**：`UIApplicationSceneManifest` 存在
2. **AppDelegate 中创建了 window**：但 Scene-based 架构下这个 window 不会被使用
3. **SceneDelegate 没有配置 window**：`scene(_:willConnectTo:options:)` 方法中只是 guard 检查，没有实际创建和配置 window

## iOS 生命周期变化

### iOS 12 及以下（传统方式）
```
AppDelegate.application(_:didFinishLaunchingWithOptions:) 
→ 创建 UIWindow 
→ 设置 rootViewController 
→ makeKeyAndVisible()
```

### iOS 13+（Scene-based 方式）
```
AppDelegate.application(_:didFinishLaunchingWithOptions:) 
→ SceneDelegate.scene(_:willConnectTo:options:) 
→ 创建 UIWindow(windowScene:) 
→ 设置 rootViewController 
→ makeKeyAndVisible()
```

## 修复方案

### 方案1：移除 Scene-based 架构
- 删除 Info.plist 中的 `UIApplicationSceneManifest`
- 在 AppDelegate 中配置 window
- 适合需要支持 iOS 12 及以下的应用

### 方案2：正确配置 SceneDelegate（推荐）
- 保持 Scene-based 架构
- 在 SceneDelegate 中正确配置 window
- 更现代，支持多窗口、iPad 分屏等特性

## 修复后的代码

### SceneDelegate.swift
```swift
func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
    guard let windowScene = (scene as? UIWindowScene) else { return }
    
    // 创建窗口并关联到windowScene
    window = UIWindow(windowScene: windowScene)
    
    // 设置根视图控制器为登录页面
    let loginViewController = LoginViewController()
    let navigationController = UINavigationController(rootViewController: loginViewController)
    
    window?.rootViewController = navigationController
    window?.makeKeyAndVisible()
}
```

### AppDelegate.swift
```swift
func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    // 只做基本配置，不创建 window
    return true
}
```

## 关键点

1. **window 创建时机**：在 `scene(_:willConnectTo:options:)` 中创建
2. **windowScene 关联**：使用 `UIWindow(windowScene:)` 初始化器
3. **生命周期顺序**：AppDelegate → SceneDelegate → ViewController
4. **多场景支持**：Scene-based 架构支持多个 window 和场景

## 验证修复

修复后应该能看到：
1. 应用正常启动，不再黑屏
2. `LoginViewController.viewDidLoad` 被调用
3. 登录页面正常显示
4. 服务器状态检查正常执行

## 注意事项

- 确保 Info.plist 中的 SceneDelegate 类名正确
- 如果将来需要支持 iOS 12，需要添加兼容性代码
- Scene-based 架构是 iOS 13+ 的标准做法，建议保持
