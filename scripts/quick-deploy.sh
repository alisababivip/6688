#!/bin/bash

# Quick Deployment Script for 6688casino.com
# For development and testing purposes

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}🚀 Quick Deploy for 6688casino.com${NC}"

# Build the application
echo -e "${YELLOW}📦 Building application...${NC}"
npm run build

# Stop existing containers
echo -e "${YELLOW}🛑 Stopping existing containers...${NC}"
docker-compose -f docker-compose.production.yml down --remove-orphans || true

# Build and start new containers
echo -e "${YELLOW}🔨 Building and starting containers...${NC}"
docker-compose -f docker-compose.production.yml up -d --build --build-arg NPM_CONFIG_LEGACY_PEER_DEPS=true

# Wait for services to start
echo -e "${YELLOW}⏳ Waiting for services to start...${NC}"
sleep 30

# Health check
echo -e "${YELLOW}🏥 Performing health check...${NC}"
if curl -f -k https://localhost/health >/dev/null 2>&1; then
    echo -e "${GREEN}✅ Deployment successful!${NC}"
    echo -e "${GREEN}🌐 Application is available at: https://6688casino.com${NC}"
else
    echo -e "${RED}❌ Health check failed!${NC}"
    echo -e "${YELLOW}📋 Container logs:${NC}"
    docker-compose -f docker-compose.production.yml logs --tail=50
    exit 1
fi

# Show running containers
echo -e "${YELLOW}📊 Running containers:${NC}"
docker-compose -f docker-compose.production.yml ps