#!/bin/sh
# 02_apply_enable_tmc.sh — Active définitivement le Pay-TMC
# Profils pris en charge : NAC Wave4 44.07.33.32_NAC-r0 et 44.06.44.22_NAC-r0
set -eu

BACKUP_DIR=/Data/mnt-wt/enable_tmc_backup
NAV=/usr/bin/NavKitApp
MCTX_SRC=/usr/share/navkit/data/home/mctx.dat
MCTX_DIR=/media/datastore_rw/nav/navengine/home

# 1. Vérifier que la sauvegarde existe
if [ ! -f "$BACKUP_DIR/NavKitApp" ]; then
    echo "[ERREUR] Sauvegarde manquante : $BACKUP_DIR/NavKitApp — exécutez 01_backup.sh d'abord !"
    exit 1
fi

# 2. Détecter le profil firmware
NAV_SHA=$(sha256sum "$NAV" | awk '{print $1}')
PROFILE=""
EXPECTED_POST_SHA=""

case "$NAV_SHA" in
    aed78b5b212e0f084f2bd6cfdc63bb46a0bfff378cedc2c225e1ac32887573df)
        PROFILE="44.07.33.32_NAC-r0"
        EXPECTED_POST_SHA="be3c8422867ff426f89d013e5e3c393ba12ac8050c76610c37d9f0efe5fedaab"
        ;;
    2e89e79e8ba42bf5f7be5c2c43ea69b635f370719431d76c927de87d8a4accc3)
        PROFILE="44.06.44.22_NAC-r0"
        EXPECTED_POST_SHA="5e7289a9ac22883b6ff233177e9e51321353d6ae979c2f1da1491f5d48cf3ed6"
        ;;
    be3c8422867ff426f89d013e5e3c393ba12ac8050c76610c37d9f0efe5fedaab)
        echo "[OK] Patch déjà appliqué (profil 44.07.33.32_NAC-r0)."
        exit 0
        ;;
    5e7289a9ac22883b6ff233177e9e51321353d6ae979c2f1da1491f5d48cf3ed6)
        echo "[OK] Patch déjà appliqué (profil 44.06.44.22_NAC-r0)."
        exit 0
        ;;
esac

if [ -z "$PROFILE" ]; then
    echo "[ERREUR] Profil firmware non reconnu pour $NAV : $NAV_SHA"
    echo "         Exécutez 00_preflight_check.sh pour diagnostiquer."
    exit 1
fi

echo "Profil détecté : $PROFILE"

# 3. Vérifier les octets avant patch
[ "$(dd if="$NAV" bs=1 skip=$((0x0379c4)) count=4 2>/dev/null | hexdump -ve '1/1 "%02x"')" = "c78900eb" ] || {
    echo "[ERREUR] Offset 0x0379c4 inattendu dans $NAV (déjà patché ou firmware différent)"
    exit 1
}

# 4. Arrêter proprement GenKit et NavKit (évite Text file busy sur /usr/bin/NavKitApp)
echo "=== Arrêt de genkit.service et navkit.service ==="
systemctl stop genkit.service navkit.service 2>/dev/null || true
sleep 1

# 5. Remontage RW de /
mount -o remount,rw /

# Helper atomique compatible BusyBox v1.21.1 (où dd ne supporte pas conv=notrunc)
patch_bytes_exec() {
    file="$1"
    offset="$2"
    nbytes="$3"
    hex_payload="$4"
    tmp="${file}.tmp.$$"
    head -c "$offset" "$file" > "$tmp"
    printf "$hex_payload" >> "$tmp"
    tail -c +"$((offset + nbytes + 1))" "$file" >> "$tmp"
    chmod 755 "$tmp"
    mv "$tmp" "$file"
}

# 6. Patch /usr/bin/NavKitApp (0x0379c4 : bl #0x620e8 -> nop)
patch_bytes_exec "$NAV" $((0x0379c4)) 4 '\x00\xf0\x20\xe3'

# 7. Vérification du SHA-256 après patch
ACTUAL_SHA=$(sha256sum "$NAV" | awk '{print $1}')
if [ "$ACTUAL_SHA" != "$EXPECTED_POST_SHA" ]; then
    echo "[ERREUR] SHA-256 post-patch inattendu : $ACTUAL_SHA (attendu $EXPECTED_POST_SHA)"
    echo "         Restauration automatique depuis $BACKUP_DIR/NavKitApp..."
    cp -a "$BACKUP_DIR/NavKitApp" "$NAV"
    sync
    mount -o remount,ro / 2>/dev/null || true
    exit 1
fi

# 8. Restauration de mctx.dat dans /media/datastore_rw/nav/navengine/home/
if [ -e "$MCTX_DIR/disabled_mctx.dat" ] && [ ! -e "$MCTX_DIR/mctx.dat" ]; then
    mv "$MCTX_DIR/disabled_mctx.dat" "$MCTX_DIR/mctx.dat"
    echo "[OK]   Renommé : disabled_mctx.dat -> mctx.dat"
elif [ ! -e "$MCTX_DIR/mctx.dat" ]; then
    ln -sf "$MCTX_SRC" "$MCTX_DIR/mctx.dat"
    echo "[OK]   Lien créé : $MCTX_DIR/mctx.dat -> $MCTX_SRC"
else
    echo "[OK]   $MCTX_DIR/mctx.dat déjà présent"
fi
rm -f "$MCTX_DIR/disabled_mctx.dat"

# 9. Sync & remontage RO
sync
mount -o remount,ro / 2>/dev/null || true

echo ""
echo "=== Patch Pay-TMC appliqué avec succès (profil $PROFILE) ==="
sha256sum "$NAV"
ls -la "$MCTX_DIR"/*mctx*
echo "Rollback autonome : sh $BACKUP_DIR/99_rollback.sh"
echo "Exécutez 'reboot' pour redémarrer NavKit avec le Pay-TMC activé."
