# MedTest iOS App

## 登录页面功能说明

### 主要特性

1. **服务器状态检查**
   - 应用启动时自动调用 `GET /health/test` API 检查服务器状态
   - 实时显示服务器连接状态（绿色表示正常，红色表示异常）
   - 如果服务器未启动，会显示相应的错误信息

2. **用户登录**
   - 支持用户名和密码输入
   - 调用 `POST /login` API 进行身份验证
   - 登录成功后自动保存用户名和token到Keychain
   - 支持键盘导航（Tab键切换输入框，回车键提交）

3. **安全存储**
   - 使用iOS Keychain安全存储用户凭据
   - 支持自动登录（应用重启后检查已保存的凭据）
   - 支持注销功能，清除所有存储的凭据

4. **错误处理**
   - 完整的网络错误处理
   - 用户友好的错误提示
   - 表单验证（用户名和密码不能为空）

### 技术架构

- **MVVM设计模式**：严格遵循MVVM架构原则
- **UIKit框架**：使用原生UIKit构建用户界面
- **Combine框架**：实现响应式数据绑定
- **异步编程**：使用async/await处理网络请求
- **自动布局**：使用Auto Layout实现响应式布局

### 文件结构

```
MedTest/
├── Services/
│   └── NetworkService.swift          # 网络服务，处理API调用
├── Utils/
│   ├── KeychainHelper.swift          # Keychain工具类
│   └── Constants.swift               # 应用常量定义
├── ViewModels/
│   └── LoginViewModel.swift          # 登录页面ViewModel
├── Views/
│   └── LoginViewController.swift     # 登录页面ViewController
└── AppDelegate.swift                 # 应用入口，设置登录页面为根视图
```

### API接口

#### 健康检查
- **GET** `/health/test`
- 用途：检查服务器状态
- 返回：200表示正常，其他状态码表示异常

#### 用户登录
- **POST** `/login`
- 请求体：
  ```json
  {
    "username": "alice",
    "password": "mypassword"
  }
  ```
- 成功返回：
  ```json
  {
    "username": "alice",
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
  ```

### 使用方法

1. **启动应用**
   - 应用会自动检查服务器状态
   - 如果服务器未启动，会显示错误信息

2. **登录操作**
   - 输入用户名和密码
   - 点击"登录"按钮或按回车键
   - 登录成功后会自动保存凭据

3. **注销操作**
   - 在ViewModel中调用 `logout()` 方法
   - 会清除所有存储的凭据

### 测试账号

根据Mock Server的配置，可以使用以下测试账号：
- 用户名：`alice`，密码：`mypassword`
- 用户名：`bob`，密码：`mypassword`

### 注意事项

1. **网络配置**
   - 默认连接 `http://localhost:3000`
   - 确保Mock Server已启动
   - 如需修改服务器地址，请更新 `Constants.API.baseURL`

2. **权限要求**
   - 需要网络访问权限
   - 需要Keychain访问权限

3. **兼容性**
   - 支持iOS 12.0+
   - 支持深色模式
   - 支持不同屏幕尺寸

### 扩展功能

登录页面为后续功能扩展提供了良好的基础：
- 可以轻松添加注册功能
- 可以集成生物识别认证（Face ID/Touch ID）
- 可以添加密码重置功能
- 可以支持多语言本地化
