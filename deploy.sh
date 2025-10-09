#!/bin/bash

# 清理之前的构建
echo "清理之前的构建..."
flutter clean

# 获取依赖
echo "获取依赖..."
flutter pub get

# 生成代码
echo "生成代码..."
flutter packages pub run build_runner build --delete-conflicting-outputs

# 构建Web版本
echo "构建Web版本..."
flutter build web

echo "构建完成！可以部署到Netlify了。"
