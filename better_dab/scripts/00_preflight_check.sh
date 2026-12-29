#!/bin/sh
# 00_preflight_check.sh — Vérification lecture seule avant installation Better DAB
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
        echo "[FAIL] $file introuvable"
        ERR=1
        return
    fi
    actual=$(sha256sum "$file" 2>/dev/null | awk '{print $1}')
    if [ "$actual" = "$expected" ]; then
        echo "[OK]   $file (stock)"
    elif [ -n "$alt" ] && [ "$actual" = "$alt" ]; then
        echo "[OK]   $file (déjà patché Better DAB)"
    else
        echo "[FAIL] $file"
        echo "       attendu: $expected"
        echo "       actuel : $actual"
        ERR=1
    fi
}

echo ""
echo "=== 3. Détection du profil firmware (SHA-256) ==="
BRS_SHA=$(sha256sum /usr/bin/brsCore 2>/dev/null | awk '{print $1}')
PROFILE=""
case "$BRS_SHA" in
    98b892f3740cee89d26953fd743b2404ec04a027d9afc5e6954ebc18fb41f28a)
        PROFILE="44.07.33.32_NAC-r0"
        ;;
    fed91f6fda6919229e69fdb5fdca99921640b044da123f4c73bf5ef4b3d3bf71)
        PROFILE="44.06.44.22_NAC-r0"
        ;;
esac
if [ -n "$PROFILE" ]; then
    echo "[OK]   /usr/bin/brsCore -> profil $PROFILE (stock)"
else
    echo "[FAIL] /usr/bin/brsCore : profil firmware non reconnu"
    echo "       actuel : $BRS_SHA"
    ERR=1
fi

QML_DIR=/mnt/mmc_ovip/media/datastore/ui/HMIApplications/Radio/qml/RadioHMILib
check_sha256 "$QML_DIR/Custom/nonDS/RADIO_0001Skin.qml" \
             d82e43e16ac8f2d8a5b399a58530fa86aa85b07ec588ebfa671156f3c3e5133c \
             "2eae359acf02a5a5efcc26b1dbda0cab28dd70e90d50dca86561fa6ae88b0497"

check_sha256 "$QML_DIR/Custom/DS/RADIO_0001Skin.qml" \
             370a6d547d14053c313ee298604401fad255092356718730af036175734e141b \
             "d9644fbcb1bbcc9779cda89f57e043736ac414a327ad1ee86b82b06dc9862c1f"

echo ""
echo "=== 4. Matériel DAB+, partition persistante & zéro patch binaire Linux ==="
echo "[INFO] Phase 1 : aucun binaire système (.so / brsCore) n'est modifié sur disque (100 % LD_PRELOAD + QML)."

if [ -f /etc/systemd/system/brs-amfmcore.service ]; then
    echo "[OK]   /etc/systemd/system/brs-amfmcore.service présent"
elif [ -f /lib/systemd/system/brs-amfmcore.service ]; then
    echo "[OK]   /lib/systemd/system/brs-amfmcore.service présent"
else
    echo "[FAIL] brs-amfmcore.service introuvable (/etc/systemd/system et /lib/systemd/system)"
    ERR=1
fi

check_free_kb() {
    mp="$1"
    min_kb="$2"
    avail=$(df -Pk "$mp" 2>/dev/null | awk 'NR==2 {print $4}')
    if [ -n "$avail" ] && [ "$avail" -ge "$min_kb" ] 2>/dev/null; then
        echo "[OK]   Espace libre sur $mp : ${avail} Ko (>= ${min_kb} Ko)"
    else
        echo "[FAIL] Espace libre insuffisant sur $mp : ${avail:-inconnu} Ko (requis >= ${min_kb} Ko)"
        ERR=1
    fi
}

check_free_kb /Data/mnt-wt 6144
check_free_kb / 2048
check_free_kb /mnt/mmc_ovip 1024

if [ -d /etc/systemd/system/brs-amfmcore.service.d ]; then
    echo "[INFO] Drop-ins existants dans /etc/systemd/system/brs-amfmcore.service.d :"
    ls -la /etc/systemd/system/brs-amfmcore.service.d/
fi

if [ -d /Data/mnt-wt ] && [ -w /Data/mnt-wt ]; then
    echo "[OK]   /Data/mnt-wt accessible en écriture (sauvegardes persistantes)"
else
    echo "[FAIL] /Data/mnt-wt absent ou non accessible en écriture"
    ERR=1
fi

if [ -c /dev/spidev2.1 ]; then
    echo "[OK]   /dev/spidev2.1 présent (module DAB+ TI DRA416 — requis pour Phase 2)"
else
    echo "[WARN] /dev/spidev2.1 absent (Phase 1 OK, mais Phase 2 DSP MOT impossible)"
fi

if [ -d /sys/class/gpio ]; then
    echo "[OK]   /sys/class/gpio présent (GPIO54/90/91 — requis pour Phase 2)"
else
    echo "[WARN] /sys/class/gpio absent (Phase 1 OK, mais Phase 2 DSP MOT impossible)"
fi

echo ""
echo "=== 5. État actuel de brs-amfmcore.service & ovip-sys-radio-app.service ==="
systemctl status brs-amfmcore.service --no-pager 2>/dev/null | head -n 10 || true
echo ""
systemctl status ovip-sys-radio-app.service --no-pager 2>/dev/null | head -n 10 || true

echo ""
if [ "$ERR" -eq 0 ]; then
    echo "PREFLIGHT OK : le système correspond au firmware $PROFILE."
else
    echo "PREFLIGHT ECHOUÉ : vérifiez les erreurs ci-dessus avant de continuer !"
fi
exit "$ERR"
