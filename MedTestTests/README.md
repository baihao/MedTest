# MedTest 单元测试说明

## 概述

本项目包含 `NetworkService` 的集成测试，测试时会自动启动真实的 mock server，测试完成后自动关闭。

## 测试文件

- `NetworkServiceIntegrationTests.swift` - NetworkService 的集成测试

## 运行要求

### 1. Node.js 环境
确保系统已安装 Node.js

```bash
# 检查 Node.js 是否安装
node --version

# 如果没有安装，使用 Homebrew 安装
brew install node
```

### 2. 依赖包
确保 mockServer 目录下的依赖已安装：

```bash
cd mockServer
npm install
```

### 3. 启动 Mock Server
在运行测试前，需要手动启动 mock server：

```bash
cd mockServer
node server.js
```

服务器启动后会在控制台显示：
```
Mock服务器启动成功
HTTP服务器运行在端口: 3000
WebSocket服务器运行在端口: 3000
UI文档访问地址: http://localhost:3000/UI设计文档.html
```

**重要：保持服务器运行状态，不要关闭终端窗口**

## 运行测试

### 在 Xcode 中运行
1. 选择 `MedTestTests` target
2. 选择 `NetworkServiceIntegrationTests` 类
3. 点击运行按钮或按 `Cmd+U`

### 命令行运行
```bash
# 运行所有测试
xcodebuild test -project MedTest.xcodeproj -scheme MedTest -destination 'platform=iOS Simulator,name=iPhone 16'

# 只运行 NetworkService 测试
xcodebuild test -project MedTest.xcodeproj -scheme MedTest -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:MedTestTests/NetworkServiceIntegrationTests
```

## 测试内容

### 1. 健康检查测试
- 测试服务器启动状态
- 验证健康检查端点响应

### 2. 登录测试
- 成功登录场景
- 失败登录场景（错误凭据）

### 3. 工作空间测试
- 获取工作空间列表
- 创建工作空间
- 删除工作空间

### 4. 实验室报告测试
- 获取报告数量
- 获取报告列表
- 获取报告详情
- 更新报告项目

### 5. OCR 数据测试
- 上传 OCR 数据
- 检查处理状态

### 6. 性能测试
- 并发请求测试
- 响应时间验证

## 测试流程

1. **启动阶段** (`setUp`)
   - 创建 NetworkService 实例
   - 启动 mock server 进程
   - 等待服务器启动完成

2. **测试执行**
   - 执行具体的测试用例
   - 验证 API 响应
   - 检查数据完整性

3. **清理阶段** (`tearDown`)
   - 停止 mock server 进程
   - 清理资源

## 注意事项

### 1. 端口冲突
- 测试使用端口 3000
- 如果端口被占用，测试会失败
- 确保没有其他服务使用该端口

### 2. 网络环境
- 测试需要本地网络访问
- 确保防火墙允许本地连接

### 3. 测试数据
- 测试使用预定义的 mock 数据
- 数据在 `mockServer/server.js` 中定义
- 包括用户、工作空间、实验室报告等

### 4. 超时设置
- 服务器启动等待时间：30秒
- 进程清理等待时间：5秒
- 并发请求超时：5秒

## 故障排除

### 1. 服务器启动失败
```bash
# 检查 Node.js 路径
which node

# 检查依赖是否安装
cd mockServer
npm list

# 手动启动服务器测试
node server.js
```

### 2. 端口被占用
```bash
# 查看端口使用情况
lsof -i :3000

# 杀死占用端口的进程
kill -9 <PID>
```

### 3. 测试超时
- 检查网络连接
- 增加超时时间设置
- 查看服务器日志

## 扩展测试

### 添加新的 API 测试
1. 在 `NetworkServiceIntegrationTests` 中添加新的测试方法
2. 遵循 Given-When-Then 模式
3. 使用 `getValidToken()` 获取认证 token
4. 验证响应数据结构和内容

### 添加新的测试场景
1. 错误处理测试
2. 边界条件测试
3. 压力测试
4. 安全测试

## 持续集成

这些测试可以集成到 CI/CD 流程中：

```yaml
# GitHub Actions 示例
- name: Run Network Service Tests
  run: |
    xcodebuild test -project MedTest.xcodeproj -scheme MedTest -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:MedTestTests/NetworkServiceIntegrationTests
```

## 总结

集成测试提供了以下优势：
- 测试真实的网络调用
- 验证完整的 API 流程
- 发现集成问题
- 确保系统稳定性

通过自动化的服务器管理，测试既真实又可靠。
