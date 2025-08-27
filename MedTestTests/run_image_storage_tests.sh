#!/bin/bash
# MedTest ImageStorageManager 单元测试运行脚本
echo "🖼️ 准备运行 MedTest ImageStorageManager 单元测试..."
echo ""

if [ ! -f "MedTest.xcodeproj/project.pbxproj" ]; then
    echo "❌ 错误: 未找到 MedTest.xcodeproj 项目文件"
    echo "请确保在正确的目录中运行此脚本"
    exit 1
fi

echo "✅ 找到 MedTest 项目"
echo ""
echo "🖼️ 开始运行 ImageStorageManager 单元测试..."

# 删除现有的结果 bundle
rm -rf ./TestResults.xcresult

xcodebuild test \
    -project MedTest.xcodeproj \
    -scheme MedTest \
    -destination 'platform=iOS Simulator,name=iPhone 16' \
    -only-testing:MedTestTests/ImageStorageManagerTests \
    -resultBundlePath ./TestResults.xcresult

echo ""
echo "🎯 ImageStorageManager 测试完成！"
echo ""
echo "💡 提示:"
echo "- 如果测试失败，请检查编译错误"
echo "- 查看详细日志: xcodebuild test -project MedTest.xcodeproj -scheme MedTest -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:MedTestTests/ImageStorageManagerTests"
echo "- 查看测试结果: open ./TestResults.xcresult"
