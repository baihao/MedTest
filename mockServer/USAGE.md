# 快速使用指南

## 🚀 快速启动

### 方法1: 使用启动脚本（推荐）
```bash
cd mockServer
./start.sh
```

### 方法2: 手动启动
```bash
cd mockServer
npm install
npm start
```

## 🧪 运行测试

### 方法1: 使用测试脚本
```bash
cd mockServer
./test.sh
```

### 方法2: 手动测试
```bash
cd mockServer
npm test
```

## 📱 访问服务

启动后可以访问以下地址：

- **服务器**: http://localhost:3000
- **UI设计文档**: http://localhost:3000/UI设计文档.html
- **健康检查**: http://localhost:3000/health/test

## 🔐 测试账户

- **用户名**: `alice`
- **密码**: `mypassword`

## 📋 API测试流程

1. **启动服务器**: `./start.sh`
2. **运行测试**: `./test.sh`
3. **查看结果**: 测试脚本会显示详细的测试结果

## 🔧 配置

可以通过环境变量配置服务器：

```bash
export HTTP_SERVER_PORT=3000
export SECRET_KEY=your-secret-key
npm start
```

## 📚 更多信息

详细文档请查看 [README.md](README.md) 