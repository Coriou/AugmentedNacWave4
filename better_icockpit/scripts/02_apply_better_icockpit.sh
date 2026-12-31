#!/bin/sh
# 02_apply_better_icockpit.sh — Installation unifiée 100 % mémoire (LD_PRELOAD)
#   - Zéro binaire stock modifié sur /usr, zéro QML modifié sur /mnt/mmc_ovip
#   - Plein écran 1920x720 (CarPlay + Android Auto) via fshook + aahook
#   - Second écran i-Cockpit (/dev/fb2 VPU #2 + GLES2 zero-copy) + TBT natif
# Cibles : NAC Wave4 44.07.33.32_NAC-r0 et 44.06.44.22_NAC-r0
set -eu

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
MOD_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
BACKUP_DIR=/Data/mnt-wt/better_icockpit_backup
ROLLBACK_SRC="$SCRIPT_DIR/99_rollback.sh"

PROFILE="44.07.33.32_NAC-r0"
if [ -e /usr/lib/cinemo/libNmeCarPlay.so ]; then
    NCP_SHA=$(sha256sum /usr/lib/cinemo/libNmeCarPlay.so 2>/dev/null | awk '{print $1}')
    if [ "$NCP_SHA" = "5535f0011af8cd7d05f9ecadf8eadf5e1bdf7920a25a6cb895e3e326cf239c0f" ]; then
        PROFILE="44.06.44.22_NAC-r0"
    fi
fi

PROD_ARCHIVE="${BICP_ARCHIVE:-$MOD_DIR/better_icockpit_payload.tar.gz.prod}"
if [ -z "${BICP_ARCHIVE:-}" ] && [ "$PROFILE" = "44.06.44.22_NAC-r0" ] && [ -f "$MOD_DIR/better_icockpit_payload_44.06.tar.gz.prod" ]; then
    PROD_ARCHIVE="$MOD_DIR/better_icockpit_payload_44.06.tar.gz.prod"
fi
CLEAR_ARCHIVE="$MOD_DIR/better_icockpit_payload.tar.gz"
KEY_FILE="${BICP_KEY_FILE:-/proc/version}"

TMP_DIR=""
MOUNTED_RW=0

cleanup() {
    if [ -n "$TMP_DIR" ] && [ -d "$TMP_DIR" ]; then
        rm -rf "$TMP_DIR"
    fi
    if [ "$MOUNTED_RW" -eq 1 ]; then
        sync
        mount -o remount,ro / 2>/dev/null || true
    fi
}
trap cleanup EXIT

extract_prod_archive() {
    archive="$1"
    if [ -n "${BICP_KEY_HEX:-}" ]; then
        KEY="$BICP_KEY_HEX"
    else
        KEY_DATA=$(tr -d '\r\n' < "$KEY_FILE" 2>/dev/null || true)
        [ -n "$KEY_DATA" ] || { echo "[ERREUR] Source de clé vide : $KEY_FILE"; exit 1; }
        KEY=$(printf '%s' "$KEY_DATA" | sha256sum | awk '{print $1}')
    fi
    HEADER=$(dd if="$archive" bs=40 count=1 2>/dev/null | tr -d '\r\n')
    case "$HEADER" in
        BICP01:*) IV=${HEADER#BICP01:} ;;
        *) echo "[ERREUR] En-tête archive chiffrée invalide"; exit 1 ;;
    esac
    TMP_DIR=$(mktemp -d /tmp/better_icockpit_install.XXXXXX)
    dd if="$archive" bs=40 skip=1 2>/dev/null \
        | openssl enc -d -aes-256-cbc -K "$KEY" -iv "$IV" > "$TMP_DIR/payload.tar.gz"
    tar xzf "$TMP_DIR/payload.tar.gz" -C "$TMP_DIR"
    rm -f "$TMP_DIR/payload.tar.gz"
    echo "[OK] Archive chiffrée (.prod) déchiffrée"
}

if [ -f "$PROD_ARCHIVE" ]; then
    extract_prod_archive "$PROD_ARCHIVE"
    SRC_ROOT="$TMP_DIR"
elif [ -f "$CLEAR_ARCHIVE" ]; then
    TMP_DIR=$(mktemp -d /tmp/better_icockpit_install.XXXXXX)
    tar xzf "$CLEAR_ARCHIVE" -C "$TMP_DIR"
    SRC_ROOT="$TMP_DIR"
else
    SRC_ROOT=""
fi

if [ -n "$SRC_ROOT" ]; then
    BIN_SRC="$SRC_ROOT/better_icockpitd"
    INTRO_SRC="$SRC_ROOT/nac_intro_arm"
    HOOK_SRC="$SRC_ROOT/libbetter_icockpit_hook.so"
    AAHOOK_SRC="$SRC_ROOT/libbetter_icockpit_aahook.so"
    FSHOOK_SRC="$SRC_ROOT/libbetter_icockpit_fshook.so"
    NAVHOOK_SRC="$SRC_ROOT/libbetter_icockpit_navhook.so"
    MEDIAHOOK_SRC="$SRC_ROOT/libbetter_icockpit_mediahook.so"
    CONF_SRC="$SRC_ROOT/better_icockpit.conf"
else
    BIN_SRC="$MOD_DIR/src/better_icockpitd"
    INTRO_SRC="$MOD_DIR/src/nac_intro_arm"
    HOOK_SRC="$MOD_DIR/src/libbetter_icockpit_hook.so"
    AAHOOK_SRC="$MOD_DIR/src/libbetter_icockpit_aahook.so"
    FSHOOK_SRC="$MOD_DIR/src/libbetter_icockpit_fshook.so"
    NAVHOOK_SRC="$MOD_DIR/src/libbetter_icockpit_navhook.so"
    MEDIAHOOK_SRC="$MOD_DIR/src/libbetter_icockpit_mediahook.so"
    CONF_SRC="$MOD_DIR/better_icockpit.conf"
fi

for f in "$BIN_SRC" "$INTRO_SRC" "$HOOK_SRC" "$AAHOOK_SRC" "$FSHOOK_SRC" "$NAVHOOK_SRC" "$MEDIAHOOK_SRC" "$CONF_SRC" "$ROLLBACK_SRC"; do
    [ -f "$f" ] || { echo "[ERREUR] Fichier introuvable : $f"; exit 1; }
done

EXPECTED_SHA="fe5ecc82267a5050e3cb2f8779cad56bda67b53f0c68d575e7c14d130d390aa4"
EXPECTED_INTRO_SHA="235e7f24d501a9f5f3b51f4318ddecebaf508facacd0ea664bb5d1c436599016"
EXPECTED_HOOK_SHA="04d074db5b2d65ab6d15c9c92ab3c9e9354f2f19f10dcca15aa01c63dbc52b99"
EXPECTED_AAHOOK_SHA="0531257e48a92acff76e2105ae414feb1d43373955b942204332bd63fb595f91"
EXPECTED_FSHOOK_SHA="aba0df850e436cbcfd1bdd07479ef4ddff985e685f8421d7b4edeed888d5198b"
EXPECTED_NAVHOOK_SHA="013952413376f1c1f92bb9636f59c834e2bb267fb26f8f78eafb81bd4f9c4f19"
EXPECTED_MEDIAHOOK_SHA="498de1ece87c9d50708044a2e87ad669e219267f7f5e566861b024a118a2f8fc"

EXPECTED_SHA_4406="839c1fcc04701b7fe3737596ce7c320b9cbc49fc3123925ce7142d484a36d844"
EXPECTED_INTRO_SHA_4406="7cc9d304905435e8dfde4ee50b26f6d676be3831d9d397bf549ce71baa66594e"
EXPECTED_HOOK_SHA_4406="f1da06085be80890015301a7f3509b9cbca32d9dda05eda130907cc8df500b40"
EXPECTED_AAHOOK_SHA_4406="1780866d4214156c84a92c4f10d699558219c14c64e1b5b881853d38969b4e68"
EXPECTED_FSHOOK_SHA_4406="a1d630d5d84692ad03433b91457e4bc15a0df5492bec07f4b9d2b6fd8899eeb4"
EXPECTED_NAVHOOK_SHA_4406="1846f85f093482554a774405d0da47df930f7dce9e6b379e6f4bec155de66bc4"
EXPECTED_MEDIAHOOK_SHA_4406="e337080b2d34134486abe4f5a3d94ba5dfb27e350e54b78ca2aebcf0a6ea9963"

verify_sha() {
    actual=$(sha256sum "$1" | awk '{print $1}')
    exp="$2"
    if [ "$PROFILE" = "44.06.44.22_NAC-r0" ] && [ -n "${3:-}" ]; then
        exp="$3"
    fi
    if [ "$actual" != "$exp" ]; then
        echo "[ERREUR] SHA-256 inattendu pour $1 ($actual != $exp)"
        exit 1
    fi
}
verify_sha "$BIN_SRC"       "$EXPECTED_SHA"       "$EXPECTED_SHA_4406"
verify_sha "$INTRO_SRC"     "$EXPECTED_INTRO_SHA" "$EXPECTED_INTRO_SHA_4406"
verify_sha "$HOOK_SRC"      "$EXPECTED_HOOK_SHA"  "$EXPECTED_HOOK_SHA_4406"
verify_sha "$AAHOOK_SRC"    "$EXPECTED_AAHOOK_SHA" "$EXPECTED_AAHOOK_SHA_4406"
verify_sha "$FSHOOK_SRC"    "$EXPECTED_FSHOOK_SHA" "$EXPECTED_FSHOOK_SHA_4406"
verify_sha "$NAVHOOK_SRC"   "$EXPECTED_NAVHOOK_SHA" "$EXPECTED_NAVHOOK_SHA_4406"
verify_sha "$MEDIAHOOK_SRC" "$EXPECTED_MEDIAHOOK_SHA" "$EXPECTED_MEDIAHOOK_SHA_4406"

mount -o remount,rw /
MOUNTED_RW=1

# 1. Config plein écran Android Auto (/etc/nac-aa.cf) + copie QML redirigée en mémoire
cat > /etc/nac-aa.cf << 'EOF'
readFromFile=true
screenWidth=1920
screenHeight=1080
widthMargin=0
heigthMargin=360
videoDPI=240
videoResolution=1080p
EOF
chmod 644 /etc/nac-aa.cf

# Nettoyage d'un éventuel ancien override QML devenu inutile (patch x=0 via showSubsurface)
rm -rf /usr/share/better_icockpit

# 2. Déploiement du démon unifié et des 5 hooks LD_PRELOAD
cp -f "$BIN_SRC"       /usr/bin/better_icockpitd
cp -f "$INTRO_SRC"     /usr/bin/nac_intro_arm
cp -f "$HOOK_SRC"      /usr/lib/libbetter_icockpit_hook.so
cp -f "$AAHOOK_SRC"    /usr/lib/libbetter_icockpit_aahook.so
cp -f "$FSHOOK_SRC"    /usr/lib/libbetter_icockpit_fshook.so
cp -f "$NAVHOOK_SRC"   /usr/lib/libbetter_icockpit_navhook.so
cp -f "$MEDIAHOOK_SRC" /usr/lib/libbetter_icockpit_mediahook.so
chmod 0755 /usr/bin/better_icockpitd \
           /usr/bin/nac_intro_arm \
           /usr/lib/libbetter_icockpit_hook.so \
           /usr/lib/libbetter_icockpit_aahook.so \
           /usr/lib/libbetter_icockpit_fshook.so \
           /usr/lib/libbetter_icockpit_navhook.so \
           /usr/lib/libbetter_icockpit_mediahook.so

# Migration depuis better_icockpit_cp (si présent)
systemctl stop better-icockpit-cp.service 2>/dev/null || true
systemctl disable better-icockpit-cp.service 2>/dev/null || true
rm -f /etc/systemd/system/better-icockpit-cp.service /usr/bin/better_icockpit_cpd /tmp/better_icockpit_cp.sock
rm -f /usr/lib/libbetter_icockpit_genkit_hook.so /etc/systemd/system/genkit.service.d/better-icockpit.conf

# Rollback automatique d'extended_carplay (si présent sur disque avec sauvegarde stock valide)
EXT_CP_BKP=/Data/mnt-wt/extended_carplay_backup
restore_ext_cp_if_needed() {
    dst="$1"
    patched_sha="$2"
    stock_sha="$3"
    mode="${4:-}"
    cur_sha=$(sha256sum "$dst" 2>/dev/null | awk '{print $1}')
    [ "$cur_sha" = "$patched_sha" ] || return 0
    base=$(basename "$dst")
    bkp="$EXT_CP_BKP/$base"
    if [ ! -f "$bkp" ]; then
        echo "[WARN] $base patché par extended_carplay mais sauvegarde absente ($bkp) — fshook reste compatible"
        return 0
    fi
    bkp_sha=$(sha256sum "$bkp" 2>/dev/null | awk '{print $1}')
    if [ "$bkp_sha" != "$stock_sha" ]; then
        echo "[WARN] Sauvegarde $bkp SHA-256 inattendu ($bkp_sha != $stock_sha) — restauration ignorée"
        return 0
    fi
    chmod u+w "$dst" 2>/dev/null || true
    cp -f "$bkp" "$dst"
    [ -z "$mode" ] || chmod "$mode" "$dst" 2>/dev/null || true
    echo "[OK] extended_carplay rollback auto : $base restauré en version stock"
}

if [ "$PROFILE" = "44.07.33.32_NAC-r0" ]; then
    restore_ext_cp_if_needed /usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0 \
        e1457407cbdb8200f987b898ac314498b74711547e57c95024409b6186393024 \
        6841e16cdba3536285cbc9f2ebaaed29dffe1567aa2b7b9b72217464b6288245
    restore_ext_cp_if_needed /usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0 \
        d043f2bdc1bfefccae3e43dc945e4a5ea5e451e003ec62e03b14bb66f22b5e21 \
        d413022b0a324ac14c890c90892cc3ba246786a1d2e7e36a366f03d4d7c18377 555
    restore_ext_cp_if_needed /usr/lib/ovip/Conn/libPhoneHMILib.so.1.0.0 \
        97d9ab1669c5a998755b7da526dedebc3f0ad0b3e55718bd0b4874b9e4ad9bc7 \
        414cd00aae1e177f056e219dcc5126bf91e9754926c4bbaacb1c85a927c066eb
    restore_ext_cp_if_needed /usr/lib/ovip/HMIInternal/HMIInternalApplication/libHMIInternalApplication.so.1.0.0 \
        f3a63b44bc4aad5bdaa24e8a8f14030d4771e603c9b251e7a3ff69606fbb0a87 \
        aa2364a06f826f4562da9aa063e6909fadd9ac30287f1a8337671b18101483b6
else
    restore_ext_cp_if_needed /usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0 \
        96feb65ecdb3555715a829e0d158631583f3b10624fc68268351dc34324b9377 \
        d42206d268a5830023f14f9dc6a5445984767a574d37e1b3bc75b257f1f6924d
    restore_ext_cp_if_needed /usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0 \
        28fdbe64fef6bca0afda7c69b343da48290b9839b6011b897b87c1ade1499ce9 \
        e436e7bce9973174b7040797957a845e30e312ae774404bb9ed87ea76e2d4b1a 555
    restore_ext_cp_if_needed /usr/lib/ovip/Conn/libPhoneHMILib.so.1.0.0 \
        ca6db9b10327ea29e463ab872c31984349556e67df6c05dcb9abec35d35d3511 \
        8f50e3208dbd65c78a6af3f0abd303e8c606d6d1d4d650ab2a365918d2de7b0f
    restore_ext_cp_if_needed /usr/lib/ovip/HMIInternal/HMIInternalApplication/libHMIInternalApplication.so.1.0.0 \
        6470f091d1a3f307a81e6dcab3c42d53ebfe68749a612d98a2559ff2bd6495d9 \
        5c6657d3ccad1ee0a0239b1a1952ebe86c24fa1507b5da8f4fe7bfe1c6be1c9d
fi

# 3. Drop-ins systemd LD_PRELOAD
for d in \
    mms.service.d \
    mms-device-monitor.service.d \
    oip-pi-dipo.service.d \
    oip-pi-androidauto.service.d \
    ovip-sys-conn-carplayapplication.service.d \
    ovip-sys-conn-phone-app.service.d \
    ovip-sys-hmi-uifwkappprocess.service.d \
    ovip-sys-connsrv-androidauto.service.d \
    navapp.service.d \
    ovip-core-ssw-export-controller.service.d \
    ovip-core-ssw-export-protocol.service.d \
    ovip-sys-media-app.service.d
do
    mkdir -p "/etc/systemd/system/$d"
done

cat << 'EOF' > /etc/systemd/system/mms.service.d/better-icockpit.conf
[Service]
Environment=LD_PRELOAD=/usr/lib/libbetter_icockpit_hook.so
EOF
cat << 'EOF' > /etc/systemd/system/mms-device-monitor.service.d/better-icockpit.conf
[Service]
Environment=LD_PRELOAD=/usr/lib/libbetter_icockpit_hook.so
EOF
cat << 'EOF' > /etc/systemd/system/oip-pi-dipo.service.d/better-icockpit.conf
[Service]
Environment=LD_PRELOAD=/usr/lib/libbetter_icockpit_hook.so
EOF
cat << 'EOF' > /etc/systemd/system/oip-pi-androidauto.service.d/better-icockpit.conf
[Service]
Environment=LD_PRELOAD=/usr/lib/libbetter_icockpit_aahook.so
EOF
cat << 'EOF' > /etc/systemd/system/ovip-sys-conn-carplayapplication.service.d/better-icockpit.conf
[Service]
Environment=LD_PRELOAD=/usr/lib/libbetter_icockpit_fshook.so
EOF
cat << 'EOF' > /etc/systemd/system/ovip-sys-conn-phone-app.service.d/better-icockpit.conf
[Service]
Environment=LD_PRELOAD=/usr/lib/libbetter_icockpit_fshook.so
EOF
cat << 'EOF' > /etc/systemd/system/ovip-sys-connsrv-androidauto.service.d/better-icockpit.conf
[Service]
Environment=LD_PRELOAD=/usr/lib/libbetter_icockpit_fshook.so
EOF

# Chaînage automatique LD_PRELOAD si better_camera est installé sur ovip-sys-hmi-uifwkappprocess
if [ -f /usr/lib/ovip/Vehicle/libbetter_camera_hmi.so ]; then
    cat << 'EOF' > /etc/systemd/system/ovip-sys-hmi-uifwkappprocess.service.d/zz-better-icockpit.conf
[Service]
Environment="LD_PRELOAD=/usr/lib/ovip/Vehicle/libbetter_camera_hmi.so:/usr/lib/libbetter_icockpit_fshook.so"
EOF
    echo "[OK] ovip-sys-hmi-uifwkappprocess chaîné avec better_camera_hmi.so"
else
    cat << 'EOF' > /etc/systemd/system/ovip-sys-hmi-uifwkappprocess.service.d/zz-better-icockpit.conf
[Service]
Environment="LD_PRELOAD=/usr/lib/libbetter_icockpit_fshook.so"
EOF
fi

cat << 'EOF' > /etc/systemd/system/navapp.service.d/better-icockpit.conf
[Service]
Environment=LD_PRELOAD=/usr/lib/libbetter_icockpit_navhook.so
EOF
cat << 'EOF' > /etc/systemd/system/ovip-core-ssw-export-controller.service.d/better-icockpit.conf
[Service]
Environment=LD_PRELOAD=/usr/lib/libbetter_icockpit_mediahook.so
EOF
cat << 'EOF' > /etc/systemd/system/ovip-core-ssw-export-protocol.service.d/better-icockpit.conf
[Service]
Environment=LD_PRELOAD=/usr/lib/libbetter_icockpit_mediahook.so
EOF
cat << 'EOF' > /etc/systemd/system/ovip-sys-media-app.service.d/better-icockpit.conf
[Service]
Environment=LD_PRELOAD=/usr/lib/libbetter_icockpit_mediahook.so
EOF

# 4. Configuration /etc/better_icockpit.conf (migration mv depuis better_icockpit_cp.conf)
if [ ! -f /etc/better_icockpit.conf ]; then
    if [ -f /etc/better_icockpit_cp.conf ]; then
        mv -f /etc/better_icockpit_cp.conf /etc/better_icockpit.conf
        echo "[OK] Configuration migrée (mv) depuis /etc/better_icockpit_cp.conf"
    else
        cp -f "$CONF_SRC" /etc/better_icockpit.conf
    fi
    chmod 0644 /etc/better_icockpit.conf
elif [ -f /etc/better_icockpit_cp.conf ]; then
    rm -f /etc/better_icockpit_cp.conf
fi
grep -q '^aa_autostart=' /etc/better_icockpit.conf || echo 'aa_autostart=1' >> /etc/better_icockpit.conf
grep -q '^aa_cluster_enabled=' /etc/better_icockpit.conf || echo 'aa_cluster_enabled=1' >> /etc/better_icockpit.conf
sed -i 's/^aa_gal_minor_version=6$/aa_gal_minor_version=5/' /etc/better_icockpit.conf
grep -q '^aa_gal_minor_version=' /etc/better_icockpit.conf || echo 'aa_gal_minor_version=5' >> /etc/better_icockpit.conf
grep -q '^aa_cluster_dpi=' /etc/better_icockpit.conf || echo 'aa_cluster_dpi=160' >> /etc/better_icockpit.conf

# 5. WindowManagerService (RVC=1 > WMDM=2 > NAV=3)
sed -i '/^CPCL /d' /etc/windowmanager.conf
sed -i 's|^NAV \(/tmp/[^ ]* /tmp/[^ ]*\) [0-9][0-9]* |NAV \1 3 |' /etc/windowmanager.conf
sed -i 's|^WMDM \(/tmp/[^ ]* /tmp/[^ ]*\) [0-9][0-9]* |WMDM \1 2 |' /etc/windowmanager.conf

# 6. Tactile haute réactivité (/etc/wayland/compositor.conf)
WL_CONF=/etc/wayland/compositor.conf
WL_STOCK_LINE='input[1] = /dev/input/localgestures0'
WL_PATCH_LINE='input[1] = /dev/input/handwriting0'
if grep -qxF "$WL_STOCK_LINE" "$WL_CONF"; then
    WL_TMP="${WL_CONF}.bicp.$$"
    awk -v old="$WL_STOCK_LINE" -v new="$WL_PATCH_LINE" '$0 == old { print new; next } { print }' "$WL_CONF" > "$WL_TMP"
    cat "$WL_TMP" > "$WL_CONF"
    rm -f "$WL_TMP"
fi

# 7. Service systemd unifié better-icockpit.service
cat << 'EOF' > /etc/systemd/system/better-icockpit.service
[Unit]
Description=Better i-Cockpit Unified Daemon (CarPlay + Android Auto VPU #2 + GLES2 FB2 + TBT)
ConditionPathExists=!/run/prohibit_service_start
After=ovip-core-ssw-window-manager.service ovip-core-ssw-sensorframework.service ovip-core-ssw-export-controller.service
Requires=ovip-core-ssw-window-manager.service

[Service]
Type=simple
ExecStart=/usr/bin/better_icockpitd /etc/better_icockpit.conf
Restart=on-failure
RestartSec=3

[Install]
WantedBy=unfocussed.target
EOF

systemctl daemon-reload
systemctl enable better-icockpit.service

mkdir -p "$BACKUP_DIR"
cp -f "$ROLLBACK_SRC" "$BACKUP_DIR/99_rollback.sh"
chmod 0755 "$BACKUP_DIR/99_rollback.sh"
sync

echo "=== better_icockpit (100 % mémoire, CarPlay + Android Auto) installé ==="
echo "Aucun binaire stock n'a été modifié sur disque. Exécutez 'reboot'."
