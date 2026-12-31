#!/bin/sh
# 03_diag_snapshot.sh — Récupère en un seul fichier les traces d'un essai voiture
#                       (CarPlay + Android Auto). À exécuter avant reboot.
set -eu

OUT="/tmp/better_icockpit_diag_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

for f in \
    /tmp/better_icockpit.log /tmp/better_icockpit.log.1 \
    /tmp/better_icockpit_hook.log /tmp/better_icockpit_hook.log.1 \
    /tmp/better_icockpit_aahook.log /tmp/better_icockpit_aahook.log.1 \
    /tmp/better_icockpit_fshook.log /tmp/better_icockpit_fshook.log.1 \
    /tmp/better_icockpit_navhook.log /tmp/better_icockpit_navhook.log.1 \
    /tmp/better_icockpit_mediahook.log /tmp/better_icockpit_mediahook.log.1 \
    /tmp/better_icockpit_intro.log \
    /tmp/better_icockpit_profile /tmp/better_icockpit_view \
    /etc/better_icockpit.conf /etc/nac-aa.cf \
    /etc/windowmanager.conf /etc/wayland/compositor.conf
do
    cp -f "$f" "$OUT/" 2>/dev/null || true
done

cp -f /tmp/better_icockpit_*.bplist "$OUT/" 2>/dev/null || true
cp -f /tmp/better_icockpit_aa_sdp_*.bin "$OUT/" 2>/dev/null || true
cat /proc/version > "$OUT/proc_version.txt" 2>/dev/null || true
ls -l /dev/fb2 /tmp/better_icockpit* /etc/better_icockpit* /etc/nac-aa.cf > "$OUT/files.txt" 2>&1 || true
ls -la /tmp/mms/ipod_* /tmp/picture.tga >> "$OUT/files.txt" 2>&1 || true
ps w 2>/dev/null | grep -E 'ipod-player|conn_Digital|conn_AndroidAuto|better_icockpit|NavigationApp|GenKit|mms|ExportController|ExportProtocol|MediaApp|UIFwkAppProcess|PhoneApp|CarPlayApp|AndroidAutoApp' > "$OUT/ps.txt" 2>&1 || true
systemctl status \
    better-icockpit.service \
    oip-pi-androidauto.service \
    oip-pi-dipo.service \
    ovip-sys-hmi-uifwkappprocess.service \
    ovip-sys-conn-phone-app.service \
    ovip-sys-conn-carplayapplication.service \
    ovip-sys-connsrv-androidauto.service > "$OUT/systemd.txt" 2>&1 || true
dmesg > "$OUT/dmesg.txt" 2>&1 || true
journalctl -n 500 --no-pager > "$OUT/journalctl.txt" 2>&1 || true
journalctl \
    -u mms.service \
    -u ovip-core-ssw-window-manager.service \
    -u oip-pi-androidauto.service \
    -u ovip-sys-connsrv-androidauto.service \
    -u oip-pi-dipo.service \
    -u better-icockpit.service \
    -n 300 --no-pager > "$OUT/journalctl_services.txt" 2>&1 || true

TAR="/tmp/$(basename "$OUT").tar.gz"
tar czf "$TAR" -C /tmp "$(basename "$OUT")"
echo "[OK] diagnostic: $TAR"
echo "     logs: better_icockpit{,_hook,_aahook,_fshook,_navhook,_mediahook}.log"
echo "     dumps: *.bplist (CarPlay) et aa_sdp_*.bin (Android Auto, si log_level=3)"
