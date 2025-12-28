#!/bin/bash

# YantriIntelli Test Generator - Simple Production Deployment
# No Docker required - Direct deployment to hosting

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
    echo "║        YantriIntelli - Simple Deployment                  ║"
    echo "║        No Docker Required - Direct Hosting                ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

check_python() {
    echo -e "${YELLOW}Checking Python installation...${NC}"

    if command -v python3 &> /dev/null; then
        PYTHON_CMD=python3
        echo -e "${GREEN}✓ Python 3 found: $(python3 --version)${NC}"
    elif command -v python &> /dev/null; then
        PYTHON_VERSION=$(python --version 2>&1)
        if [[ $PYTHON_VERSION == *"Python 3"* ]]; then
            PYTHON_CMD=python
            echo -e "${GREEN}✓ Python 3 found: $PYTHON_VERSION${NC}"
        else
            echo -e "${RED}✗ Python 3 is required. Found: $PYTHON_VERSION${NC}"
            exit 1
        fi
    else
        echo -e "${RED}✗ Python is not installed${NC}"
        exit 1
    fi
}

setup_virtual_environment() {
    echo -e "${YELLOW}Setting up virtual environment...${NC}"

    # Create virtual environment if it doesn't exist
    if [ ! -d \"venv\" ]; then
        echo -e "${YELLOW}Creating virtual environment...${NC}"
        $PYTHON_CMD -m venv venv
    fi

    # Activate virtual environment
    source venv/bin/activate

    # Upgrade pip
    pip install --upgrade pip

    # Install dependencies
    echo -e "${YELLOW}Installing dependencies...${NC}"
    pip install -r backend/requirements.txt

    echo -e "${GREEN}✓ Virtual environment ready${NC}"
}

setup_production_config() {
    echo -e "${YELLOW}Setting up production configuration...${NC}"

    # Create production environment file
    if [ ! -f \".env\" ]; then
        cp .env.production .env
        echo -e "${GREEN}✓ Environment file created${NC}"
    else
        echo -e "${YELLOW}⚠ .env file already exists, skipping...${NC}"
    fi

    # Set production environment
    export FLASK_ENV=production
    export PYTHONPATH=\"$(pwd)/backend\"

    echo -e "${GREEN}✓ Production configuration ready${NC}"
}

start_application() {
    echo -e "${YELLOW}Starting application...${NC}"

    # Navigate to backend directory
    cd backend

    # Start application with gunicorn (production WSGI server)
    echo -e "${GREEN}Starting production server...${NC}"
    echo -e "${BLUE}Application will be available at: http://localhost:5000${NC}"

    # Kill any existing process on port 5000
    lsof -ti:5000 | xargs kill -9 2>/dev/null || true

    # Start in background
    nohup ../venv/bin/gunicorn --bind 0.0.0.0:5000 --workers 4 --timeout 120 --daemon --pid ../app.pid server:app

    # Wait for startup
    sleep 3

    # Check if application started
    if curl -f http://localhost:5000/api/health &>/dev/null; then
        echo -e "${GREEN}✓ Application started successfully${NC}"
        echo -e "${GREEN}✓ Health check passed${NC}"
    else
        echo -e "${RED}✗ Application failed to start${NC}"
        cat nohup.out
        exit 1
    fi

    cd ..
}

setup_nginx_config() {
    echo -e "${YELLOW}Setting up Nginx configuration...${NC}"

    # Create nginx configuration for the subdomain
    cat > nginx-testgen.conf << EOF
server {
    listen 80;
    server_name testgen.yantriintelli.com;

    # Static files (frontend)
    location / {
        root $(pwd)/frontend;
        index index.html;
        try_files \$uri \$uri/ /index.html;

        # Cache static files
        location ~* \\.(js|css|png|jpg|jpeg|gif|ico|svg)\$ {
            expires 1y;
            add_header Cache-Control \"public, immutable\";
        }
    }

    # API proxy to Python backend
    location /api/ {
        proxy_pass http://127.0.0.1:5000/api/;
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_connect_timeout 120s;
        proxy_send_timeout 120s;
        proxy_read_timeout 120s;
        client_max_body_size 10M;
    }

    # Health check
    location /health {
        proxy_pass http://127.0.0.1:5000/api/health;
        access_log off;
    }
}

# HTTPS configuration (add after SSL certificate setup)
server {
    listen 443 ssl http2;
    server_name testgen.yantriintelli.com;

    # SSL configuration (update paths as needed)
    ssl_certificate /etc/ssl/certs/testgen.yantriintelli.com.pem;
    ssl_certificate_key /etc/ssl/private/testgen.yantriintelli.com.key;

    # Same location blocks as above...
    location / {
        root $(pwd)/frontend;
        index index.html;
        try_files \$uri \$uri/ /index.html;
    }

    location /api/ {
        proxy_pass http://127.0.0.1:5000/api/;
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }

    location /health {
        proxy_pass http://127.0.0.1:5000/api/health;
    }
}
EOF

    echo -e "${GREEN}✓ Nginx configuration created: nginx-testgen.conf${NC}"
    echo -e "${YELLOW}→ Copy this file to your web server's nginx sites-available${NC}"
}

create_startup_script() {
    echo -e "${YELLOW}Creating startup script...${NC}"

    cat > start-testgen.sh << 'EOF'
#!/bin/bash

# YantriIntelli Test Generator - Startup Script
cd "$(dirname "$0")"

# Activate virtual environment
source venv/bin/activate

# Set environment
export FLASK_ENV=production
export PYTHONPATH="$(pwd)/backend"

# Kill existing process
if [ -f app.pid ]; then
    kill $(cat app.pid) 2>/dev/null || true
    rm app.pid
fi

# Start application
cd backend
nohup ../venv/bin/gunicorn --bind 0.0.0.0:5000 --workers 4 --timeout 120 --daemon --pid ../app.pid server:app

echo "Test Generator started on http://localhost:5000"
echo "PID: $(cat ../app.pid)"
EOF

    chmod +x start-testgen.sh

    cat > stop-testgen.sh << 'EOF'
#!/bin/bash

# YantriIntelli Test Generator - Stop Script
cd "$(dirname "$0")"

if [ -f app.pid ]; then
    PID=$(cat app.pid)
    kill $PID 2>/dev/null || true
    rm app.pid
    echo "Test Generator stopped (PID: $PID)"
else
    echo "No PID file found. Killing any gunicorn processes..."
    pkill -f "gunicorn.*server:app" || true
fi
EOF

    chmod +x stop-testgen.sh

    echo -e "${GREEN}✓ Startup scripts created: start-testgen.sh, stop-testgen.sh${NC}"
}

show_deployment_info() {
    echo -e "${GREEN}"
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║                    DEPLOYMENT SUCCESSFUL                   ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"

    echo -e "${BLUE}Application Status:${NC}"
    if [ -f app.pid ]; then
        echo "  • Status: ✅ Running (PID: $(cat app.pid))"
    else
        echo "  • Status: ❌ Not running"
    fi
    echo "  • Local URL: http://localhost:5000"
    echo "  • Health Check: http://localhost:5000/api/health"
    echo ""

    echo -e "${BLUE}Files Created:${NC}"
    echo "  • nginx-testgen.conf - Nginx configuration"
    echo "  • start-testgen.sh - Start application"
    echo "  • stop-testgen.sh - Stop application"
    echo "  • .env - Environment configuration"
    echo ""

    echo -e "${YELLOW}Next Steps:${NC}"
    echo "1. Copy nginx-testgen.conf to your web server"
    echo "2. Configure SSL certificate for HTTPS"
    echo "3. Set up DNS A record: testgen.yantriintelli.com → YOUR_SERVER_IP"
    echo "4. Test the deployment"
    echo ""

    echo -e "${BLUE}Useful Commands:${NC}"
    echo "  • Start app: ./start-testgen.sh"
    echo "  • Stop app: ./stop-testgen.sh"
    echo "  • Check logs: tail -f nohup.out"
    echo "  • Test API: curl http://localhost:5000/api/health"
}

main() {
    print_banner
    check_python
    setup_virtual_environment
    setup_production_config
    start_application
    setup_nginx_config
    create_startup_script
    show_deployment_info
}

# Handle script arguments
case "${1:-deploy}" in
    deploy)
        main
        ;;
    start)
        echo -e "${YELLOW}Starting application...${NC}"
        ./start-testgen.sh
        ;;
    stop)
        echo -e "${YELLOW}Stopping application...${NC}"
        ./stop-testgen.sh
        ;;
    restart)
        echo -e "${YELLOW}Restarting application...${NC}"
        ./stop-testgen.sh
        sleep 2
        ./start-testgen.sh
        ;;
    status)
        if [ -f app.pid ]; then
            PID=$(cat app.pid)
            if ps -p $PID > /dev/null; then
                echo -e "${GREEN}✓ Application is running (PID: $PID)${NC}"
                curl -s http://localhost:5000/api/health || echo -e "${RED}✗ Health check failed${NC}"
            else
                echo -e "${RED}✗ Application is not running (stale PID file)${NC}"
                rm app.pid
            fi
        else
            echo -e "${RED}✗ Application is not running${NC}"
        fi
        ;;
    *)
        echo "Usage: $0 {deploy|start|stop|restart|status}"
        echo ""
        echo "Commands:"
        echo "  deploy  - Full deployment setup (default)"
        echo "  start   - Start the application"
        echo "  stop    - Stop the application"
        echo "  restart - Restart the application"
        echo "  status  - Show application status"
        exit 1
        ;;
esac