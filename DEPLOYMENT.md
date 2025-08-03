# Production Deployment Guide - 6688casino.com

## Overview

This guide covers the complete deployment process for the 6688casino.com Next.js application using Docker, Nginx, and automated CI/CD with GitHub Actions.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Server Setup](#server-setup)
3. [Environment Configuration](#environment-configuration)
4. [Deployment Methods](#deployment-methods)
5. [SSL Certificate Setup](#ssl-certificate-setup)
6. [Monitoring and Maintenance](#monitoring-and-maintenance)
7. [Troubleshooting](#troubleshooting)

## Prerequisites

### System Requirements

- Ubuntu 20.04+ or similar Linux distribution
- Minimum 4GB RAM, 2 CPU cores
- 50GB+ storage space
- Domain name (6688casino.com) pointed to server IP

### Required Software

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Install additional tools
sudo apt install git curl wget openssl nginx certbot python3-certbot-nginx -y
```

## Server Setup

### 1. Clone Repository

```bash
cd /opt
sudo git clone <your-repository-url> 6688casino
cd 6688casino
sudo chown -R $USER:$USER .
```

### 2. Directory Structure

```
/opt/6688casino/
├── .env.production          # Production environment variables
├── docker-compose.production.yml
├── Dockerfile.production
├── scripts/
│   └── deploy.sh           # Deployment automation script
├── nginx/
│   ├── nginx.conf          # Basic nginx config
│   └── nginx.production.conf # Production nginx config
├── ssl/                    # SSL certificates
├── monitoring/             # Monitoring configurations
└── logs/                   # Application logs
```

## Environment Configuration

### 1. Create Production Environment File

Copy `.env.production` and update with your actual values:

```bash
cp .env.production .env.production.local
nano .env.production.local
```

**Required Variables:**
- `API_URL`: Your backend API URL
- `STORAGE_URL`: CDN or storage URL for assets
- `SOCKET_URL`: WebSocket server URL
- `AUTHKEY`: Authentication key
- `GOOGLE_CLIENT_ID`: Google OAuth client ID
- `STRIPE_*`: Stripe payment configuration
- `TELEGRAM_BOT_*`: Telegram bot configuration

### 2. GitHub Secrets Configuration

Set up the following secrets in your GitHub repository:

**Server Access:**
- `PROD_HOST`: Production server IP address
- `PROD_USER`: SSH username
- `PROD_SSH_KEY`: SSH private key
- `PROD_SSH_PORT`: SSH port (default: 22)

**Application Configuration:**
- `API_URL`: Backend API URL
- `STORAGE_URL`: Storage/CDN URL
- `SOCKET_URL`: WebSocket URL
- `AUTHKEY`: Authentication key
- `GOOGLE_CLIENT_ID`: Google OAuth client ID
- `STRIPE_PUBLISHABLE_KEY`: Stripe publishable key
- `STRIPE_SECRET_KEY`: Stripe secret key
- `STRIPE_WEBHOOK_SECRET`: Stripe webhook secret
- `TELEGRAM_BOT_ID`: Telegram bot ID
- `TELEGRAM_BOT_NAME`: Telegram bot name
- `EXCHANGE_RATE_KEY`: Exchange rate API key
- `STREAM_CHAT_API_KEY`: Stream chat API key
- `STREAM_CHAT_API_SECRET`: Stream chat API secret
- `WALLET_CONNECT_PROJECT`: WalletConnect project ID
- `GOOGLE_ANALYTICS_ID`: Google Analytics ID

**Optional:**
- `SLACK_WEBHOOK`: Slack notification webhook
- `DEPLOYMENT_URL`: Custom deployment package URL

## Deployment Methods

### Method 1: Automated Deployment (Recommended)

Push to main branch triggers automatic deployment:

```bash
git add .
git commit -m "Deploy to production"
git push origin main
```

### Method 2: Manual Deployment

```bash
# Navigate to project directory
cd /opt/6688casino

# Run deployment script
sudo ./scripts/deploy.sh deploy
```

### Method 3: Manual Docker Commands

```bash
# Build and start services
docker-compose -f docker-compose.production.yml build --no-cache
docker-compose -f docker-compose.production.yml up -d

# Check status
docker-compose -f docker-compose.production.yml ps
```

## SSL Certificate Setup

### Option 1: Let's Encrypt (Recommended)

```bash
# Stop nginx if running
sudo systemctl stop nginx

# Install certbot
sudo apt install certbot python3-certbot-nginx

# Generate certificate
sudo certbot certonly --standalone -d 6688casino.com -d www.6688casino.com

# Copy certificates to Docker volume
sudo cp /etc/letsencrypt/live/6688casino.com/fullchain.pem /opt/6688casino/ssl/6688casino.com.crt
sudo cp /etc/letsencrypt/live/6688casino.com/privkey.pem /opt/6688casino/ssl/6688casino.com.key

# Set proper permissions
sudo chown -R 1001:1001 /opt/6688casino/ssl/
```

### Option 2: Self-Signed Certificate (Development)

```bash
# Create self-signed certificate
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /opt/6688casino/ssl/6688casino.com.key \
    -out /opt/6688casino/ssl/6688casino.com.crt \
    -subj "/C=US/ST=State/L=City/O=Organization/OU=OrgUnit/CN=6688casino.com"
```

### Certificate Renewal

Add to crontab for automatic renewal:

```bash
sudo crontab -e

# Add this line for monthly renewal
0 0 1 * * /usr/bin/certbot renew --quiet && /opt/6688casino/scripts/deploy.sh restart
```

## Monitoring and Maintenance

### Health Checks

```bash
# Check application health
curl -k https://6688casino.com/health

# Check service status
sudo ./scripts/deploy.sh status

# View logs
sudo ./scripts/deploy.sh logs
```

### Monitoring URLs

- **Application**: https://6688casino.com
- **Traefik Dashboard**: https://traefik.6688casino.com:8080
- **Grafana Dashboard**: https://6688casino.com:3001 (admin/admin123)
- **Prometheus**: https://6688casino.com:9090

### Backup and Restore

```bash
# Create backup
sudo ./scripts/deploy.sh backup

# View backups
ls -la /opt/backups/6688casino/

# Restore from backup (manual process)
cd /opt/6688casino
sudo docker-compose -f docker-compose.production.yml down
sudo tar -xzf /opt/backups/6688casino/backup-YYYYMMDD-HHMMSS.tar.gz
sudo ./scripts/deploy.sh deploy
```

### Log Management

```bash
# Application logs
docker-compose -f docker-compose.production.yml logs -f app

# Nginx logs
docker-compose -f docker-compose.production.yml logs -f nginx

# System logs
sudo tail -f /var/log/6688casino-deploy.log

# Log rotation setup
sudo logrotate -d /etc/logrotate.d/6688casino
```

## Troubleshooting

### Common Issues

**1. Container Won't Start**
```bash
# Check container logs
docker-compose -f docker-compose.production.yml logs app

# Check system resources
df -h
free -m
docker system df
```

**2. SSL Certificate Issues**
```bash
# Verify certificate
openssl x509 -in /opt/6688casino/ssl/6688casino.com.crt -text -noout

# Test SSL connection
openssl s_client -connect 6688casino.com:443 -servername 6688casino.com
```

**3. Application Not Accessible**
```bash
# Check nginx configuration
docker-compose -f docker-compose.production.yml exec app nginx -t

# Check port binding
sudo netstat -tlnp | grep :443
sudo netstat -tlnp | grep :80
```

**4. Performance Issues**
```bash
# Check resource usage
docker stats

# Check application performance
curl -w "@curl-format.txt" -o /dev/null -s https://6688casino.com/
```

### Emergency Procedures

**Rollback Deployment:**
```bash
cd /opt/6688casino
sudo docker-compose -f docker-compose.production.yml down
sudo tar -xzf backup-YYYYMMDD-HHMMSS.tar.gz
sudo ./scripts/deploy.sh deploy
```

**Scale Services:**
```bash
# Scale application containers
docker-compose -f docker-compose.production.yml up -d --scale app=3
```

**Emergency Maintenance Mode:**
```bash
# Enable maintenance mode
sudo docker-compose -f docker-compose.production.yml stop app
echo "Site under maintenance" | sudo tee /opt/6688casino/maintenance.html
```

## Security Best Practices

1. **Firewall Configuration**
```bash
sudo ufw allow ssh
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
```

2. **Regular Updates**
```bash
# Update system packages
sudo apt update && sudo apt upgrade -y

# Update Docker images
docker-compose -f docker-compose.production.yml pull
docker-compose -f docker-compose.production.yml up -d
```

3. **Security Monitoring**
- Monitor application logs for suspicious activity
- Set up alerts for failed login attempts
- Regularly review SSL certificate expiration
- Monitor resource usage for DDoS attacks

## Support and Maintenance

For ongoing support and maintenance:

1. Monitor GitHub Actions for deployment status
2. Set up Slack notifications for alerts
3. Regular security updates and patches
4. Performance monitoring with Lighthouse CI
5. Database backups (if applicable)

## Contact Information

- **Technical Team**: tech@6688casino.com
- **Emergency Contact**: emergency@6688casino.com
- **Documentation**: This file and inline code comments

---

*Last updated: $(date)*
*Version: 1.0*