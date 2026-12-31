#!/bin/sh
# 00_preflight_check.sh — Vérification lecture seule pour better_icockpit (100 % mémoire LD_PRELOAD)
# Cibles : NAC Wave4 44.07.33.32_NAC-r0 et 44.06.44.22_NAC-r0 (CarPlay + Android Auto plein écran 1920x720 + i-Cockpit)
set -eu

echo "=== Preflight better_icockpit (100 % mémoire, zéro patch binaire) ==="

check_sha256_one_of() {
    file="$1"
    label="$2"
    shift 2
    if [ ! -e "$file" ]; then
        echo "[ERREUR] $label manquant : $file"
        exit 1
    fi
    actual=$(sha256sum "$file" | awk '{print $1}')
    for expected in "$@"; do
        if [ "$actual" = "$expected" ]; then
            echo "[OK] $label"
            return 0
        fi
    done
    echo "[ERREUR] $label inattendu sur $file"
    echo "         actuel : $actual"
    exit 1
}

# 0. Détection automatique du profil firmware (44.07.33.32_NAC-r0 vs 44.06.44.22_NAC-r0)
NCP_LIB=/usr/lib/cinemo/libNmeCarPlay.so
[ -e "$NCP_LIB" ] || { echo "[ERREUR] libNmeCarPlay.so manquant : $NCP_LIB"; exit 1; }
NCP_SHA=$(sha256sum "$NCP_LIB" | awk '{print $1}')
PROFILE=""
case "$NCP_SHA" in
    35d2cef724429e68bb7bc296d06d718cbb8ef5ae6d89039ea1ade21f34f65dd7)
        PROFILE="44.07.33.32_NAC-r0"
        ;;
    5535f0011af8cd7d05f9ecadf8eadf5e1bdf7920a25a6cb895e3e326cf239c0f)
        PROFILE="44.06.44.22_NAC-r0"
        ;;
    *)
        echo "[ERREUR] Firmware non pris en charge (libNmeCarPlay.so SHA-256 inconnu : $NCP_SHA)"
        exit 1
        ;;
esac
echo "[OK] Profil firmware détecté : $PROFILE"

# 1. Bibliothèques cibles plein écran 1920x720 (accepte stock OU déjà patché par extended_carplay/aa)
# 2. Bibliothèques cibles i-Cockpit / TBT / Média
if [ "$PROFILE" = "44.07.33.32_NAC-r0" ]; then
    check_sha256_one_of /usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0 \
        "libCarPlayHMILib.so.1.0.0" \
        6841e16cdba3536285cbc9f2ebaaed29dffe1567aa2b7b9b72217464b6288245 \
        e1457407cbdb8200f987b898ac314498b74711547e57c95024409b6186393024

    check_sha256_one_of /usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0 \
        "libCarPlayAL.so.1.0.0" \
        d413022b0a324ac14c890c90892cc3ba246786a1d2e7e36a366f03d4d7c18377 \
        d043f2bdc1bfefccae3e43dc945e4a5ea5e451e003ec62e03b14bb66f22b5e21

    check_sha256_one_of /usr/lib/ovip/Conn/libPhoneHMILib.so.1.0.0 \
        "libPhoneHMILib.so.1.0.0" \
        414cd00aae1e177f056e219dcc5126bf91e9754926c4bbaacb1c85a927c066eb \
        97d9ab1669c5a998755b7da526dedebc3f0ad0b3e55718bd0b4874b9e4ad9bc7

    check_sha256_one_of /usr/lib/ovip/Android/libAndroidAutoAppLogic.so \
        "libAndroidAutoAppLogic.so" \
        7d4cbfb944f2da83eaf44cff6035f9fa36bbbad1104d68fa08ee9d4159e152e8 \
        c73a0a6ece53294b6dfb6df17cf134ebb43f817cd8da8eb56739a07f115349a1

    check_sha256_one_of /usr/bin/conn_AndroidAutoProjection.out \
        "conn_AndroidAutoProjection.out" \
        a9d276efb4e23d63b680bebc998b1aa4aea84f41e57798b1c761599d457d873f \
        e74a64a2376ccaedb9c0e6813fe8e4f1148d1c9804dc2931e906c377b88ca532

    check_sha256_one_of /usr/lib/ovip/AAuto/libAAutoHMILib.so.1.0.0 \
        "libAAutoHMILib.so.1.0.0" \
        729c8f66ad835ce6fb62833311e635474a32213dfac0545257f925da29a98585 \
        27e34ed218640cf63f173f8eae721c232605de4b7ff27142977cf3c3062eaa9c

    check_sha256_one_of /usr/lib/ovip/HMIInternal/HMIInternalApplication/libHMIInternalApplication.so.1.0.0 \
        "libHMIInternalApplication.so.1.0.0" \
        aa2364a06f826f4562da9aa063e6909fadd9ac30287f1a8337671b18101483b6 \
        f3a63b44bc4aad5bdaa24e8a8f14030d4771e603c9b251e7a3ff69606fbb0a87 \
        5f02037e7389e2a750f5b098e04da5cca298891da16436e5c84d14bee9f73f8f

    check_sha256_one_of /usr/lib/cinemo/libNmeCarPlay.so \
        "libNmeCarPlay.so (AirPlay/CarPlay 320.17.2)" \
        35d2cef724429e68bb7bc296d06d718cbb8ef5ae6d89039ea1ade21f34f65dd7

    check_sha256_one_of /usr/lib/cinemo/libNmeAndroidAuto.so \
        "libNmeAndroidAuto.so (Cinemo GAL v1.5)" \
        d4d0aaf2519b4f7d313763efec66c709633e7ee25d615023bb343f7aaa8c5766

    check_sha256_one_of /usr/lib/libiap.so \
        "libiap.so (iAP2)" \
        333193f1fa1546dc524bebdb438c00e7abc5d73a444283244c28907fc2bfcf2a

    check_sha256_one_of /usr/lib/ovip/Nav/libNavigationAppLogicLib.so.1.0.0 \
        "libNavigationAppLogicLib (navhook)" \
        656c54691cf840ab43aa67b01378dd50108bc83565bac09a068d4d6c5c1f31fb

    check_sha256_one_of /usr/bin/ExportController \
        "ExportController (mediahook)" \
        75a393a89d79b8c7112a13d4cc3482d9088f8da23da95fe579569e75ce2106eb

    check_sha256_one_of /usr/bin/ExportProtocol \
        "ExportProtocol (mediahook)" \
        d7b2c6d41fc83c00e70f3d17c2f858ab9b9f4c7cd00ab00710a1ad51f568a42f

    check_sha256_one_of /usr/lib/ovip/Media/libMediaAppLogic.so.1.0.0 \
        "libMediaAppLogic.so (mediahook)" \
        6a6a19095602a1960e8f9acdda37f3da408d01acd531e0a87a879a40483019d2
else
    check_sha256_one_of /usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0 \
        "libCarPlayHMILib.so.1.0.0" \
        d42206d268a5830023f14f9dc6a5445984767a574d37e1b3bc75b257f1f6924d \
        96feb65ecdb3555715a829e0d158631583f3b10624fc68268351dc34324b9377

    check_sha256_one_of /usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0 \
        "libCarPlayAL.so.1.0.0" \
        e436e7bce9973174b7040797957a845e30e312ae774404bb9ed87ea76e2d4b1a \
        28fdbe64fef6bca0afda7c69b343da48290b9839b6011b897b87c1ade1499ce9

    check_sha256_one_of /usr/lib/ovip/Conn/libPhoneHMILib.so.1.0.0 \
        "libPhoneHMILib.so.1.0.0" \
        8f50e3208dbd65c78a6af3f0abd303e8c606d6d1d4d650ab2a365918d2de7b0f \
        ca6db9b10327ea29e463ab872c31984349556e67df6c05dcb9abec35d35d3511

    check_sha256_one_of /usr/lib/ovip/Android/libAndroidAutoAppLogic.so \
        "libAndroidAutoAppLogic.so" \
        b19f49e2b51245ab45604a8394f5919d1381365a3db2e40ab5d5a80009354839

    check_sha256_one_of /usr/bin/conn_AndroidAutoProjection.out \
        "conn_AndroidAutoProjection.out" \
        925f8b7031868ecd40f979155e7dbb2dd687e8e9831f48cc8546e5045f9fc073

    check_sha256_one_of /usr/lib/ovip/AAuto/libAAutoHMILib.so.1.0.0 \
        "libAAutoHMILib.so.1.0.0" \
        9202daf5854c19a1da6fbfe579bc82111c3aefc0273979b0cf6d9a48d1d8ff9d

    check_sha256_one_of /usr/lib/ovip/HMIInternal/HMIInternalApplication/libHMIInternalApplication.so.1.0.0 \
        "libHMIInternalApplication.so.1.0.0" \
        5c6657d3ccad1ee0a0239b1a1952ebe86c24fa1507b5da8f4fe7bfe1c6be1c9d \
        6470f091d1a3f307a81e6dcab3c42d53ebfe68749a612d98a2559ff2bd6495d9

    check_sha256_one_of /usr/lib/cinemo/libNmeCarPlay.so \
        "libNmeCarPlay.so (AirPlay/CarPlay 320.17.2)" \
        5535f0011af8cd7d05f9ecadf8eadf5e1bdf7920a25a6cb895e3e326cf239c0f

    check_sha256_one_of /usr/lib/cinemo/libNmeAndroidAuto.so \
        "libNmeAndroidAuto.so (Cinemo GAL v1.5)" \
        0a529f94e3dabc69714953eef5a0e66ea33ed820f298f341fabbd4151283387e

    check_sha256_one_of /usr/lib/libiap.so \
        "libiap.so (iAP2)" \
        4c3e592a5fc05b029b24d7d7ede8acd84b627229f31a822ac39931266ec57795

    check_sha256_one_of /usr/lib/ovip/Nav/libNavigationAppLogicLib.so.1.0.0 \
        "libNavigationAppLogicLib (navhook)" \
        b084ec419171f9426b2d00fc05a1260f46dbf1cd8f03a1c07fcf078d7a88bd76

    check_sha256_one_of /usr/bin/ExportController \
        "ExportController (mediahook)" \
        998692b4363552f7d94e7b8194d9bee88a189635bf6f129d6834934cd48e31d7

    check_sha256_one_of /usr/bin/ExportProtocol \
        "ExportProtocol (mediahook)" \
        ba4874f91bce3e127e2bb9fbc24e4421df7e64fd25bc26ff5c1e81923ca8ae7b

    check_sha256_one_of /usr/lib/ovip/Media/libMediaAppLogic.so.1.0.0 \
        "libMediaAppLogic.so (mediahook)" \
        fee4091c779812ac9d6464dfb2ad9025744224c0321b2f5605cc9a632fae120d
fi

# 3. Périphériques matériels & bibliothèques runtime
for dev in /dev/mxc_vpu /dev/fb2 /dev/input/handwriting0; do
    [ -e "$dev" ] || { echo "[ERREUR] Périphérique manquant : $dev"; exit 1; }
    echo "[OK] $dev présent"
done

for lib in \
    /usr/lib/libvpu.so.4 \
    /usr/lib/libWindowManagerLib.so \
    /usr/lib/libEGL.so.1 \
    /usr/lib/libGLESv2.so.2 \
    /usr/lib/libdbus-1.so.3 \
    /usr/lib/ovip/AppFwk/Domains/libAfwNavExport.so.1.0.0 \
    /usr/lib/ovip/AppFwk/Domains/libExportClient.so.1.0.0
do
    [ -e "$lib" ] || { echo "[ERREUR] Bibliothèque manquante : $lib"; exit 1; }
    echo "[OK] $lib"
done

# 4. Unités systemd recevant les drop-ins LD_PRELOAD
for svc in \
    mms.service \
    mms-device-monitor.service \
    oip-pi-dipo.service \
    oip-pi-androidauto.service \
    ovip-sys-conn-carplayapplication.service \
    ovip-sys-conn-phone-app.service \
    ovip-sys-hmi-uifwkappprocess.service \
    ovip-sys-connsrv-androidauto.service \
    navapp.service \
    ovip-core-ssw-export-controller.service \
    ovip-core-ssw-export-protocol.service \
    ovip-sys-media-app.service
do
    if [ -e "/etc/systemd/system/$svc" ] || [ -e "/lib/systemd/system/$svc" ] || [ -e "/usr/lib/systemd/system/$svc" ]; then
        echo "[OK] unité $svc présente"
    else
        echo "[ERREUR] unité systemd introuvable : $svc"
        exit 1
    fi
done

if [ -f /usr/lib/ovip/Vehicle/libbetter_camera_hmi.so ]; then
    echo "[INFO] better_camera détecté : LD_PRELOAD sera chaîné automatiquement sur ovip-sys-hmi-uifwkappprocess"
fi

# 5. /etc/windowmanager.conf & /etc/wayland/compositor.conf
[ -f /etc/windowmanager.conf ] || { echo "[ERREUR] /etc/windowmanager.conf absent"; exit 1; }
for client in NAV RVC WMDM; do
    grep -q "^$client " /etc/windowmanager.conf || { echo "[ERREUR] $client absent de /etc/windowmanager.conf"; exit 1; }
done
[ -f /etc/wayland/compositor.conf ] || { echo "[ERREUR] /etc/wayland/compositor.conf absent"; exit 1; }
echo "[OK] /etc/windowmanager.conf et /etc/wayland/compositor.conf valides"

# 6. Archive ou binaires locaux
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
MOD_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
PROD_ARCHIVE="${BICP_ARCHIVE:-$MOD_DIR/better_icockpit_payload.tar.gz.prod}"
if [ -z "${BICP_ARCHIVE:-}" ] && [ "$PROFILE" = "44.06.44.22_NAC-r0" ] && [ -f "$MOD_DIR/better_icockpit_payload_44.06.tar.gz.prod" ]; then
    PROD_ARCHIVE="$MOD_DIR/better_icockpit_payload_44.06.tar.gz.prod"
fi
CLEAR_ARCHIVE="$MOD_DIR/better_icockpit_payload.tar.gz"
if [ -f "$PROD_ARCHIVE" ]; then
    echo "[OK] Archive chiffrée présente : $PROD_ARCHIVE"
elif [ -f "$CLEAR_ARCHIVE" ]; then
    echo "[OK] Archive en clair présente : $CLEAR_ARCHIVE"
elif [ -f "$MOD_DIR/src/better_icockpitd" ] && [ -f "$MOD_DIR/src/libbetter_icockpit_fshook.so" ] && [ -f "$MOD_DIR/src/libbetter_icockpit_aahook.so" ]; then
    echo "[OK] Binaires locaux présents dans src/"
else
    echo "[ERREUR] Aucune archive ni binaire compilé trouvé sous $MOD_DIR"
    exit 1
fi

echo "=== Preflight better_icockpit OK ==="
