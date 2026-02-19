#!/bin/bash

# Restore CivilAura database from encrypted backup
# Usage: ./restore.sh <backup-file.sql.gz.gpg>

set -e

if [ -z "$1" ]; then
    echo "❌ Error: No backup file specified"
    echo "Usage: ./restore.sh <backup-file.sql.gz.gpg>"
    echo ""
    echo "Example: ./restore.sh db_20260215_020000.sql.gz.gpg"
    exit 1
fi

BACKUP_FILE=$1

if [ ! -f "$BACKUP_FILE" ]; then
    echo "❌ Error: Backup file not found: $BACKUP_FILE"
    exit 1
fi

echo "========================================="
echo "CivilAura Database Restore"
echo "========================================="
echo "Backup file: $BACKUP_FILE"
echo ""
read -p "⚠️  This will OVERWRITE the current database. Continue? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo "❌ Restore cancelled"
    exit 0
fi

echo ""
echo "Step 1/3: Decrypting backup..."
gpg --decrypt "$BACKUP_FILE" | gunzip > temp_restore.sql

echo "Step 2/3: Dropping existing database..."
docker exec civilaura-db psql -U postgres -c "DROP DATABASE IF EXISTS civilaura;"
docker exec civilaura-db psql -U postgres -c "CREATE DATABASE civilaura;"

echo "Step 3/3: Restoring database..."
cat temp_restore.sql | docker exec -i civilaura-db psql -U postgres civilaura

# Cleanup
rm temp_restore.sql

echo ""
echo "========================================="
echo "✅ Database restore complete!"
echo "========================================="
