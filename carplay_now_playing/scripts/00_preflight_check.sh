#!/bin/sh
# 00_preflight_check.sh - read-only check for carplay_now_playing
# Targets: NAC Wave 4 44.07.33.32_NAC-r0 and 44.06.44.22_NAC-r0
set -eu

MOD_DIR=$(cd "$(dirname "$0")/.." && pwd)
UNITS="ovip-core-ssw-export-controller ovip-core-ssw-export-protocol mms-device-monitor"
DROPIN=10-carplay-now-playing.conf

sha() { sha256sum "$1" 2>/dev/null | awk '{print $1}'; }
fail() {
    echo "[ERROR] $1"
    shift
    for line in "$@"; do echo "        $line"; done
    echo "        Nothing was changed."
    exit 1
}

echo "=== Preflight carplay_now_playing ==="

# 1. The three factory files, all from the same known firmware
profile_of() {
    case "$1" in
        75a393a89d79b8c7112a13d4cc3482d9088f8da23da95fe579569e75ce2106eb) echo 44.07.33.32_NAC-r0 ;;
        998692b4363552f7d94e7b8194d9bee88a189635bf6f129d6834934cd48e31d7) echo 44.06.44.22_NAC-r0 ;;
        d7b2c6d41fc83c00e70f3d17c2f858ab9b9f4c7cd00ab00710a1ad51f568a42f) echo 44.07.33.32_NAC-r0 ;;
        ba4874f91bce3e127e2bb9fbc24e4421df7e64fd25bc26ff5c1e81923ca8ae7b) echo 44.06.44.22_NAC-r0 ;;
        333193f1fa1546dc524bebdb438c00e7abc5d73a444283244c28907fc2bfcf2a) echo 44.07.33.32_NAC-r0 ;;
        4c3e592a5fc05b029b24d7d7ede8acd84b627229f31a822ac39931266ec57795) echo 44.06.44.22_NAC-r0 ;;
    esac
}
PROFILE=""
for f in /usr/bin/ExportController /usr/bin/ExportProtocol /usr/lib/libiap.so; do
    [ -e "$f" ] || fail "$f is missing: this is not a supported NAC."
    s=$(sha "$f")
    p=$(profile_of "$s")
    [ -n "$p" ] || fail "$f is not the factory file of a supported firmware." "found: $s" \
        "Supported: 44.07.33.32_NAC-r0 and 44.06.44.22_NAC-r0, with these files unmodified." \
        "Another mod may have changed it (nac_unchained does): remove that mod first."
    [ -z "$PROFILE" ] || [ "$PROFILE" = "$p" ] || fail "Files from two firmwares: $PROFILE and $p ($f)."
    PROFILE=$p
    echo "[OK] $f ($p)"
done
[ -x /usr/bin/convert ] || fail "/usr/bin/convert is missing."

# 2. Nobody else may be loaded into the same services (better_icockpit and
#    better_icockpit_cp are: they show the song and its cover themselves)
for u in $UNITS; do
    [ -e "/etc/systemd/system/$u.service" ] || [ -e "/lib/systemd/system/$u.service" ] ||
        fail "$u.service is missing."
    for c in "/etc/systemd/system/$u.service" "/lib/systemd/system/$u.service" \
        "/etc/systemd/system/$u.service.d"/*.conf "/lib/systemd/system/$u.service.d"/*.conf \
        "/run/systemd/system/$u.service.d"/*.conf; do
        [ -f "$c" ] || continue
        [ "${c##*/}" != "$DROPIN" ] || continue
        if grep -q LD_PRELOAD "$c"; then
            fail "Another mod is loaded into $u: $c" \
                "better_icockpit already shows the CarPlay song and cover: you do not need this module."
        fi
    done
done
[ ! -e /usr/lib/libbetter_icockpit_mediahook.so ] ||
    fail "better_icockpit is installed: it already shows the CarPlay song and cover."
echo "[OK] No other mod in these services"

# 3. The module's own files
( cd "$MOD_DIR/bin" && sha256sum -c SHA256SUMS >/dev/null 2>&1 ) ||
    fail "The files in bin/ are incomplete or damaged: copy the module again."
echo "[OK] Module files"

# 4. Room on the system partition (the module needs about 20 KB)
FREE=$(df -Pk /usr/lib | awk 'NR==2 {print $4}')
[ "${FREE:-0}" -ge 1024 ] || fail "Less than 1 MB free on the system partition (${FREE:-?} KB)."
echo "[OK] Free space: $FREE KB"

if [ -e "/etc/systemd/system/ovip-core-ssw-export-controller.service.d/$DROPIN" ]; then
    echo "[INFO] The module is already installed; installing again is safe."
fi
echo "=== Preflight passed ($PROFILE) ==="
