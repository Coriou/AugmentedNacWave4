#!/bin/sh
# 00_preflight_check.sh — Vérification lecture seule avant patch Enable Pay-TMC
# Profils pris en charge : NAC Wave4 44.07.33.32_NAC-r0 et 44.06.44.22_NAC-r0
set -u

ERR=0

echo "=== 1. Points de montage ==="
mount | grep -E ' / |datastore_rw|mnt-wt' || true

echo ""
echo "=== 2. État actuel de mctx.dat ==="
ls -la /media/datastore_rw/nav/navengine/home/*mctx* /usr/share/navkit/data/home/mctx.dat 2>&1 || true

check_sha256() {
    file="$1"
    expected="$2"
    actual=$(sha256sum "$file" 2>/dev/null | awk '{print $1}')
    if [ "$actual" = "$expected" ]; then
        echo "[OK]   $file"
    else
        echo "[FAIL] $file"
        echo "       attendu: $expected"
        echo "       actuel : $actual"
        ERR=1
    fi
}

check_bytes() {
    file="$1"
    offset="$2"
    expected="$3"
    actual=$(dd if="$file" bs=1 skip="$offset" count=4 2>/dev/null | hexdump -ve '1/1 "%02x"')
    if [ "$actual" = "$expected" ]; then
        echo "[OK]   $file @ $offset = $actual"
    else
        echo "[FAIL] $file @ $offset (attendu $expected, actuel $actual)"
        ERR=1
    fi
}

echo ""
echo "=== 3. Détection du profil firmware (SHA-256) ==="
NAV_SHA=$(sha256sum /usr/bin/NavKitApp 2>/dev/null | awk '{print $1}')
PROFILE=""
STATE=""

case "$NAV_SHA" in
    aed78b5b212e0f084f2bd6cfdc63bb46a0bfff378cedc2c225e1ac32887573df)
        PROFILE="44.07.33.32_NAC-r0"
        STATE="original"
        ;;
    2e89e79e8ba42bf5f7be5c2c43ea69b635f370719431d76c927de87d8a4accc3)
        PROFILE="44.06.44.22_NAC-r0"
        STATE="original"
        ;;
    be3c8422867ff426f89d013e5e3c393ba12ac8050c76610c37d9f0efe5fedaab)
        PROFILE="44.07.33.32_NAC-r0"
        STATE="patched"
        ;;
    5e7289a9ac22883b6ff233177e9e51321353d6ae979c2f1da1491f5d48cf3ed6)
        PROFILE="44.06.44.22_NAC-r0"
        STATE="patched"
        ;;
esac

if [ -z "$PROFILE" ]; then
    echo "[FAIL] /usr/bin/NavKitApp : profil firmware non reconnu"
    echo "       actuel : $NAV_SHA"
    ERR=1
else
    echo "[OK]   /usr/bin/NavKitApp -> profil $PROFILE (état : $STATE)"
fi

check_sha256 /usr/share/navkit/data/home/mctx.dat 706c5634a80d042819974d22eb43ec9cd3bdaecf47e47b87a306bd5905c4afef

echo ""
echo "=== 4. Vérification des octets ARM (CRDSTMCServiceLinux::DoOnAcquire) ==="
if [ "$STATE" = "patched" ]; then
    check_bytes /usr/bin/NavKitApp $((0x0379c4)) 00f020e3
    echo "[INFO] Patch Enable Pay-TMC déjà appliqué pour $PROFILE."
else
    check_bytes /usr/bin/NavKitApp $((0x0379c4)) c78900eb
fi

echo ""
if [ "$ERR" -eq 0 ]; then
    echo "PREFLIGHT OK : tous les fichiers correspondent au firmware $PROFILE ($STATE)."
else
    echo "PREFLIGHT ECHOUÉ : NE PAS APPLIQUER LE PATCH BINAIRE sans vérification !"
fi
exit "$ERR"
