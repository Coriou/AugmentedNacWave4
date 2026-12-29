#!/bin/sh
# 03_flash_dsp_phase2.sh — Phase 2 (optionnelle) : Flash DSP TI DRA416 (DabApp_mot.fli) pour pochettes MOT Slideshow
# PRÉREQUIS :
#   - Phase 1 installée et validée (02_apply_better_dab.sh)
#   - Moteur tournant ou alimentation 12V stabilisée (ne PAS couper le contact pendant ~2 min)
#   - Fichier DabApp_stock.fli présent (archive de rollback garantie sur /Data/mnt-wt/better_dab_backup/)
set -eu

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
MOD_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
BACKUP_DIR=/Data/mnt-wt/better_dab_backup
FLASHER=/usr/bin/dab_flasher
if [ ! -x "$FLASHER" ] && [ -x "$BACKUP_DIR/dab_flasher" ]; then
    FLASHER="$BACKUP_DIR/dab_flasher"
fi

if [ -n "${1:-}" ]; then
    STOCK_FLI="$1"
else
    STOCK_FLI="$BACKUP_DIR/DabApp_stock.fli"
    if [ ! -f "$STOCK_FLI" ] && [ -f "$MOD_DIR/build/DabApp_stock.fli" ]; then
        STOCK_FLI="$MOD_DIR/build/DabApp_stock.fli"
    fi
fi

if [ -n "${2:-}" ]; then
    PATCHED_FLI="$2"
else
    PATCHED_FLI="$MOD_DIR/build/DabApp_mot.fli"
fi
BKP_FLI="$BACKUP_DIR/DabApp_stock.fli"
MARKER_FILE="$BACKUP_DIR/dsp_flashed_mot.marker"

EXPECTED_SHA_STOCK_FLI="fa44b438501823997e20d8703157f36962932df6dd0d7ce04b0697b5f0c0f1da"
EXPECTED_SHA_STOCK_FLI_4406="e66cb17992f6676f8d047d5d8872d9da96e4cbbe29efb10d30ac8fa9de552d14"
EXPECTED_SHA_MOT_FLI="c55d4294ad376df5fd048e4c054259dab93ce3ee9519c7b5054af6ff98503b69"

echo "=== Better DAB Phase 2 : Flash DSP TI DRA416 (MOT Slideshow) ==="

if [ "$(id -u)" -ne 0 ]; then
    echo "[ERREUR] Doit être exécuté en root."
    exit 1
fi

if [ ! -x "$FLASHER" ]; then
    echo "[ERREUR] $FLASHER introuvable — exécutez 02_apply_better_dab.sh d'abord !"
    exit 1
fi

if [ ! -f "$BACKUP_DIR/99_rollback.sh" ]; then
    echo "[ERREUR] Sauvegarde manquante dans $BACKUP_DIR — exécutez 01_backup.sh d'abord !"
    exit 1
fi

if [ ! -f "$STOCK_FLI" ]; then
    echo "[ERREUR] Image stock manquante : $STOCK_FLI"
    echo "         Fournissez le firmware stock DabApp.fli (44.07.33.32_NAC-r0) pour garantir le rollback."
    echo "         Usage : ./03_flash_dsp_phase2.sh <DabApp_stock.fli> [DabApp_mot.fli]"
    exit 1
fi

if [ ! -f "$PATCHED_FLI" ]; then
    echo "[ERREUR] Image patchée manquante : $PATCHED_FLI"
    exit 1
fi

# 1. Vérification SHA-256 + intégrité FLI (magic + CRC-32) des deux images AVANT de toucher au matériel
echo "[1/5] Vérification SHA-256 & CRC-32 de DabApp_stock.fli..."
actual_stock=$(sha256sum "$STOCK_FLI" | awk '{print $1}')
if [ "$actual_stock" != "$EXPECTED_SHA_STOCK_FLI" ] && [ "$actual_stock" != "$EXPECTED_SHA_STOCK_FLI_4406" ]; then
    echo "[ERREUR] SHA-256 inattendu pour $STOCK_FLI"
    echo "         attendu 44.07 : $EXPECTED_SHA_STOCK_FLI"
    echo "         attendu 44.06 : $EXPECTED_SHA_STOCK_FLI_4406"
    echo "         actuel        : $actual_stock"
    exit 1
fi
"$FLASHER" verify "$STOCK_FLI"

if [ ! -f "$BKP_FLI" ]; then
    cp -a "$STOCK_FLI" "$BKP_FLI"
    sync
    echo "[OK]   Archive de rollback DSP stock sauvegardée : $BKP_FLI"
else
    echo "[SKIP] Archive de rollback DSP stock déjà présente : $BKP_FLI"
fi

echo "[2/5] Vérification SHA-256 & CRC-32 de DabApp_mot.fli..."
actual_mot=$(sha256sum "$PATCHED_FLI" | awk '{print $1}')
if [ "$actual_mot" != "$EXPECTED_SHA_MOT_FLI" ]; then
    echo "[ERREUR] SHA-256 inattendu pour $PATCHED_FLI"
    echo "         attendu : $EXPECTED_SHA_MOT_FLI"
    echo "         actuel  : $actual_mot"
    exit 1
fi
"$FLASHER" verify "$PATCHED_FLI"

# 2. Arrêt propre de brs-amfmcore.service (bloque recovery@brs-amfmcore:2.service via /run/prohibit_service_start)
PROHIBIT_FILE=/run/prohibit_service_start
prohibit_set=0
brs_stopped=0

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
    if [ "$brs_stopped" -eq 1 ]; then
        systemctl start brs-amfmcore.service 2>/dev/null || true
        brs_stopped=0
    fi
}
trap cleanup EXIT

echo "[3/5] Arrêt de brs-amfmcore.service (blocage temporaire de recovery)..."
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
if is_brscore_alive; then
    echo "[ERREUR] brsCore est toujours actif — abandon AVANT toute action sur /dev/spidev2.1."
    exit 2
fi

# 3. Sonde matérielle NON DESTRUCTIVE du Mask ROM TI avant tout effacement NOR
echo "[4/5] Sonde non destructive TI Mask ROM (dab_flasher probe)..."
if ! "$FLASHER" probe; then
    echo "[ERREUR] Échec de la sonde Mask ROM ! Abandon AVANT toute modification de la flash NOR."
    exit 2
fi

# 4. Flash de DabApp_mot.fli (~2 minutes) avec auto-recovery stock en cas d'échec
echo "[5/5] Flash de DabApp_mot.fli en cours (NE COUPEZ PAS LE CONTACT ! ~2 min)..."
if ! "$FLASHER" flash "$PATCHED_FLI"; then
    echo "[WARN] Échec du flash ! Tentative de restauration automatique avec $BKP_FLI..."
    "$FLASHER" flash "$BKP_FLI" || true
    exit 3
fi

echo "flashed_sha256=$EXPECTED_SHA_MOT_FLI" > "$MARKER_FILE"
sync

echo "[INFO] Redémarrage de brs-amfmcore.service..."
rm -f "$PROHIBIT_FILE"
prohibit_set=0
systemctl start brs-amfmcore.service
brs_stopped=0
sleep 3
if ! systemctl is-active --quiet brs-amfmcore.service; then
    echo "[WARN] brs-amfmcore.service n'est pas actif — vérifiez : systemctl status brs-amfmcore.service"
    systemctl status brs-amfmcore.service --no-pager || true
    exit 4
fi

echo ""
echo "=== Better DAB Phase 2 (MOT Slideshow DSP) flashé avec succès ==="
echo "Syntonisez une station DAB+ (ex. FIP, France Inter, Nova, RFM) puis vérifiez :"
echo "  grep -i mot /tmp/better_dab_ipc/better_dab.log"
echo "  ls -la /tmp/better_dab_ipc/cover_*"
echo "Rollback intégral (Phase 1 + DSP stock) : sh $BACKUP_DIR/99_rollback.sh --restore-dsp"
