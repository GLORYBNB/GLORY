#!/bin/bash

# Configuration
SOURCE_DIR="/www/wwwroot/glorybnb.com"
BACKUP_DIR="/www/wwwroot/backups/arena"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
FILES_TO_BACKUP=("arena.html" "server.js")

# Create backup directory if not exists
mkdir -p "$BACKUP_DIR"

# Create a specific folder for this backup
CURRENT_BACKUP_PATH="$BACKUP_DIR/$TIMESTAMP"
mkdir -p "$CURRENT_BACKUP_PATH"

# Perform Backup
echo "Starting backup for Arena Protocol..."
for file in "${FILES_TO_BACKUP[@]}"; do
    if [ -f "$SOURCE_DIR/$file" ]; then
        cp "$SOURCE_DIR/$file" "$CURRENT_BACKUP_PATH/"
        echo "✅ Backed up: $file"
    else
        echo "⚠️ Warning: $file not found in $SOURCE_DIR"
    fi
done

# Create a zip archive for easier handling
cd "$BACKUP_DIR"
zip -r "arena_backup_$TIMESTAMP.zip" "$TIMESTAMP"
rm -rf "$TIMESTAMP" # Remove the raw folder after zipping to keep it clean
echo "📦 Archive created: arena_backup_$TIMESTAMP.zip"

# Retention Policy: Keep only the last 7 backups
echo "Cleaning up old backups (keeping last 7)..."
ls -tp arena_backup_*.zip | grep -v '/$' | tail -n +8 | xargs -I {} rm -- {}

echo "🎉 Backup process completed successfully!"
