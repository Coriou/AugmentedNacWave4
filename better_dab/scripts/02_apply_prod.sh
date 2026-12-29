#!/bin/sh
# 02_apply_prod.sh — Installe Better DAB depuis l'archive chiffrée better_dab_payload.tar.gz.prod
# Déchiffrement AES-256-CBC via /proc/version (compatible OpenSSL 1.0.2k natif NAC Wave 4)
# Aucun binaire système modifié sur disque (LD_PRELOAD + QML Radio)
set -eu

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
MOD_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
PROD_ARCHIVE="${BDAB_ARCHIVE:-$MOD_DIR/better_dab_payload.tar.gz.prod}"
CLEAR_ARCHIVE="$MOD_DIR/better_dab_payload.tar.gz"
KEY_FILE="${BDAB_KEY_FILE:-/proc/version}"

BACKUP_DIR=/Data/mnt-wt/better_dab_backup
LIB_DAB=/usr/lib/libbetter_dab.so
FLASHER=/usr/bin/dab_flasher
DROPIN_DIR=/etc/systemd/system/brs-amfmcore.service.d
DROPIN=$DROPIN_DIR/10-better-dab.conf
QML_DIR=/mnt/mmc_ovip/media/datastore/ui/HMIApplications/Radio/qml/RadioHMILib

EXPECTED_SHA_BRSCORE_4407="98b892f3740cee89d26953fd743b2404ec04a027d9afc5e6954ebc18fb41f28a"
EXPECTED_SHA_BRSCORE_4406="fed91f6fda6919229e69fdb5fdca99921640b044da123f4c73bf5ef4b3d3bf71"
EXPECTED_SHA_LIB="425b2733059cce11fd7cff2d635fe3f5b303d4e9c7e48ba998c9e136231105e6"
EXPECTED_SHA_FLASHER="42236d0258e76cfab89cfe056a18418d65cc6a185f4cb1c65a2d833f854fa759"
EXPECTED_SHA_QML_OVERLAY="eedf44138e5fe3a1ddae1991357c44fe79fbf6f32f40c9526828c36408a1f11b"
EXPECTED_SHA_QML_NONDS="2eae359acf02a5a5efcc26b1dbda0cab28dd70e90d50dca86561fa6ae88b0497"
EXPECTED_SHA_QML_DS="d9644fbcb1bbcc9779cda89f57e043736ac414a327ad1ee86b82b06dc9862c1f"
EXPECTED_SHA_QML_PRESET_NONDS="fc3f8471a6662c04bf341fe7ba35d2b06e19f60e7a3e2de6f10ada66a30db595"
EXPECTED_SHA_QML_PRESET_DS="f1eeff532d137c562286d903bb983813a4b4762dcb11d3525a32c42c7787ee58"
EXPECTED_SHA_FLI_STOCK="fa44b438501823997e20d8703157f36962932df6dd0d7ce04b0697b5f0c0f1da"
EXPECTED_SHA_FLI_MOT="c55d4294ad376df5fd048e4c054259dab93ce3ee9519c7b5054af6ff98503b69"

if [ "$(id -u)" -ne 0 ]; then
    echo "[ERREUR] Doit être exécuté en root."
    exit 1
fi

# 1. Vérifier que les sauvegardes stock existent
for f in brs-amfmcore.service nonDS_RADIO_0001Skin.qml DS_RADIO_0001Skin.qml nonDS_RADIO_0001_PresetList.qml DS_RADIO_0001_PresetList.qml 99_rollback.sh; do
    if [ ! -f "$BACKUP_DIR/$f" ]; then
        echo "[ERREUR] Sauvegarde manquante ($BACKUP_DIR/$f) — exécutez ./scripts/01_backup.sh d'abord !"
        exit 1
    fi
done

# 2. Détecter le profil firmware sur /usr/bin/brsCore (44.07.33.32_NAC-r0 ou 44.06.44.22_NAC-r0)
cur_sha_brs=$(sha256sum /usr/bin/brsCore | awk '{print $1}')
case "$cur_sha_brs" in
    "$EXPECTED_SHA_BRSCORE_4407")
        FW_PROFILE="44.07.33.32_NAC-r0"
        ;;
    "$EXPECTED_SHA_BRSCORE_4406")
        FW_PROFILE="44.06.44.22_NAC-r0"
        if [ -z "${BDAB_ARCHIVE:-}" ] && [ -f "$MOD_DIR/better_dab_payload_44.06.tar.gz.prod" ]; then
            PROD_ARCHIVE="$MOD_DIR/better_dab_payload_44.06.tar.gz.prod"
        fi
        ;;
    *)
        echo "[ERREUR] /usr/bin/brsCore ne correspond à aucun firmware pris en charge !"
        echo "         attendu 44.07 : $EXPECTED_SHA_BRSCORE_4407"
        echo "         attendu 44.06 : $EXPECTED_SHA_BRSCORE_4406"
        echo "         actuel        : $cur_sha_brs"
        exit 1
        ;;
esac
echo "[OK]   Profil firmware détecté : $FW_PROFILE"

TMP_DIR=""
mount_root_rw=0
mount_ovip_rw=0
applied_ok=0

cleanup() {
    rc=$?
    if [ "$applied_ok" -eq 0 ] && [ "$rc" -ne 0 ]; then
        echo "[WARN] Échec en cours d'installation (code $rc) — restauration transactionnelle..."
        if [ "$mount_ovip_rw" -eq 1 ]; then
            rm -f "$QML_DIR/DAB_InfoOverlay.qml" "$QML_DIR"/*.tmp "$QML_DIR"/Custom/*/*.tmp 2>/dev/null || true
            [ -f "$BACKUP_DIR/nonDS_RADIO_0001Skin.qml" ]       && cp -a "$BACKUP_DIR/nonDS_RADIO_0001Skin.qml"       "$QML_DIR/Custom/nonDS/RADIO_0001Skin.qml" 2>/dev/null || true
            [ -f "$BACKUP_DIR/DS_RADIO_0001Skin.qml" ]          && cp -a "$BACKUP_DIR/DS_RADIO_0001Skin.qml"          "$QML_DIR/Custom/DS/RADIO_0001Skin.qml" 2>/dev/null || true
            [ -f "$BACKUP_DIR/nonDS_RADIO_0001_PresetList.qml" ] && cp -a "$BACKUP_DIR/nonDS_RADIO_0001_PresetList.qml" "$QML_DIR/Custom/nonDS/RADIO_0001_PresetList.qml" 2>/dev/null || true
            [ -f "$BACKUP_DIR/DS_RADIO_0001_PresetList.qml" ]    && cp -a "$BACKUP_DIR/DS_RADIO_0001_PresetList.qml"    "$QML_DIR/Custom/DS/RADIO_0001_PresetList.qml" 2>/dev/null || true
        fi
        if [ "$mount_root_rw" -eq 1 ]; then
            rm -f "$DROPIN" "$LIB_DAB.tmp" "$FLASHER.tmp" 2>/dev/null || true
        fi
    fi
    if [ -n "$TMP_DIR" ] && [ -d "$TMP_DIR" ]; then
        rm -rf "$TMP_DIR"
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
}
trap cleanup EXIT

extract_prod_archive() {
    archive="$1"
    for tool in openssl sha256sum dd tar gzip awk tr mktemp; do
        if ! command -v "$tool" >/dev/null 2>&1 && ! which "$tool" >/dev/null 2>&1; then
            echo "[ERREUR] Outil manquant pour le déchiffrement : $tool"
            exit 1
        fi
    done
    if [ -n "${BDAB_KEY_HEX:-}" ]; then
        KEY="$BDAB_KEY_HEX"
    else
        if [ ! -r "$KEY_FILE" ]; then
            echo "[ERREUR] Source de clé illisible : $KEY_FILE"
            exit 1
        fi
        KEY_DATA=$(tr -d '\r\n' < "$KEY_FILE" 2>/dev/null || true)
        if [ -z "$KEY_DATA" ]; then
            echo "[ERREUR] Source de clé vide : $KEY_FILE"
            exit 1
        fi
        KEY=$(printf '%s' "$KEY_DATA" | sha256sum | awk '{print $1}')
    fi
    HEADER=$(dd if="$archive" bs=40 count=1 2>/dev/null | tr -d '\r\n')
    case "$HEADER" in
        BDAB01:*) IV=${HEADER#BDAB01:} ;;
        *)
            echo "[ERREUR] En-tête d'archive chiffrée invalide : $archive"
            exit 1 ;;
    esac
    TMP_DIR=$(mktemp -d /tmp/better_dab_install.XXXXXX)
    if ! dd if="$archive" bs=40 skip=1 2>/dev/null \
         | openssl enc -d -aes-256-cbc -K "$KEY" -iv "$IV" > "$TMP_DIR/payload.tar.gz" 2>/dev/null; then
        echo "[ERREUR] Échec du déchiffrement de $archive (firmware /proc/version incompatible ou archive corrompue)"
        exit 1
    fi
    if ! gzip -t "$TMP_DIR/payload.tar.gz" 2>/dev/null \
       || ! tar xzf "$TMP_DIR/payload.tar.gz" -C "$TMP_DIR" 2>/dev/null; then
        echo "[ERREUR] Archive déchiffrée invalide ou corrompue : $archive"
        exit 1
    fi
    rm -f "$TMP_DIR/payload.tar.gz"
    echo "[OK] Archive chiffrée (.prod) déchiffrée"
}

if [ -n "${BDAB_ARCHIVE:-}" ]; then
    if [ ! -f "$BDAB_ARCHIVE" ]; then
        echo "[ERREUR] Archive introuvable : $BDAB_ARCHIVE"
        exit 1
    fi
    FIRST_HDR=$(dd if="$BDAB_ARCHIVE" bs=7 count=1 2>/dev/null || true)
    if [ "$FIRST_HDR" = "BDAB01:" ]; then
        extract_prod_archive "$BDAB_ARCHIVE"
    else
        TMP_DIR=$(mktemp -d /tmp/better_dab_install.XXXXXX)
        tar xzf "$BDAB_ARCHIVE" -C "$TMP_DIR"
        echo "[INFO] Archive en clair extraite : $BDAB_ARCHIVE"
    fi
elif [ -f "$PROD_ARCHIVE" ]; then
    extract_prod_archive "$PROD_ARCHIVE"
elif [ -f "$CLEAR_ARCHIVE" ]; then
    TMP_DIR=$(mktemp -d /tmp/better_dab_install.XXXXXX)
    tar xzf "$CLEAR_ARCHIVE" -C "$TMP_DIR"
    echo "[INFO] Archive .prod absente — fallback sur archive en clair (.tar.gz)"
else
    echo "[ERREUR] Aucune archive payload trouvée ($PROD_ARCHIVE ou $CLEAR_ARCHIVE)"
    exit 1
fi

verify_and_install() {
    src="$1"
    dst="$2"
    expected="$3"
    mode="$4"
    if [ ! -f "$src" ]; then
        echo "[ERREUR] Fichier manquant dans l'archive : $src"
        exit 1
    fi
    actual=$(sha256sum "$src" | awk '{print $1}')
    if [ "$actual" != "$expected" ]; then
        echo "[ERREUR] SHA-256 inattendu pour $src (attendu $expected, actuel $actual)"
        exit 1
    fi
    cp -f "$src" "$dst.tmp"
    chmod "$mode" "$dst.tmp"
    mv "$dst.tmp" "$dst"
    echo "[OK]   $dst ($actual)"
}

# 3. Déploiement des binaires
mount -o remount,rw /
mount_root_rw=1

verify_and_install "$TMP_DIR/libbetter_dab.so" "$LIB_DAB" "$EXPECTED_SHA_LIB" 755
verify_and_install "$TMP_DIR/dab_flasher" "$FLASHER" "$EXPECTED_SHA_FLASHER" 755
cp -f "$FLASHER" "$BACKUP_DIR/dab_flasher"
chmod 755 "$BACKUP_DIR/dab_flasher"

mkdir -p /etc/better_dab "$DROPIN_DIR"
rm -f /etc/better_dab/disable "$DROPIN_DIR/better_dab.conf"
cat > "$DROPIN" <<'EOF_DROPIN'
[Service]
Environment="LD_PRELOAD=/usr/lib/libbetter_dab.so"
EOF_DROPIN
chmod 644 "$DROPIN"
echo "[OK]   Drop-in systemd : $DROPIN"

# 4. Déploiement des QML
mount -o remount,rw /mnt/mmc_ovip
mount_ovip_rw=1

verify_and_install "$TMP_DIR/DAB_InfoOverlay.qml"                "$QML_DIR/DAB_InfoOverlay.qml"                "$EXPECTED_SHA_QML_OVERLAY"      644
verify_and_install "$TMP_DIR/nonDS_RADIO_0001Skin.qml"         "$QML_DIR/Custom/nonDS/RADIO_0001Skin.qml"         "$EXPECTED_SHA_QML_NONDS"        644
verify_and_install "$TMP_DIR/DS_RADIO_0001Skin.qml"            "$QML_DIR/Custom/DS/RADIO_0001Skin.qml"            "$EXPECTED_SHA_QML_DS"           644
verify_and_install "$TMP_DIR/nonDS_RADIO_0001_PresetList.qml"  "$QML_DIR/Custom/nonDS/RADIO_0001_PresetList.qml"  "$EXPECTED_SHA_QML_PRESET_NONDS" 644
verify_and_install "$TMP_DIR/DS_RADIO_0001_PresetList.qml"     "$QML_DIR/Custom/DS/RADIO_0001_PresetList.qml"     "$EXPECTED_SHA_QML_PRESET_DS"    644

sync
mount -o remount,ro /mnt/mmc_ovip 2>/dev/null || true
mount_ovip_rw=0
sync
mount -o remount,ro / 2>/dev/null || true
mount_root_rw=0

# 5. Déploiement des firmwares DSP (stock -> backup persistant, MOT -> build/ pour Phase 2)
verify_and_install "$TMP_DIR/DabApp_stock.fli" "$BACKUP_DIR/DabApp_stock.fli" "$EXPECTED_SHA_FLI_STOCK" 644
mkdir -p "$MOD_DIR/build"
verify_and_install "$TMP_DIR/DabApp_mot.fli" "$MOD_DIR/build/DabApp_mot.fli" "$EXPECTED_SHA_FLI_MOT" 644
sync

applied_ok=1

# 5. Redémarrage propre avec filet kill-switch
mkdir -p /tmp/better_dab_ipc
chmod 755 /tmp/better_dab_ipc
rm -f /tmp/better_dab_ipc/better_dab.log /tmp/better_dab_ipc/.crash_guard

systemctl daemon-reload
if ! systemctl restart brs-amfmcore.service; then
    echo "[ERREUR] brs-amfmcore.service n'a pas démarré — activation automatique du kill-switch !"
    mount -o remount,rw / 2>/dev/null || true
    touch /etc/better_dab/disable
    sync
    mount -o remount,ro / 2>/dev/null || true
    systemctl restart brs-amfmcore.service || true
    exit 1
fi

sleep 2
systemctl restart ovip-sys-radio-app.service || true

echo ""
echo "=== Better DAB (.prod) installé avec succès ==="
echo "Rollback autonome : sh $BACKUP_DIR/99_rollback.sh"
