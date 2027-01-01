#!/bin/sh
# 00_preflight_check.sh - read only: can the drive logger be installed on this NAC?
set -u
ERR=0
ok() { echo "[OK]   $*"; }
fail() { echo "[FAIL] $*"; ERR=1; }
DATA=/mnt/mmc_ovip_rw

[ "$(id -u)" = 0 ] && ok "root" || fail "root needed"
[ -e /lib/ld-linux-armhf.so.3 ] && ok "ARM hard float" || fail "/lib/ld-linux-armhf.so.3 missing"
[ -e /usr/lib/libdbus-1.so.3 ] && ok "libdbus-1.so.3" || fail "/usr/lib/libdbus-1.so.3 missing"
[ -x /usr/bin/SensorFramework ] && ok "SensorFramework" || fail "/usr/bin/SensorFramework missing"
for c in systemctl sha256sum awk df; do which $c >/dev/null 2>&1 && ok "$c" || fail "$c missing"; done

MOUNT=$(awk -v d=$DATA '$2 == d { print $1, $3, $4 }' /proc/mounts | tail -n 1)
case "$MOUNT" in
    /dev/mmcblk*" ext4 rw"*) ok "$DATA: $MOUNT" ;;
    "") fail "$DATA is not mounted" ;;
    *) fail "$DATA: unexpected mount ($MOUNT)" ;;
esac
FREE=$(df -k $DATA 2>/dev/null | awk 'NR > 1 && NF >= 5 { print $(NF - 2) }' | tail -n 1)
[ "${FREE:-0}" -ge 200000 ] 2>/dev/null && ok "free space: $((FREE / 1024)) MB" || fail "less than 200 MB free on $DATA"

[ "$ERR" = 0 ] && echo "PREFLIGHT OK" || echo "PREFLIGHT FAILED: nothing was changed"
exit $ERR
