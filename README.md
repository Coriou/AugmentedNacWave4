# AugmentedNacWave4

> **English** · [Français](#français)

## English

> ☕ **Support the project:** [Buy me a coffee on Ko-fi](https://ko-fi.com/smeukinou)

**AugmentedNacWave4** is a collection of optional, reversible mods for **PSA / Stellantis Continental NAC Wave 4** infotainment systems (Peugeot, Citroën, DS Automobiles, Opel, Vauxhall, Toyota Proace, and Fiat). Each module targets a specific annoyance in the car (camera image quality, CarPlay screen size, dual-screen CarPlay in the i-Cockpit cluster, CarPlay voice volume, Pay-TMC traffic, DAB+ radio UI, or radio station logos) without altering how the rest of the system works.

Every module checks compatibility before touching anything, backs up the original files, and includes a rollback script to return the unit to stock. The mods are stable and lightweight: they do not overload the NAC (no risk of overheating) and do not slow it down (camera rendering is actually faster than stock). Each module only touches its target feature, leaving navigation, radio, phone, cameras, climate controls, and driving functions working normally with no side effects.

> [!WARNING]
> **Before you start**
>
> Your NAC Wave 4 must already be rooted with SSH/SFTP access.
>
> The camera, DAB+, i-Cockpit dual-screen CarPlay, traffic, and CarPlay sound modules are verified on firmwares **`44.07.33.32_NAC-r0`** and **`44.06.44.22_NAC-r0`**. Extended CarPlay is verified on **`44.07.33.32_NAC-r0`**, **`44.06.44.22_NAC-r0`**, and **`42.03.33.42_NAC-r0`**. Run each module's preflight check before installing.
>
> All `README.md` files are bilingual (English then French). Detailed technical architecture docs are in French.

---

### Supported Vehicles (NAC Wave 4)

These mods apply to vehicles equipped with a **Continental NAC Wave 4** head unit running a supported firmware (not all model years use NAC Wave 4):

| Brand | Models |
|---|---|
| **Peugeot** | 208 / e-208, 2008 / e-2008, 308, 3008, 5008, 508 (SW / PSE), Rifter, Partner |
| **Citroën** | C3, C3 Aircross, C4 / ë-C4, C4 Picasso / SpaceTourer, C5 Aircross, Berlingo |
| **DS Automobiles** | DS 3 Crossback, DS 4, DS 7 Crossback, DS 9 |
| **Opel / Vauxhall** | Corsa / Corsa-e, Mokka / Mokka-e, Crossland X, Grandland X, Combo, Vivaro |
| **Toyota** | Proace, Proace City |
| **Fiat** | Scudo, Doblò |

---

### Modules

| Module | What changes in the car | Firmware | Links |
|---|---|---|---|
| [`better_camera/`](better_camera/README.md) | Fullscreen parking camera for VisioPark 1 and VisioPark 2: hides both climate sidebars during camera and Park Assist views without cropping, renders at 30 FPS (`fullscreen=2`, `sharp`, `rcas=70`) with stronger contrast and reduced interlacing, keeps the 360° view active at standstill, and opens the front camera on a double-click of the Car piano key (VisioPark 2). | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](better_camera/README.md) · [User Guide](better_camera/USER_GUIDE.md) · [Install & Config](better_camera/README.md#installation-and-configuration) · [Architecture](better_camera/ARCHITECTURE.md) |
| [`better_dab/`](better_dab/README.md) | Updated DAB+ & FM Radio UI (`800×480` & `1280×720`, non-DS & DS): full DL+ & DLS decoding with a 6-track history, live MOT Slideshow album art (optional Phase 2 DSP patch), redesigned Frequency & Presets screens (larger cover/logo, all memory slots in an `8×2` grid, source pills), and continuous `DAB → FM` handover history. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](better_dab/README.md) · [Install](better_dab/README.md#installation) |
| [`better_icockpit_cp/`](better_icockpit_cp/README.md) | Dual-screen CarPlay & native Turn-by-Turn in the i-Cockpit cluster: hardware-accelerated CarPlay navigation stream on Cirocco and Visteon clusters (auto-detected; *Navigation*, *Personal*, *Popup*, and *Driving / Dials* views), native maneuver arrows, street names, and ETA, plus High-Fidelity Touch on the central display. Requires [`extended_carplay`](extended_carplay/README.md). | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](better_icockpit_cp/README.md) · [Install](better_icockpit_cp/README.md#installation) · [Config](better_icockpit_cp/README.md#configuration-etcbetter_icockpit_cpconf) |
| [`enable-tmc/`](enable-tmc/README.md) | Re-enables Pay-TMC traffic information on boot instead of letting the system disable it. Works wherever FM Pay-TMC traffic is broadcast. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](enable-tmc/README.md) · [Install](enable-tmc/README.md#installation) · [Architecture](enable-tmc/ARCHITECTURE.md) |
| [`extended_carplay/`](extended_carplay/README.md) | Expands Apple CarPlay across the full 10" screen by hiding the two climate sidebars. Remaps the physical *Phone* button to open the CarPlay home/dashboard instead of forcing the phone app. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0`, `42.03.33.42_NAC-r0` | [README](extended_carplay/README.md) · [Install](extended_carplay/README.md#installation) · [Architecture](extended_carplay/ARCHITECTURE.md) · [i-Cockpit Cluster Video](extended_carplay/ICOCKPIT_CLUSTER_VIDEO.md) |
| [`fix_carplay_sound/`](fix_carplay_sound/README.md) | Raises Siri and CarPlay navigation voice volume at the same volume step, without touching CarPlay music or the car's built-in voice prompts. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](fix_carplay_sound/README.md) · [Install](fix_carplay_sound/README.md#installation) |
| [`new_radio_icons/`](new_radio_icons/README.md) | Adds 587 French radio station logos (with Graphite Dark Glass tiles for transparent dark logos on the NAC's dark UI), covering the 94 stock stations plus extra DAB+ and FM stations. | NAC Wave 4 | [README](new_radio_icons/README.md) · [Install](new_radio_icons/README.md#installation) · [Preview](new_radio_icons/preview.html) |

---

### Screenshots

Photos taken on a real NAC Wave 4:

| Preview | Module |
|---|---|
| <a href="screenshots/better_camera2.png"><img src="screenshots/better_camera2.png" alt="Better Camera fullscreen view" width="320"></a> | [`better_camera`](better_camera/README.md) — fullscreen parking camera without climate sidebars, 360° panel on the right |
| <a href="screenshots/better-dab3.jpg"><img src="screenshots/better-dab3.jpg" alt="Better DAB redesigned Radio screen with MOT Slideshow and presets grid" width="320"></a> | [`better_dab`](better_dab/README.md) — Radio screen with live MOT Slideshow cover, `DL+`/`SLS` pills, and full presets grid |
| <a href="screenshots/better-icockpit-cp-gmap2.jpg"><img src="screenshots/better-icockpit-cp-gmap2.jpg" alt="Better i-Cockpit CarPlay Navigation view" width="320"></a> | [`better_icockpit_cp`](better_icockpit_cp/README.md) — dual-screen CarPlay in *Navigation* view with native Turn-by-Turn and ETA |
| <a href="screenshots/extended_carplay.jpeg"><img src="screenshots/extended_carplay.jpeg" alt="Extended CarPlay full screen" width="320"></a> | [`extended_carplay`](extended_carplay/README.md) — full-screen CarPlay |
| <a href="screenshots/new_radio_icons.jpeg"><img src="screenshots/new_radio_icons.jpeg" alt="New radio icons" width="320"></a> | [`new_radio_icons`](new_radio_icons/README.md) — French radio station logos |

More images in [`screenshots/`](screenshots/).

---

### Changelog

- **All modules** (2026-12-29): added `44.06.44.22_NAC-r0` support with automatic firmware detection (`enable-tmc`, `extended_carplay`, `fix_carplay_sound`, `better_camera`, `better_dab`, `better_icockpit_cp`), a `44.06` variant of `DRIVE_0158SkinLogic.qml` (without GSR2 properties), multi-firmware `better_icockpit_cp`, dedicated `44.06` `.prod` archives, and persistent `99_rollback.sh` scripts in `/Data/mnt-wt/`.
- **`better_icockpit_cp`** (2026-12-29): added Visteon cluster support and auto-detection (`800×480` full-screen `155×87 mm` geometry, `cluster_profile=auto`), plus `tbt_enabled`, `tbt_eta_enabled`, `carplay_cluster_url_notbt`, and `safe_area_*` options applied on iPhone replug without rebooting.
- **`better_dab`** (2026-12-28): initial release (`44.07.33.32_NAC-r0`, non-DS & DS, `800×480` & `1280×720`). In-RAM DL+ & DLS decoding with a 6-track Levenshtein-deduplicated history, optional Phase 2 live MOT Slideshow album art from the TI DRA416 DSP, redesigned Frequency & Presets screens, and FM/RDS & `DAB → FM` handover continuity.
- **`better_camera`** (2026-12-26): fixed black bars during Park Assist maneuvers (`DRIVE_0166`, `DRIVE_0167`, `DRIVE_3644`, `DRIVE_3783`), hid climate sidebars in Park Assist mode, and aligned the 360° panel and guidance overlays at `1920×720` (`fullscreen=2` & `fullscreen=1`).
- **`new_radio_icons`** (2026-12-26): transparent logos with dark areas are now placed on a rounded Graphite Dark Glass tile (`#4B5563` → `#334155`) for readability on dark backgrounds; `PI_Code_List.csv` is now bundled in `new_radio_icons/`.
- **`better_icockpit_cp`** (2026-12-24): initial release (`44.07.33.32_NAC-r0`, Cirocco cluster). Dual VPU H.264 + zero-copy Vivante GLES2 pipeline up to 60 FPS, dynamic *Navigation* / *Personal* / *Popup* / *Driving (Dials)* views, native Turn-by-Turn & ETA export, and High-Fidelity Touch on the main screen.
- **`better_camera`** (2026-12-23): VisioPark 2 fullscreen FPS raised from 15–20 FPS to 30 FPS with sharpening and color grading enabled; new defaults (`fullscreen=2`, `shader=sharp`, `rcas=70`, `light_360=1`) and options (`fullscreen=2`, `light_360`, `rcas_taps=2|3`).
- **`better_camera`** (2026-12-22): wide-display fullscreen on VisioPark 1 & 2 (no cropping, aligned 360° panel), double-click Car piano key to open Front Camera on VisioPark 2 (`double_click_camera=1`), fixed VisioPark 1 color artifacts on 360° and zoomed views.
- **`better_camera`** (2026-12-19): fixed `sharp`, `easu`, and `bicubic` application on VisioPark 1; luma-only sharpening/RCAS, optional edge-preserving denoise (`denoise=0..100`), limited-range expansion (`range=off|limited`), improved split view, fixed `hires=1` zoomed rear sizing, and added `hires_zoom=0|1`.
- **`new_radio_icons`** (2026-12-18): added MTI (`F83A`) and Radio Mega (`F8A8`) for Valence/Montélimar, updated Virgin Radio and Tsugi Radio logos, and fixed several station mappings.
- **`better_camera`** (2026-12-16): new default fast high-quality mode, zero-cost sharpening bypass on VisioPark 2, and documented deinterlacing options.
- **`extended_carplay`** (2026-12-19): added `42.03.33.42_NAC-r0` firmware detection and offsets.
- **`enable-tmc`** (2026-12-14): initial release.
- **`fix_carplay_sound`** (2026-12-14): initial release.
- **`new_radio_icons`** (2026-12-14): initial release (587 French station logos).

---

### Installation

> [!TIP]
> **Guided installer (Beta):** if you prefer not to run commands manually over SSH, try the companion desktop app [**OpenMyNacWider**](https://github.com/smeukinou/OpenMyNacWider).

0. Download the ZIP from GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) and extract it, or clone with `git clone https://github.com/smeukinou/AugmentedNacWave4.git`.
1. Copy the module folder to `/tmp` on the NAC via SCP/SFTP (e.g., WinSCP).
2. Open a terminal on the NAC, `cd` into the module's `scripts` folder, and run `chmod +x *`.
3. Run the scripts in order: `00_preflight_check.sh` (read-only compatibility check), `01_backup.sh`, then `02_apply_...sh`. Check each module's README for exact steps.
4. To undo a module, run its persistent rollback script saved in `/Data/mnt-wt/<module>_backup/99_rollback.sh` (backups stay in `/Data/mnt-wt/` even after `/tmp` is cleared on reboot).

Modules are independent: install only what you want, in any order.

---

### Documentation

Detailed technical references are available in French:

- Camera: [`better_camera/README.md`](better_camera/README.md) · [`better_camera/USER_GUIDE.md`](better_camera/USER_GUIDE.md) · [`better_camera/ARCHITECTURE.md`](better_camera/ARCHITECTURE.md)
- DAB+ & Radio: [`better_dab/README.md`](better_dab/README.md)
- i-Cockpit dual-screen CarPlay: [`better_icockpit_cp/README.md`](better_icockpit_cp/README.md)
- Traffic: [`enable-tmc/README.md`](enable-tmc/README.md) · [`enable-tmc/ARCHITECTURE.md`](enable-tmc/ARCHITECTURE.md)
- CarPlay display: [`extended_carplay/README.md`](extended_carplay/README.md) · [`extended_carplay/ARCHITECTURE.md`](extended_carplay/ARCHITECTURE.md) · [`extended_carplay/ICOCKPIT_CLUSTER_VIDEO.md`](extended_carplay/ICOCKPIT_CLUSTER_VIDEO.md)
- CarPlay sound: [`fix_carplay_sound/README.md`](fix_carplay_sound/README.md)
- Radio logos: [`new_radio_icons/README.md`](new_radio_icons/README.md) · [`preview.html`](new_radio_icons/preview.html)

---

### Credits & Disclaimer

- Root access and tooling: [ludwig-v/open-my-nac](https://github.com/ludwig-v/open-my-nac)
- Provided as-is. Modifying your vehicle's infotainment system carries inherent risk — check compatibility and keep backups.

### Support

If these mods are useful to you, you can support the project on Ko-fi: **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.

---

## Français

> ☕ **Soutenir le projet :** [M'offrir un café sur Ko-fi](https://ko-fi.com/smeukinou)

**AugmentedNacWave4** regroupe des modifications optionnelles et réversibles pour les systèmes multimédia **PSA / Stellantis Continental NAC Wave 4** (Peugeot, Citroën, DS Automobiles, Opel, Vauxhall, Toyota Proace et Fiat). Chaque module corrige un point précis dans la voiture (qualité de la caméra, taille de l'écran CarPlay, CarPlay double écran dans le combiné i-Cockpit, volume des voix CarPlay, trafic Pay-TMC, interface radio DAB+ ou logos de stations) sans modifier le fonctionnement du reste du système.

Chaque module vérifie la compatibilité avant d'agir, sauvegarde les fichiers d'origine et inclut un script de rollback pour revenir à l'état d'origine. Les modifications sont stables et légères : elles ne chargent pas le NAC (aucun risque de surchauffe) et ne le ralentissent pas (le rendu caméra est même accéléré par rapport à l'origine). Chaque module ne touche qu'à sa fonction dédiée, sans effet de bord sur la navigation, la radio, le téléphone, les caméras, la climatisation ou les autres fonctions de conduite.

> [!WARNING]
> **Avant de commencer**
>
> Votre NAC Wave 4 doit déjà être rooté avec un accès SSH/SFTP.
>
> Les modules caméra, DAB+, CarPlay double écran i-Cockpit, trafic et son CarPlay sont vérifiés sur les firmwares **`44.07.33.32_NAC-r0`** et **`44.06.44.22_NAC-r0`**. Extended CarPlay est vérifié sur **`44.07.33.32_NAC-r0`**, **`44.06.44.22_NAC-r0`** et **`42.03.33.42_NAC-r0`**. Lancez toujours la vérification de compatibilité du module avant d'installer.
>
> Tous les `README.md` sont bilingues (anglais puis français). Les guides d'architecture technique détaillés sont en français.

---

### Véhicules compatibles (NAC Wave 4)

Ces modifications concernent les véhicules équipés d'un autoradio **Continental NAC Wave 4** sur un firmware pris en charge (toutes les années-modèles ne disposent pas d'un NAC Wave 4) :

| Marque | Modèles |
|---|---|
| **Peugeot** | 208 / e-208, 2008 / e-2008, 308, 3008, 5008, 508 (SW / PSE), Rifter, Partner |
| **Citroën** | C3, C3 Aircross, C4 / ë-C4, C4 Picasso / SpaceTourer, C5 Aircross, Berlingo |
| **DS Automobiles** | DS 3 Crossback, DS 4, DS 7 Crossback, DS 9 |
| **Opel / Vauxhall** | Corsa / Corsa-e, Mokka / Mokka-e, Crossland X, Grandland X, Combo, Vivaro |
| **Toyota** | Proace, Proace City |
| **Fiat** | Scudo, Doblò |

---

### Modules

| Module | Ce qui change dans la voiture | Firmware | Liens |
|---|---|---|---|
| [`better_camera/`](better_camera/README.md) | Caméra de stationnement en plein écran pour VisioPark 1 et VisioPark 2 : masque les deux bandeaux de climatisation pendant la caméra et Park Assist sans rognage, rendu à 30 FPS (`fullscreen=2`, `sharp`, `rcas=70`) avec meilleur contraste et moins d'entrelacement, vue 360° maintenue à l'arrêt et ouverture de la caméra avant sur double-clic de la touche piano Voiture (VisioPark 2). | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](better_camera/README.md) · [Guide utilisateur](better_camera/USER_GUIDE.md) · [Installation et config](better_camera/README.md#installation-et-configuration) · [Architecture](better_camera/ARCHITECTURE.md) |
| [`better_dab/`](better_dab/README.md) | Interface Radio & DAB+ modernisée (`800×480` et `1280×720`, non-DS et DS) : décodage DL+ & DLS complet avec historique de 6 titres, pochettes MOT Slideshow en direct (Phase 2 DSP optionnelle), onglets Fréquence et Mémoires refondus (logo/pochette agrandi, tous les presets en grille `8×2`, pastilles sources) et continuité d'historique `DAB → FM`. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](better_dab/README.md) · [Installation](better_dab/README.md#installation-1) |
| [`better_icockpit_cp/`](better_icockpit_cp/README.md) | CarPlay double écran et Turn-by-Turn natif sur combiné i-Cockpit : flux CarPlay accéléré matériellement sur combinés Cirocco et Visteon (détection automatique ; vues *Navigation*, *Personnel*, *Popup* et *Conduite / Cadrans*), flèches de manœuvre, noms de rues et ETA natifs, et tactile haute précision sur l'écran central. Requiert [`extended_carplay`](extended_carplay/README.md). | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](better_icockpit_cp/README.md) · [Installation](better_icockpit_cp/README.md#installation-1) · [Configuration](better_icockpit_cp/README.md#configuration-etcbetter_icockpit_cpconf-1) |
| [`enable-tmc/`](enable-tmc/README.md) | Réactive les informations trafic Pay-TMC à chaque démarrage au lieu de laisser le système les désactiver. Fonctionne là où le Pay-TMC FM est diffusé. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](enable-tmc/README.md) · [Installation](enable-tmc/README.md#installation-1) · [Architecture](enable-tmc/ARCHITECTURE.md) |
| [`extended_carplay/`](extended_carplay/README.md) | Affiche Apple CarPlay sur tout l'écran 10" en masquant les deux bandeaux de climatisation. Le bouton physique *Téléphone* ouvre l'accueil / le tableau de bord CarPlay au lieu de forcer l'application téléphone. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0`, `42.03.33.42_NAC-r0` | [README](extended_carplay/README.md) · [Installation](extended_carplay/README.md#installation-1) · [Architecture](extended_carplay/ARCHITECTURE.md) · [Vidéo combiné i-Cockpit](extended_carplay/ICOCKPIT_CLUSTER_VIDEO.md) |
| [`fix_carplay_sound/`](fix_carplay_sound/README.md) | Augmente le volume de Siri et du guidage CarPlay au même cran de volume, sans modifier la musique CarPlay ni la voix interne de la voiture. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](fix_carplay_sound/README.md) · [Installation](fix_carplay_sound/README.md#installation-1) |
| [`new_radio_icons/`](new_radio_icons/README.md) | Ajoute 587 logos de radios françaises (avec tuile Graphite Dark Glass pour les logos transparents sombres sur le fond noir du NAC), couvrant les 94 stations d'origine plus de nombreuses stations DAB+ et FM. | NAC Wave 4 | [README](new_radio_icons/README.md) · [Installation](new_radio_icons/README.md#installation-1) · [Aperçu](new_radio_icons/preview.html) |

---

### Captures d'écran

Photos prises dans un vrai NAC Wave 4 :

| Aperçu | Module |
|---|---|
| <a href="screenshots/better_camera2.png"><img src="screenshots/better_camera2.png" alt="Better Camera plein écran" width="320"></a> | [`better_camera`](better_camera/README.md) — caméra plein écran sans bandeaux de climatisation, panneau 360° à droite |
| <a href="screenshots/better-dab3.jpg"><img src="screenshots/better-dab3.jpg" alt="Better DAB écran Radio modernisé avec MOT Slideshow et grille de mémoires" width="320"></a> | [`better_dab`](better_dab/README.md) — écran Radio avec pochette MOT Slideshow en direct, pastilles `DL+`/`SLS` et grille complète des mémoires |
| <a href="screenshots/better-icockpit-cp-gmap2.jpg"><img src="screenshots/better-icockpit-cp-gmap2.jpg" alt="Better i-Cockpit CarPlay vue Navigation" width="320"></a> | [`better_icockpit_cp`](better_icockpit_cp/README.md) — CarPlay double écran en vue *Navigation* avec Turn-by-Turn et ETA natifs |
| <a href="screenshots/extended_carplay.jpeg"><img src="screenshots/extended_carplay.jpeg" alt="Extended CarPlay plein écran" width="320"></a> | [`extended_carplay`](extended_carplay/README.md) — CarPlay plein écran |
| <a href="screenshots/new_radio_icons.jpeg"><img src="screenshots/new_radio_icons.jpeg" alt="Nouveaux logos radio" width="320"></a> | [`new_radio_icons`](new_radio_icons/README.md) — logos des radios françaises |

Autres captures dans [`screenshots/`](screenshots/).

---

### Historique des versions

- **Tous les modules** (29/12/2026) : prise en charge du firmware `44.06.44.22_NAC-r0` avec détection automatique du profil (`enable-tmc`, `extended_carplay`, `fix_carplay_sound`, `better_camera`, `better_dab`, `better_icockpit_cp`), variante `44.06` de `DRIVE_0158SkinLogic.qml` (sans propriétés GSR2), `better_icockpit_cp` multi-firmwares, archives `.prod` dédiées `44.06` et sauvegarde persistante de `99_rollback.sh` dans `/Data/mnt-wt/`.
- **`better_icockpit_cp`** (29/12/2026) : support des combinés Visteon et détection automatique (géométrie plein écran `800×480`, `155×87 mm`, `cluster_profile=auto`), plus options `tbt_enabled`, `tbt_eta_enabled`, `carplay_cluster_url_notbt` et `safe_area_*` appliquées au rebranchement de l'iPhone sans redémarrer.
- **`better_dab`** (28/12/2026) : première version (`44.07.33.32_NAC-r0`, non-DS et DS, `800×480` et `1280×720`). Décodage DL+ & DLS en RAM avec historique de 6 titres dédupliqué par distance de Levenshtein, pochettes MOT Slideshow en direct depuis le DSP TI DRA416 (Phase 2 optionnelle), onglets Fréquence et Mémoires refondus, et continuité FM/RDS & `DAB → FM`.
- **`better_camera`** (26/12/2026) : suppression des bandes noires pendant les manœuvres Park Assist (`DRIVE_0166`, `DRIVE_0167`, `DRIVE_3644`, `DRIVE_3783`), masquage des bandeaux de climatisation en mode Park Assist et alignement du panneau 360° et des aides en `1920×720` (`fullscreen=2` et `fullscreen=1`).
- **`new_radio_icons`** (26/12/2026) : les logos transparents comportant des zones sombres sont placés sur une tuile arrondie Graphite Dark Glass (`#4B5563` → `#334155`) pour rester lisibles sur fond noir ; `PI_Code_List.csv` est inclus dans `new_radio_icons/`.
- **`better_icockpit_cp`** (24/12/2026) : première version (`44.07.33.32_NAC-r0`, combiné Cirocco). Pipeline matériel double VPU H.264 + Vivante GLES2 zero-copy jusqu'à 60 FPS, vues dynamiques *Navigation* / *Personnel* / *Popup* / *Conduite (Cadrans)*, export Turn-by-Turn & ETA natifs et tactile haute précision sur l'écran central.
- **`better_camera`** (23/12/2026) : passage de 15–20 FPS à 30 FPS en plein écran sur VisioPark 2 avec netteté et colorimétrie activées ; nouveaux réglages par défaut (`fullscreen=2`, `shader=sharp`, `rcas=70`, `light_360=1`) et options (`fullscreen=2`, `light_360`, `rcas_taps=2|3`).
- **`better_camera`** (22/12/2026) : plein écran sur dalle large pour VisioPark 1 et 2 (sans rognage, panneau 360° aligné), double-clic sur la touche piano Voiture pour ouvrir la caméra avant sur VisioPark 2 (`double_click_camera=1`), correction des défauts de couleurs VisioPark 1 sur les vues 360° et zoomée.
- **`better_camera`** (19/12/2026) : application effective de `sharp`, `easu` et `bicubic` sur VisioPark 1 ; netteté/RCAS sur la luminance seule, débruitage adaptatif optionnel (`denoise=0..100`), extension de plage limitée (`range=off|limited`), vue split plus fidèle, correction du dimensionnement `hires=1` de la vue arrière zoomée et option `hires_zoom=0|1`.
- **`new_radio_icons`** (18/12/2026) : ajout de MTI (`F83A`) et Radio Mega (`F8A8`) pour Valence/Montélimar, mise à jour Virgin Radio et Tsugi Radio, et correction de plusieurs associations.
- **`better_camera`** (16/12/2026) : nouveau mode rapide haute qualité par défaut, contournement sans surcoût de la netteté sur VisioPark 2 et documentation complète du désentrelacement.
- **`extended_carplay`** (19/12/2026) : ajout de la détection et des offsets pour le firmware `42.03.33.42_NAC-r0`.
- **`enable-tmc`** (14/12/2026) : première version.
- **`fix_carplay_sound`** (14/12/2026) : première version.
- **`new_radio_icons`** (14/12/2026) : première version (587 logos de radios françaises).

---

### Installation

> [!TIP]
> **Installateur guidé (Bêta) :** si vous préférez éviter les commandes SSH manuelles, essayez l'application compagnon [**OpenMyNacWider**](https://github.com/smeukinou/OpenMyNacWider).

0. Téléchargez le ZIP depuis GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) et extrayez-le, ou clonez le dépôt avec `git clone https://github.com/smeukinou/AugmentedNacWave4.git`.
1. Copiez le dossier du module dans `/tmp` sur le NAC via SCP/SFTP (par exemple avec WinSCP).
2. Ouvrez un terminal sur le NAC, placez-vous dans le sous-dossier `scripts` du module et exécutez `chmod +x *`.
3. Lancez les scripts dans l'ordre : `00_preflight_check.sh` (lecture seule), `01_backup.sh`, puis `02_apply_...sh`. Consultez le README de chaque module pour le détail.
4. Pour annuler l'installation d'un module, lancez son script de rollback persistant conservé dans `/Data/mnt-wt/<module>_backup/99_rollback.sh` (les sauvegardes restent dans `/Data/mnt-wt/` même après vidage de `/tmp` au redémarrage).

Les modules sont indépendants : installez uniquement ceux qui vous intéressent, dans l'ordre de votre choix.

---

### Documentation technique

Les références techniques détaillées sont en français :

- Caméra : [`better_camera/README.md`](better_camera/README.md) · [`better_camera/USER_GUIDE.md`](better_camera/USER_GUIDE.md) · [`better_camera/ARCHITECTURE.md`](better_camera/ARCHITECTURE.md)
- DAB+ et Radio : [`better_dab/README.md`](better_dab/README.md)
- CarPlay double écran i-Cockpit : [`better_icockpit_cp/README.md`](better_icockpit_cp/README.md)
- Trafic : [`enable-tmc/README.md`](enable-tmc/README.md) · [`enable-tmc/ARCHITECTURE.md`](enable-tmc/ARCHITECTURE.md)
- CarPlay plein écran : [`extended_carplay/README.md`](extended_carplay/README.md) · [`extended_carplay/ARCHITECTURE.md`](extended_carplay/ARCHITECTURE.md) · [`extended_carplay/ICOCKPIT_CLUSTER_VIDEO.md`](extended_carplay/ICOCKPIT_CLUSTER_VIDEO.md)
- Son CarPlay : [`fix_carplay_sound/README.md`](fix_carplay_sound/README.md)
- Logos radio : [`new_radio_icons/README.md`](new_radio_icons/README.md) · [`preview.html`](new_radio_icons/preview.html)

---

### Crédits et avertissement

- Accès root et outillage : [ludwig-v/open-my-nac](https://github.com/ludwig-v/open-my-nac)
- Fourni tel quel. La modification du système multimédia de votre véhicule comporte des risques — vérifiez toujours la compatibilité et conservez des sauvegardes.

### Soutien

Si ces mods vous sont utiles, vous pouvez soutenir le projet sur Ko-fi : **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.
