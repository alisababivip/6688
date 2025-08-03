#!/bin/bash

# Production Deployment Script for 6688casino.com
# Author: Casino Team
# Version: 1.0

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
DOMAIN="6688casino.com"
APP_NAME="6688casino"
DOCKER_COMPOSE_FILE="docker-compose.production.yml"
BACKUP_DIR="/opt/backups/${APP_NAME}"
LOG_FILE="/var/log/${APP_NAME}-deploy.log"

# Functions
log() {
    echo -e "${BLUE}[$(date +'%Y-%m-%d %H:%M:%S')]${NC} $1" | tee -a "$LOG_FILE"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1" | tee -a "$LOG_FILE"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1" | tee -a "$LOG_FILE"
    exit 1
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1" | tee -a "$LOG_FILE"
}

# Check if running as root
check_root() {
    if [ "$EUID" -ne 0 ]; then
        error "Please run this script as root or with sudo"
    fi
}

# Check dependencies
check_dependencies() {
    log "Checking dependencies..."
    
    command -v docker >/dev/null 2>&1 || error "Docker is not installed"
    command -v docker-compose >/dev/null 2>&1 || error "Docker Compose is not installed"
    command -v git >/dev/null 2>&1 || error "Git is not installed"
    
    success "All dependencies are installed"
}

# Create necessary directories
create_directories() {
    log "Creating necessary directories..."
    
    mkdir -p "$BACKUP_DIR"
    mkdir -p "/etc/nginx/ssl"
    mkdir -p "/var/www/certbot"
    mkdir -p "/opt/${APP_NAME}/logs"
    mkdir -p "/opt/${APP_NAME}/ssl"
    
    success "Directories created"
}

# Backup existing deployment
backup_current() {
    log "Creating backup of current deployment..."
    
    BACKUP_NAME="${APP_NAME}-backup-$(date +%Y%m%d-%H%M%S)"
    
    if [ -f "$DOCKER_COMPOSE_FILE" ]; then
        docker-compose -f "$DOCKER_COMPOSE_FILE" down --remove-orphans || warning "No existing containers to stop"
        
        # Backup volumes
        docker run --rm -v ${APP_NAME}_redis-data:/data -v "$BACKUP_DIR":/backup alpine tar czf "/backup/${BACKUP_NAME}-redis.tar.gz" -C /data .
        
        success "Backup created: $BACKUP_NAME"
    else
        warning "No existing deployment found"
    fi
}

# Pull latest code
pull_code() {
    log "Pulling latest code..."
    
    if [ -d ".git" ]; then
        git fetch origin
        git reset --hard origin/main
        success "Code updated to latest version"
    else
        error "Not a git repository. Please ensure you're in the project directory"
    fi
}

# Build and deploy
build_and_deploy() {
    log "Building and deploying application..."
    
    # Copy environment file
    if [ ! -f ".env.production" ]; then
        error ".env.production file not found. Please create it with proper configuration"
    fi
    
    # Build and start services with legacy peer deps
    docker-compose -f "$DOCKER_COMPOSE_FILE" build --no-cache --build-arg NPM_CONFIG_LEGACY_PEER_DEPS=true
    docker-compose -f "$DOCKER_COMPOSE_FILE" up -d
    
    success "Application deployed successfully"
}

# Setup SSL certificates
setup_ssl() {
    log "Setting up SSL certificates..."
    
    # Create self-signed certificate if Let's Encrypt is not available
    if [ ! -f "/etc/nginx/ssl/${DOMAIN}.crt" ]; then
        warning "SSL certificate not found. Creating self-signed certificate..."
        
        openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
            -keyout "/etc/nginx/ssl/${DOMAIN}.key" \
            -out "/etc/nginx/ssl/${DOMAIN}.crt" \
            -subj "/C=US/ST=State/L=City/O=Organization/OU=OrgUnit/CN=${DOMAIN}"
        
        success "Self-signed SSL certificate created"
    else
        success "SSL certificate already exists"
    fi
}

# Health check
health_check() {
    log "Performing health check..."
    
    # Wait for services to start
    sleep 30
    
    # Check if application is responding
    if curl -f -k "https://localhost/health" >/dev/null 2>&1; then
        success "Application is healthy"
    else
        error "Application health check failed"
    fi
}

# Setup monitoring
setup_monitoring() {
    log "Setting up monitoring..."
    
    # Create Prometheus configuration
    cat > monitoring/prometheus.yml << EOF
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: 'nginx'
    static_configs:
      - targets: ['app:80']
  
  - job_name: 'redis'
    static_configs:
      - targets: ['redis:6379']
EOF

    success "Monitoring configuration created"
}

# Cleanup old images and containers
cleanup() {
    log "Cleaning up old Docker images and containers..."
    
    docker system prune -f
    docker image prune -f
    
    success "Cleanup completed"
}

# Main deployment function
main() {
    log "Starting deployment for ${DOMAIN}"
    
    check_root
    check_dependencies
    create_directories
    backup_current
    pull_code
    setup_ssl
    setup_monitoring
    build_and_deploy
    health_check
    cleanup
    
    success "Deployment completed successfully!"
    log "Application is now available at: https://${DOMAIN}"
    log "Monitoring dashboard: https://${DOMAIN}:3001 (admin/admin123)"
    log "Traefik dashboard: https://traefik.${DOMAIN}:8080"
}

# Help function
show_help() {
    echo "Usage: $0 [OPTION]"
    echo ""
    echo "Options:"
    echo "  deploy    Full deployment (default)"
    echo "  backup    Backup current deployment only"
    echo "  restart   Restart services"
    echo "  logs      Show application logs"
    echo "  status    Show service status"
    echo "  help      Show this help message"
    echo ""
}

# Handle command line arguments
case "${1:-deploy}" in
    deploy)
        main
        ;;
    backup)
        backup_current
        ;;
    restart)
        log "Restarting services..."
        docker-compose -f "$DOCKER_COMPOSE_FILE" restart
        success "Services restarted"
        ;;
    logs)
        docker-compose -f "$DOCKER_COMPOSE_FILE" logs -f
        ;;
    status)
        docker-compose -f "$DOCKER_COMPOSE_FILE" ps
        ;;
    help)
        show_help
        ;;
    *)
        error "Unknown option: $1. Use 'help' for available options."
        ;;
esac