# 部署指南

## 本地开发环境

### 1. 启动后端

```bash
cd backend

# 安装依赖
go mod download

# 复制环境变量文件
cp .env.example .env

# 编辑.env配置（可选）
vim .env

# 启动服务
go run main.go
```

### 2. 启动前端

```bash
cd frontend

# 安装依赖
flutter pub get

# 启动Web应用
flutter run -d chrome
```

或使用Flutter Web：

```bash
flutter build web
# 然后使用任何静态文件服务器托管 build/ 目录
```

## Docker部署

### 使用Docker Compose

```bash
# 启动所有服务
docker-compose up -d

# 查看日志
docker-compose logs -f

# 停止服务
docker-compose down
```

### 单独构建

#### 构建后端

```bash
cd backend
docker build -t inventory-backend .
docker run -p 8080:8080 -v $(pwd)/uploads:/root/uploads inventory-backend
```

#### 构建前端

```bash
cd frontend
flutter build web
# 将 build/ 目录部署到Nginx等Web服务器
```

## 生产环境

### 后端配置

1. 修改 `.env` 文件：
   ```env
   PORT=8080
   DATABASE_URL=postgres://user:password@host:5432/inventory
   BAIDU_OCR_API_KEY=your_key
   BAIDU_OCR_SECRET_KEY=your_secret
   ```

2. 使用进程管理器（如systemd）：
   ```ini
   [Unit]
   Description=Home Inventory Backend
   After=network.target

   [Service]
   User=www-data
   WorkingDirectory=/path/to/backend
   ExecStart=/path/to/backend/main
   Restart=always

   [Install]
   WantedBy=multi-user.target
   ```

### 前端配置

1. 构建生产版本：
   ```bash
   cd frontend
   flutter build web --release
   ```

2. 使用Nginx托管：
   ```nginx
   server {
       listen 80;
       server_name your-domain.com;

       root /path/to/frontend/build;
       index index.html;

       location / {
           try_files $uri $uri/ /index.html;
       }

       # API代理
       location /api {
           proxy_pass http://localhost:8080;
           proxy_set_header Host $host;
           proxy_set_header X-Real-IP $remote_addr;
       }

       location /uploads {
           proxy_pass http://localhost:8080;
       }
   }
   ```

## OCR配置

### 使用百度OCR（推荐）

1. 注册百度智能云账号
2. 创建OCR应用获取API Key和Secret Key
3. 配置到后端 `.env` 文件

### 使用Tesseract（开源）

```bash
# Ubuntu/Debian
sudo apt-get install tesseract-ocr tesseract-ocr-chi-sim

# Alpine
apk add tesseract-ocr tesseract-ocr-data-chi-sim
```

## 数据库迁移

### SQLite -> PostgreSQL

1. 导出SQLite数据：
   ```bash
   sqlite3 inventory.db .dump > backup.sql
   ```

2. 导入PostgreSQL：
   ```bash
   psql -U postgres -d inventory -f backup.sql
   ```

## 常见问题

### 跨域问题

确保后端配置了CORS：
```go
app.Use(cors.New(cors.Config{
    AllowOrigins: "*", // 生产环境应设置具体域名
    AllowHeaders: "Origin, Content-Type, Accept, Authorization",
    AllowMethods: "GET, POST, PUT, DELETE, OPTIONS",
}))
```

### 文件上传大小限制

调整Nginx配置：
```nginx
client_max_body_size 10M;
```

### OCR识别不准确

- 确保图片清晰度足够
- 使用百度OCR获得更好的识别效果
- 调整图片预处理参数

## 性能优化

1. **数据库索引**：为常用查询字段添加索引
2. **缓存**：使用Redis缓存热点数据
3. **CDN**：使用CDN托管静态资源
4. **压缩**：启用Gzip压缩

## 安全建议

1. 修改默认数据库密码
2. 使用HTTPS
3. 配置防火墙规则
4. 定期备份数据
5. 限制API请求频率

## 监控

建议使用以下工具监控服务状态：
- Prometheus + Grafana
- Sentry（错误追踪）
- Log聚合工具（ELK/Loki）