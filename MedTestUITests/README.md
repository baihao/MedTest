# MedTest UI 测试说明

## 概述

本目录包含 MedTest iOS 应用的 UI 测试，主要测试登录页面的各种功能和用户交互。

## 测试文件结构

```
MedTestUITests/
├── LoginViewUITests.swift          # 登录页面UI测试
├── TestConfiguration.swift         # 测试配置和常量
├── MedTestUITests.swift            # 基础UI测试
├── MedTestUITestsLaunchTests.swift # 启动性能测试
└── README.md                       # 本说明文档
```

## 测试覆盖范围

### 1. 登录页面元素验证
- ✅ Logo 和标题显示
- ✅ 输入框存在和可交互
- ✅ 按钮状态和功能
- ✅ 服务器状态指示器

### 2. 服务器状态检查
- ✅ 启动时自动检查服务器状态
- ✅ 服务器正常/异常状态显示
- ✅ 状态变化对UI的影响

### 3. 登录功能测试
- ✅ 使用正确凭据登录
- ✅ 使用错误凭据登录
- ✅ 空凭据验证
- ✅ 部分空凭据验证

### 4. 错误处理测试
- ✅ 登录失败后显示错误popup
- ✅ 错误信息准确性验证
- ✅ 表单验证错误提示

### 5. 用户交互测试
- ✅ 键盘导航（Tab键、回车键）
- ✅ 输入框焦点管理
- ✅ 按钮状态变化
- ✅ 注册按钮功能

### 6. Keychain 验证
- ✅ 登录成功后验证凭据保存
- ✅ 用户名和token的正确性

## 运行测试

### 前置条件

1. **启动 Mock Server**
   ```bash
   cd mockServer
   npm install
   npm start
   ```
   
   确保服务器在 `http://localhost:3000` 运行

2. **检查服务器状态**
   ```bash
   curl http://localhost:3000/health/test
   ```
   应该返回 200 状态码

### 运行方法

#### 方法1：Xcode 中运行
1. 打开 MedTest.xcodeproj
2. 选择 MedTestUITests target
3. 选择测试设备（模拟器或真机）
4. 按 Cmd+U 运行所有测试
5. 或在测试导航器中运行特定测试

#### 方法2：命令行运行
```bash
# 运行所有UI测试
xcodebuild test -scheme MedTest -destination 'platform=iOS Simulator,name=iPhone 15'

# 运行特定测试类
xcodebuild test -scheme MedTest -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:MedTestUITests/LoginViewUITests
```

## 测试账号

### 有效账号
- **alice** / **mypassword**
- **bob** / **mypassword**

### 无效账号
- **wronguser** / **wrongpass**
- 空用户名或密码

## 测试场景详解

### 1. 正确凭据登录测试
```swift
func testLoginWithValidCredentials() throws
```
- 输入正确的用户名和密码
- 点击登录按钮
- 验证登录成功提示
- 检查Keychain数据保存

### 2. 错误凭据登录测试
```swift
func testLoginWithInvalidCredentials() throws
```
- 输入错误的用户名和密码
- 验证显示错误popup
- 检查错误信息准确性

### 3. 表单验证测试
```swift
func testLoginWithEmptyCredentials() throws
func testLoginWithEmptyUsername() throws
func testLoginWithEmptyPassword() throws
```
- 测试各种空输入情况
- 验证表单验证逻辑
- 检查错误提示显示

### 4. 键盘导航测试
```swift
func testKeyboardNavigation() throws
```
- 测试Tab键切换输入框
- 测试回车键触发登录
- 验证焦点管理

### 5. 按钮状态测试
```swift
func testLoginButtonState() throws
```
- 测试按钮启用/禁用状态
- 验证服务器状态对按钮的影响

## 测试配置

### 超时设置
- 元素存在检查：5秒
- 服务器状态检查：10秒
- 登录请求：10秒
- 弹窗显示：3秒
- 加载指示器：10秒

### 测试环境
- iOS 13.0+
- 支持 Scene-based 架构
- 使用 UIKit 框架
- 支持深色模式

## 故障排除

### 常见问题

1. **测试失败：找不到元素**
   - 检查元素标识符是否正确
   - 确认应用已完全加载
   - 检查模拟器/设备状态

2. **测试失败：服务器连接失败**
   - 确认 Mock Server 正在运行
   - 检查端口 3000 是否被占用
   - 验证网络连接

3. **测试失败：Keychain 验证失败**
   - 检查登录是否真正成功
   - 验证 popup 显示
   - 检查测试数据清理

### 调试技巧

1. **使用 Xcode 调试器**
   - 设置断点
   - 查看控制台输出
   - 使用 LLDB 命令

2. **截图和录制**
   - 测试失败时自动截图
   - 录制测试过程视频
   - 分析失败原因

3. **日志输出**
   - 添加测试步骤日志
   - 记录关键状态变化
   - 便于问题定位

## 持续集成

### 自动化测试
- 支持 CI/CD 流水线
- 可配置测试环境
- 测试结果报告生成

### 性能监控
- 启动时间测试
- 内存使用监控
- 网络请求性能

## 扩展建议

1. **添加更多测试场景**
   - 网络异常情况
   - 内存压力测试
   - 多语言支持测试

2. **集成测试**
   - 端到端用户流程
   - 跨页面导航测试
   - 数据持久化验证

3. **性能测试**
   - 响应时间测试
   - 内存泄漏检测
   - 电池消耗测试

## 联系信息

如有问题或建议，请联系开发团队。
