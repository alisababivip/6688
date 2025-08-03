#!/bin/bash

# Automated Deployment Script for 6688casino.com to Ubuntu VPS
# Author: Casino Team
# Version: 2.0

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m'

# Configuration
DOMAIN="6688casino.com"
APP_NAME="6688casino"
VPS_USER="root"
VPS_HOST=""
VPS_PORT="22"
DEPLOY_PATH="/var/www/6688casino"
PM2_APP_NAME="6688casino-app"
BACKUP_DIR="/opt/backups/6688casino"

# Package manager detection
if command -v pnpm >/dev/null 2>&1; then
    PKG_MANAGER="pnpm"
    INSTALL_CMD="pnpm install"
    BUILD_CMD="pnpm build"
    START_CMD="pnpm start"
elif command -v npm >/dev/null 2>&1; then
    PKG_MANAGER="npm"
    INSTALL_CMD="npm ci --legacy-peer-deps"
    BUILD_CMD="npm run build"
    START_CMD="npm start"
else
    echo -e "${RED}❌ Neither npm nor pnpm found!${NC}"
    exit 1
fi

# Logging function
log() {
    echo -e "${BLUE}[$(date +'%Y-%m-%d %H:%M:%S')]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
    exit 1
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

info() {
    echo -e "${PURPLE}[INFO]${NC} $1"
}

# Check if configuration is set
check_config() {
    if [ -z "$VPS_HOST" ]; then
        echo -e "${YELLOW}VPS_HOST not set. Please enter your VPS IP:${NC}"
        read -p "VPS IP: " VPS_HOST
        if [ -z "$VPS_HOST" ]; then
            error "VPS_HOST is required"
        fi
    fi
}

# Check prerequisites
check_prerequisites() {
    log "Checking prerequisites..."
    
    # Check if we have SSH access
    if ! command -v ssh >/dev/null 2>&1; then
        error "SSH client not found"
    fi
    
    # Check if we have rsync
    if ! command -v rsync >/dev/null 2>&1; then
        error "rsync not found. Please install rsync"
    fi
    
    # Check package manager
    info "Using package manager: ${PKG_MANAGER}"
    
    success "Prerequisites check passed"
}

# Setup VPS environment
setup_vps() {
    log "Setting up VPS environment..."
    
    ssh -p $VPS_PORT $VPS_USER@$VPS_HOST << 'EOF'
# Update system
apt update && apt upgrade -y

# Install Node.js 18
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
apt-get install -y nodejs

# Install PM2 globally
npm install -g pm2

# Install pnpm if not exists
if ! command -v pnpm >/dev/null 2>&1; then
    npm install -g pnpm
fi

# Install nginx
apt install -y nginx

# Install certbot for SSL
apt install -y certbot python3-certbot-nginx

# Create application directory
mkdir -p /var/www/6688casino
mkdir -p /opt/backups/6688casino

# Setup firewall
ufw allow ssh
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

echo "✅ VPS setup completed!"
EOF

    success "VPS environment setup completed"
}

# Build application locally
build_app() {
    log "Building application locally..."
    
    # Clean previous builds
    rm -rf out/ .next/
    
    # Install dependencies
    log "Installing dependencies with ${PKG_MANAGER}..."
    $INSTALL_CMD
    
    # Build application
    log "Building application..."
    $BUILD_CMD
    
    # Verify build output
    if [ ! -d "out" ]; then
        error "Build failed - 'out' directory not found"
    fi
    
    success "Application built successfully"
}

# Deploy to VPS
deploy_to_vps() {
    log "Deploying to VPS..."
    
    # Create deployment package
    log "Creating deployment package..."
    tar -czf deploy-package.tar.gz \
        out/ \
        package.json \
        .env.production \
        ecosystem.config.js \
        nginx/ \
        scripts/
    
    # Upload to VPS
    log "Uploading files to VPS..."
    scp -P $VPS_PORT deploy-package.tar.gz $VPS_USER@$VPS_HOST:/tmp/
    
    # Extract and setup on VPS
    ssh -p $VPS_PORT $VPS_USER@$VPS_HOST << EOF
# Backup current deployment
if [ -d "$DEPLOY_PATH" ]; then
    cp -r $DEPLOY_PATH $BACKUP_DIR/backup-\$(date +%Y%m%d-%H%M%S)
fi

# Extract new deployment
cd $DEPLOY_PATH
tar -xzf /tmp/deploy-package.tar.gz

# Setup nginx configuration
cp nginx/nginx.vps.conf /etc/nginx/sites-available/$DOMAIN
ln -sf /etc/nginx/sites-available/$DOMAIN /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default

# Test nginx configuration
nginx -t && systemctl reload nginx

# Setup SSL certificate
if [ ! -f "/etc/letsencrypt/live/$DOMAIN/fullchain.pem" ]; then
    certbot --nginx -d $DOMAIN -d www.$DOMAIN --non-interactive --agree-tos --email admin@$DOMAIN
fi

# Clean up
rm -f /tmp/deploy-package.tar.gz

echo "✅ Deployment completed!"
EOF

    # Clean up local package
    rm -f deploy-package.tar.gz
    
    success "Application deployed successfully"
}

# Setup PM2 for process management
setup_pm2() {
    log "Setting up PM2 process management..."
    
    ssh -p $VPS_PORT $VPS_USER@$VPS_HOST << EOF
cd $DEPLOY_PATH

# Stop existing PM2 process
pm2 stop $PM2_APP_NAME 2>/dev/null || true
pm2 delete $PM2_APP_NAME 2>/dev/null || true

# Start with PM2
pm2 start ecosystem.config.js

# Save PM2 configuration
pm2 save

# Setup PM2 startup
pm2 startup systemd -u $VPS_USER --hp /root

echo "✅ PM2 setup completed!"
EOF

    success "PM2 process management setup completed"
}

# Health check
health_check() {
    log "Performing health check..."
    
    sleep 10
    
    if curl -f -k "https://$DOMAIN/health" >/dev/null 2>&1; then
        success "✅ Health check passed - Application is running"
    else
        warning "⚠️ Health check failed - Checking HTTP..."
        if curl -f "http://$DOMAIN" >/dev/null 2>&1; then
            warning "HTTP is working but HTTPS might need time to setup"
        else
            error "❌ Application is not responding"
        fi
    fi
}

# Main deployment function
main() {
    echo -e "${GREEN}"
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║              6688casino.com Auto Deployment                 ║"
    echo "║                    VPS Ubuntu Target                        ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    
    check_config
    check_prerequisites
    
    echo -e "${YELLOW}Deployment Configuration:${NC}"
    echo "  Domain: $DOMAIN"
    echo "  VPS: $VPS_USER@$VPS_HOST:$VPS_PORT"
    echo "  Package Manager: $PKG_MANAGER"
    echo "  Deploy Path: $DEPLOY_PATH"
    echo ""
    
    read -p "Continue with deployment? (y/N): " confirm
    if [[ ! $confirm =~ ^[Yy]$ ]]; then
        log "Deployment cancelled"
        exit 0
    fi
    
    log "Starting deployment process..."
    
    build_app
    deploy_to_vps
    setup_pm2
    health_check
    
    echo -e "${GREEN}"
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                🎉 Deployment Successful! 🎉                ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    
    echo -e "${BLUE}Access your application:${NC}"
    echo "  🌐 Website: https://$DOMAIN"
    echo "  🏥 Health: https://$DOMAIN/health"
    echo ""
    echo -e "${BLUE}Useful commands:${NC}"
    echo "  📊 PM2 Status: ssh $VPS_USER@$VPS_HOST 'pm2 status'"
    echo "  📋 PM2 Logs: ssh $VPS_USER@$VPS_HOST 'pm2 logs $PM2_APP_NAME'"
    echo "  🔄 Restart: ssh $VPS_USER@$VPS_HOST 'pm2 restart $PM2_APP_NAME'"
    echo "  🛑 Stop: ssh $VPS_USER@$VPS_HOST 'pm2 stop $PM2_APP_NAME'"
}

# Handle command line arguments
case "${1:-deploy}" in
    setup)
        check_config
        setup_vps
        ;;
    build)
        build_app
        ;;
    deploy)
        main
        ;;
    health)
        health_check
        ;;
    *)
        echo "Usage: $0 {setup|build|deploy|health}"
        echo ""
        echo "Commands:"
        echo "  setup   - Setup VPS environment only"
        echo "  build   - Build application only"
        echo "  deploy  - Full deployment (default)"
        echo "  health  - Health check only"
        exit 1
        ;;
esac