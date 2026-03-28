# 家庭库存管理系统

Flutter移动应用，支持订单截图识别和导入。适用于iOS和Android平台。

## 📱 功能特性

✅ **库存管理**
- 商品增删改查
- 分类管理（10个默认分类）
- 搜索功能
- 数量、价格、有效期、品牌等详细字段

✅ **订单截图识别**
- 支持淘宝、京东、拼多多订单截图
- 支持超市小票识别
- 拍照或相册选择
- 自动识别订单号、商品列表、金额

✅ **订单管理**
- 查看所有识别的订单
- 编辑、删除订单
- 一键确认并更新库存

✅ **移动端优化**
- Material Design 3设计
- 滑动操作（编辑/删除）
- 下拉刷新
- 底部导航栏
- 离线缓存
- 权限管理

## 🛠 技术栈

**前端**
- Flutter 3.x
- Dart 3.x
- Riverpod (状态管理)
- Go Router (路由)
- Image Picker (图片选择)
- Permission Handler (权限管理)
- Hive (本地存储)

**后端**
- Go 1.21
- Fiber框架
- SQLite / PostgreSQL
- Tesseract / 百度OCR

## 📦 快速开始

### 前置要求

- Flutter SDK 3.x
- Dart 3.x
- Android Studio (Android开发)
- Xcode (iOS开发，仅macOS)

### 安装依赖

```bash
cd frontend
flutter pub get
```

### 运行应用

#### Android
```bash
# 连接设备或启动模拟器
flutter devices

# 运行应用
flutter run
```

#### iOS (仅macOS)
```bash
# 打开Xcode项目
open ios/Runner.xcworkspace

# 或直接运行
flutter run
```

### 构建发布版本

#### Android APK
```bash
# Debug版本
flutter build apk --debug

# Release版本
./build-android.sh
```

#### iOS
```bash
# Debug版本
flutter build ios --debug

# Release版本
./build-ios.sh
```

详细构建说明请参考 [MOBILE_BUILD.md](./MOBILE_BUILD.md)

## 🚀 后端部署

### 快速启动
```bash
cd backend
go mod download
cp .env.example .env
go run main.go
```

### Docker部署
```bash
docker-compose up -d
```

详细部署说明请参考 [DEPLOYMENT.md](./DEPLOYMENT.md)

## 📸 OCR配置

### 百度OCR（推荐）
1. 注册百度智能云账号
2. 创建OCR应用
3. 获取API Key和Secret Key
4. 配置到 `backend/.env`

### Tesseract（开源）
```bash
# Ubuntu/Debian
sudo apt-get install tesseract-ocr tesseract-ocr-chi-sim

# macOS
brew install tesseract tesseract-lang

# Alpine
apk add tesseract-ocr tesseract-ocr-data-chi-sim
```

## 📱 应用截图

- 📋 库存列表 - 分类筛选、搜索、滑动操作
- 📷 扫描识别 - 拍照/相册选择，智能识别
- 📊 订单管理 - 查看订单、导入库存
- ⚙️ 设置 - API配置、应用信息

## 🔧 配置说明

### API地址配置

在应用的"设置"页面配置后端API地址：

**开发环境:**
```
http://localhost:8080
```

**生产环境:**
```
https://your-domain.com
```

### 权限说明

应用需要以下权限：
- **相机权限** - 拍摄订单截图
- **存储权限** - 保存和选择图片
- **网络权限** - 与后端API通信

权限已在 `AndroidManifest.xml` 和 `Info.plist` 中配置。

## 📦 项目结构

```
home-inventory/
├── frontend/              # Flutter应用
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app/          # 应用配置
│   │   ├── models/       # 数据模型
│   │   ├── screens/      # 页面
│   │   ├── services/     # 服务层
│   │   └── widgets/      # 组件
│   ├── android/          # Android配置
│   ├── ios/              # iOS配置
│   └── pubspec.yaml
├── backend/              # Go后端
│   ├── main.go
│   ├── database.go
│   ├── routes.go
│   ├── ocr/              # OCR模块
│   └── Dockerfile
├── build-android.sh      # Android构建脚本
├── build-ios.sh          # iOS构建脚本
├── docker-compose.yml
├── DEPLOYMENT.md
├── MOBILE_BUILD.md
└── README.md
```

## 🎯 路线图

- [ ] 数据备份与恢复
- [ ] 统计报表
- [ ] 多用户支持
- [ ] 云同步
- [ ] 条形码/二维码扫描
- [ ] 库存预警
- [ ] 购物清单生成
- [ ] 分享功能

## 🤝 贡献

欢迎提交Issue和Pull Request！

## 📄 许可证

MIT License

## 📞 支持

- Flutter文档: https://flutter.dev/docs
- 问题反馈: 创建Issue
- 技术支持: 联系开发者

---

**用Flutter构建，用Go驱动，让家庭库存管理更简单！** 📱✨