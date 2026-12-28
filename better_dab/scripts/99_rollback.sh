#!/bin/sh
# 99_rollback.sh — Supprime Better DAB et restaure intégralement le comportement d'origine
# Usage :
#   sh /Data/mnt-wt/better_dab_backup/99_rollback.sh                 # Rollback Phase 1 (Hook + QML)
#   sh /Data/mnt-wt/better_dab_backup/99_rollback.sh --restore-dsp   # Rollback Phase 1 + reflash DSP stock
set -eu

RESTORE_DSP=0
if [ "${1:-}" = "--restore-dsp" ]; then
    RESTORE_DSP=1
fi

BACKUP_DIR=/Data/mnt-wt/better_dab_backup
DROPIN=/etc/systemd/system/brs-amfmcore.service.d/10-better-dab.conf
DROPIN_LEGACY=/etc/systemd/system/brs-amfmcore.service.d/better_dab.conf
LIB_DAB=/usr/lib/libbetter_dab.so
FLASHER_SYS=/usr/bin/dab_flasher
FLASHER_BKP="$BACKUP_DIR/dab_flasher"
QML_DIR=/mnt/mmc_ovip/media/datastore/ui/HMIApplications/Radio/qml/RadioHMILib
BKP_FLI="$BACKUP_DIR/DabApp_stock.fli"
MARKER_FILE="$BACKUP_DIR/dsp_flashed_mot.marker"

STOCK_SHA_NONDS="d82e43e16ac8f2d8a5b399a58530fa86aa85b07ec588ebfa671156f3c3e5133c"
STOCK_SHA_DS="370a6d547d14053c313ee298604401fad255092356718730af036175734e141b"
STOCK_SHA_PRESET_NONDS="8f5c2ac089863178382ce9a8fd48aa90002aa7b6d8702d47ce17d346d53feab0"
STOCK_SHA_PRESET_DS="80e9cdbf858dce35728611e782e7b77ce0a264e39bf98d5872dbbd6190301553"
STOCK_SHA_FLI="fa44b438501823997e20d8703157f36962932df6dd0d7ce04b0697b5f0c0f1da"

PROHIBIT_FILE=/run/prohibit_service_start
prohibit_set=0
brs_stopped=0
mount_root_rw=0
mount_ovip_rw=0

is_brscore_alive() {
    for c in /proc/[0-9]*/comm; do
        [ -r "$c" ] || continue
        read -r name < "$c" 2>/dev/null || continue
        if [ "$name" = "brsCore" ]; then
            return 0
        fi
    done
    return 1
}

cleanup() {
    if [ "$prohibit_set" -eq 1 ]; then
        rm -f "$PROHIBIT_FILE"
        prohibit_set=0
    fi
    if [ "$mount_ovip_rw" -eq 1 ]; then
        sync
        mount -o remount,ro /mnt/mmc_ovip 2>/dev/null || true
        mount_ovip_rw=0
    fi
    if [ "$mount_root_rw" -eq 1 ]; then
        sync
        mount -o remount,ro / 2>/dev/null || true
        mount_root_rw=0
    fi
    if [ "$brs_stopped" -eq 1 ]; then
        systemctl start brs-amfmcore.service 2>/dev/null || true
        brs_stopped=0
    fi
}
trap cleanup EXIT

echo "=== Rollback Better DAB ==="

# 1. Option Phase 2 : restauration du firmware DSP stock (utilise la copie persistante $FLASHER_BKP)
if [ "$RESTORE_DSP" -eq 1 ]; then
    FLASHER=""
    if [ -x "$FLASHER_BKP" ]; then
        FLASHER="$FLASHER_BKP"
    elif [ -x "$FLASHER_SYS" ]; then
        FLASHER="$FLASHER_SYS"
    fi
    if [ -z "$FLASHER" ] || [ ! -f "$BKP_FLI" ]; then
        echo "[ERREUR] Impossible de restaurer le DSP : dab_flasher ou $BKP_FLI introuvable."
        exit 2
    fi
    actual_fli=$(sha256sum "$BKP_FLI" | awk '{print $1}')
    if [ "$actual_fli" != "$STOCK_SHA_FLI" ]; then
        echo "[ERREUR] SHA-256 inattendu pour $BKP_FLI (attendu $STOCK_SHA_FLI, actuel $actual_fli)"
        exit 2
    fi
    "$FLASHER" verify "$BKP_FLI"

    echo "[INFO] Arrêt de brs-amfmcore.service (blocage temporaire de recovery) et reflash de DabApp_stock.fli (~2 min)..."
    touch "$PROHIBIT_FILE"
    prohibit_set=1
    brs_stopped=1
    systemctl stop brs-amfmcore.service 2>/dev/null || true
    i=0
    while [ "$i" -lt 10 ]; do
        if ! is_brscore_alive; then
            break
        fi
        sleep 1
        i=$((i + 1))
    done
    if is_brscore_alive; then
        systemctl kill -s SIGKILL brs-amfmcore.service 2>/dev/null || true
        sleep 1
    fi
    if ! "$FLASHER" probe; then
        echo "[ERREUR] Échec de la sonde Mask ROM (probe) — redémarrage de brs-amfmcore.service."
        exit 3
    fi
    if ! "$FLASHER" flash "$BKP_FLI"; then
        echo "[ERREUR] Échec du reflash SPI de DabApp_stock.fli — redémarrage de brs-amfmcore.service."
        echo "         Vous pouvez relancer : sh $BACKUP_DIR/99_rollback.sh --restore-dsp"
        exit 4
    fi
    rm -f "$MARKER_FILE"
    rm -f "$PROHIBIT_FILE"
    prohibit_set=0
    echo "[OK]   Firmware DSP stock restauré dans la flash NOR TI DRA416"
fi

# 2. Suppression du drop-in systemd, de libbetter_dab.so et de /usr/bin/dab_flasher
#    IMPORTANT : $BACKUP_DIR/dab_flasher est CONSERVÉ pour permettre --restore-dsp ultérieurement !
mount -o remount,rw /
mount_root_rw=1

rm -f "$DROPIN" "$DROPIN_LEGACY" "$LIB_DAB" "$FLASHER_SYS" /etc/better_dab/disable
rmdir /etc/systemd/system/brs-amfmcore.service.d 2>/dev/null || true
rmdir /etc/better_dab 2>/dev/null || true

# 3. Restauration des QML Radio stock sur /mnt/mmc_ovip
if [ -f "$QML_DIR/DAB_InfoOverlay.qml" ] || [ -f "$BACKUP_DIR/nonDS_RADIO_0001Skin.qml" ] || [ -f "$BACKUP_DIR/DS_RADIO_0001Skin.qml" ]; then
    mount -o remount,rw /mnt/mmc_ovip
    mount_ovip_rw=1

    if [ -f "$QML_DIR/DAB_InfoOverlay.qml" ]; then
        rm -f "$QML_DIR/DAB_InfoOverlay.qml"
        echo "[OK]   Supprimé : $QML_DIR/DAB_InfoOverlay.qml"
    fi

    if [ -f "$BACKUP_DIR/nonDS_RADIO_0001Skin.qml" ]; then
        cp -a "$BACKUP_DIR/nonDS_RADIO_0001Skin.qml" "$QML_DIR/Custom/nonDS/RADIO_0001Skin.qml"
        sha_nonds=$(sha256sum "$QML_DIR/Custom/nonDS/RADIO_0001Skin.qml" | awk '{print $1}')
        if [ "$sha_nonds" = "$STOCK_SHA_NONDS" ]; then
            echo "[OK]   Restauré (SHA-256 stock OK) : $QML_DIR/Custom/nonDS/RADIO_0001Skin.qml"
        else
            echo "[WARN] Restauré (SHA-256=$sha_nonds) : $QML_DIR/Custom/nonDS/RADIO_0001Skin.qml"
        fi
    fi

    if [ -f "$BACKUP_DIR/DS_RADIO_0001Skin.qml" ]; then
        cp -a "$BACKUP_DIR/DS_RADIO_0001Skin.qml" "$QML_DIR/Custom/DS/RADIO_0001Skin.qml"
        sha_ds=$(sha256sum "$QML_DIR/Custom/DS/RADIO_0001Skin.qml" | awk '{print $1}')
        if [ "$sha_ds" = "$STOCK_SHA_DS" ]; then
            echo "[OK]   Restauré (SHA-256 stock OK) : $QML_DIR/Custom/DS/RADIO_0001Skin.qml"
        else
            echo "[WARN] Restauré (SHA-256=$sha_ds) : $QML_DIR/Custom/DS/RADIO_0001Skin.qml"
        fi
    fi

    if [ -f "$BACKUP_DIR/nonDS_RADIO_0001_PresetList.qml" ]; then
        cp -a "$BACKUP_DIR/nonDS_RADIO_0001_PresetList.qml" "$QML_DIR/Custom/nonDS/RADIO_0001_PresetList.qml"
        sha_pn=$(sha256sum "$QML_DIR/Custom/nonDS/RADIO_0001_PresetList.qml" | awk '{print $1}')
        if [ "$sha_pn" = "$STOCK_SHA_PRESET_NONDS" ]; then
            echo "[OK]   Restauré (SHA-256 stock OK) : $QML_DIR/Custom/nonDS/RADIO_0001_PresetList.qml"
        else
            echo "[WARN] Restauré (SHA-256=$sha_pn) : $QML_DIR/Custom/nonDS/RADIO_0001_PresetList.qml"
        fi
    fi

    if [ -f "$BACKUP_DIR/DS_RADIO_0001_PresetList.qml" ]; then
        cp -a "$BACKUP_DIR/DS_RADIO_0001_PresetList.qml" "$QML_DIR/Custom/DS/RADIO_0001_PresetList.qml"
        sha_pd=$(sha256sum "$QML_DIR/Custom/DS/RADIO_0001_PresetList.qml" | awk '{print $1}')
        if [ "$sha_pd" = "$STOCK_SHA_PRESET_DS" ]; then
            echo "[OK]   Restauré (SHA-256 stock OK) : $QML_DIR/Custom/DS/RADIO_0001_PresetList.qml"
        else
            echo "[WARN] Restauré (SHA-256=$sha_pd) : $QML_DIR/Custom/DS/RADIO_0001_PresetList.qml"
        fi
    fi
fi

cleanup

# 4. Rechargement systemd & redémarrage propre des services Radio
rm -rf /tmp/better_dab_ipc
rm -f /tmp/better_dab/state.json /tmp/better_dab/better_dab.log /tmp/better_dab/cover_*
brs_stopped=0
systemctl daemon-reload
systemctl restart brs-amfmcore.service || true
sleep 2
systemctl restart ovip-sys-radio-app.service || true

echo ""
echo "=== Restauration Better DAB terminée ==="
if [ "$RESTORE_DSP" -eq 0 ] && [ -f "$MARKER_FILE" ]; then
    echo "[WARN] Le DSP TI DRA416 tourne encore sous DabApp_mot.fli (inoffensif en usage normal)."
    echo "       Pour reflasher le DSP d'origine à tout moment : sh $BACKUP_DIR/99_rollback.sh --restore-dsp"
elif [ "$RESTORE_DSP" -eq 0 ] && [ -f "$BKP_FLI" ]; then
    echo "[INFO] Note : une archive DSP stock existe ($BKP_FLI). Pour reflasher aussi le DSP d'origine, relancez avec --restore-dsp."
fi
