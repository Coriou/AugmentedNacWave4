#!/bin/sh
# 01_backup.sh — Sauvegarde persistante avant installation Better DAB
set -eu

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
MOD_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
BACKUP_DIR=/Data/mnt-wt/better_dab_backup
QML_DIR=/mnt/mmc_ovip/media/datastore/ui/HMIApplications/Radio/qml/RadioHMILib

STOCK_SHA_NONDS="d82e43e16ac8f2d8a5b399a58530fa86aa85b07ec588ebfa671156f3c3e5133c"
STOCK_SHA_DS="370a6d547d14053c313ee298604401fad255092356718730af036175734e141b"
STOCK_SHA_PRESET_NONDS="8f5c2ac089863178382ce9a8fd48aa90002aa7b6d8702d47ce17d346d53feab0"
STOCK_SHA_PRESET_DS="80e9cdbf858dce35728611e782e7b77ce0a264e39bf98d5872dbbd6190301553"
STOCK_SHA_FLI="fa44b438501823997e20d8703157f36962932df6dd0d7ce04b0697b5f0c0f1da"

mkdir -p "$BACKUP_DIR"

backup_file() {
    src="$1"
    dst="$BACKUP_DIR/$2"
    expected_sha="${3:-}"
    if [ ! -f "$src" ]; then
        echo "[SKIP] Absent : $src"
        return 0
    fi
    if [ -f "$dst" ]; then
        echo "[SKIP] Sauvegarde déjà présente : $dst"
        return 0
    fi
    if [ -n "$expected_sha" ]; then
        actual_sha=$(sha256sum "$src" | awk '{print $1}')
        if [ "$actual_sha" != "$expected_sha" ]; then
            echo "[ERREUR] Refus de sauvegarder $src : SHA-256 non stock !"
            echo "         attendu : $expected_sha"
            echo "         actuel  : $actual_sha"
            exit 1
        fi
    fi
    cp -a "$src" "$dst"
    echo "[OK]   Sauvegardé : $dst"
}

if [ -f /etc/systemd/system/brs-amfmcore.service ]; then
    backup_file /etc/systemd/system/brs-amfmcore.service "brs-amfmcore.service"
else
    backup_file /lib/systemd/system/brs-amfmcore.service "brs-amfmcore.service"
fi

backup_file "$QML_DIR/Custom/nonDS/RADIO_0001Skin.qml"       "nonDS_RADIO_0001Skin.qml"       "$STOCK_SHA_NONDS"
backup_file "$QML_DIR/Custom/DS/RADIO_0001Skin.qml"          "DS_RADIO_0001Skin.qml"          "$STOCK_SHA_DS"
backup_file "$QML_DIR/Custom/nonDS/RADIO_0001_PresetList.qml" "nonDS_RADIO_0001_PresetList.qml" "$STOCK_SHA_PRESET_NONDS"
backup_file "$QML_DIR/Custom/DS/RADIO_0001_PresetList.qml"    "DS_RADIO_0001_PresetList.qml"    "$STOCK_SHA_PRESET_DS"
backup_file "$MOD_DIR/build/DabApp_stock.fli"                "DabApp_stock.fli"               "$STOCK_SHA_FLI"

if [ -f "$MOD_DIR/build/dab_flasher" ]; then
    cp -f "$MOD_DIR/build/dab_flasher" "$BACKUP_DIR/dab_flasher"
    chmod 755 "$BACKUP_DIR/dab_flasher"
    echo "[OK]   Flasheur autonome sauvegardé : $BACKUP_DIR/dab_flasher"
fi

if [ -f "$SCRIPT_DIR/99_rollback.sh" ]; then
    cp -f "$SCRIPT_DIR/99_rollback.sh" "$BACKUP_DIR/99_rollback.sh"
    chmod 755 "$BACKUP_DIR/99_rollback.sh"
    echo "[OK]   Script de rollback copié : $BACKUP_DIR/99_rollback.sh"
else
    echo "[ERREUR] $SCRIPT_DIR/99_rollback.sh introuvable"
    exit 1
fi

if [ ! -f "$BACKUP_DIR/stock.sha256" ]; then
    sha256sum /usr/bin/brsCore \
        "$QML_DIR/Custom/nonDS/RADIO_0001Skin.qml" \
        "$QML_DIR/Custom/DS/RADIO_0001Skin.qml" \
        "$QML_DIR/Custom/nonDS/RADIO_0001_PresetList.qml" \
        "$QML_DIR/Custom/DS/RADIO_0001_PresetList.qml" \
        > "$BACKUP_DIR/stock.sha256" 2>/dev/null || true
    echo "[OK]   Manifeste SHA-256 stock enregistré : $BACKUP_DIR/stock.sha256"
else
    echo "[SKIP] Manifeste SHA-256 stock déjà présent : $BACKUP_DIR/stock.sha256"
fi

sync

echo ""
echo "=== Contenu de $BACKUP_DIR ==="
ls -la "$BACKUP_DIR"
