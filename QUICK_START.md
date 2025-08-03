# Quick Start - Deploy 6688casino.com

## ✅ Problem Fixed!

Vấn đề dependency conflict đã được giải quyết:
- ✅ Cập nhật TypeScript ESLint về phiên bản tương thích
- ✅ Tạo lại package-lock.json với `--legacy-peer-deps`
- ✅ Cập nhật tất cả Dockerfile để sử dụng `npm ci --legacy-peer-deps`
- ✅ Build thành công

## 🚀 Deploy ngay

### Bước 1: Sử dụng Dockerfile mới
Dockerfile đã được sửa: `Dockerfile.simple` 
```bash
# Docker compose sẽ tự động sử dụng Dockerfile.simple
docker-compose -f docker-compose.production.yml up -d --build
```

### Bước 2: Hoặc sử dụng script tự động
```bash
# Deploy đầy đủ
npm run deploy:prod

# Deploy nhanh cho test
npm run deploy:quick
```

### Bước 3: Kiểm tra deployment
```bash
# Kiểm tra status
npm run deploy:status

# Xem logs
npm run deploy:logs

# Restart nếu cần
npm run deploy:restart
```

## 🔧 Các thay đổi chính

### 1. Package.json
```json
{
  "@typescript-eslint/eslint-plugin": "^5.62.0",
  "@typescript-eslint/parser": "^5.62.0"
}
```

### 2. Dockerfile.simple (Mới)
- Multi-stage build tối ưu
- Sử dụng `npm ci --legacy-peer-deps`
- Nginx với Alpine Linux
- Health checks và security

### 3. Scripts NPM mới
```json
{
  "deploy:prod": "./scripts/deploy.sh deploy",
  "deploy:quick": "./scripts/quick-deploy.sh",
  "deploy:backup": "./scripts/deploy.sh backup",
  "deploy:status": "./scripts/deploy.sh status",
  "deploy:logs": "./scripts/deploy.sh logs",
  "deploy:restart": "./scripts/deploy.sh restart"
}
```

## 📋 Checklist trước khi deploy

- [x] Dependencies đã được sửa
- [x] Build thành công locally
- [x] Dockerfile.simple đã sẵn sàng
- [x] Scripts deployment đã được tạo
- [ ] Cập nhật .env.production với giá trị thực
- [ ] Setup domain 6688casino.com point to server
- [ ] Cấu hình GitHub Secrets
- [ ] Setup SSL certificates

## 🌐 URLs sau khi deploy

- **Website**: https://6688casino.com
- **Health check**: https://6688casino.com/health
- **Monitoring**: https://6688casino.com:3001
- **Traefik**: https://traefik.6688casino.com:8080

## 🚨 Lỗi thường gặp và cách xử lý

### 1. Nếu vẫn gặp dependency conflict:
```bash
rm -rf node_modules package-lock.json
npm install --legacy-peer-deps
```

### 2. Nếu Docker build fail:
```bash
# Sử dụng Dockerfile.simple thay vì Dockerfile cũ
docker build -f Dockerfile.simple -t 6688casino:latest .
```

### 3. Nếu cần debug:
```bash
# Xem logs chi tiết
docker-compose -f docker-compose.production.yml logs -f app
```

## 📞 Support

- **Documentation**: [DEPLOYMENT.md](./DEPLOYMENT.md)
- **GitHub Issues**: For technical problems
- **Email**: tech@6688casino.com

---

**Trạng thái**: ✅ Ready to deploy
**Lần cập nhật cuối**: $(date)
**Build status**: ✅ Successful