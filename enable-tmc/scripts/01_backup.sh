#!/bin/sh
# 01_backup.sh — Sauvegarde persistante des fichiers originaux avant patch Enable Pay-TMC
set -eu

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
BACKUP_DIR=/Data/mnt-wt/enable_tmc_backup
MCTX_DIR=/media/datastore_rw/nav/navengine/home

mkdir -p "$BACKUP_DIR"

if [ -f "$BACKUP_DIR/NavKitApp" ]; then
    echo "[SKIP] Sauvegarde déjà présente : $BACKUP_DIR/NavKitApp"
else
    cp -a /usr/bin/NavKitApp "$BACKUP_DIR/NavKitApp"
    echo "[OK]   Sauvegardé : $BACKUP_DIR/NavKitApp"
fi

if [ ! -f "$BACKUP_DIR/mctx_state_before.txt" ]; then
    ls -la "$MCTX_DIR"/*mctx* > "$BACKUP_DIR/mctx_state_before.txt" 2>&1 || true
    echo "[OK]   État mctx.dat enregistré : $BACKUP_DIR/mctx_state_before.txt"
fi

if [ -f "$SCRIPT_DIR/99_rollback.sh" ]; then
    cp -f "$SCRIPT_DIR/99_rollback.sh" "$BACKUP_DIR/99_rollback.sh"
    chmod 755 "$BACKUP_DIR/99_rollback.sh"
    echo "[OK]   Script de rollback autonome sauvegardé : $BACKUP_DIR/99_rollback.sh"
fi

sync
echo ""
echo "=== Contenu de $BACKUP_DIR ==="
sha256sum "$BACKUP_DIR/NavKitApp"
cat "$BACKUP_DIR/mctx_state_before.txt"
