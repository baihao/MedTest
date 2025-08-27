# MedTest Mock Server

这是一个完整的MedTest后端服务的Mock实现，包含所有REST API接口和WebSocket服务器功能。

## 功能特性

- ✅ **完整的REST API**: 实现README.md中描述的所有API接口
- ✅ **WebSocket服务器**: 支持实时通信和消息推送
- ✅ **JWT认证**: 完整的用户认证和授权系统
- ✅ **内存数据存储**: 使用内存存储模拟数据库
- ✅ **CORS支持**: 支持跨域请求
- ✅ **健康检查**: 服务状态监控
- ✅ **完整测试**: 包含所有API的测试脚本

## 快速开始

### 1. 安装依赖

```bash
cd mockServer
npm install
```

### 2. 启动服务器

```bash
# 开发模式（自动重启）
npm run dev

# 生产模式
npm start
```

服务器将在 `http://localhost:3000` 启动。

### 3. 运行测试

```bash
# 运行所有API测试
npm test

# 监听模式（文件变化时自动重新测试）
npm run test:watch
```

## API文档

### 基础URL
```
http://localhost:3000
```

### WebSocket URL
```
ws://localhost:3000/ws?token=<jwt_token>
```

### 认证
所有需要认证的API都需要在请求头中包含JWT token：
```
Authorization: Bearer <jwt_token>
```

## 预置数据

### 用户账户
- **用户名**: `alice`, **密码**: `mypassword`
- **用户名**: `bob`, **密码**: `mypassword`

### Mock数据概览
用户alice拥有3个工作空间，每个工作空间包含3个化验单，每个化验单包含3-4个检验项目，总计：
- **3个工作空间**
- **9个化验单**
- **33个检验项目**
- **9个OCR数据文件**

## 📊 详细Mock数据说明

### 工作空间1: 体检报告2024
- **创建时间**: 2024-01-15
- **医院**: 市医院体检中心
- **化验单数量**: 3个
- **检验项目总数**: 10个

#### 化验单详情：
1. **张三的体检报告** (2024-01-15)
   - 检验项目：白细胞计数、红细胞计数、血红蛋白、血小板计数
   - 特点：血常规检查，指标正常

2. **李四的体检报告** (2024-01-16)
   - 检验项目：白细胞计数、红细胞计数、丙氨酸转氨酶
   - 特点：血常规+肝功能检查

3. **王五的体检报告** (2024-01-17)
   - 检验项目：白细胞计数、尿蛋白、尿糖
   - 特点：血常规+尿常规检查

### 工作空间2: 住院检查
- **创建时间**: 2024-02-01
- **医院**: 市医院内科
- **化验单数量**: 3个
- **检验项目总数**: 9个

#### 化验单详情：
1. **赵六的住院检查** (2024-02-01)
   - 检验项目：白细胞计数、C反应蛋白、降钙素原
   - 特点：炎症指标检查，白细胞升高

2. **孙七的住院检查** (2024-02-02)
   - 检验项目：白细胞计数、血肌酐、尿素氮
   - 特点：肾功能检查，指标异常

3. **周八的住院检查** (2024-02-03)
   - 检验项目：白细胞计数、总胆红素、直接胆红素
   - 特点：肝功能检查，胆红素升高

### 工作空间3: 复查报告
- **创建时间**: 2024-02-10
- **医院**: 市医院门诊部
- **化验单数量**: 3个
- **检验项目总数**: 14个

#### 化验单详情：
1. **吴九的复查报告** (2024-02-10)
   - 检验项目：白细胞计数、红细胞计数、血红蛋白
   - 特点：血常规复查，指标正常

2. **郑十的复查报告** (2024-02-11)
   - 检验项目：白细胞计数、丙氨酸转氨酶、天门冬氨酸转氨酶
   - 特点：肝功能复查

3. **钱十一的复查报告** (2024-02-12)
   - 检验项目：白细胞计数、尿蛋白、尿潜血
   - 特点：血常规+尿常规复查

## 🧪 UI测试数据特点

### 1. **数据多样性**
- 不同工作空间类型（体检、住院、复查）
- 不同患者姓名（张三到钱十一）
- 不同检验项目类型（血常规、肝功能、肾功能、尿常规）
- 不同时间范围（1月到2月）

### 2. **数据完整性**
- 每个工作空间都有完整的化验单
- 每个化验单都有详细的检验项目
- 包含正常和异常的检验结果
- 完整的OCR数据对应关系

### 3. **测试场景覆盖**
- **工作空间列表显示**: 3个工作空间，不同名称和创建时间
- **报告数量统计**: 每个工作空间显示3个化验单
- **数据筛选**: 支持按患者、检验项目、时间范围筛选
- **数据导出**: 不同工作空间的数据组合
- **权限验证**: 用户只能访问自己的工作空间

### 4. **数据质量**
- 真实的医疗检验项目名称
- 合理的参考值范围
- 符合医疗行业的数据格式
- 支持中文患者姓名和医院名称

## API接口列表

### 1. 认证
- `POST /login` - 用户登录

### 2. 工作空间管理
- `GET /workspace/` - 获取用户工作空间列表
- `POST /workspace/create` - 创建工作空间
- `GET /workspace/:id` - 获取单个工作空间
- `POST /workspace/delete/:id` - 删除工作空间

### 3. 实验室报告
- `GET /labreport/count/:workspaceId` - 获取工作空间报告数量
- `GET /labreport/workspace/:workspaceId` - 获取工作空间所有报告
- `GET /labreport/workspace/:workspaceId/paginated` - 分页获取报告
- `GET /labreport/:id` - 获取单个报告详情
- `POST /labreport/` - 创建新报告
- `PUT /labreport/:id` - 更新报告
- `DELETE /labreport/:id` - 删除报告
- `POST /labreport/search` - 搜索报告

### 4. 实验室报告项目
- `GET /labreportitem/:id` - 获取报告项目详情
- `PUT /labreportitem/:id` - 更新报告项目
- `DELETE /labreportitem/:id` - 删除报告项目

### 5. OCR数据
- `POST /ocrdata/batch/:workspaceId` - 批量上传OCR数据
- `GET /ocrdata/workspace/:workspaceId` - 获取工作空间OCR数据
- `GET /ocrdata/:id` - 获取单个OCR数据
- `DELETE /ocrdata/batch` - 批量删除OCR数据
- `POST /ocrdata/process` - 触发OCR处理

### 6. 健康检查
- `GET /health/test` - 服务健康状态

## WebSocket消息类型

### 客户端消息
- `ping` - 心跳消息
- `echo` - 回显消息

### 服务器消息
- `auth_success` - 认证成功
- `auth_failure` - 认证失败
- `pong` - 心跳响应
- `echo_response` - 回显响应
- `error` - 错误消息

## 环境变量

可以通过环境变量配置服务器：

```bash
export HTTP_SERVER_PORT=3000
export SECRET_KEY=your-secret-key
export OCR_PROCESSOR_DELAY=30000
export OCR_PROCESSOR_BATCH_SIZE=5
export AI_PROCESSOR_TIMEOUT=60000
export WS_SERVER_HEARTBEAT_INTERVAL=60000
```

## 测试说明

测试脚本 `clientTest.js` 会：

1. **检查服务器状态** - 确保服务器正在运行
2. **登录测试** - 测试用户认证功能
3. **工作空间测试** - 测试工作空间CRUD操作
4. **实验室报告测试** - 测试报告管理功能
5. **报告项目测试** - 测试检验项目管理
6. **OCR数据测试** - 测试OCR数据处理
7. **健康检查测试** - 测试服务状态
8. **WebSocket测试** - 测试实时通信
9. **清理测试数据** - 删除测试过程中创建的数据

## 开发说明

### 数据结构
所有数据存储在内存中，服务器重启后数据会重置。数据结构包括：

- `users` - 用户信息
- `workspaces` - 工作空间
- `labReports` - 实验室报告
- `labReportItems` - 报告检验项目
- `ocrData` - OCR数据

### 权限控制
- 用户只能访问自己创建的工作空间
- 所有操作都需要有效的JWT token
- WebSocket连接需要token认证

### 错误处理
- 所有API都有完整的错误处理
- 返回标准的HTTP状态码
- 错误消息包含详细信息

## 故障排除

### 常见问题

1. **端口被占用**
   ```bash
   # 更改端口
   export HTTP_SERVER_PORT=3001
   npm start
   ```

2. **JWT token过期**
   - token有效期为1小时
   - 过期后需要重新登录

3. **WebSocket连接失败**
   - 检查token是否有效
   - 确保URL格式正确：`ws://localhost:3000/ws?token=<token>`

4. **测试失败**
   - 确保服务器正在运行
   - 检查网络连接
   - 查看服务器日志

### 日志
服务器会在控制台输出详细的日志信息，包括：
- 连接建立和关闭
- API请求处理
- 错误信息
- WebSocket消息

## 许可证

MIT License 