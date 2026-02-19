# CivilAura Production Deployment Guide

## Prerequisites

- Ubuntu 22.04 LTS server (2GB RAM minimum, 4GB+ recommended)
- Domain name pointed to server IP
- SSH access to server

---

## Step 1: Server Setup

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

# Verify
docker --version
docker-compose --version

# Logout and login again for docker group to take effect
```

---

## Step 2: Clone Backend Repository

```bash
cd /opt
sudo git clone https://github.com/your-org/civilaura-backend.git
cd civilaura-backend
```

---

## Step 3: Configure Environment

```bash
# Copy example env
cp .env.example .env

# Generate secrets
node gen_secrets.js

# Edit .env with your values
nano .env
```

**Required Environment Variables:**

```env
# Supabase
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=eyJh...
SUPABASE_SERVICE_ROLE_KEY=eyJh...
POSTGRES_PASSWORD=your-strong-password

# Redis
REDIS_PASSWORD=redis-strong-password

# Razorpay
RAZORPAY_KEY_ID=rzp_live_...
RAZORPAY_KEY_SECRET=your-secret

# Monitoring (Optional)
GRAFANA_ADMIN_PASSWORD=admin-password

#Alertmanager (WhatsApp/Email)
WHATSAPP_API_KEY=your-twilio-whatsapp-key
ALERT_EMAIL=alerts@your domain.com
```

---

## Step 4: Start Backend Services

```bash
# Start all services
docker-compose up -d

# Check status
docker-compose ps

# View logs
docker-compose logs -f

# Expected output: 11 services running
# - postgres
# - pgbouncer
# - redis
# - kong
# - supabase services (auth, rest, realtime, storage, meta, imgproxy)
# - prometheus
# - grafana
# - alertmanager
```

---

## Step 5: Run Database Migrations

```bash
# Connect to PostgreSQL
docker exec -it postgres psql -U postgres

# Run migrations
\i /migrations/001_initial_schema.sql
\i /migrations/002_seed_data.sql

# Verify tables
\dt

# Exit
\q
```

---

## Step 6: Configure Nginx (Reverse Proxy)

```bash
sudo apt install nginx certbot python3-certbot-nginx -y

# Create config
sudo nano /etc/nginx/sites-available/civilaura
```

**Nginx Configuration:**

```nginx
server {
    listen 80;
    server_name api.civilaura.com;

    location / {
        proxy_pass http://localhost:8000;  # Kong API Gateway
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}

server {
    listen 80;
    server_name admin.civilaura.com;

    location / {
        proxy_pass http://localhost:3001;  # Admin Portal
        proxy_set_header Host $host;
    }
}

server {
    listen 80;
    server_name grafana.civilaura.com;

    location / {
        proxy_pass http://localhost:3000;  # Grafana
        proxy_set_header Host $host;
    }
}
```

```bash
# Enable config
sudo ln -s /etc/nginx/sites-available/civilaura /etc/nginx/sites-enabled/

# Test config
sudo nginx -t

# Restart Nginx
sudo systemctl restart nginx

# Get SSL certificates
sudo certbot --nginx -d api.civilaura.com -d admin.civilaura.com -d grafana.civilaura.com
```

---

## Step 7: Deploy Admin Portal (Next.js)

```bash
cd /opt/civilaura-backend/admin

# Install dependencies
npm install

# Build
npm run build

# Start with PM2
npm install -g pm2
pm2 start npm --name "civilaura-admin" -- start
pm2 save
pm2 startup
```

---

## Step 8: Configure Firewall

```bash
sudo ufw allow 22/tcp    # SSH
sudo ufw allow 80/tcp    # HTTP
sudo ufw allow 443/tcp   # HTTPS
sudo ufw enable
sudo ufw status
```

---

## Step 9: Set Up Monitoring

Access Grafana at `https://grafana.civilaura.com`

**Create Dashboards:**
1. System Metrics (CPU, RAM, Disk)
2. PostgreSQL Metrics
3. Redis Metrics
4. API Request Rates
5. Error Rates

**Configure Alerts:**
- CPU > 80% for 5 minutes
- RAM > 90%
- Disk > 85%
- API 5xx errors > 10/min

---

## Step 10: Mobile App Configuration

Update Flutter app with production endpoints:

```dart
// lib/core/services/supabase_service.dart
static const String supabaseUrl = 'https://api.civilaura.com';
static const String supabaseAnonKey = 'your-anon-key';

// lib/core/services/payment_service.dart
static const String razorpayKeyId = 'rzp_live_...';
```

Build APK:

```bash
cd mobile
flutter build apk --release

# Output: build/app/outputs/flutter-apk/app-release.apk
```

---

## Step 11: Health Checks

Create health check script:

```bash
nano /opt/civilaura-backend/health-check.sh
```

```bash
#!/bin/bash

# Check services
docker-compose ps | grep "Up" || echo "ALERT: Services down"

# Check PostgreSQL
docker exec postgres pg_isready -U postgres || echo "ALERT: Postgres down"

# Check Redis
docker exec redis redis-cli ping || echo "ALERT: Redis down"

# Check disk space
df -h | awk '$5 > 85 {print "ALERT: Disk usage high: " $5}'
```

```bash
chmod +x health-check.sh

# Add to crontab (every 5 minutes)
crontab -e
*/5 * * * * /opt/civilaura-backend/health-check.sh
```

---

## Step 12: Backup Setup

```bash
# Create backup script
nano /opt/civilaura-backend/backup.sh
```

```bash
#!/bin/bash
BACKUP_DIR="/backups/civilaura"
DATE=$(date +%Y%m%d_%H%M%S)

# Backup PostgreSQL
docker exec postgres pg_dump -U postgres civilaura > $BACKUP_DIR/db_$DATE.sql

# Backup Redis
docker exec redis redis-cli SAVE
cp /var/lib/docker/volumes/redis_data/_data/dump.rdb $BACKUP_DIR/redis_$DATE.rdb

# Cleanup old backups (keep 7 days)
find $BACKUP_DIR -type f -mtime +7 -delete
```

```bash
# Make executable
chmod +x backup.sh

# Add to crontab (daily at 2 AM)
crontab -e
0 2 * * * /opt/civilaura-backend/backup.sh
```

---

## Verification Checklist

- [ ] All 11 Docker services running
- [ ] PostgreSQL accessible
- [ ] Redis working
- [ ] Kong API Gateway responding
- [ ] SSL certificates active
- [ ] Grafana dashboard accessible
- [ ] Admin portal running
- [ ] Health checks configured
- [ ] Backups scheduled
- [ ] Firewall enabled
- [ ] Monitoring alerts working

---

## Troubleshooting

**Services not starting:**
```bash
docker-compose logs [service-name]
docker-compose down
docker-compose up -d
```

**Database connection issues:**
```bash
docker exec -it postgres psql -U postgres
# Check connections
SELECT count(*) FROM pg_stat_activity;
```

**Redis issues:**
```bash
docker exec -it redis redis-cli
# Test
PING
# Check memory
INFO memory
```

---

## Scaling Guide

**Vertical Scaling (Single Server):**
- 2GB RAM: ~500 concurrent users
- 4GB RAM: ~1500 concurrent users
- 8GB RAM: ~3000 concurrent users

**Horizontal Scaling:**
1. Add read replicas for PostgreSQL
2. Redis Cluster for leaderboards
3. Load balancer (Nginx/HAProxy)
4. CDN for static assets (Cloudflare)

---

## Maintenance

**Update Dependencies:**
```bash
docker-compose pull
docker-compose up -d
```

**Review Logs:**
```bash
docker-compose logs -f --tail=100
```

**Monitor Performance:**
- Grafana: System metrics
- Prometheus: API metrics  
- AlertManager: Critical alerts

---

## Support

For issues, check:
- Grafana dashboards
- Docker logs
- `/var/log/nginx/error.log`
- Supabase logs

Emergency contact: your-email@domain.com
