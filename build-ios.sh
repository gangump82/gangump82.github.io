#!/bin/bash

# iOS应用构建脚本

set -e

echo "================================"
echo "家庭库存管理 - iOS应用构建"
echo "================================"

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 检查是否在macOS上
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo -e "${RED}错误: iOS构建只能在macOS上进行${NC}"
    exit 1
fi

# 检查Flutter是否安装
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}错误: Flutter未安装${NC}"
    echo "请访问 https://flutter.dev/docs/get-started/install 安装Flutter"
    exit 1
fi

# 检查Xcode是否安装
if ! command -v xcodebuild &> /dev/null; then
    echo -e "${RED}错误: Xcode未安装${NC}"
    echo "请从App Store安装Xcode"
    exit 1
fi

echo -e "${GREEN}✓ Flutter已安装${NC}"
flutter --version

echo -e "${GREEN}✓ Xcode已安装${NC}"
xcodebuild -version

# 进入前端目录
cd frontend

# 获取依赖
echo -e "\n${YELLOW}正在获取依赖...${NC}"
flutter pub get

# 检查CocoaPods
if ! command -v pod &> /dev/null; then
    echo -e "\n${YELLOW}安装CocoaPods...${NC}"
    sudo gem install cocoapods
fi

# 安装iOS依赖
echo -e "\n${YELLOW}正在安装iOS依赖...${NC}"
cd ios
pod install
cd ..

# 构建选项
echo -e "\n${YELLOW}选择构建模式:${NC}"
echo "1) Debug"
echo "2) Release"
read -p "请选择 (1/2): " choice

case $choice in
    1)
        BUILD_MODE="debug"
        echo -e "${YELLOW}正在构建Debug版本...${NC}"
        flutter build ios --debug
        ;;
    2)
        BUILD_MODE="release"
        echo -e "${YELLOW}正在构建Release版本...${NC}"
        flutter build ios --release
        ;;
    *)
        echo -e "${RED}无效选择${NC}"
        exit 1
        ;;
esac

# 打开Xcode
echo -e "\n${GREEN}✓ 构建成功！${NC}"
echo -e "${YELLOW}正在打开Xcode...${NC}"
open ios/Runner.xcworkspace

echo -e "\n${GREEN}================================${NC}"
echo "构建完成！"
echo "在Xcode中选择设备并运行，或进行Archive上传到App Store"
echo "================================${NC}"