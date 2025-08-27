#!/bin/bash

# MedTest Mock Server 测试脚本

echo "=== MedTest Mock Server API 测试 ==="
echo ""

# 检查Node.js是否安装
if ! command -v node &> /dev/null; then
    echo "❌ 错误: 未找到Node.js，请先安装Node.js"
    exit 1
fi

# 检查依赖是否安装
if [ ! -d "node_modules" ]; then
    echo "📦 安装依赖..."
    npm install
    if [ $? -ne 0 ]; then
        echo "❌ 依赖安装失败"
        exit 1
    fi
    echo "✅ 依赖安装完成"
fi

# 检查服务器是否运行
PORT=${HTTP_SERVER_PORT:-3000}
echo "🔍 检查服务器状态..."
if ! curl -s http://localhost:$PORT/health/test > /dev/null; then
    echo "❌ 错误: 服务器未运行"
    echo "请先启动服务器: ./start.sh 或 npm start"
    exit 1
fi

echo "✅ 服务器运行正常"
echo "🧪 开始运行API测试..."
echo ""

# 运行测试
npm test

echo ""
echo "测试完成！" 