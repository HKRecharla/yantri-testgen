# Simple Deployment Guide - No Docker Required

Deploy YantriIntelli Test Generator directly to your hosting without Docker containers.

## 🚀 Quick Start

```bash
# 1. Upload project files to your server
# 2. Run simple deployment
./deploy-simple.sh

# That's it! ✅
```

## 📋 What You Need

### Server Requirements
- **Python 3.7+** (most hosting providers have this)
- **Nginx** or Apache web server
- **2GB RAM** (minimum)
- **SSH access** to your hosting

### Files to Upload
```
yantri-testgen/
├── backend/           # Python backend
├── frontend/          # HTML/CSS/JS frontend
├── deploy-simple.sh   # Deployment script
├── .env.production    # Configuration
└── requirements.txt   # Python packages
```

## 🔧 Step-by-Step Deployment

### 1. Upload Files to Your Hosting

**Option A: Using SSH/SCP**
```bash
# Compress project locally
tar -czf yantri-testgen.tar.gz yantri-testgen/

# Upload to server
scp yantri-testgen.tar.gz user@your-server.com:~/

# Extract on server
ssh user@your-server.com
tar -xzf yantri-testgen.tar.gz
cd yantri-testgen
```

**Option B: Using cPanel File Manager**
1. Zip the project folder
2. Upload via cPanel File Manager
3. Extract in public_html or desired directory

**Option C: Using Git**
```bash
# On your server
git clone YOUR_REPOSITORY_URL yantri-testgen
cd yantri-testgen
```

### 2. Run Simple Deployment

```bash
# Make script executable
chmod +x deploy-simple.sh

# Deploy (this installs everything)
./deploy-simple.sh
```

The script will:
- ✅ Check Python installation
- ✅ Create virtual environment
- ✅ Install required packages
- ✅ Configure production settings
- ✅ Start the application
- ✅ Generate Nginx configuration

### 3. Configure Your Web Server

**For Nginx hosting:**
```bash
# Copy the generated configuration
sudo cp nginx-testgen.conf /etc/nginx/sites-available/testgen.yantriintelli.com
sudo ln -s /etc/nginx/sites-available/testgen.yantriintelli.com /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

**For cPanel/Shared Hosting:**
Create `.htaccess` in your domain root:
```apache
RewriteEngine On

# API requests to Python backend
RewriteRule ^api/(.*)$ http://localhost:5000/api/$1 [P,L]

# Health check
RewriteRule ^health$ http://localhost:5000/api/health [P,L]

# Frontend files (default)
RewriteCond %{REQUEST_FILENAME} !-f
RewriteCond %{REQUEST_FILENAME} !-d
RewriteRule . /frontend/index.html [L]
```

### 4. Set Up DNS

Add DNS A record:
```
Type: A
Name: testgen
Value: YOUR_SERVER_IP
```

### 5. Configure SSL (Optional but Recommended)

**Let's Encrypt (Free):**
```bash
sudo certbot --nginx -d testgen.yantriintelli.com
```

**Or use your existing SSL certificate**

## 🎯 Application Management

### Start/Stop/Restart
```bash
# Start application
./deploy-simple.sh start

# Stop application
./deploy-simple.sh stop

# Restart application
./deploy-simple.sh restart

# Check status
./deploy-simple.sh status
```

### View Logs
```bash
# Application logs
tail -f nohup.out

# Web server logs (Nginx)
sudo tail -f /var/log/nginx/access.log
sudo tail -f /var/log/nginx/error.log
```

### Monitor Application
```bash
# Check if running
curl http://localhost:5000/api/health

# Test from outside
curl https://testgen.yantriintelli.com/api/health
```

## 🔧 Configuration Files

### Environment Configuration (.env)
```bash
# Production settings
FLASK_ENV=production
PYTHONPATH=/path/to/yantri-testgen/backend

# Optional API key (framework works without it)
# ANTHROPIC_API_KEY=your_key_here

# Security
SECRET_KEY=your_random_secret_key
```

### Startup Scripts Created
- `start-testgen.sh` - Start the application
- `stop-testgen.sh` - Stop the application
- `nginx-testgen.conf` - Nginx configuration

## 🌐 Hosting Provider Specific

### VPS/Dedicated Server
- Use the standard deployment above
- Full control over Nginx/Apache
- Can install packages globally

### Shared Hosting (cPanel/Plesk)
```bash
# Use Python app setup in cPanel
# Point to: yantri-testgen/backend/server.py
# Startup file: server:app
```

### Cloudflare/CDN
```bash
# Add page rules for API caching
# /api/* - Cache Level: Bypass
# /* - Cache Level: Standard
```

## 🐛 Troubleshooting

### Application Won't Start
```bash
# Check Python version
python3 --version

# Check dependencies
pip list

# Check logs
cat nohup.out
```

### Port Already in Use
```bash
# Find process using port 5000
sudo lsof -i :5000

# Kill process
sudo kill -9 PID_NUMBER
```

### Permission Issues
```bash
# Fix file permissions
chmod +x *.sh
chmod -R 755 frontend/
chmod -R 755 backend/
```

### DNS Not Resolving
```bash
# Check DNS propagation
nslookup testgen.yantriintelli.com
```

## ✨ What You Get

After deployment, you'll have:

🎯 **https://testgen.yantriintelli.com**
- ✅ **80+ comprehensive test cases** for any API
- ✅ **Security, performance, compliance testing**
- ✅ **Excel and CSV export**
- ✅ **No Docker maintenance required**
- ✅ **Simple start/stop commands**

## 🔄 Updates

```bash
# Pull latest changes
git pull origin main

# Restart application
./deploy-simple.sh restart
```

## 💾 Backup

```bash
# Backup generated test cases
tar -czf testcases-backup-$(date +%Y%m%d).tar.gz backend/outputs/

# Backup configuration
cp .env .env.backup
```

## 📞 Support

Simple deployment issues:
1. Check `nohup.out` for errors
2. Verify Python 3.7+ is installed
3. Ensure port 5000 is available
4. Check file permissions
5. Verify DNS configuration

**This deployment method is much simpler - no Docker containers to manage!** 🎉