#!/bin/bash

# CivilAura Automated Backup Script
# Runs daily via cron at 2 AM
# Features: pg_dump → gzip → GPG AES-256 encrypt → Upload to Cloudflare R2

set -e  # Exit on error

# Configuration
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/opt/civilaura/backups"
BACKUP_FILE="$BACKUP_DIR/db_$DATE.sql"
LOG_FILE="/var/log/civilaura-backup.log"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

# Logging function
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log "========================================="
log "Starting CivilAura backup process"
log "========================================="

# Create backup directory if not exists
mkdir -p "$BACKUP_DIR"

# 1. Dump PostgreSQL database
log "Step 1/5: Dumping PostgreSQL database..."
if docker exec civilaura-db pg_dump -U postgres civilaura > "$BACKUP_FILE" 2>> "$LOG_FILE"; then
    BACKUP_SIZE=$(du -h "$BACKUP_FILE" | cut -f1)
    log "${GREEN}✅ Database dump complete: $BACKUP_SIZE${NC}"
else
    log "${RED}❌ Database dump failed!${NC}"
    exit 1
fi

# 2. Compress with gzip
log "Step 2/5: Compressing with gzip..."
if gzip "$BACKUP_FILE" 2>> "$LOG_FILE"; then
    COMPRESSED_SIZE=$(du -h "$BACKUP_FILE.gz" | cut -f1)
    log "${GREEN}✅ Compression complete: $COMPRESSED_SIZE${NC}"
else
    log "${RED}❌ Compression failed!${NC}"
    exit 1
fi

# 3. Encrypt with GPG (AES-256)
log "Step 3/5: Encrypting with GPG (AES-256)..."
if echo "$GPG_PASSPHRASE" | gpg --batch --yes --passphrase-fd 0 --symmetric --cipher-algo AES256 --output "$BACKUP_FILE.gz.gpg" "$BACKUP_FILE.gz" 2>> "$LOG_FILE"; then
    ENCRYPTED_SIZE=$(du -h "$BACKUP_FILE.gz.gpg" | cut -f1)
    log "${GREEN}✅ Encryption complete: $ENCRYPTED_SIZE${NC}"
    
    # Delete unencrypted compressed file
    rm "$BACKUP_FILE.gz"
    log "🗑️  Deleted unencrypted file for security"
else
    log "${RED}❌ Encryption failed!${NC}"
    exit 1
fi

# 4. Upload to Cloudflare R2
log "Step 4/5: Uploading to Cloudflare R2..."
if rclone copy "$BACKUP_FILE.gz.gpg" cloudflare-r2:civilaura-backups/ --progress 2>> "$LOG_FILE"; then
    log "${GREEN}✅ Upload to R2 successful${NC}"
else
    log "${RED}❌ Upload to R2 failed!${NC}"
    exit 1
fi

# 5. Cleanup old backups
log "Step 5/5: Cleaning up old local backups (>7 days)..."
DELETED_COUNT=$(find "$BACKUP_DIR" -name "*.gpg" -mtime +7 -delete -print | wc -l)
log "🗑️  Deleted $DELETED_COUNT old backup(s)"

# Final summary
log "========================================="
log "${GREEN}✅ Backup completed successfully!${NC}"
log "File: $BACKUP_FILE.gz.gpg"
log "Size: $ENCRYPTED_SIZE"
log "Location: Cloudflare R2 (civilaura-backups)"
log "Encryption: GPG AES-256"
log "========================================="

# Optional: Send success notification to Telegram
if command -v curl &> /dev/null && [ -n "$TELEGRAM_BOT_TOKEN" ]; then
    MESSAGE="✅ *CivilAura Backup Successful*%0A%0ADate: $(date '+%Y-%m-%d %H:%M')%0ASize: $ENCRYPTED_SIZE%0ALocation: Cloudflare R2"
    curl -s -X POST "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/sendMessage" \
        -d "chat_id=$TELEGRAM_CHAT_ID" \
        -d "text=$MESSAGE" \
        -d "parse_mode=Markdown" &> /dev/null
fi

exit 0
