#!/bin/sh
# 03_status.sh - read-only: is carplay_now_playing at work?
LIB=libcarplay_now_playing
RUN=/run/carplay_now_playing

for p in ExportController:export_controller ExportProtocol:export_protocol ipod-player:ipod_player; do
    name=${p%%:*}
    pid=$(pidof "$name" 2>/dev/null | awk '{print $1}')
    if [ -z "$pid" ]; then
        echo "$name: not running"
        [ "$name" != ipod-player ] || echo "    (normal when no iPhone is connected)"
        continue
    fi
    if ! grep -q "$LIB" "/proc/$pid/maps" 2>/dev/null; then
        echo "$name: factory state (module not loaded)"
        continue
    fi
    read -r starts _ state < "$RUN/${p##*:}" 2>/dev/null || { starts=0; state=passive; }
    case "$state" in
        active) echo "$name: module active" ;;
        *) echo "$name: module loaded but standing aside ($starts starts since the NAC booted or close together, or unknown program)" ;;
    esac
done
pid=$(pidof ExportProtocol 2>/dev/null | awk '{print $1}')
[ -z "$pid" ] || echo "Cover files left open by ExportProtocol: $(ls -l "/proc/$pid/fd" 2>/dev/null | grep -c picture.tga) (at most 1 with the module)"
echo "Covers kept in memory: $(ls /tmp/mms/*/*_artwork 2>/dev/null | wc -l)"
