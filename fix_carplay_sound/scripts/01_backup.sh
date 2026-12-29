#!/bin/sh
# 01_backup.sh — Sauvegarde persistante de libprodControllerCfg.so.1.0.0
set -eu

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
BACKUP_DIR=/Data/mnt-wt/fix_carplay_sound_backup
LIB_CFG=/usr/lib/libprodControllerCfg.so.1.0.0

mkdir -p "$BACKUP_DIR"

if [ ! -f "$BACKUP_DIR/libprodControllerCfg.so.1.0.0" ]; then
    cp -p "$LIB_CFG" "$BACKUP_DIR/"
    echo "[OK] Sauvegarde créée dans $BACKUP_DIR/libprodControllerCfg.so.1.0.0"
else
    echo "[SKIP] Sauvegarde déjà présente dans $BACKUP_DIR/libprodControllerCfg.so.1.0.0"
fi

if [ -f "$SCRIPT_DIR/99_rollback.sh" ]; then
    cp -f "$SCRIPT_DIR/99_rollback.sh" "$BACKUP_DIR/99_rollback.sh"
    chmod 755 "$BACKUP_DIR/99_rollback.sh"
    echo "[OK] Script de rollback autonome sauvegardé : $BACKUP_DIR/99_rollback.sh"
fi

sync
sha256sum "$BACKUP_DIR/libprodControllerCfg.so.1.0.0"
