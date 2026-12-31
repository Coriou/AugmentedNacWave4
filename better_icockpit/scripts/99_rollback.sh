#!/bin/sh
# 99_rollback.sh — Désinstalle better_icockpit (aucun binaire firmware n'a été modifié sur disque)
set -eu

systemctl stop better-icockpit.service 2>/dev/null || true
systemctl disable better-icockpit.service 2>/dev/null || true
systemctl stop better-icockpit-cp.service 2>/dev/null || true
systemctl disable better-icockpit-cp.service 2>/dev/null || true

cleanup() {
    sync
    mount -o remount,ro / 2>/dev/null || true
}
trap cleanup EXIT

mount -o remount,rw /

rm -f /etc/systemd/system/better-icockpit.service
rm -f /etc/systemd/system/better-icockpit-cp.service
for svc in \
    mms.service.d \
    mms-device-monitor.service.d \
    oip-pi-dipo.service.d \
    oip-pi-androidauto.service.d \
    ovip-sys-conn-carplayapplication.service.d \
    ovip-sys-conn-phone-app.service.d \
    ovip-sys-hmi-uifwkappprocess.service.d \
    ovip-sys-connsrv-androidauto.service.d \
    navapp.service.d \
    genkit.service.d \
    ovip-core-ssw-export-controller.service.d \
    ovip-core-ssw-export-protocol.service.d \
    ovip-sys-media-app.service.d
do
    rm -f "/etc/systemd/system/$svc/better-icockpit.conf"
    rm -f "/etc/systemd/system/$svc/zz-better-icockpit.conf"
    rmdir "/etc/systemd/system/$svc" 2>/dev/null || true
done

rm -rf /usr/share/better_icockpit
rm -f /usr/bin/better_icockpitd /usr/bin/better_icockpit_cpd /usr/bin/nac_intro_arm
rm -f /usr/lib/libbetter_icockpit_hook.so
rm -f /usr/lib/libbetter_icockpit_aahook.so
rm -f /usr/lib/libbetter_icockpit_fshook.so
rm -f /usr/lib/libbetter_icockpit_navhook.so
rm -f /usr/lib/libbetter_icockpit_mediahook.so
rm -f /etc/better_icockpit.conf /etc/better_icockpit_cp.conf /etc/nac-aa.cf
rm -f /tmp/better_icockpit*.log /tmp/better_icockpit*.log.1 /tmp/better_icockpit*.sock
rm -f /tmp/better_icockpit_aa_sdp_*.bin /tmp/better_icockpit_profile /tmp/better_icockpit_view /tmp/better_icockpit_mode

# Régénération /etc/windowmanager.conf d'origine (identique sur 44.07.33.32_NAC-r0 et 44.06.44.22_NAC-r0)
cat << 'EOF' > /etc/windowmanager.conf
# /* ************************************************************************
# * Copyright (c) Continental AG and subsidiaries 2013
# * All rights reserved
# *
# * The reproduction, transmission or use of this document or its contents is
# * not permitted without express written authority.
# * Offenders will be liable for damages. All rights, including rights created
# * by patent grant or registration of a utility model or design, are reserved.
# * ************************************************************************/

NAV /tmp/wm_client_nav_sv_out /tmp/wm_client_nav_sv_in 2 200 190
RVC /tmp/wm_client_rvc_sv_out /tmp/wm_client_rvc_sv_in 1 200 190
WMDM /tmp/wm_client_demo_sv_out /tmp/wm_client_demo_sv_in 3 200 190
WindowManagerService 200 180
EOF

# Régénération /etc/wayland/compositor.conf d'origine (identique sur 44.07.33.32_NAC-r0 et 44.06.44.22_NAC-r0)
cat << 'EOF' > /etc/wayland/compositor.conf
#############################################
# Project         OIP
# (c) copyright   2015
# Company         XS Embedded GmbH
#                 All rights reserved.
# Secrecy Level   STRICTLY CONFIDENTIAL
#############################################
# @file           compositor-vg.conf
# @ingroup        Wayland
# @author         CBruder
# @brief          Wayland Compositor Settings
#############################################

fb = /dev/fb0
#background = /usr/share/wayland/wallpaper.png

#keymap to use
xkbmap=/usr/share/wayland/evdev-pc105-de.xkm
#xkbmap=/usr/share/wayland/evdev-pc105-us.xkm

# input pointer icon + hotspot
#touchpoint = /usr/share/wayland/blackpie.png, 3,15
pointer = /usr/share/wayland/blackpie.png, 3,15

# touchscreen input device
# tsdev = /dev/input/event0

# input devices
# MRNEVSgp#37955
input[1] = /dev/input/localgestures0
input[2] = /dev/input/handwriting0
ignore-evdev = /dev/input/globalgestures0, /dev/input/keys0

# display size in mm
output-0-geometry = 160, 90

# changing focus by mouse events 
# 0: mouse event on surface sets focus
# 1: focus is never changed upon mouse events
disable-click-focus = 0

# initially hide new surfaces (which registered with id)
#initial-visibility = hide

# alpha threshold for picking
picking-alpha = 1

# plugins to load
# MRNEVSgp#37955: udev plugin removed
plugin = ivi, viv-output, xkb, screenshooter, notify

# ivi-shell
ivi-shell-gid=10579

# fully opaque surfaces (external ones not managed by UIFwk), see chapter 6 from xswayland-imx6-userguide.pdf
opaque-surface-pattern = WelcomeSurface:NavigationAppHMILibMap-1:LMM_PLAT_ID_ANDROIDAUTO:CARPLAY_LOW_NOTIFICATION_ZONE:CARPLAY_MAIN_ZONE:LMM_PLAT_ID_MIRRORLINK:LMM_PLAT_ID_CarLifeProjection:v4lcapture:CinemoVideo:/Browser/IWebPageWindow*:NaviMiddleware

EOF

systemctl daemon-reload
echo "=== Rollback better_icockpit terminé — exécutez 'reboot' ==="
