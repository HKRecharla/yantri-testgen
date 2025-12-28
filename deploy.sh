#!/bin/bash

# YantriIntelli Test Generator - Production Deployment Script
# Deploy to testgen.yantriintelli.com

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_banner() {
    echo -e "${BLUE}"
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║        YantriIntelli - Test Generator Deployment          ║"
    echo "║        Deploy to: testgen.yantriintelli.com               ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

check_prerequisites() {
    echo -e "${YELLOW}Checking prerequisites...${NC}"

    if ! command -v docker &> /dev/null; then
        echo -e "${RED}Docker is not installed. Please install Docker first.${NC}"
        exit 1
    fi

    if ! command -v docker-compose &> /dev/null; then
        echo -e "${RED}Docker Compose is not installed. Please install Docker Compose first.${NC}"
        exit 1
    fi

    echo -e "${GREEN}✓ Prerequisites check passed${NC}"
}

build_application() {
    echo -e "${YELLOW}Building production containers...${NC}"

    # Stop any running containers
    docker-compose -f docker-compose.prod.yml down 2>/dev/null || true

    # Build the production image
    docker-compose -f docker-compose.prod.yml build --no-cache

    echo -e "${GREEN}✓ Application built successfully${NC}"
}

deploy_application() {
    echo -e "${YELLOW}Deploying application...${NC}"

    # Start the production container
    docker-compose -f docker-compose.prod.yml up -d

    # Wait for application to start
    echo -e "${YELLOW}Waiting for application to start...${NC}"
    sleep 10

    # Check if container is running
    if docker-compose -f docker-compose.prod.yml ps | grep -q "Up"; then
        echo -e "${GREEN}✓ Application deployed successfully${NC}"
        echo -e "${GREEN}✓ Container is running on port 8080${NC}"
    else
        echo -e "${RED}✗ Deployment failed${NC}"
        echo -e "${YELLOW}Container logs:${NC}"
        docker-compose -f docker-compose.prod.yml logs
        exit 1
    fi
}

test_deployment() {
    echo -e "${YELLOW}Testing deployment...${NC}"

    # Wait a bit more for full startup
    sleep 5

    # Test health endpoint
    if curl -f http://localhost:8080/health &>/dev/null; then
        echo -e "${GREEN}✓ Health check passed${NC}"
    else
        echo -e "${RED}✗ Health check failed${NC}"
        echo -e "${YELLOW}Checking container logs...${NC}"
        docker-compose -f docker-compose.prod.yml logs --tail=20
        exit 1
    fi

    # Test API endpoint
    if curl -f http://localhost:8080/api/health &>/dev/null; then
        echo -e "${GREEN}✓ API endpoint accessible${NC}"
    else
        echo -e "${RED}✗ API endpoint test failed${NC}"
        exit 1
    fi
}

show_deployment_info() {
    echo -e "${GREEN}"
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║                    DEPLOYMENT SUCCESSFUL                   ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"

    echo -e "${BLUE}Application Information:${NC}"
    echo "  • Local URL: http://localhost:8080"
    echo "  • Production URL: https://testgen.yantriintelli.com"
    echo "  • Health Check: http://localhost:8080/health"
    echo "  • API Health: http://localhost:8080/api/health"
    echo ""

    echo -e "${BLUE}Container Status:${NC}"
    docker-compose -f docker-compose.prod.yml ps
    echo ""

    echo -e "${YELLOW}Next Steps:${NC}"
    echo "1. Configure your reverse proxy/load balancer to route testgen.yantriintelli.com to port 8080"
    echo "2. Set up SSL certificates for HTTPS"
    echo "3. Configure DNS A record for testgen.yantriintelli.com"
    echo "4. Update firewall rules to allow traffic on port 8080"
    echo ""

    echo -e "${YELLOW}Useful Commands:${NC}"
    echo "  • View logs: docker-compose -f docker-compose.prod.yml logs -f"
    echo "  • Stop app: docker-compose -f docker-compose.prod.yml down"
    echo "  • Restart: docker-compose -f docker-compose.prod.yml restart"
    echo "  • Update: ./deploy.sh"
}

main() {
    print_banner
    check_prerequisites
    build_application
    deploy_application
    test_deployment
    show_deployment_info
}

# Handle script arguments
case "${1:-deploy}" in
    deploy)
        main
        ;;
    stop)
        echo -e "${YELLOW}Stopping application...${NC}"
        docker-compose -f docker-compose.prod.yml down
        echo -e "${GREEN}✓ Application stopped${NC}"
        ;;
    restart)
        echo -e "${YELLOW}Restarting application...${NC}"
        docker-compose -f docker-compose.prod.yml restart
        echo -e "${GREEN}✓ Application restarted${NC}"
        ;;
    logs)
        echo -e "${YELLOW}Showing application logs...${NC}"
        docker-compose -f docker-compose.prod.yml logs -f
        ;;
    status)
        echo -e "${YELLOW}Application Status:${NC}"
        docker-compose -f docker-compose.prod.yml ps
        ;;
    *)
        echo "Usage: $0 {deploy|stop|restart|logs|status}"
        echo ""
        echo "Commands:"
        echo "  deploy  - Build and deploy the application (default)"
        echo "  stop    - Stop the running application"
        echo "  restart - Restart the application"
        echo "  logs    - Show application logs"
        echo "  status  - Show container status"
        exit 1
        ;;
esac