# 6688casino.com - Casino Platform

Một ứng dụng casino trực tuyến được xây dựng với Next.js, TypeScript, và Tailwind CSS.

## 🚀 Quick Start

### Development
```bash
npm install
npm run dev
```

### Production Deployment

#### Automated Deployment (Recommended)
```bash
git push origin main  # Triggers automatic deployment via GitHub Actions
```

#### Manual Deployment
```bash
npm run deploy:prod     # Full production deployment
npm run deploy:quick    # Quick deployment for testing
npm run deploy:status   # Check deployment status
npm run deploy:logs     # View deployment logs
npm run deploy:restart  # Restart services
npm run deploy:backup   # Create backup
```

## 🌐 Live URLs

- **Production**: https://6688casino.com
- **Monitoring**: https://6688casino.com:3001 (admin/admin123)
- **Traefik Dashboard**: https://traefik.6688casino.com:8080

## 📚 Documentation

- [Complete Deployment Guide](./DEPLOYMENT.md)
- [Environment Configuration](./.env.production)
- [Docker Configuration](./docker-compose.production.yml)
- [Nginx Configuration](./nginx/nginx.production.conf)

## 🔧 Technology Stack

- **Frontend**: Next.js 14, React 18, TypeScript
- **Styling**: Tailwind CSS, SCSS
- **State Management**: Redux Toolkit
- **Authentication**: OAuth (Google), Telegram
- **Payments**: Stripe
- **Real-time**: Socket.io, WebSocket
- **Deployment**: Docker, Nginx, GitHub Actions
- **Monitoring**: Prometheus, Grafana, Lighthouse CI

## 🏗️ Architecture

```
Frontend (Next.js) → Nginx → Docker → Server
                 ↓
            Redis Cache
                 ↓
            Monitoring Stack
```

## 📋 Features

- 🎰 Casino games integration
- 💳 Payment processing (Stripe)
- 🔐 Multi-factor authentication
- 📱 Responsive design
- 🌐 Multi-language support
- 📊 Real-time analytics
- 🛡️ Security headers & SSL
- 📈 Performance monitoring

## 🚨 Support

For technical support:
- **Documentation**: [DEPLOYMENT.md](./DEPLOYMENT.md)
- **Issues**: GitHub Issues
- **Emergency**: emergency@6688casino.com

---

**Version**: 1.0  
**Last Updated**: $(date)  
**Maintainer**: Casino Development Team
