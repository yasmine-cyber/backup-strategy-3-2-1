#!/bin/bash

# ===== Configuration =====
DB_NAME="ccdad_corp"
BACKUP_DIR="/datapool/basededonnees"
DATASET="datapool/basededonnees"
RESTIC_REPO="/backup/restic-repo"
RESTIC_PASS="/root/.restic-password"
KEEP=24
DATE=$(date +%Y%m%d_%H%M%S)

# ===== 1. Dump PostgreSQL =====
echo "[1/4] Dump PostgreSQL..."
sudo -u postgres pg_dump "$DB_NAME" > "$BACKUP_DIR/backup_$DATE.sql"
if [ $? -ne 0 ]; then
    echo "Erreur lors du pg_dump"
    exit 1
fi
echo "Dump termine."

# ===== 2. Snapshot ZFS (copie 1) =====
echo "[2/4] Snapshot ZFS..."
zfs snapshot "$DATASET@backup_$DATE"
if [ $? -ne 0 ]; then
    echo "Erreur lors de la creation du snapshot"
    exit 1
fi
echo "Snapshot ZFS cree."

# ===== 3. Sauvegarde Restic (copie 2) =====
echo "[3/4] Sauvegarde Restic..."
restic -r "$RESTIC_REPO" --password-file "$RESTIC_PASS" backup "$BACKUP_DIR"
if [ $? -ne 0 ]; then
    echo "Erreur lors de la sauvegarde Restic"
    exit 1
fi
echo "Sauvegarde Restic terminee."

# ===== 4. Retention (on garde les $KEEP dernieres) =====
echo "[4/4] Nettoyage des anciennes sauvegardes..."

# vieux snapshots ZFS
zfs list -H -t snapshot -o name -s creation -r -d 1 "$DATASET" | grep "@backup_" | head -n -$KEEP | while read SNAP; do
    zfs destroy "$SNAP"
done
# vieux snapshots Restic
restic -r "$RESTIC_REPO" --password-file "$RESTIC_PASS" forget --keep-last $KEEP --prune
# vieux fichiers .sql
ls -1t "$BACKUP_DIR"/backup_*.sql | tail -n +$((KEEP+1)) | xargs -r rm -f

echo "Nettoyage termine."

