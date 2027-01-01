#!/bin/sh
# 02_apply_drive_logger.sh - installs the logger. Run from a folder that holds drive_logger and drive-logger.service.
# One new file and one link on the system partition; no stock file is changed.
set -eu
trap '' HUP INT TERM PIPE      # a lost Wi-Fi link must not stop this halfway, with / left writable
HERE=$(cd "$(dirname "$0")" && pwd)
DIR=/mnt/mmc_ovip_rw/drive_logger
UNIT=/etc/systemd/system/drive-logger.service

sh "$HERE/00_preflight_check.sh" "$@"

systemctl stop drive-logger.service 2>/dev/null || true
mkdir -p $DIR
chmod 0700 $DIR
cp "$HERE/drive_logger" $DIR/drive_logger.new
chmod 0755 $DIR/drive_logger.new
mv $DIR/drive_logger.new $DIR/drive_logger
cp "$HERE/99_rollback.sh" $DIR/99_rollback.sh
rm -f $DIR/disabled $DIR/starts

if cmp -s "$HERE/drive-logger.service" $UNIT && [ -L /etc/systemd/system/unfocussed.target.wants/drive-logger.service ]; then
    sync
    systemctl start drive-logger.service
    echo "drive_logger updated, system partition not touched"
    exit 0
fi

WAS_RO=$(awk '$2 == "/" && $4 ~ /^ro/ { r = 1 } $2 == "/" && $4 ~ /^rw/ { r = 0 } END { print r + 0 }' /proc/mounts)
restore() { sync; [ "$WAS_RO" = 0 ] || mount -o remount,ro / || echo "[WARN] / stays writable until the next restart"; }
trap restore EXIT
mount -o remount,rw /
cp "$HERE/drive-logger.service" $UNIT.new
chmod 0644 $UNIT.new
sync
mv $UNIT.new $UNIT
systemctl daemon-reload
systemctl enable drive-logger.service
systemctl start drive-logger.service
echo "drive_logger installed"
