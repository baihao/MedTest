# OCR功能使用说明

## 功能概述

MedTest应用现在集成了iOS原生的Vision框架OCR功能，可以对化验单图片进行文字识别，并将识别结果发送到服务器进行处理。

## 技术实现

### 1. TextRecognizerHelper类
- **位置**: `MedTest/Utils/TextRecognizerHelper.swift`
- **功能**: 使用iOS Vision框架进行OCR文字识别
- **特点**: 
  - 支持中文和英文识别
  - 返回文字位置坐标
  - 异步处理，不阻塞UI

### 2. 核心方法

#### `recognizeText(in image: UIImage)`
- 输入：UIImage对象
- 输出：OCRPrimitiveResponse（包含识别到的文字和位置信息）
- 功能：识别图片中的文字并返回结构化数据

#### `recognizeText(from imageData: Data)`
- 输入：图片数据
- 输出：OCRPrimitiveResponse
- 功能：从图片数据直接进行OCR识别

### 3. 返回数据格式

```swift
struct OCRPrimitiveResponse {
    let totalTextsFound: Int
    let textResults: [OCRTextResult]
}

struct OCRTextResult {
    let x: Int        // 文字在图片中的x坐标
    let y: Int        // 文字在图片中的y坐标
    let text: String  // 识别到的文字内容
}
```

## 使用流程

### 1. 用户操作
1. 在Workspace Detail页面点击"📷 添加化验单"按钮
2. 系统弹出图片选择器
3. 用户可以选择：
   - 拍照：直接拍摄化验单
   - 相册：从照片库选择已有图片

### 2. 系统处理
1. **图片选择**: 使用PHPickerViewController选择图片
2. **OCR识别**: 调用TextRecognizerHelper进行文字识别
3. **数据组装**: 将OCR结果转换为JSON格式
4. **上传服务器**: 调用`POST /ocrdata/batch/{workspaceId}` API
5. **UI更新**: 在列表顶部显示"正在提取中"的处理项

### 3. 权限要求

应用需要在`Info.plist`中声明以下权限：

```xml
<key>NSCameraUsageDescription</key>
<string>此应用需要访问相机来拍摄化验单照片进行OCR识别</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>此应用需要访问照片库来选择化验单照片进行OCR识别</string>
```

## 技术特点

### 1. 坐标系统
- Vision框架返回的坐标是相对坐标（0-1范围）
- 系统自动转换为绝对像素坐标
- Y轴从底部开始，自动转换为左上角为原点的坐标系

### 2. 语言支持
- 支持中文简体（zh-Hans）
- 支持英文（en-US）
- 可扩展支持更多语言

### 3. 识别精度
- 使用`.accurate`识别级别
- 启用语言纠正功能
- 支持多候选结果

### 4. 错误处理
- 完善的错误类型定义
- 用户友好的错误提示
- 异步错误处理

## 调试功能

### 测试方法
```swift
let textRecognizer = TextRecognizerHelper.shared
let debugInfo = await textRecognizer.testRecognition(in: image)
print(debugInfo)
```

### 调试信息包含
- 识别是否成功
- 识别到的文本数量
- 每个文本的内容和位置坐标
- 详细的错误信息

## 性能优化

### 1. 异步处理
- 使用`async/await`进行异步OCR识别
- 不阻塞主线程UI更新
- 支持取消操作

### 2. 内存管理
- 及时释放图片资源
- 使用弱引用避免循环引用
- 合理的错误处理

### 3. 用户体验
- 实时显示处理状态
- 清晰的错误提示
- 流畅的UI交互

## 注意事项

1. **图片质量**: 清晰的图片能获得更好的识别效果
2. **文字方向**: 支持水平文字识别
3. **网络连接**: 需要网络连接上传OCR数据到服务器
4. **存储空间**: 确保设备有足够的存储空间
5. **权限授权**: 首次使用需要用户授权相机和照片库权限

## 未来扩展

1. **多语言支持**: 添加更多语言识别
2. **表格识别**: 支持表格结构识别
3. **手写文字**: 支持手写文字识别
4. **离线模式**: 支持离线OCR处理
5. **批量处理**: 支持多张图片批量识别
