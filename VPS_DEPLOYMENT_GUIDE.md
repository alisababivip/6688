# VPS Deployment Guide - 6688casino.com

## 🚀 Tự động Deploy lên Ubuntu VPS với npm/pnpm

### ✨ Tính năng

- ✅ Tự động phát hiện npm/pnpm
- ✅ Build ứng dụng locally với dependency fixes
- ✅ Upload và deploy lên VPS Ubuntu
- ✅ Cấu hình nginx với SSL (Let's Encrypt)
- ✅ PM2 process management với clustering
- ✅ Health checks và monitoring
- ✅ Backup và rollback tự động
- ✅ Security headers và firewall

### 📋 Yêu cầu

**Local Machine:**
- Node.js 18+ với npm hoặc pnpm
- SSH client và rsync
- Quyền truy cập SSH vào VPS

**VPS Ubuntu:**
- Ubuntu 20.04+ 
- Minimum 2GB RAM, 2 CPU cores
- Domain 6688casino.com đã point về VPS
- Root access hoặc sudo privileges

## 🚀 Quick Start

### Bước 1: Cấu hình VPS IP

```bash
# Sửa file deploy-vps.sh, dòng VPS_HOST
VPS_HOST="YOUR_VPS_IP_HERE"
```

Hoặc script sẽ hỏi IP khi chạy lần đầu.

### Bước 2: Setup VPS Environment (chỉ chạy 1 lần)

```bash
npm run deploy:setup
# hoặc
./deploy-vps.sh setup
```

Lệnh này sẽ:
- ✅ Cài đặt Node.js 18
- ✅ Cài đặt PM2, nginx, certbot
- ✅ Cấu hình firewall
- ✅ Tạo thư mục ứng dụng

### Bước 3: Deploy Application

```bash
npm run deploy:vps
# hoặc
./deploy-vps.sh
```

Quá trình deploy:
1. 📦 Build ứng dụng locally (npm/pnpm tự động)
2. 📤 Upload files lên VPS
3. 🔧 Cấu hình nginx
4. 🔒 Setup SSL với Let's Encrypt
5. 🏃 Start với PM2
6. 🏥 Health check

### Bước 4: Kiểm tra

```bash
# Health check
./deploy-vps.sh health

# Hoặc truy cập trực tiếp
curl https://6688casino.com/health
```

## 📊 Quản lý sau khi deploy

### PM2 Commands

```bash
# SSH vào VPS
ssh root@YOUR_VPS_IP

# Kiểm tra status
pm2 status

# Xem logs
pm2 logs 6688casino-app

# Restart application
pm2 restart 6688casino-app

# Stop application  
pm2 stop 6688casino-app

# Monitor real-time
pm2 monit
```

### Nginx Commands

```bash
# Kiểm tra nginx status
systemctl status nginx

# Reload nginx config
systemctl reload nginx

# Test nginx config
nginx -t

# Xem logs
tail -f /var/log/nginx/6688casino.access.log
tail -f /var/log/nginx/6688casino.error.log
```

### SSL Certificate Management

```bash
# Renew SSL certificate
certbot renew

# Check certificate status
certbot certificates

# Force renew
certbot renew --force-renewal
```

## 🔧 Cấu trúc Files

```
/var/www/6688casino/          # Application directory
├── out/                      # Static build files
├── package.json              # Package info
├── server.js                 # Express server
├── ecosystem.config.js       # PM2 configuration
└── nginx/
    └── nginx.vps.conf        # Nginx configuration

/etc/nginx/sites-available/   # Nginx sites
└── 6688casino.com           # Domain config

/var/log/6688casino/         # Application logs
├── access.log
├── error.log
└── combined.log

/opt/backups/6688casino/     # Backup directory
└── backup-YYYYMMDD-HHMMSS/
```

## 🛠️ Troubleshooting

### 1. Build Errors

```bash
# Local dependency issues
rm -rf node_modules package-lock.json
npm install --legacy-peer-deps

# Hoặc với pnpm
rm -rf node_modules pnpm-lock.yaml
pnpm install --shamefully-hoist
```

### 2. SSH Connection Issues

```bash
# Test SSH connection
ssh root@YOUR_VPS_IP

# Copy SSH key
ssh-copy-id root@YOUR_VPS_IP

# Debug SSH
ssh -v root@YOUR_VPS_IP
```

### 3. Domain/DNS Issues

```bash
# Check domain pointing
nslookup 6688casino.com
dig 6688casino.com

# Test from different locations
curl -I http://6688casino.com
```

### 4. SSL Certificate Issues

```bash
# Check SSL status
openssl s_client -connect 6688casino.com:443

# Manual SSL setup
certbot --nginx -d 6688casino.com -d www.6688casino.com

# Debug certbot
certbot --nginx -d 6688casino.com --dry-run
```

### 5. Application Not Starting

```bash
# Check PM2 logs
pm2 logs 6688casino-app

# Check application files
ls -la /var/www/6688casino/

# Test server directly
cd /var/www/6688casino
node server.js
```

### 6. Nginx Issues

```bash
# Test nginx config
nginx -t

# Check nginx error logs
tail -f /var/log/nginx/error.log

# Restart nginx
systemctl restart nginx
```

## 🔄 Update Deployment

Để update ứng dụng:

```bash
# 1. Deploy version mới
npm run deploy:vps

# 2. Hoặc chỉ build và upload
./deploy-vps.sh build
./deploy-vps.sh deploy

# 3. Zero-downtime restart
ssh root@YOUR_VPS_IP 'pm2 reload 6688casino-app'
```

## 📈 Performance Optimization

### 1. PM2 Clustering

File `ecosystem.config.js` đã cấu hình:
- `instances: 'max'` - sử dụng tất cả CPU cores
- `exec_mode: 'cluster'` - cluster mode
- Memory limit và auto-restart

### 2. Nginx Caching

```nginx
# Static assets cache 1 year
location ~* \.(css|js|png|jpg|jpeg|gif|ico|svg|woff|woff2)$ {
    expires 1y;
    add_header Cache-Control "public, immutable";
}
```

### 3. Gzip Compression

Nginx đã cấu hình gzip cho:
- HTML, CSS, JS
- JSON, XML
- SVG images

## 🔒 Security Features

### 1. Firewall (UFW)

```bash
# Chỉ cho phép SSH, HTTP, HTTPS
ufw allow ssh
ufw allow 80/tcp
ufw allow 443/tcp
ufw enable
```

### 2. Security Headers

```nginx
add_header Strict-Transport-Security "max-age=63072000" always;
add_header X-Frame-Options SAMEORIGIN;
add_header X-Content-Type-Options nosniff;
add_header X-XSS-Protection "1; mode=block";
```

### 3. Rate Limiting

```nginx
limit_req_zone $binary_remote_addr zone=api:10m rate=10r/s;
limit_req_zone $binary_remote_addr zone=general:10m rate=30r/s;
```

## 📊 Monitoring URLs

Sau khi deploy thành công:

- **Website**: https://6688casino.com
- **Health Check**: https://6688casino.com/health
- **API Info**: https://6688casino.com/api/info
- **Nginx Status**: https://6688casino.com/nginx_status (localhost only)

## 🆘 Support Commands

```bash
# View deployment help
./deploy-vps.sh --help

# Quick commands
npm run deploy:vps      # Full deployment
npm run deploy:setup    # Setup VPS only
./deploy-vps.sh build   # Build only
./deploy-vps.sh health  # Health check only

# Remote management
ssh root@YOUR_VPS_IP 'pm2 status'
ssh root@YOUR_VPS_IP 'pm2 logs 6688casino-app'
ssh root@YOUR_VPS_IP 'systemctl status nginx'
```

## 🎯 Next Steps

1. **Domain DNS**: Point 6688casino.com to your VPS IP
2. **Environment Variables**: Update `.env.production` with real values
3. **Monitoring**: Setup external monitoring (UptimeRobot, etc.)
4. **Backups**: Schedule automated backups
5. **CDN**: Consider CloudFlare for global distribution

---

**Deployment Status**: ✅ Ready for Production  
**Last Updated**: $(date)  
**Support**: tech@6688casino.com