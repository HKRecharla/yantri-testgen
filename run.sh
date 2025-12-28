#!/bin/bash

# YantriIntelli API Test Case Generator - Local Development Script
# Usage: ./run.sh [dev|prod|stop]

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_banner() {
    echo -e "${BLUE}"
    echo "╔═══════════════════════════════════════════════════════════╗"
    echo "║     YantriIntelli - API Test Case Generator               ║"
    echo "║     https://testgen.yantriintelli.com                     ║"
    echo "╚═══════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

check_env() {
    if [ ! -f .env ]; then
        echo -e "${YELLOW}⚠ .env file not found. Creating from template...${NC}"
        cp .env.example .env
        echo -e "${GREEN}✓ Environment file created. Using framework-based test generation.${NC}"
    fi

    source .env
    echo -e "${GREEN}✓ Framework-based test generation ready (no API key required)${NC}"
}

run_dev() {
    echo -e "${GREEN}Starting development servers...${NC}"
    
    # Check if Python virtual environment exists
    if [ ! -d "venv" ]; then
        echo -e "${YELLOW}Creating Python virtual environment...${NC}"
        python3 -m venv venv
    fi
    
    source venv/bin/activate
    pip install -q -r backend/requirements.txt
    
    echo -e "${GREEN}Starting backend server on http://localhost:5001${NC}"
    cd backend
    python server.py &
    BACKEND_PID=$!
    cd ..
    
    echo -e "${GREEN}Starting frontend server on http://localhost:8000${NC}"
    cd frontend
    python3 -m http.server 8000 &
    FRONTEND_PID=$!
    cd ..
    
    echo ""
    echo -e "${GREEN}✓ Servers started successfully!${NC}"
    echo -e "  Backend:  ${BLUE}http://localhost:5001${NC}"
    echo -e "  Frontend: ${BLUE}http://localhost:8000${NC}"
    echo ""
    echo -e "${YELLOW}Press Ctrl+C to stop all servers${NC}"
    
    trap "kill $BACKEND_PID $FRONTEND_PID 2>/dev/null" EXIT
    wait
}

run_docker_dev() {
    echo -e "${GREEN}Starting development with Docker...${NC}"
    docker-compose --profile dev up --build
}

run_docker_prod() {
    echo -e "${GREEN}Starting production with Docker...${NC}"
    docker-compose --profile prod up -d --build
    echo ""
    echo -e "${GREEN}✓ Production server started!${NC}"
    echo -e "  Application: ${BLUE}http://localhost${NC}"
    echo ""
}

stop_docker() {
    echo -e "${YELLOW}Stopping all containers...${NC}"
    docker-compose --profile dev --profile prod down
    echo -e "${GREEN}✓ All containers stopped${NC}"
}

print_banner
check_env

case "${1:-dev}" in
    dev)
        run_dev
        ;;
    docker-dev)
        run_docker_dev
        ;;
    prod|docker-prod)
        run_docker_prod
        ;;
    stop)
        stop_docker
        ;;
    *)
        echo "Usage: $0 [dev|docker-dev|prod|stop]"
        echo ""
        echo "  dev         - Run locally with Python"
        echo "  docker-dev  - Run with Docker (development)"
        echo "  prod        - Run with Docker (production)"
        echo "  stop        - Stop all Docker containers"
        exit 1
        ;;
esac
