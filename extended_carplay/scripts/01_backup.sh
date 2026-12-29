#!/bin/sh
# 01_backup.sh — Sauvegarde persistante des fichiers originaux avant patch Extended CarPlay
# Profils pris en charge : NAC Wave4 44.07.33.32_NAC-r0, 44.06.44.22_NAC-r0 et 42.03.33.42_NAC-r0
set -eu

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
BACKUP_DIR=/Data/mnt-wt/extended_carplay_backup
MANIFEST="$BACKUP_DIR/manifest.txt"

LIB_HMI=/usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0
LIB_AL=/usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0
LIB_IA=/usr/lib/ovip/HMIInternal/HMIInternalApplication/libHMIInternalApplication.so.1.0.0
LIB_PHONE=/usr/lib/ovip/Conn/libPhoneHMILib.so.1.0.0

sha_of() {
    sha256sum "$1" 2>/dev/null | awk '{print $1}'
}

HMI_SHA=$(sha_of "$LIB_HMI")
AL_SHA=$(sha_of "$LIB_AL")
IA_SHA=$(sha_of "$LIB_IA")
PHONE_SHA=$(sha_of "$LIB_PHONE")

PROFILE=""
case "$HMI_SHA:$AL_SHA:$IA_SHA:$PHONE_SHA" in
    "6841e16cdba3536285cbc9f2ebaaed29dffe1567aa2b7b9b72217464b6288245:d413022b0a324ac14c890c90892cc3ba246786a1d2e7e36a366f03d4d7c18377:aa2364a06f826f4562da9aa063e6909fadd9ac30287f1a8337671b18101483b6:414cd00aae1e177f056e219dcc5126bf91e9754926c4bbaacb1c85a927c066eb")
        PROFILE="44.07.33.32_NAC-r0"
        ;;
    "d42206d268a5830023f14f9dc6a5445984767a574d37e1b3bc75b257f1f6924d:e436e7bce9973174b7040797957a845e30e312ae774404bb9ed87ea76e2d4b1a:5c6657d3ccad1ee0a0239b1a1952ebe86c24fa1507b5da8f4fe7bfe1c6be1c9d:8f50e3208dbd65c78a6af3f0abd303e8c606d6d1d4d650ab2a365918d2de7b0f")
        PROFILE="44.06.44.22_NAC-r0"
        ;;
    "e9e63c9a369f923691f75073532d3d464c5fc92b0c33d9d8c139b5ee89eba8e6:de3fa63d87b7902cdeabe7d64ed0e5f12f29a92526f7d13ff0f23793ec74c732:a1092fe43d2ccc8c2fb9f824946c3ad30d01286b643ac5325d3cb11f28d4c1b9:8e95f80e3590219f92a06226c1a725d7306d06f4debbeeec255d3c23a69bb95d")
        PROFILE="42.03.33.42_NAC-r0"
        ;;
    "e1457407cbdb8200f987b898ac314498b74711547e57c95024409b6186393024:d043f2bdc1bfefccae3e43dc945e4a5ea5e451e003ec62e03b14bb66f22b5e21:f3a63b44bc4aad5bdaa24e8a8f14030d4771e603c9b251e7a3ff69606fbb0a87:97d9ab1669c5a998755b7da526dedebc3f0ad0b3e55718bd0b4874b9e4ad9bc7")
        echo "[ERREUR] Le système est déjà patché (44.07.33.32_NAC-r0) — sauvegarde refusée."
        exit 1
        ;;
    "96feb65ecdb3555715a829e0d158631583f3b10624fc68268351dc34324b9377:28fdbe64fef6bca0afda7c69b343da48290b9839b6011b897b87c1ade1499ce9:6470f091d1a3f307a81e6dcab3c42d53ebfe68749a612d98a2559ff2bd6495d9:ca6db9b10327ea29e463ab872c31984349556e67df6c05dcb9abec35d35d3511")
        echo "[ERREUR] Le système est déjà patché (44.06.44.22_NAC-r0) — sauvegarde refusée."
        exit 1
        ;;
    "917fee1acec675791bf4136f781aa15d4f66770507a8aac82464617abd00d59c:950a43cf6b5749dc0ac19bd9c60105d358f659d1d7d32aa1bf528fd64c1cecac:363824b54d7e00b7912abb760b5cc531b3ad0b357bcada79eefcb888784507c0:a1660005a43683c82f8c7d21c7610343f9153a3c91f08c2e07215938f0f4fb51")
        echo "[ERREUR] Le système est déjà patché (42.03.33.42_NAC-r0) — sauvegarde refusée."
        exit 1
        ;;
esac

if [ -z "$PROFILE" ]; then
    echo "[ERREUR] Profil firmware non reconnu — lancez 00_preflight_check.sh avant la sauvegarde."
    exit 1
fi

echo "Profil détecté : $PROFILE"

mkdir -p "$BACKUP_DIR"

# Ne jamais mélanger des sauvegardes provenant de firmwares différents
if [ -f "$MANIFEST" ]; then
    OLD_PROFILE=$(sed -n 's/^profile=//p' "$MANIFEST" | head -n 1)
    if [ -n "$OLD_PROFILE" ] && [ "$OLD_PROFILE" != "$PROFILE" ]; then
        echo "[ERREUR] Sauvegarde existante pour un autre firmware ($OLD_PROFILE) dans $BACKUP_DIR."
        echo "         Déplacez ou supprimez ce dossier avant de sauvegarder $PROFILE."
        exit 1
    fi
fi

backup_one() {
    src="$1"
    base=$(basename "$src")
    orig_sha="$2"
    if [ -f "$BACKUP_DIR/$base" ]; then
        bak_sha=$(sha_of "$BACKUP_DIR/$base")
        if [ "$bak_sha" != "$orig_sha" ]; then
            echo "[ERREUR] Sauvegarde existante différente pour $base (attendu $orig_sha, trouvé $bak_sha)."
            echo "         Elle provient probablement d'un autre firmware. Déplacez $BACKUP_DIR avant de continuer."
            exit 1
        fi
        echo "[SKIP] Sauvegarde déjà présente et conforme : $BACKUP_DIR/$base"
    else
        cp -a "$src" "$BACKUP_DIR/$base"
        echo "[OK]   Sauvegardé : $BACKUP_DIR/$base"
    fi
}

backup_one "$LIB_HMI"   "$HMI_SHA"
backup_one "$LIB_AL"    "$AL_SHA"
backup_one "$LIB_IA"    "$IA_SHA"
backup_one "$LIB_PHONE" "$PHONE_SHA"

# Écrire le manifeste (profil + empreintes des originaux sauvegardés)
{
    echo "profile=$PROFILE"
    echo "libCarPlayHMILib.so.1.0.0=$HMI_SHA"
    echo "libCarPlayAL.so.1.0.0=$AL_SHA"
    echo "libHMIInternalApplication.so.1.0.0=$IA_SHA"
    echo "libPhoneHMILib.so.1.0.0=$PHONE_SHA"
} > "$MANIFEST"

# Sauvegarder le script de rollback autonome dans $BACKUP_DIR
if [ -f "$SCRIPT_DIR/99_rollback.sh" ]; then
    cp -f "$SCRIPT_DIR/99_rollback.sh" "$BACKUP_DIR/99_rollback.sh"
    chmod 755 "$BACKUP_DIR/99_rollback.sh"
    echo "[OK]   Script de rollback autonome sauvegardé : $BACKUP_DIR/99_rollback.sh"
fi

sync
echo ""
echo "=== Contenu de $BACKUP_DIR ==="
sha256sum "$BACKUP_DIR"/*.so.1.0.0
echo ""
echo "=== Manifeste ==="
cat "$MANIFEST"
