#!/bin/sh
# 99_rollback.sh [--purge] - removes the logger. --purge also deletes the recordings.
set -eu
trap '' HUP INT TERM PIPE      # a lost Wi-Fi link must not stop this halfway, with / left writable
DIR=/mnt/mmc_ovip_rw/drive_logger
UNIT=/etc/systemd/system/drive-logger.service

systemctl stop drive-logger.service 2>/dev/null || true
WAS_RO=$(awk '$2 == "/" && $4 ~ /^ro/ { r = 1 } $2 == "/" && $4 ~ /^rw/ { r = 0 } END { print r + 0 }' /proc/mounts)
restore() { sync; [ "$WAS_RO" = 0 ] || mount -o remount,ro / || echo "[WARN] / stays writable until the next restart"; }
trap restore EXIT
mount -o remount,rw /
systemctl disable drive-logger.service 2>/dev/null || true
rm -f /etc/systemd/system/unfocussed.target.wants/drive-logger.service $UNIT $UNIT.new
systemctl daemon-reload

rm -f $DIR/drive_logger $DIR/drive_logger.new $DIR/starts $DIR/disabled $DIR/99_rollback.sh /run/drive_logger.status
if [ "${1:-}" = --purge ]; then rm -f $DIR/drive-*.log; fi
if rmdir $DIR 2>/dev/null || [ ! -d $DIR ]; then
    echo "drive_logger removed"
else
    echo "drive_logger removed, recordings kept in $DIR"
fi
