#!/bin/bash

# 设置错误时退出
set -e

echo "开始构建Flutter Web应用..."

# 安装Flutter
echo "安装Flutter SDK..."
curl -o flutter_linux.tar.xz https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.24.0-stable.tar.xz
tar xf flutter_linux.tar.xz
export PATH="$PATH:`pwd`/flutter/bin"

# 验证Flutter安装
echo "验证Flutter安装..."
flutter --version

# 获取依赖
echo "获取Flutter依赖..."
flutter pub get

# 生成代码
echo "生成代码..."
flutter packages pub run build_runner build --delete-conflicting-outputs

# 构建Web版本
echo "构建Web版本..."
flutter build web --release --no-tree-shake-icons

echo "构建完成！"
