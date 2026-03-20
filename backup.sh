#!/bin/bash

# Load environment variables from .env file
set -a
source .env
set +a

# Generate timestamp for unique filename
TIMESTAMP=$(date +"%Y-%m-%d-%H%M")
BACKUP_FILE="backup-$TIMESTAMP.sql"

# Step 1: Run mysqldump inside the MySQL container
echo "Dumping database '$MYSQL_DATABASE'..."
docker exec wordpress-db \
    mysqldump -u root -p$MYSQL_ROOT_PASSWORD $MYSQL_DATABASE > $BACKUP_FILE

# Stop script if dump failed
if [ $? -ne 0 ]; then
    echo "ERROR: mysqldump failed. Aborting."
    rm -f $BACKUP_FILE   # remove empty/broken file
    exit 1
fi

# Step 2: Upload to S3 bucket
echo "Uploading to S3..."
aws s3 cp $BACKUP_FILE s3://wordpress-backup-success-2026/

# Stop script if upload failed
if [ $? -ne 0 ]; then
    echo "ERROR: S3 upload failed."
    exit 1
fi

# Step 3: Confirmation message
echo "Backup uploaded to S3:"
echo "s3://wordpress-backup-success-2026/$BACKUP_FILE"

# Step 4: Clean up local file
rm -f $BACKUP_FILE
echo "Local file cleaned up."