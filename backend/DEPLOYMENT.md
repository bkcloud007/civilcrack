# CivilAura Phase 1 Deployment Checklist

## Pre-Deployment (Do this on your local machine)

### 1. Review Configuration Files  ✅ DONE
- [x] `docker-compose.yml` - All services configured
- [x] `kong.yml` - Rate limiting rules
- [x] `prometheus.yml` - Metrics scraping
- [x] `alert-rules.yml` - Alert thresholds
- [x] `alertmanager.yml` - Notification routing
- [x] `scripts/backup.sh` - Automated backups
- [x] `scripts/restore.sh` - Disaster recovery

### 2. Prepare Environment File
- [ ] Copy `.env.example` to `.env`
- [ ] Generate secrets (see below)
- [ ] Fill in all environment variables

#### Generate Secrets (Run on your PC):
```powershell
# Open PowerShell and run these commands:

# 1. JWT Secret (128 characters)
$bytes = New-Object byte[] 96
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
[Convert]::ToBase64String($bytes)

# 2. Database Password (32 characters)
$bytes = New-Object byte[] 32
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
[Convert]::ToBase64String($bytes)

# 3. GPG Passphrase (32 characters)
$bytes = New-Object byte[] 32
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
[Convert]::ToBase64String($bytes)
```

---

## VPS Deployment Steps

### Step 1: Provision OVH Cloud VPS
- [ ] Go to https://www.ovhcloud.com/en-in/
- [ ] Choose: VPS → Essential 8GB (₹600/month)
  - RAM: 8GB
  - vCPU: 4 cores
  - Storage: 160GB SSD
  - **Image: Distribution with application - Docker (Debian 12)** 🏆 (Recommended)
- [ ] Note down IP address: `___.___._____.___`

### Step 2: Initial Server Setup
```bash
# SSH into VPS
ssh root@your-vps-ip

# Update system
apt update && apt upgrade -y

# NOTE: If you chose the "Docker (Debian 12)" image, 
# Docker & Docker Compose are ALREADY installed.
# You can verify with:
docker --version
docker-compose --version

# IF NOT INSTALLED (Standard Ubuntu/Debian):
# curl -fsSL https://get.docker.com | sh
# apt install docker-compose -y
```

### Step 3: Configure Firewall
```bash
# Install UFW
apt install ufw -y

# Allow SSH (CRITICAL - don't lock yourself out!)
ufw allow 22/tcp

# Allow HTTP/HTTPS (for Cloudflare)
ufw allow 80/tcp
ufw allow 443/tcp

# Allow Kong API Gateway
ufw allow 8000/tcp

# Allow Grafana (monitoring dashboard)
ufw allow 3001/tcp

# Enable firewall
ufw enable

# Check status
ufw status
```

### Step 4: Transfer Backend Files
```powershell
# On your Windows PC, open PowerShell in the backend folder
cd C:\Users\bkishore\Documents\2026\civilaura\backend

# Transfer files to VPS using scp
scp -r * root@your-vps-ip:/opt/civilaura/
```

**Alternative (Recommended): Use Git**
```bash
# On VPS
cd /opt
git clone https://github.com/yourusername/civilaura-backend.git civilaura
cd civilaura
```

### Step 5: Configure Environment
```bash
# On VPS
cd /opt/civilaura

# Create .env file
cp .env.example .env
nano .env

# Fill in ALL the secrets generated earlier
# CTRL+X to save
```

### Step 6: Install rclone (for backups)
```bash
# On VPS
curl https://rclone.org/install.sh | sudo bash

# Configure Cloudflare R2
rclone config
# Choose: n (new remote)
# Name: cloudflare-r2
# Type: 5 (s3)
# Provider: Cloudflare
# Access Key: <from Cloudflare dashboard>
# Secret Key: <from Cloudflare dashboard>
# Endpoint: https://<account-id>.r2.cloudflarestorage.com
```

### Step 7: Create Cloudflare R2 Bucket
- [ ] Go to Cloudflare Dashboard
- [ ] R2 → Create Bucket → Name: `civilaura-backups`
- [ ] Create API Token → Copy keys to `.env`

### Step 8: Start Services
```bash
# On VPS
cd /opt/civilaura

# Start all containers
docker-compose up -d

# Check status (wait 30 seconds for startup)
docker-compose ps

# All services should show "Up (healthy)"
```

### Step 9: Verify Services
```bash
# PostgreSQL
docker exec civilaura-db psql -U postgres -c "SELECT version();"

# Redis
docker exec civilaura-redis redis-cli ping
# Should return: PONG

# PgBouncer
docker exec civilaura-pgbouncer psql -h localhost -U postgres -c "SHOW POOLS;"

# Kong
curl http://localhost:8000/
# Should return Kong response

# Prometheus
curl http://localhost:9090/api/v1/query?query=up
# Should return JSON with targets

# Grafana
curl http://localhost:3001/api/health
# Should return: "ok"
```

### Step 10: Setup Automated Backups
```bash
# Make backup script executable
chmod +x /opt/civilaura/scripts/backup.sh
chmod +x /opt/civilaura/scripts/restore.sh

# Test backup manually first
source /opt/civilaura/.env
/opt/civilaura/scripts/backup.sh

# If successful, add to crontab
crontab -e
# Add this line:
0 2 * * * source /opt/civilaura/.env && /opt/civilaura/scripts/backup.sh >> /var/log/civilaura-backup.log 2>&1
```

### Step 11: Configure Telegram Bot (for alerts)
- [ ] Open Telegram → Search for @BotFather
- [ ] Send: `/newbot`
- [ ] Name: `CivilAura Alerts`
- [ ] Username: `civilaura_alerts_bot`
- [ ] Copy the token → Add to `.env` as `TELEGRAM_BOT_TOKEN`
- [ ] Get your chat ID:
  - Search for @userinfobot
  - Send: `/start`
  - Copy the ID → Add to `.env` as `TELEGRAM_CHAT_ID`

### Step 12: Test Alerts
```bash
# Trigger a test alert
docker exec civilaura-prometheus wget -O /dev/null http://alertmanager:9093/api/v1/alerts

# Or manually trigger high CPU usage:
stress-ng --cpu 8 --timeout 180s

# You should receive alerts on Telegram within 2-3 minutes
```

---

## Post-Deployment Verification

### Access Dashboards

| Service | URL | Credentials |
|---------|-----|-------------|
| **Grafana** | http://your-vps-ip:3001 | admin / (from .env) |
| **Prometheus** | http://your-vps-ip:9090 | None |
| **AlertManager** | http://your-vps-ip:9093 | None |
| **Supabase Studio** | http://your-vps-ip:3002 | (setup required) |

### Import Grafana Dashboards

1. Go to http://your-vps-ip:3001
2. Login with credentials from `.env`
3. Import these dashboards:
   - Node Exporter Full (ID: 1860)
   - PostgreSQL Database (ID: 9628)
   - Redis Dashboard (ID: 11835)

### Monitor Health

```bash
# View all container logs
docker-compose logs -f

# View specific service
docker-compose logs -f pgbouncer
docker-compose logs -f redis

# Check resource usage
docker stats

# View backup logs
tail -f /var/log/civilaura-backup.log
```

---

## Troubleshooting

### Container Won't Start
```bash
# Check logs
docker-compose logs <service-name>

# Common fixes:
docker-compose down
docker-compose up -d
```

### PgBouncer Connection Refused
- Check `.env` → DB_PASSWORD matches PostgreSQL
- Restart: `docker-compose restart pgbouncer`

### Prometheus Not Scraping
- Check `prometheus.yml` syntax
- Restart: `docker-compose restart prometheus`

### Backup Script Fails
- Check rclone config: `rclone config`
- Test R2 access: `rclone ls cloudflare-r2:civilaura-backups/`
- Check `.env` → GPG_PASSPHRASE is set

---

## Security Hardening (Do After Deployment)

### 1. Change SSH Port
```bash
nano /etc/ssh/sshd_config
# Change: Port 22 → Port 2222
systemctl restart sshd

# Update firewall
ufw allow 2222/tcp
ufw delete allow 22/tcp
```

### 2. Disable Root Login
```bash
# Create non-root user first
adduser civilaura
usermod -aG sudo,docker civilaura

# Disable root
nano /etc/ssh/sshd_config
# Set: PermitRootLogin no
systemctl restart sshd
```

### 3. Setup Fail2Ban
```bash
apt install fail2ban -y
systemctl enable fail2ban
systemctl start fail2ban
```

---

## Success Criteria ✅

Phase 1 is complete when:

- [ ] All Docker containers are running (`docker-compose ps`)
- [ ] PostgreSQL is accessible
- [ ] PgBouncer shows 25 connections in pool
- [ ] Redis responds to PING
- [ ] Kong API Gateway responds on port 8000
- [ ] Prometheus shows all targets as "UP"
- [ ] Grafana dashboards display metrics
- [ ] Alerts reach Telegram within 3 minutes
- [ ] Backup script completes successfully
- [ ] Backup file appears in Cloudflare R2

---

## Next Steps

After Phase 1 completion:
→ **Phase 2**: Security Hardening (Firebase App Check, Signed URLs)  
→ **Phase 3**: Flutter App Scaffolding

---

## Estimated Time

- VPS Provisioning: 15 minutes
- Server Setup: 30 minutes
- Docker Deployment: 20 minutes
- Testing & Verification: 30 minutes
- **Total: ~2 hours**

---

## Cost Tracking

- OVH VPS (8GB): ₹600/month
- Cloudflare R2: ₹0 (free tier)
- Twilio WhatsApp: ₹0 (free tier <1k msgs)
- **Total Phase 1 Cost: ₹600/month**
