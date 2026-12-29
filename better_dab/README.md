# Better DAB (`better_dab`) — Live DAB+ MOT Slideshow, DL+ Metadata & Modern Radio UI for NAC Wave 4

> **English** · [Français](#français)

## English

> ☕ **Support the project:** [Buy me a coffee on Ko-fi](https://ko-fi.com/smeukinou)

**Better DAB** updates the Radio UI and DAB+ / FM handling on **Continental NAC Wave 4** (`44.07.33.32_NAC-r0` and `44.06.44.22_NAC-r0`) for **non-DS (Peugeot / Citroën / Opel)** and **DS** themes, on both `800×480` and `1280×720` screens:

- Full DL+ & DLS parsing in RAM (`libbetter_dab.so`), decoding structured tags (`Title`, `Artist`, `Album`, `Programme Now/Next`, `Host`, `Genre`) and DLS fallback with a 6-track history deduplicated via normalized Levenshtein distance.
- Live MOT Slideshow album art (optional Phase 2 DSP patch): decodes ETSI EN 301 234 MSC Data Groups (JPEG & PNG) directly from the TI DRA416 DSP (`DabApp_mot.fli`), resetting to the station logo on station change.
- Redesigned Frequency & Presets screens: larger station logo / MOT cover (`168×168` non-DS, `158×158` DS), subtle `+` button on the artwork, compact frequency bar, all memory slots shown at once (`8×2` grid without scroll arrows), `DL+ → SLS → RDS` now-playing card, and source pills (`DAB+`, `FM`, `DAB → FM`, `DL+`, `SLS`, `RDS`).
- Continuous FM / RDS & `DAB → FM` handover support: keeps history across `DAB → FM` handovers, feeds RDS RadioText into the overlay, and shows `DAB → FM` status badges.
- Safe `/tmp` footprint: log capped at 16 KB, only the latest cover kept on disk, RAM-only anti-bootloop guard, and hardware kill-switch.
- Reversible: no stock ARM binary modified on disk (`LD_PRELOAD` on `brsCore` + QML UI).

### Changelog

- **2026-12-29:** added **`44.06.44.22_NAC-r0`** firmware support (automatic `brsCore` profile detection, dedicated `44.06` `.prod` archive, and unified `DabApp_mot.fli` Phase 2 support).
- **2026-12-28:** initial release with instant logo reset on station change, 6-track Levenshtein-deduplicated history, redesigned Frequency & Presets tabs, continuous FM/RDS & `DAB → FM` handover overlay, strict `/tmp` limits, and AES-256-CBC `.prod` packaging.

### Screenshots

Photos taken on a real NAC Wave 4:

![Better DAB Overlay with MOT Slideshow & DL+ in a real NAC Wave 4](../screenshots/better-dab1.jpg)

![Better DAB Main Radio screen with MOT cover thumbnail in a real NAC Wave 4](../screenshots/better-dab2.jpg)

![Better DAB Overlay with RF Telemetry & Station Logo in a real NAC Wave 4](../screenshots/better-dab3.jpg)

- [screenshots/better-dab1.jpg](../screenshots/better-dab1.jpg) — Overlay with live MOT Slideshow cover (`MOT SLS`), DL+ metadata (`Title`, `Artist`), track history, and signal bar (`100% / 26 dB`).
- [screenshots/better-dab2.jpg](../screenshots/better-dab2.jpg) — Main Radio screen with live MOT Slideshow thumbnail on the station artwork.
- [screenshots/better-dab3.jpg](../screenshots/better-dab3.jpg) — Overlay with `Signal RF` panel (`SNR`, `FIC BER`, `MSC BER`, `RSSI`, `MOT DG`) and station logo fallback.
- See the [screenshots gallery](../screenshots/).

### Installation

> [!IMPORTANT]
> Your NAC Wave 4 must already be rooted with SSH/SFTP access and running firmware **`44.07.33.32_NAC-r0`** or **`44.06.44.22_NAC-r0`**. Run `00_preflight_check.sh` and `01_backup.sh` first.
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
> **About flashing the DSP (Phase 2):** Phase 2 flashes `DabApp_mot.fli` (~2 minutes) onto the external SPI NOR flash of the TI DRA416 DAB+ coprocessor to enable live MOT Slideshow album art. Keep the NAC powered (ignition ON / engine running or battery charger connected) and do not interrupt the flash.
>
> Phase 1 already gives you the redesigned UI, DL+, 6-track history, and FM/RDS handover without touching the DSP. The main NAC system (Linux, CarPlay, Navigation, FM, Reverse Camera) is independent of the DAB+ DSP, and the TI DRA416 boots from its internal **Mask ROM** bootloader (`dab_flasher probe`), so even an interrupted flash can be recovered by reflashing the stock firmware (`DabApp_stock.fli`, backed up in `/Data/mnt-wt/better_dab_backup/`) with `sh /Data/mnt-wt/better_dab_backup/99_rollback.sh --restore-dsp`.

4. **Full rollback** at any time:
   ```sh
   sh /Data/mnt-wt/better_dab_backup/99_rollback.sh
   # Add --restore-dsp to also reflash the stock TI DRA416 DSP firmware
   ```

### Support

If this mod is useful to you, you can support the project on Ko-fi: **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.

---

## Français

> ☕ **Soutenir le projet :** [M'offrir un café sur Ko-fi](https://ko-fi.com/smeukinou)

**Better DAB** modernise l'interface Radio et la gestion DAB+ / FM sur **Continental NAC Wave 4** (`44.07.33.32_NAC-r0` et `44.06.44.22_NAC-r0`), pour les univers **non-DS (Peugeot / Citroën / Opel)** et **DS**, en `800×480` et `1280×720` :

- Décodage DL+ & DLS complet en RAM (`libbetter_dab.so`), avec extraction des champs (`Titre`, `Artiste`, `Album`, `Émission`, `Animateur`, `Genre`) et historique de 6 titres dédupliqué par distance de Levenshtein.
- Pochettes MOT Slideshow en direct (Phase 2 optionnelle) : décodage des paquets ETSI EN 301 234 (JPEG & PNG) depuis le DSP TI DRA416 (`DabApp_mot.fli`), avec retour immédiat sur le logo radio au changement de station.
- Refonte des onglets « Fréquence » et « Mémoires » : logo/pochette agrandi (`168×168` non-DS, `158×158` DS), bouton `+` discret sur le visuel, zone fréquence compacte, affichage simultané de tous les slots mémoire en grille `8×2` sans flèches de défilement, carte texte priorisée `DL+ → SLS → RDS` et pastilles (`DAB+`, `FM`, `DAB → FM`, `DL+`, `SLS`, `RDS`).
- Continuité FM / RDS & bascule `DAB → FM` : conservation de l'historique lors d'un handover `DAB → FM`, alimentation via le RadioText RDS et affichage dédié dans l'overlay.
- Empreinte `/tmp` maîtrisée : log limité à 16 Ko, seule la dernière pochette est conservée sur disque, garde anti-bootloop en RAM et kill-switch.
- Réversible : aucun binaire système modifié sur disque (`LD_PRELOAD` sur `brsCore` + QML Radio).

### Historique

- **29/12/2026 :** support du firmware **`44.06.44.22_NAC-r0`** (détection automatique du profil `brsCore`, archive `.prod` dédiée `44.06` et support unifié de `DabApp_mot.fli` en Phase 2).
- **28/12/2026 :** première version avec réinitialisation immédiate du logo au changement de station, historique à 6 titres dédupliqué par distance de Levenshtein, refonte des onglets Fréquence & Mémoires, continuité FM/RDS & bascule `DAB → FM` dans l'overlay, limite `/tmp` stricte (log 16 Ko, 1 seule cover) et empaquetage `.prod` (AES-256-CBC).

### Captures d'écran

Photos prises dans un vrai NAC Wave 4 :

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
> **À propos du flash DSP (Phase 2) :** la Phase 2 écrit `DabApp_mot.fli` (~2 minutes) dans la flash SPI NOR externe du coprocesseur DAB+ TI DRA416 pour activer les pochettes MOT Slideshow en direct. Gardez le NAC alimenté (contact mis / moteur tournant ou chargeur batterie) et n'interrompez pas l'opération.
>
> La Phase 1 fournit déjà toute la nouvelle interface, le DL+, l'historique 6 titres et la bascule FM/RDS sans toucher au DSP. Le système principal du NAC (Linux, CarPlay, GPS, FM, caméra de recul) est indépendant du DSP DAB+, et le TI DRA416 démarre sur son bootloader interne en **Mask ROM** (`dab_flasher probe`) : même en cas d'interruption, il reste possible de reflasher le firmware d'origine (`DabApp_stock.fli`, sauvegardé dans `/Data/mnt-wt/better_dab_backup/`) via `sh /Data/mnt-wt/better_dab_backup/99_rollback.sh --restore-dsp`.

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

Si ce mod vous est utile, vous pouvez soutenir le projet sur Ko-fi : **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.
