# YantriIntelli Test Generator - Production Deployment Guide

Deploy the enhanced API Test Case Generator to `testgen.yantriintelli.com`

## 🚀 Quick Deployment

```bash
# 1. Clone/upload project to your server
# 2. Configure environment
cp .env.production .env
# 3. Deploy with one command
./deploy.sh
```

## 📋 Prerequisites

### Server Requirements
- **CPU**: 2+ cores recommended
- **RAM**: 4GB+ recommended
- **Storage**: 10GB+ available space
- **OS**: Linux (Ubuntu 20.04+ or CentOS 8+)

### Software Requirements
- Docker Engine 20.10+
- Docker Compose 2.0+
- Nginx (for reverse proxy)
- SSL certificates for HTTPS

## 🔧 Deployment Steps

### 1. Server Preparation

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/download/v2.21.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
```

### 2. Application Deployment

```bash
# Clone/upload project
git clone <your-repo> yantri-testgen
cd yantri-testgen

# Configure environment
cp .env.production .env
# Edit .env with your settings

# Deploy
./deploy.sh
```

### 3. DNS Configuration

**Add DNS A Record:**
```
Type: A
Name: testgen
Value: YOUR_SERVER_IP
TTL: 300
```

**Verify DNS:**
```bash
nslookup testgen.yantriintelli.com
```

### 4. SSL Certificate Setup

**Option A: Let's Encrypt (Recommended)**
```bash
# Install Certbot
sudo apt install certbot python3-certbot-nginx

# Get certificate
sudo certbot --nginx -d testgen.yantriintelli.com

# Auto-renewal
sudo crontab -e
# Add: 0 12 * * * /usr/bin/certbot renew --quiet
```

**Option B: Existing Wildcard Certificate**
```bash
# Copy certificates
sudo cp yantriintelli.com.pem /etc/ssl/certs/
sudo cp yantriintelli.com.key /etc/ssl/private/
sudo chmod 600 /etc/ssl/private/yantriintelli.com.key
```

### 5. Reverse Proxy Configuration

**Nginx Configuration:**
```bash
# Create site configuration
sudo nano /etc/nginx/sites-available/testgen.yantriintelli.com
```

**Add configuration:**
```nginx
server {
    listen 80;
    server_name testgen.yantriintelli.com;
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name testgen.yantriintelli.com;

    ssl_certificate /etc/letsencrypt/live/testgen.yantriintelli.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/testgen.yantriintelli.com/privkey.pem;

    location / {
        proxy_pass http://localhost:8080;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_connect_timeout 120s;
        proxy_send_timeout 120s;
        proxy_read_timeout 120s;
        client_max_body_size 10M;
    }
}
```

**Enable site:**
```bash
sudo ln -s /etc/nginx/sites-available/testgen.yantriintelli.com /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

### 6. Firewall Configuration

```bash
# UFW (Ubuntu)
sudo ufw allow 22     # SSH
sudo ufw allow 80     # HTTP
sudo ufw allow 443    # HTTPS
sudo ufw allow 8080   # Application
sudo ufw enable

# Or iptables
sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 80 -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 443 -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 8080 -j ACCEPT
```

## 🔍 Monitoring & Maintenance

### Health Checks

```bash
# Application health
curl https://testgen.yantriintelli.com/health

# API health
curl https://testgen.yantriintelli.com/api/health

# Container status
docker compose -f docker-compose.prod.yml ps
```

### Log Management

```bash
# View application logs
./deploy.sh logs

# Container logs
docker compose -f docker-compose.prod.yml logs -f

# Nginx logs
sudo tail -f /var/log/nginx/access.log
sudo tail -f /var/log/nginx/error.log
```

### Updates

```bash
# Update application
git pull origin main
./deploy.sh

# Update system
sudo apt update && sudo apt upgrade -y
```

### Backup

```bash
# Backup generated test cases
sudo tar -czf testcases-backup-$(date +%Y%m%d).tar.gz outputs/

# Backup configuration
sudo tar -czf config-backup-$(date +%Y%m%d).tar.gz .env nginx-prod.conf
```

## 📊 Performance Optimization

### Resource Limits

**docker-compose.prod.yml:**
```yaml
services:
  yantri-testgen-prod:
    deploy:
      resources:
        limits:
          cpus: '2.0'
          memory: 2G
        reservations:
          cpus: '1.0'
          memory: 1G
```

### Nginx Optimization

```nginx
# Add to nginx.conf
worker_processes auto;
worker_connections 1024;

# Gzip compression
gzip on;
gzip_vary on;
gzip_min_length 1024;
gzip_types text/plain text/css application/json application/javascript;

# Connection optimization
keepalive_timeout 65;
keepalive_requests 100;
```

## 🐛 Troubleshooting

### Common Issues

**1. Container won't start:**
```bash
# Check logs
docker compose -f docker-compose.prod.yml logs

# Check port conflicts
sudo lsof -i :8080
```

**2. DNS not resolving:**
```bash
# Check DNS propagation
nslookup testgen.yantriintelli.com 8.8.8.8

# Clear local DNS cache
sudo systemctl restart systemd-resolved
```

**3. SSL certificate issues:**
```bash
# Test SSL
openssl s_client -connect testgen.yantriintelli.com:443

# Renew certificate
sudo certbot renew --dry-run
```

**4. High memory usage:**
```bash
# Check container stats
docker stats

# Restart container
./deploy.sh restart
```

## 📞 Support

For deployment issues:
1. Check logs: `./deploy.sh logs`
2. Verify configuration
3. Check firewall and DNS settings
4. Contact system administrator if needed

## 🔐 Security Best Practices

1. **Keep system updated**
2. **Use strong SSL certificates**
3. **Configure proper firewall rules**
4. **Regular security audits**
5. **Monitor access logs**
6. **Use fail2ban for brute force protection**

## 🚀 Post-Deployment

After successful deployment, your enhanced test generator will be available at:

**https://testgen.yantriintelli.com**

Features available:
- ✅ **80+ comprehensive test cases** for any API
- ✅ **Security, performance, and compliance testing**
- ✅ **Excel and CSV export**
- ✅ **Professional test documentation**
- ✅ **Enterprise-grade test coverage**