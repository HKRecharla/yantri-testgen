# DNS Configuration for testgen.yantriintelli.com

## 📌 DNS Records Required

### A Record Configuration
```
Type: A
Name: testgen
Host: testgen.yantriintelli.com
Value: YOUR_SERVER_IP_ADDRESS
TTL: 300 (5 minutes) or 3600 (1 hour)
```

### Alternative CNAME Configuration (if using same server)
```
Type: CNAME
Name: testgen
Host: testgen.yantriintelli.com
Value: www.yantriintelli.com
TTL: 300 (5 minutes)
```

## 🔧 DNS Provider Instructions

### Cloudflare
1. Login to Cloudflare Dashboard
2. Select `yantriintelli.com` domain
3. Go to **DNS** tab
4. Click **Add record**
5. Configure:
   - **Type**: A
   - **Name**: testgen
   - **IPv4 address**: YOUR_SERVER_IP
   - **Proxy status**: Proxied (🧡) or DNS only (Grey ☁️)
   - **TTL**: Auto
6. Click **Save**

### GoDaddy
1. Login to GoDaddy Account
2. Go to **My Products** > **DNS**
3. Find `yantriintelli.com` and click **DNS**
4. In DNS Records, click **Add**
5. Configure:
   - **Type**: A
   - **Host**: testgen
   - **Points to**: YOUR_SERVER_IP
   - **TTL**: 1 Hour
6. Click **Save**

### Namecheap
1. Login to Namecheap Account
2. Go to **Domain List**
3. Click **Manage** next to `yantriintelli.com`
4. Go to **Advanced DNS** tab
5. Click **Add New Record**
6. Configure:
   - **Type**: A Record
   - **Host**: testgen
   - **Value**: YOUR_SERVER_IP
   - **TTL**: 5 min
7. Click **Save**

### AWS Route 53
1. Go to Route 53 Console
2. Select **Hosted zones**
3. Click on `yantriintelli.com`
4. Click **Create record**
5. Configure:
   - **Record name**: testgen
   - **Record type**: A
   - **Value**: YOUR_SERVER_IP
   - **TTL**: 300
6. Click **Create records**

### Google Cloud DNS
```bash
# Using gcloud CLI
gcloud dns record-sets transaction start --zone=yantriintelli-com
gcloud dns record-sets transaction add YOUR_SERVER_IP --name=testgen.yantriintelli.com. --ttl=300 --type=A --zone=yantriintelli-com
gcloud dns record-sets transaction execute --zone=yantriintelli-com
```

## 🔍 DNS Verification

### Check DNS Propagation
```bash
# Check from different DNS servers
nslookup testgen.yantriintelli.com 8.8.8.8        # Google
nslookup testgen.yantriintelli.com 1.1.1.1        # Cloudflare
nslookup testgen.yantriintelli.com 208.67.222.222 # OpenDNS

# Using dig command
dig testgen.yantriintelli.com
dig @8.8.8.8 testgen.yantriintelli.com

# Online DNS checker
# Visit: https://dnschecker.org/
# Enter: testgen.yantriintelli.com
```

### Test Website Availability
```bash
# Test HTTP connection
curl -I http://testgen.yantriintelli.com

# Test HTTPS connection (after SSL setup)
curl -I https://testgen.yantriintelli.com

# Test specific endpoint
curl https://testgen.yantriintelli.com/api/health
```

## ⏱️ DNS Propagation Timeline

- **Local DNS**: 5-15 minutes
- **ISP DNS**: 30 minutes - 4 hours
- **Global propagation**: 24-48 hours (maximum)

## 🚨 Troubleshooting DNS Issues

### DNS Not Resolving
```bash
# Clear local DNS cache
# macOS
sudo dscacheutil -flushcache

# Windows
ipconfig /flushdns

# Linux
sudo systemctl restart systemd-resolved
```

### Wrong IP Resolution
1. Verify DNS record in provider dashboard
2. Check TTL - old records may be cached
3. Wait for propagation period
4. Test from different locations

### SSL Certificate Issues
```bash
# Check if DNS resolves before requesting SSL
nslookup testgen.yantriintelli.com

# Verify certificate after setup
openssl s_client -connect testgen.yantriintelli.com:443 -servername testgen.yantriintelli.com
```

## 📋 Pre-Deployment Checklist

Before deploying the application:

- [ ] DNS A record created and propagated
- [ ] Server firewall configured (ports 80, 443, 8080)
- [ ] SSL certificate ready or Let's Encrypt configured
- [ ] Docker and Docker Compose installed on server
- [ ] Application files uploaded to server
- [ ] Environment variables configured
- [ ] Nginx reverse proxy configured

## 🌐 Complete DNS Setup Example

For a server with IP `192.168.1.100`:

```
# DNS Record
Type: A
Name: testgen
Value: 192.168.1.100
TTL: 300

# Results in:
testgen.yantriintelli.com → 192.168.1.100
```

Then configure Nginx to proxy:
```nginx
server {
    listen 443 ssl;
    server_name testgen.yantriintelli.com;

    location / {
        proxy_pass http://localhost:8080;
        # ... other proxy settings
    }
}
```

## 🔗 Next Steps After DNS Setup

1. **Verify DNS resolution**: `nslookup testgen.yantriintelli.com`
2. **Setup SSL certificate**: Let's Encrypt or existing wildcard
3. **Deploy application**: `./deploy.sh`
4. **Test deployment**: Visit https://testgen.yantriintelli.com
5. **Monitor logs**: `./deploy.sh logs`

## 📞 Support

If DNS issues persist:
1. Contact your domain registrar support
2. Verify domain ownership
3. Check nameserver configuration
4. Allow 24-48 hours for full propagation