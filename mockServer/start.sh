#!/bin/bash

# MedTest Mock Server 启动脚本

echo "=== MedTest Mock Server ==="
echo ""

# 检查Node.js是否安装
if ! command -v node &> /dev/null; then
    echo "❌ 错误: 未找到Node.js，请先安装Node.js"
    exit 1
fi

# 检查npm是否安装
if ! command -v npm &> /dev/null; then
    echo "❌ 错误: 未找到npm，请先安装npm"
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

# 检查端口是否被占用
PORT=${HTTP_SERVER_PORT:-3000}
if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null ; then
    echo "⚠️  警告: 端口 $PORT 已被占用"
    echo "请停止占用该端口的进程，或者设置环境变量 HTTP_SERVER_PORT 使用其他端口"
    exit 1
fi

echo "🚀 启动Mock服务器..."
echo "服务器地址: http://localhost:$PORT"
echo "UI文档地址: http://localhost:$PORT/UI设计文档.html"
echo "WebSocket地址: ws://localhost:$PORT/ws"
echo ""
echo "按 Ctrl+C 停止服务器"
echo ""

# 启动服务器
npm start 