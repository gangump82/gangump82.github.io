# 移动应用构建指南

## 开发环境准备

### Android开发

1. 安装Android Studio
2. 配置Android SDK（API 21+）
3. 创建签名密钥（用于发布）

### iOS开发

1. 安装Xcode（14+）
2. 配置开发者账号（用于真机测试和发布）
3. 配置签名证书和Provisioning Profile

## 构建步骤

### Android

#### Debug版本
```bash
cd frontend
flutter build apk --debug
# 输出: build/app/outputs/flutter-apk/app-debug.apk
```

#### Release版本
```bash
# 1. 创建签名密钥
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# 2. 创建 key.properties 文件
cd android
cat > key.properties << EOF
storePassword=your_store_password
keyPassword=your_key_password
keyAlias=upload
storeFile=/path/to/upload-keystore.jks
EOF

# 3. 构建
cd ..
flutter build apk --release
# 输出: build/app/outputs/flutter-apk/app-release.apk

# 或构建App Bundle（推荐用于Google Play）
flutter build appbundle --release
# 输出: build/app/outputs/bundle/release/app-release.aab
```

#### 运行到设备
```bash
# 查看连接的设备
flutter devices

# 安装到设备
flutter install

# 运行应用
flutter run
```

### iOS

#### Debug版本
```bash
cd frontend
flutter build ios --debug
# 使用Xcode运行: open ios/Runner.xcworkspace
```

#### Release版本
```bash
# 1. 更新签名配置
# 在Xcode中打开项目并配置签名

# 2. 构建
flutter build ios --release

# 3. 使用Xcode Archive
# 在Xcode中: Product > Archive
```

## 真机调试

### Android真机
```bash
# 启用开发者选项和USB调试
# 连接设备后
flutter devices
flutter run
```

### iOS真机
```bash
# 需要Apple Developer账号
# 在Xcode中配置Team和签名
flutter run
```

## 发布到应用商店

### Google Play

1. 创建Google Play开发者账号
2. 应用准备
   - 更新版本号
   - 准备应用图标、截图
   - 准备隐私政策
3. 构建App Bundle
   ```bash
   flutter build appbundle --release
   ```
4. 上传到Google Play Console
5. 填写应用信息并提交审核

### App Store

1. 注册Apple Developer账号
2. 在App Store Connect创建应用
3. 更新应用元数据
4. 构建并上传
   ```bash
   # 在Xcode中: Product > Archive
   # 然后上传到App Store Connect
   ```
5. 提交审核

## 应用配置

### 应用名称和图标

#### Android
编辑 `android/app/src/main/AndroidManifest.xml`:
```xml
<application
    android:label="家庭库存"
    android:icon="@mipmap/ic_launcher">
```

替换 `android/app/src/main/res/mipmap-*` 目录下的图标文件。

#### iOS
编辑 `ios/Runner/Info.plist`:
```xml
<key>CFBundleDisplayName</key>
<string>家庭库存</string>
```

在Xcode中替换应用图标。

### 版本号

编辑 `frontend/pubspec.yaml`:
```yaml
version: 1.0.0+1
# 格式: 版本号+构建号
```

编辑 `android/app/build.gradle`:
```gradle
defaultConfig {
    versionCode 1
    versionName "1.0.0"
}
```

编辑 `ios/Runner.xcodeproj/project.pbxproj`:
```
MARKETING_VERSION = 1.0.0;
CURRENT_PROJECT_VERSION = 1;
```

### 权限配置

#### Android
已在 `android/app/src/main/AndroidManifest.xml` 中配置：
- INTERNET
- CAMERA
- READ_EXTERNAL_STORAGE
- WRITE_EXTERNAL_STORAGE
- READ_MEDIA_IMAGES

#### iOS
已在 `ios/Runner/Info.plist` 中配置：
- NSCameraUsageDescription
- NSPhotoLibraryUsageDescription
- NSPhotoLibraryAddUsageDescription

## 代码混淆（Android）

在 `android/app/build.gradle` 中启用混淆：
```gradle
android {
    buildTypes {
        release {
            minifyEnabled true
            proguardFiles getDefaultProguardFile('proguard-android.txt'), 'proguard-rules.pro'
        }
    }
}
```

创建 `android/app/proguard-rules.pro`:
```proguard
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-dontwarn io.flutter.embedding.**
```

## 性能优化

1. **减小APK大小**
   ```bash
   flutter build apk --split-per-abi
   ```

2. **启用代码混淆**
   ```bash
   flutter build apk --obfuscate --split-debug-info=./debug-info
   ```

3. **优化图片**
   - 使用WebP格式
   - 压缩图片资源

4. **延迟加载**
   - 使用懒加载组件

## 常见问题

### 构建失败
```bash
# 清理构建缓存
flutter clean
flutter pub get

# 升级依赖
flutter upgrade
flutter pub upgrade
```

### 权限问题
- Android: 检查 `AndroidManifest.xml`
- iOS: 检查 `Info.plist`

### 网络请求失败
- 检查API地址配置
- 确认网络权限
- 检查防火墙设置

### OCR识别问题
- 确认后端服务正常运行
- 检查API地址配置
- 查看网络连接

## 测试

### 单元测试
```bash
flutter test
```

### 集成测试
```bash
flutter test integration_test
```

### 性能测试
```bash
flutter drive --target=test_driver/app.dart
```

## CI/CD

### GitHub Actions示例
```yaml
name: Build and Release

on:
  push:
    tags:
      - 'v*'

jobs:
  build-android:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.16.0'
      - run: flutter pub get
      - run: flutter build apk --release
      - uses: actions/upload-artifact@v2
        with:
          name: release-apk
          path: build/app/outputs/flutter-apk/app-release.apk
```

## 支持

- Flutter官方文档: https://flutter.dev/docs
- Android开发文档: https://developer.android.com/docs
- iOS开发文档: https://developer.apple.com/documentation/