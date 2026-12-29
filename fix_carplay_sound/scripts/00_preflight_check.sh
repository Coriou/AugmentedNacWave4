#!/bin/sh
# 00_preflight_check.sh — Vérification lecture seule avant patch Fix CarPlay Sound
# Profils pris en charge : NAC Wave4 44.07.33.32_NAC-r0 et 44.06.44.22_NAC-r0
set -u

ERR=0
LIB_CFG=/usr/lib/libprodControllerCfg.so.1.0.0

echo "=== 1. Détection du profil firmware (SHA-256) ==="
ACTUAL_SHA=$(sha256sum "$LIB_CFG" 2>/dev/null | awk '{print $1}')
PROFILE=""
STATE=""

case "$ACTUAL_SHA" in
    80274c19bb57453d2e9b091df926f8ccb01ab22dcefc6be7fc41dbf63bec0923)
        PROFILE="44.07.33.32_NAC-r0"
        STATE="original"
        OFF_SIRI1=0x0450b4
        OFF_SIRI2=0x0450cc
        OFF_GUID=0x0462e4
        ;;
    063af2543896465e62d9f720887deba401e74312d6e7f9361e02a6e2e427bf7c)
        PROFILE="44.06.44.22_NAC-r0"
        STATE="original"
        OFF_SIRI1=0x044eb0
        OFF_SIRI2=0x044ec8
        OFF_GUID=0x0460e0
        ;;
    8e460d9d4db5e6d133f4dd05b51bac80f63b1853aae64fdeef7ee7699352c6d3)
        PROFILE="44.07.33.32_NAC-r0"
        STATE="patched"
        OFF_SIRI1=0x0450b4
        OFF_SIRI2=0x0450cc
        OFF_GUID=0x0462e4
        ;;
    173dc19b36c77b63b58af0c196bcb7ea487394b2af3bb4a9e199933bbcc0865d)
        PROFILE="44.06.44.22_NAC-r0"
        STATE="patched"
        OFF_SIRI1=0x044eb0
        OFF_SIRI2=0x044ec8
        OFF_GUID=0x0460e0
        ;;
esac

if [ -z "$PROFILE" ]; then
    echo "[FAIL] $LIB_CFG : profil firmware non reconnu"
    echo "       actuel : $ACTUAL_SHA"
    exit 1
fi

echo "[OK]   $LIB_CFG -> profil $PROFILE (état : $STATE)"

check_bytes() {
    offset="$1"
    expected="$2"
    actual=$(dd if="$LIB_CFG" bs=1 skip="$offset" count=4 2>/dev/null | hexdump -ve '1/1 "%02x"')
    if [ "$actual" = "$expected" ]; then
        echo "[OK]   @ $offset = $actual"
    else
        echo "[FAIL] @ $offset (attendu $expected, actuel $actual)"
        ERR=1
    fi
}

echo ""
echo "=== 2. Vérification des octets cibles ==="
if [ "$STATE" = "patched" ]; then
    check_bytes $((OFF_SIRI1)) 02000000
    check_bytes $((OFF_SIRI2)) 02000000
    check_bytes $((OFF_GUID))  02000000
    echo "[INFO] Patch Fix CarPlay Sound déjà appliqué pour $PROFILE."
else
    check_bytes $((OFF_SIRI1)) 0a000000
    check_bytes $((OFF_SIRI2)) 0a000000
    check_bytes $((OFF_GUID))  03000000
fi

echo ""
if [ "$ERR" -eq 0 ]; then
    echo "PREFLIGHT OK : libprodControllerCfg.so.1.0.0 correspond au firmware $PROFILE ($STATE)."
else
    echo "PREFLIGHT ECHEC : ne pas appliquer le patch."
fi
exit "$ERR"
