# CivilAura Backend Infrastructure

Production-grade backend infrastructure for CivilAura exam platform.

## Tech Stack

- **PostgreSQL 15** - Primary database
- **PgBouncer** - Connection pooling (2000 clients → 25 pool)
- **Redis 7** - Leaderboards & caching (512MB)
- **Kong API Gateway** - Rate limiting & routing
- **Prometheus** - Metrics collection
- **AlertManager** - Alert routing (WhatsApp/Email/Telegram)
- **Grafana** - Monitoring dashboards

## Quick Start

### Prerequisites
- Ubuntu 22.04 VPS (8GB RAM, 4 vCPU)
- Docker & Docker Compose installed
- Domain pointed to VPS IP

### 1. Initial Setup

```bash
# Clone repository
cd /opt
git clone https://github.com/yourusername/civilaura-backend.git civilaura
cd civilaura

# Copy environment file
cp .env.example .env
nano .env  # Fill in all secrets
```

### 2. Generate Secrets

```bash
# Generate 128-character JWT secret
openssl rand -base64 96

# Generate strong database password
openssl rand -base64 32

# Generate GPG passphrase for backups
openssl rand -base64 32
```

### 3. Configure Cloudflare R2

1. Go to Cloudflare Dashboard
2. Create R2 bucket: `civilaura-backups`
3. Generate API tokens
4. Add credentials to `.env`

### 4. Install rclone (for backups)

```bash
curl https://rclone.org/install.sh | sudo bash

# Configure R2
rclone config
# Choose: s3 → Cloudflare R2 → enter keys
```

### 5. Start Services

```bash
# Start all containers
docker-compose up -d

# Check status
docker-compose ps

# View logs
docker-compose logs -f
```

### 6. Verify Services

```bash
# Check PostgreSQL
docker exec civilaura-db psql -U postgres -c "SELECT version();"

# Check Redis
docker exec civilaura-redis redis-cli ping

# Check PgBouncer
docker exec civilaura-pgbouncer psql -h localhost -U postgres -c "SHOW POOLS;"
```

### 7. Setup Automated Backups

```bash
# Make backup script executable
chmod +x scripts/backup.sh

# Add to crontab
crontab -e

# Add this line (runs daily at 2 AM):
0 2 * * * /opt/civilaura/scripts/backup.sh >> /var/log/civilaura-backup.log 2>&1
```

### 8. Test Backup Manually

```bash
# Load environment variables
source .env

# Run backup
./scripts/backup.sh
```

## Access Points

| Service | URL | Port |
|---------|-----|------|
| Kong API Gateway | http://your-vps-ip:8000 | 8000 |
| Grafana | http://your-vps-ip:3001 | 3001 |
| Prometheus | http://your-vps-ip:9090 | 9090 |
| AlertManager | http://your-vps-ip:9093 | 9093 |
| Supabase Studio | http://your-vps-ip:3002 | 3002 |

## Monitoring

### View Metrics
```bash
# Prometheus targets
open http://your-vps-ip:9090/targets

# Grafana dashboards
open http://your-vps-ip:3001
# Login: admin / <GRAFANA_PASSWORD>
```

### Check Alert Status
```bash
# AlertManager
open http://your-vps-ip:9093
```

## Database Management

### Connect to PostgreSQL
```bash
docker exec -it civilaura-db psql -U postgres civilaura
```

### View PgBouncer Stats
```bash
docker exec civilaura-pgbouncer psql -h localhost -U postgres -p 5432 -c "SHOW STATS;"
docker exec civilaura-pgbouncer psql -h localhost -U postgres -p 5432 -c "SHOW POOLS;"
```

### Monitor Redis
```bash
docker exec civilaura-redis redis-cli INFO stats
docker exec civilaura-redis redis-cli INFO memory
```

## Backup & Restore

### Manual Backup
```bash
./scripts/backup.sh
```

### Restore from Backup
```bash
# List backups in R2
rclone ls cloudflare-r2:civilaura-backups/

# Download backup
rclone copy cloudflare-r2:civilaura-backups/db_20260215_020000.sql.gz.gpg ./

# Restore
./scripts/restore.sh db_20260215_020000.sql.gz.gpg
```

## Troubleshooting

### Container Won't Start
```bash
# View logs
docker-compose logs <service-name>

# Example
docker-compose logs civilaura-db
docker-compose logs pgbouncer
```

### High CPU Usage
```bash
# Check processes
docker stats

# Check PostgreSQL queries
docker exec civilaura-db psql -U postgres -c "SELECT * FROM pg_stat_activity WHERE state = 'active';"
```

### PgBouncer Connection Issues
```bash
# Check pool status
docker exec civilaura-pgbouncer psql -h localhost -U postgres -p 5432 -c "SHOW POOLS;"

# Restart PgBouncer
docker-compose restart pgbouncer
```

### Redis Memory Full
```bash
# Check memory
docker exec civilaura-redis redis-cli INFO memory

# Flush if needed (⚠️ USE WITH CAUTION)
docker exec civilaura-redis redis-cli FLUSHALL
```

## Security Checklist

- [ ] All secrets in `.env` are strong (32+ characters)
- [ ] JWT secret is 128+ characters
- [ ] GPG passphrase is secure
- [ ] Cloudflare WAF enabled
- [ ] UFW firewall configured
- [ ] Only required ports open (8000, 3001, 22)
- [ ] SSH key-based auth only
- [ ] Automated backups working
- [ ] Alerts reaching WhatsApp/Email

## Maintenance

### Update Images
```bash
docker-compose pull
docker-compose up -d
```

### View Disk Usage
```bash
docker system df
```

### Clean Old Images
```bash
docker system prune -a
```

### Rotate Logs
```bash
# Add to crontab
0 0 * * 0 docker system prune -f
```

## Cost

- OVH VPS (8GB RAM): ₹600/month
- Cloudflare R2 (10GB): ₹0 (free tier)
- **Total: ₹600/month**

## Support

For issues, check:
1. `docker-compose logs`
2. Grafana dashboards
3. `/var/log/civilaura-backup.log`
4. AlertManager (if alerts stopped working)
