#!/bin/sh
# 00_preflight_check.sh [--untested-firmware] - read only: can the drive logger be installed on this NAC?
set -u
ERR=0
ok() { echo "[OK]   $*"; }
fail() { echo "[FAIL] $*"; ERR=1; }
DATA=/mnt/mmc_ovip_rw
HERE=$(cd "$(dirname "$0")" && pwd)

FIRMWARE=$(sed -n 's/^VERSION_ID="*\([^"]*\)"*$/\1/p' /etc/os-release 2>/dev/null)
case "$FIRMWARE" in
    *44.07.33.32_NAC*) ok "firmware $FIRMWARE" ;;
    *) if [ "${1:-}" = --untested-firmware ]; then echo "[WARN] firmware ${FIRMWARE:-unknown}: never tested"
       else fail "firmware ${FIRMWARE:-unknown}: never tested with this logger"; fi ;;
esac

[ "$(id -u)" = 0 ] && ok "root" || fail "root needed"
[ -e /lib/ld-linux-armhf.so.3 ] && ok "ARM hard float" || fail "/lib/ld-linux-armhf.so.3 missing"
[ -e /usr/lib/libdbus-1.so.3 ] && ok "libdbus-1.so.3" || fail "/usr/lib/libdbus-1.so.3 missing"
[ -x /usr/bin/SensorFramework ] && ok "SensorFramework" || fail "/usr/bin/SensorFramework missing"
for c in systemctl sha256sum awk df cmp nice pidof; do which $c >/dev/null 2>&1 && ok "$c" || fail "$c missing"; done

MOUNT=$(awk -v d=$DATA '$2 == d { print $1, $3, $4 }' /proc/mounts | tail -n 1)
case "$MOUNT" in
    /dev/mmcblk*" ext4 rw"*) ok "$DATA: $MOUNT" ;;
    "") fail "$DATA is not mounted" ;;
    *) fail "$DATA: unexpected mount ($MOUNT)" ;;
esac
FREE=$(df -k $DATA 2>/dev/null | awk 'NR > 1 && NF >= 5 { print $(NF - 2) }' | tail -n 1)
[ "${FREE:-0}" -ge 200000 ] 2>/dev/null && ok "free space: $((FREE / 1024)) MB" || fail "less than 200 MB free on $DATA"

# Loads the program with this NAC's own libraries; without an argument it only prints its usage
if [ -f "$HERE/drive_logger" ]; then
    "$HERE/drive_logger" >/dev/null 2>&1
    [ $? = 2 ] && ok "the program runs here" || fail "the program does not run here"
fi

[ "$ERR" = 0 ] && echo "PREFLIGHT OK" || echo "PREFLIGHT FAILED: nothing was changed"
exit $ERR
