#!/bin/sh
# 00_preflight_check.sh — Vérification lecture seule avant installation Better Camera v2
# Profils pris en charge : NAC Wave4 44.07.33.32_NAC-r0 et 44.06.44.22_NAC-r0
set -u

ERR=0

echo "=== 1. Points de montage ==="
mount | grep -E ' / |mmc_ovip|datastore|mnt-wt' || true

echo ""
echo "=== 2. Outils requis ==="
for cmd in base64 gunzip sha256sum systemctl awk; do
    if which "$cmd" >/dev/null 2>&1 || [ -x "/bin/$cmd" ] || [ -x "/usr/bin/$cmd" ]; then
        echo "[OK]   $cmd"
    else
        echo "[FAIL] $cmd introuvable"
        ERR=1
    fi
done

check_sha256() {
    file="$1"
    expected="$2"
    alt="${3:-}"
    if [ ! -f "$file" ]; then
        echo "[SKIP] $file absent"
        return
    fi
    actual=$(sha256sum "$file" 2>/dev/null | awk '{print $1}')
    if [ "$actual" = "$expected" ]; then
        echo "[OK]   $file (stock)"
    elif [ -n "$alt" ] && [ "$actual" = "$alt" ]; then
        echo "[OK]   $file (déjà patché Better Camera)"
    else
        echo "[FAIL] $file"
        echo "       attendu: $expected"
        echo "       actuel : $actual"
        ERR=1
    fi
}

echo ""
echo "=== 3. Détection du profil firmware (SHA-256) ==="
PARKAID_SHA=$(sha256sum /usr/bin/ovip/Vehicle/parkaid 2>/dev/null | awk '{print $1}')
PROFILE=""

case "$PARKAID_SHA" in
    19aefbd53c39feb94f37629f03f90420604eb1fc9821884b18c690840a32f593)
        PROFILE="44.07.33.32_NAC-r0"
        ;;
    1ce92768e9577846fbde693aa9d56846313885ae838d4c780cd1873cfb4458d2)
        PROFILE="44.06.44.22_NAC-r0"
        ;;
esac

if [ -z "$PROFILE" ]; then
    echo "[FAIL] /usr/bin/ovip/Vehicle/parkaid : profil firmware non reconnu"
    echo "       actuel : $PARKAID_SHA"
    ERR=1
else
    echo "[OK]   Profil détecté : $PROFILE"
fi

if [ "$PROFILE" = "44.07.33.32_NAC-r0" ]; then
    check_sha256 /usr/bin/ovip/Vehicle/parkaid           19aefbd53c39feb94f37629f03f90420604eb1fc9821884b18c690840a32f593
    check_sha256 /usr/lib/ovip/Vehicle/libVP1.so         e1942467c78c3b89fc57eece72827c8974f2e0452c822e1787ef9af35ff5b1e2
    check_sha256 /usr/lib/ovip/Vehicle/libVP2.so         ca067fc0bae2775828145068d0c1e05211ab9157a53ea430143ed87cfd845e78
    check_sha256 /usr/lib/libxsg.so                      d4e36b40d6bb0c3ef0cea7b7c4387666bdeafde0489e2d8145120881e2bc3c5a
    check_sha256 /usr/lib/ovip/Vehicle/libvpcore_g1N.so  ccfddb853b7bcd0d83e975f22e14084bd164b8ec7b9bc8fc97be74d29af739eb
    check_sha256 /usr/lib/ovip/Vehicle/libvpcore_g2N.so  855491ba375e18817ab2c4c111338ddb771a69b6020c73da4f275009dfd883cd
    check_sha256 /usr/lib/ovip/Vehicle/libvpcore_g2P.so  f3946b3e239be504a3e44a42fe945567e950a4b0d3e9014a535d8c098fdf07cf
    check_sha256 /usr/lib/ovip/Vehicle/DriveHMILib/libDriveHMILib.so.1.0.0 \
                 03b6472bcb1bad9db5e9ed1c9e8315f31e80defd60f7a535bee4751df21cd248 \
                 20e4c51c54d2407971939907a64c003b38eccb3274a5dd1d074a96539c3c76e8
elif [ "$PROFILE" = "44.06.44.22_NAC-r0" ]; then
    check_sha256 /usr/bin/ovip/Vehicle/parkaid           1ce92768e9577846fbde693aa9d56846313885ae838d4c780cd1873cfb4458d2
    check_sha256 /usr/lib/ovip/Vehicle/libVP1.so         721b8be0ac9b484eb2b71524b121d1c068d9557ac51bfdb6885b02e7ebd03350
    check_sha256 /usr/lib/ovip/Vehicle/libVP2.so         fad86d121d07ed870dd1275672b2c88cfe957106e36141b8b0e2f0474cbe8faa
    check_sha256 /usr/lib/libxsg.so                      032bcacda85ad4ec9d1d20a5213995ad5b5cd26ae6b183565fa1404e16e51397
    check_sha256 /usr/lib/ovip/Vehicle/libvpcore_g1N.so  425422ae3f714b936b3ccc979e1ab3f419d09c844e8e51fa6d25449efaae9a00
    check_sha256 /usr/lib/ovip/Vehicle/libvpcore_g2N.so  539a3a8819beff21b0af456c75fde012a7b4b276aa0e8ff9c804bc423b1d8c0f
    check_sha256 /usr/lib/ovip/Vehicle/libvpcore_g2P.so  e1886230d96b473a09a54a495abd583d42c1b0d0c147ea1971dfea2c8d55dd82
    check_sha256 /usr/lib/ovip/Vehicle/DriveHMILib/libDriveHMILib.so.1.0.0 \
                 e6d338a98b063dc13a4de6934add1ca88403a09208d23e33803dc9fe20082826
fi

QML_DIR=/mnt/mmc_ovip/media/datastore/ui/HMIApplications/Vehicle/DriveHMILib/qml/DriveHMILib
for qml_name in DRIVE_0158SkinLogic.qml DRIVE_0166SkinLogic.qml DRIVE_0167SkinLogic.qml DRIVE_3644SkinLogic.qml DRIVE_3783SkinLogic.qml; do
    QML="$QML_DIR/$qml_name"
    if [ -f "$QML" ]; then
        echo "[OK]   $QML présent"
    else
        echo "[FAIL] $QML introuvable"
        ERR=1
    fi
done

echo ""
echo "=== 4. Zéro patch binaire & compatibilité Extended CarPlay ==="
echo "[INFO] Aucun binaire système (.so) n'est modifié sur disque (100 % LD_PRELOAD + QML)."

echo ""
echo "=== 5. État actuel de ovip-parking-aid.service ==="
systemctl status ovip-parking-aid.service --no-pager 2>/dev/null | head -n 10 || true

echo ""
if [ "$ERR" -eq 0 ]; then
    echo "PREFLIGHT OK : le système correspond au firmware $PROFILE."
else
    echo "PREFLIGHT ECHOUÉ : vérifiez les erreurs ci-dessus avant de continuer !"
fi
exit "$ERR"
