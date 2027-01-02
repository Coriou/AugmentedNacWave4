#!/bin/sh
# 99_rollback.sh - removes carplay_now_playing (no factory file was ever changed).
# Also cleans up an installation that was interrupted. Can be run again at any time.
set -eu

DROPIN=10-carplay-now-playing.conf
LIB=/usr/lib/libcarplay_now_playing

# A library still in use by a running program can keep the system partition writable
read_only() {
    sync
    mount -o remount,ro / 2>/dev/null || true
    if awk '$2 == "/" { o = $4 } END { exit o !~ /^rw/ }' /proc/mounts; then
        echo "[!] The system partition is still writable: run 'reboot' now." || true
    fi
}
trap read_only EXIT
mount -o remount,rw /

# The services first: from here on they start alone, as from the factory
for u in ovip-core-ssw-export-controller ovip-core-ssw-export-protocol mms-device-monitor; do
    d="/etc/systemd/system/$u.service.d"
    rm -f "$d/$DROPIN" "$d/$DROPIN.cnp-new"
    rmdir "$d" 2>/dev/null || true
done
sync
rm -f "${LIB}_patch.so" "${LIB}_patch.so.cnp-new" "${LIB}_cover.so" "${LIB}_cover.so.cnp-new"
sync
systemctl daemon-reload 2>/dev/null || true
echo "=== carplay_now_playing removed: run 'reboot' ===" || true
