#!/bin/bash

# MedTest 集成测试运行脚本

echo "🚀 准备运行 MedTest 集成测试..."
echo ""

# 检查 Node.js 是否安装
if ! command -v node &> /dev/null; then
    echo "❌ 错误: Node.js 未安装"
    echo "请先安装 Node.js: brew install node"
    exit 1
fi

echo "✅ Node.js 已安装: $(node --version)"

# 检查 mockServer 依赖
if [ ! -d "mockServer/node_modules" ]; then
    echo "📦 安装 mockServer 依赖..."
    cd mockServer
    npm install
    cd ..
    echo "✅ 依赖安装完成"
else
    echo "✅ mockServer 依赖已安装"
fi

echo ""
echo "⚠️  重要提示:"
echo "1. 请确保 mockServer 正在运行"
echo "2. 在另一个终端窗口中运行: cd mockServer && node server.js"
echo "3. 保持服务器运行状态"
echo ""

# 等待用户确认
read -p "确认 mockServer 正在运行后，按回车键继续..."

echo ""
echo "🧪 开始运行集成测试..."

# 运行测试
xcodebuild test \
    -project MedTest.xcodeproj \
    -scheme MedTest \
    -destination 'platform=iOS Simulator,name=iPhone 16' \
    -only-testing:MedTestTests/NetworkServiceIntegrationTests

echo ""
echo "🎯 测试完成！"
echo ""
echo "💡 提示:"
echo "- 如果测试失败，请检查 mockServer 是否正在运行"
echo "- 查看详细日志: xcodebuild test -project MedTest.xcodeproj -scheme MedTest -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:MedTestTests/NetworkServiceIntegrationTests"
