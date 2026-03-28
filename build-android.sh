#!/bin/bash

# Android APK构建脚本

set -e

echo "================================"
echo "家庭库存管理 - Android APK构建"
echo "================================"

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 检查Flutter是否安装
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}错误: Flutter未安装${NC}"
    echo "请访问 https://flutter.dev/docs/get-started/install 安装Flutter"
    exit 1
fi

echo -e "${GREEN}✓ Flutter已安装${NC}"
flutter --version

# 进入前端目录
cd frontend

# 获取依赖
echo -e "\n${YELLOW}正在获取依赖...${NC}"
flutter pub get

# 检查是否已配置签名
if [ ! -f "android/key.properties" ]; then
    echo -e "\n${YELLOW}警告: 未找到签名配置，将构建Debug版本${NC}"
    echo "要构建Release版本，请先配置签名密钥"
    BUILD_TYPE="debug"
else
    BUILD_TYPE="release"
fi

# 构建APK
echo -e "\n${YELLOW}正在构建APK ($BUILD_TYPE)...${NC}"
if [ "$BUILD_TYPE" = "debug" ]; then
    flutter build apk --debug
    APK_PATH="build/app/outputs/flutter-apk/app-debug.apk"
else
    flutter build apk --release
    APK_PATH="build/app/outputs/flutter-apk/app-release.apk"
fi

# 检查构建结果
if [ -f "$APK_PATH" ]; then
    echo -e "\n${GREEN}✓ 构建成功！${NC}"
    echo "APK路径: $APK_PATH"
    echo "文件大小: $(du -h $APK_PATH | cut -f1)"

    # 安装到连接的设备
    echo -e "\n${YELLOW}检查连接的设备...${NC}"
    DEVICE_COUNT=$(adb devices | grep -v "List of devices" | grep -c "device" || true)

    if [ "$DEVICE_COUNT" -gt 0 ]; then
        echo -e "${GREEN}发现 $DEVICE_COUNT 个设备${NC}"
        read -p "是否安装到设备？ (y/n) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            flutter install
            echo -e "${GREEN}✓ 安装成功${NC}"
        fi
    else
        echo -e "${YELLOW}未发现连接的设备${NC}"
        echo "连接设备后运行: flutter install"
    fi
else
    echo -e "\n${RED}✗ 构建失败${NC}"
    exit 1
fi

echo -e "\n${GREEN}================================${NC}"
echo "构建完成！"
echo "================================${NC}"