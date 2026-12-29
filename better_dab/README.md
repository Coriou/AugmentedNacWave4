# Better DAB (`better_dab`) — Live DAB+ MOT Slideshow, DL+ Metadata & Modern Radio UI for NAC Wave 4

> *"This is what DAB+ and Radio should have looked like on NAC Wave 4."*

> **English** · [Français](#français)

## English

> ☕ **Support the project:** [Buy me a coffee on Ko-fi](https://ko-fi.com/smeukinou)

### Executive summary

**Better DAB** upgrades the **Continental NAC Wave 4** (`44.07.33.32_NAC-r0` and `44.06.44.22_NAC-r0`) Radio experience for both **non-DS (Peugeot / Citroën / Opel)** and **DS** universes, on both `800×480` and `1280×720` WHD screens:

- **Full DL+ & DLS parsing in RAM (`libbetter_dab.so`):** decodes structured DAB+ Dynamic Label Plus tags (`Title`, `Artist`, `Album`, `Programme Now/Next`, `Host`, `Genre`) and DLS fallback, with an **extended 6-track history** deduplicated via normalized Levenshtein edit distance.
- **Live MOT Slideshow album art (optional Phase 2 DSP patch):** decodes ETSI EN 301 234 MSC Data Groups (JPEG & PNG) directly from the TI DRA416 DSP (`DabApp_mot.fli`), with instant station-logo fallback on every station change.
- **Redesigned Frequency & Presets screens:** larger station logo / MOT cover (`168×168` non-DS, `158×158` DS), subtle `+` button on the artwork, compact frequency bar, **all memory slots displayed at once** without scroll arrows (`8×2` grid), prioritized `DL+ → SLS → RDS` now-playing card, and discrete source pills (`DAB+`, `FM`, `DAB → FM`, `DL+`, `SLS`, `RDS`).
- **Continuous FM / RDS & DAB → FM handover support:** seamlessly preserves history during `DAB → FM` handovers, feeds RDS RadioText into the overlay history, and clearly displays `DAB → FM` status badges.
- **Safe `/tmp` footprint:** log file capped at **16 KB** and only the **latest downloaded cover** kept on disk; RAM-only anti-bootloop crash guard + hardware kill-switch.
- **100% reversible:** zero stock ARM binary modified on disk (`LD_PRELOAD` on `brsCore` + QML UI).

### Latest changes

> **Last updated:** 2026-12-29
>
> **Latest changes:** added **`44.06.44.22_NAC-r0`** firmware support (automatic `brsCore` profile detection, dedicated `44.06` `.prod` archive, and unified `DabApp_mot.fli` Phase 2 support), instant station-logo reset on station change, 6-track history with Levenshtein deduplication, redesigned Frequency & Presets tabs, continuous FM/RDS history & `DAB → FM` handover overlay, strict `/tmp` limits, and AES-256-CBC `.prod` packaging.

### Screenshots

Photos taken in a real NAC Wave 4:

![Better DAB Overlay with MOT Slideshow & DL+ in a real NAC Wave 4](../screenshots/better-dab1.jpg)

![Better DAB Main Radio screen with MOT cover thumbnail in a real NAC Wave 4](../screenshots/better-dab2.jpg)

![Better DAB Overlay with RF Telemetry & Station Logo in a real NAC Wave 4](../screenshots/better-dab3.jpg)

- [screenshots/better-dab1.jpg](../screenshots/better-dab1.jpg) — Detailed overlay with live MOT Slideshow cover (`MOT SLS`), DL+ metadata (`Title`, `Artist`), track history, and signal bar (`100% / 26 dB`).
- [screenshots/better-dab2.jpg](../screenshots/better-dab2.jpg) — Main Radio screen with live MOT Slideshow cover thumbnail on the station artwork.
- [screenshots/better-dab3.jpg](../screenshots/better-dab3.jpg) — Detailed overlay with `Signal RF` panel (`SNR`, `FIC BER`, `MSC BER`, `RSSI`, `MOT DG`) and station logo fallback.
- See the shared [screenshots gallery](../screenshots/).

### Installation

> [!IMPORTANT]
> Your NAC Wave 4 must already be rooted with SSH/SFTP access and running firmware **`44.07.33.32_NAC-r0`** or **`44.06.44.22_NAC-r0`**. Always run `00_preflight_check.sh` and `01_backup.sh` first.
>
> **Prefer a guided tool?** You can also install this mod using **[OpenMyNacWider](https://github.com/smeukinou/OpenMyNacWider)** instead of running the manual SSH commands below.

1. Copy `better_dab` (or extract `better_dab_release.tar.gz`) to `/tmp/better_dab` on the NAC (`scp -r better_dab root@192.168.4.2:/tmp/`).
2. Connect via SSH (`ssh root@192.168.4.2`) and run:
   ```sh
   cd /tmp/better_dab
   sh scripts/00_preflight_check.sh
   sh scripts/01_backup.sh
   sh scripts/02_apply_prod.sh
   ```
   *(Or `sh scripts/02_apply_better_dab.sh` for the self-contained installer.)*
3. *(Optional Phase 2 — MOT Slideshow album art)*:
   ```sh
   sh scripts/03_flash_dsp_phase2.sh
   ```

> [!NOTE]
> **About flashing the DSP (Phase 2):** Phase 2 flashes `DabApp_mot.fli` (~2 minutes) onto the external SPI NOR flash of the TI DRA416 DAB+ coprocessor to unlock live MOT Slideshow album art. As with any firmware flash, keep the NAC powered (ignition ON / engine running or battery charger connected) and do not interrupt the process.
>
> That said, there is no need to panic:
> - **Phase 1 already gives you the full redesigned UI, DL+, 6-track history, and FM/RDS handover** without touching the DSP at all.
> - **The main NAC system (Linux, CarPlay, Navigation, FM, Reverse Camera) is completely independent** of the DAB+ DSP.
> - **Recoverable by design:** the TI DRA416 boots from its immutable internal **Mask ROM** bootloader (`dab_flasher probe`), not from the external SPI flash. So even if a flash is interrupted or fails, **in theory you can always re-enter Mask ROM mode and reflash the stock firmware** (`DabApp_stock.fli`, automatically backed up in `/Data/mnt-wt/better_dab_backup/`) using `sh /Data/mnt-wt/better_dab_backup/99_rollback.sh --restore-dsp`.
4. **Full rollback** at any time:
   ```sh
   sh /Data/mnt-wt/better_dab_backup/99_rollback.sh
   # Add --restore-dsp to also reflash the stock TI DRA416 DSP firmware
   ```

### Support

If you find this project useful and would like to support its development, you can buy me a coffee on Ko-fi: **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.

---

## Français

> ☕ **Soutenir le projet :** [M'offrir un café sur Ko-fi](https://ko-fi.com/smeukinou)

### Présentation

**Better DAB** modernise l'interface Radio et l'expérience DAB+ / FM sur **Continental NAC Wave 4** (`44.07.33.32_NAC-r0` et `44.06.44.22_NAC-r0`), pour les univers **non-DS (Peugeot / Citroën / Opel)** et **DS**, en `800×480` et `1280×720` WHD :

- **Décodage DL+ & DLS complet en RAM (`libbetter_dab.so`) :** extraction des champs structurés (`Titre`, `Artiste`, `Album`, `Émission`, `Animateur`, `Genre`) et **historique de 6 titres précédents** dédupliqué par distance d'édition (Levenshtein).
- **Pochettes MOT Slideshow en direct (Phase 2 optionnelle) :** décodage des paquets ETSI EN 301 234 (JPEG & PNG) depuis le DSP TI DRA416 (`DabApp_mot.fli`), avec retour immédiat sur le logo radio à chaque changement de station.
- **Refonte des onglets « Fréquence » et « Mémoires » :** logo/pochette agrandi (`168×168` non-DS, `158×158` DS), petit bouton `+` discret sur le visuel, zone fréquence compacte, **affichage simultané de tous les slots mémoire** sans flèches de défilement (grille `8×2`), carte texte priorisée `DL+ → SLS → RDS` et pastilles discrètes (`DAB+`, `FM`, `DAB → FM`, `DL+`, `SLS`, `RDS`).
- **Continuité FM / RDS & bascule DAB → FM :** conservation de l'historique lors d'un handover `DAB → FM`, alimentation continue via le RadioText RDS et affichage dédié dans l'overlay.
- **Empreinte `/tmp` maîtrisée :** log limité à **16 Ko** et conservation uniquement de la **dernière cover téléchargée** ; garde anti-bootloop en RAM et kill-switch.
- **100 % réversible :** aucun binaire système modifié sur disque (`LD_PRELOAD` sur `brsCore` + QML Radio).

### Dernières évolutions

> **Dernière mise à jour :** 2026-12-28
>
> **Nouveautés :** réinitialisation immédiate du logo au changement de station, historique à 6 titres dédupliqué par distance de Levenshtein, refonte complète des onglets Fréquence & Mémoires (tous les presets visibles d'un coup, logo agrandi, bouton `+` discret, pastilles sources), continuité FM/RDS & bascule `DAB → FM` dans l'overlay, limite `/tmp` stricte (log 16 Ko, 1 seule cover) et empaquetage chiffré `.prod` (AES-256-CBC).

### Captures d'écran

Photos prises dans un véritable NAC Wave 4 :

![Better DAB Overlay avec MOT Slideshow et DL+ dans un vrai NAC Wave 4](../screenshots/better-dab1.jpg)

![Better DAB écran principal Radio avec pochette MOT dans un vrai NAC Wave 4](../screenshots/better-dab2.jpg)

![Better DAB Overlay avec télémétrie RF et logo station dans un vrai NAC Wave 4](../screenshots/better-dab3.jpg)

- [screenshots/better-dab1.jpg](../screenshots/better-dab1.jpg) — Vue détaillée avec pochette MOT Slideshow en direct (`MOT SLS`), métadonnées DL+ (`Titre`, `Artiste`), historique des titres et barre de signal (`100% / 26 dB`).
- [screenshots/better-dab2.jpg](../screenshots/better-dab2.jpg) — Écran principal Radio avec miniature MOT Slideshow en direct sur le visuel de la station.
- [screenshots/better-dab3.jpg](../screenshots/better-dab3.jpg) — Vue détaillée avec panneau `Signal RF` (`SNR`, `FIC BER`, `MSC BER`, `RSSI`, `MOT DG`) et logo de la station.
- Voir la [galerie complète](../screenshots/).

### Installation

> [!IMPORTANT]
> Le NAC Wave 4 doit être rooté (accès SSH/SFTP) sous firmware **`44.07.33.32_NAC-r0`** ou **`44.06.44.22_NAC-r0`**. Exécutez toujours `00_preflight_check.sh` et `01_backup.sh` avant toute installation.
>
> **Vous préférez un outil guidé ?** Vous pouvez également utiliser **[OpenMyNacWider](https://github.com/smeukinou/OpenMyNacWider)** pour l'installation au lieu des commandes SSH manuelles ci-dessous.

1. Copiez `better_dab` (ou décompressez `better_dab_release.tar.gz`) dans `/tmp/better_dab` sur le NAC (`scp -r better_dab root@192.168.4.2:/tmp/`).
2. En SSH (`ssh root@192.168.4.2`) :
   ```sh
   cd /tmp/better_dab
   sh scripts/00_preflight_check.sh
   sh scripts/01_backup.sh
   sh scripts/02_apply_prod.sh
   ```
   *(Ou `sh scripts/02_apply_better_dab.sh` pour le script autonome.)*
3. *(Optionnel Phase 2 — Pochettes MOT Slideshow)* :
   ```sh
   sh scripts/03_flash_dsp_phase2.sh
   ```

> [!NOTE]
> **À propos du flash DSP (Phase 2) :** la Phase 2 écrit `DabApp_mot.fli` (~2 minutes) dans la flash SPI NOR externe du coprocesseur DAB+ TI DRA416 afin d'activer les pochettes MOT Slideshow en direct. Comme pour tout flash firmware, gardez le NAC alimenté (contact mis / moteur tournant ou chargeur batterie) et n'interrompez pas l'opération.
>
> Pour autant, pas de panique :
> - **La Phase 1 offre déjà toute la nouvelle interface, le DL+, l'historique 6 titres et la bascule FM/RDS** sans jamais toucher au DSP.
> - **Le système principal du NAC (Linux, CarPlay, GPS, FM, caméra de recul) est totalement indépendant** du DSP DAB+.
> - **Récupérable par conception :** le TI DRA416 démarre sur son bootloader interne immuable en **Mask ROM** (`dab_flasher probe`), et non sur la flash SPI externe. Ainsi, même si un flash venait à être interrompu ou à mal se passer, **en théorie il est toujours possible de reprendre la main en Mask ROM et de reflasher le firmware d'origine** (`DabApp_stock.fli`, sauvegardé automatiquement dans `/Data/mnt-wt/better_dab_backup/`) via `sh /Data/mnt-wt/better_dab_backup/99_rollback.sh --restore-dsp`.
4. **Désinstallation complète (rollback)** :
   ```sh
   sh /Data/mnt-wt/better_dab_backup/99_rollback.sh
   # Ajouter --restore-dsp pour reflasher aussi le firmware DSP stock TI DRA416
   ```

### Compilation & Empaquetage (PC / WSL `nac_simu`)

```sh
make all audit test installer package
```
- `make package` génère `better_dab_payload.tar.gz`, `better_dab_payload.tar.gz.prod` (chiffrée AES-256-CBC via `/proc/version`, sans packing binaire) et `better_dab_release.tar.gz`.

### Soutien

Si vous trouvez ce projet utile et souhaitez soutenir son développement, vous pouvez m'offrir un café sur Ko-fi : **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.
