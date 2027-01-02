#!/bin/sh
# 02_apply_carplay_now_playing.sh - installs carplay_now_playing (no factory file is changed)
# Targets: NAC Wave 4 44.07.33.32_NAC-r0 and 44.06.44.22_NAC-r0
set -eu

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
MOD_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
BACKUP_DIR=/Data/mnt-wt/carplay_now_playing_backup
ROLLBACK="$SCRIPT_DIR/99_rollback.sh"
DROPIN=10-carplay-now-playing.conf
LIB=libcarplay_now_playing

sh "$SCRIPT_DIR/00_preflight_check.sh"
[ -f "$ROLLBACK" ] || { echo "[ERROR] $ROLLBACK is missing. Nothing was changed."; exit 1; }

# The way back first, where it stays after this folder is gone
mkdir -p "$BACKUP_DIR"
cp "$ROLLBACK" "$BACKUP_DIR/99_rollback.sh.new"
sync
mv -f "$BACKUP_DIR/99_rollback.sh.new" "$BACKUP_DIR/99_rollback.sh"
sync

# A library still in use by a running program can keep the system partition writable
read_only() {
    sync
    mount -o remount,ro / 2>/dev/null || true
    if awk '$2 == "/" { o = $4 } END { exit o !~ /^rw/ }' /proc/mounts; then
        echo "[!] The system partition is still writable: run 'reboot' now." || true
    fi
}

DONE=0
finish() {
    # nothing may stop this part, not even a lost connection
    set +e
    trap - EXIT
    trap '' HUP INT TERM PIPE
    if [ "$DONE" -ne 1 ]; then
        echo "[ERROR] Installation interrupted: removing what was added."
        sh "$ROLLBACK" || echo "[ERROR] Run again: sh $BACKUP_DIR/99_rollback.sh"
        exit 1
    fi
    read_only
}
trap finish EXIT
trap 'exit 1' HUP INT TERM PIPE
mount -o remount,rw /

# Written under another name, checked, then renamed: a power cut never leaves half a file
# under the final name.
put() { # SOURCE DESTINATION
    cp "$1" "$2.cnp-new"
    chmod 644 "$2.cnp-new"
    sync
    cmp -s "$1" "$2.cnp-new" || { echo "[ERROR] $2 was not written correctly."; exit 1; }
    mv -f "$2.cnp-new" "$2"
}

# 1. The libraries: nothing uses them yet
put "$MOD_DIR/bin/${LIB}_patch.so" "/usr/lib/${LIB}_patch.so"
put "$MOD_DIR/bin/${LIB}_cover.so" "/usr/lib/${LIB}_cover.so"
sync
echo "[OK] Libraries installed"

# 2. The services load them at the next start. A missing library is ignored by the
#    system, which then starts the factory program alone.
TMP=$(mktemp /tmp/cnp.XXXXXX)
dropin() { # SERVICE LIBRARY
    printf '# carplay_now_playing\n[Service]\nEnvironment="LD_PRELOAD=/usr/lib/%s.so"\n' "$2" > "$TMP"
    mkdir -p "/etc/systemd/system/$1.service.d"
    put "$TMP" "/etc/systemd/system/$1.service.d/$DROPIN"
}
dropin ovip-core-ssw-export-protocol "${LIB}_cover"
dropin mms-device-monitor "${LIB}_patch"
dropin ovip-core-ssw-export-controller "${LIB}_patch"
rm -f "$TMP"
sync
systemctl daemon-reload
DONE=1
echo "[OK] Services configured"
echo "=== carplay_now_playing installed: run 'reboot' ==="
echo "    To remove it: sh $BACKUP_DIR/99_rollback.sh"
