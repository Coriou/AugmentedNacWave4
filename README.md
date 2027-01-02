# AugmentedNacWave4

> **English** · [Français](#français)

## English

> ☕ **Support the project:** [buy me a coffee on Ko-fi](https://ko-fi.com/smeukinou)
>
> 🧰 **No SSH?** Install the mods with a few clicks using [**OpenMyNacWider**](https://github.com/smeukinou/OpenMyNacWider), the companion desktop app (beta).

**AugmentedNacWave4** is a collection of optional, reversible mods for **PSA / Stellantis Continental NAC Wave 4** infotainment systems (Peugeot, Citroën, DS Automobiles, Opel, Vauxhall, Toyota Proace and Fiat). Each module fixes one thing in the car: parking camera quality, fullscreen CarPlay and Android Auto with a map in the i-Cockpit cluster, CarPlay voice volume, Pay-TMC traffic, the DAB+ radio screen, or radio station logos. The rest of the system is left alone.

Every module checks compatibility before touching anything, backs up the original files and ships a rollback script that puts the unit back to stock. The mods are light on the NAC: no extra heat, no slowdown (camera rendering is actually faster than stock). Navigation, radio, phone, cameras, climate and driving functions keep working as before.

> [!NOTE]
> 🆕 **New: [`better_icockpit`](better_icockpit/README.md)**, fullscreen CarPlay **and Android Auto** with a live map in the i-Cockpit cluster. Video is decoded by the i.MX6 hardware VPU rather than the CPU, so the NAC stays cool and both screens hold a steady 30 FPS, even after hours of driving with navigation on both displays.

> [!WARNING]
> **Before you start**
>
> Your NAC Wave 4 must already be rooted with SSH/SFTP access. To root it, use [ludwig-v/open-my-nac](https://github.com/ludwig-v/open-my-nac).
>
> All current modules are verified on firmwares **`44.07.33.32_NAC-r0`** and **`44.06.44.22_NAC-r0`**. The legacy `extended_carplay` module also runs on **`42.03.33.42_NAC-r0`**. Run each module's preflight check before installing.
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
| [`better_camera/`](better_camera/README.md) | Fullscreen parking camera for VisioPark 1 and VisioPark 2. Both climate sidebars are hidden during camera and Park Assist views without cropping, the image runs at 30 FPS (`fullscreen=2`, `sharp`, `rcas=70`) with more contrast and less interlacing, the 360° view stays on at standstill, and a double-click on the Car piano key opens the front camera (VisioPark 2). | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](better_camera/README.md) · [User Guide](better_camera/USER_GUIDE.md) · [Install & Config](better_camera/README.md#installation-and-configuration) · [Architecture](better_camera/ARCHITECTURE.md) |
| [`better_dab/`](better_dab/README.md) | New DAB+ & FM radio screens (`800x480` & `1280x720`, non-DS & DS): full DL+ & DLS decoding with a 6-track history, live MOT Slideshow album art (optional Phase 2 DSP patch), redesigned Frequency & Presets tabs (larger cover/logo, all memory slots in an `8x2` grid, source pills), and a history that carries over on `DAB -> FM` handover. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](better_dab/README.md) · [Install](better_dab/README.md#installation) |
| [`better_icockpit/`](better_icockpit/README.md) | Fullscreen `1920x720` **Apple CarPlay and Android Auto** on the 10" central screen, plus a live map in the i-Cockpit cluster (Cirocco and Visteon, auto-detected) in every view: *Navigation*, *Personal*, *Popup* and *Driving / Dials*. Native Turn-by-Turn in the cluster (arrows, street names, ETA) for both CarPlay and Android Auto, `48 kHz` HD guidance audio in Android Auto, High-Fidelity Touch for CarPlay and USB autostart for Android Auto. Both video streams go through the hardware VPU with zero-copy rendering instead of the CPU: the NAC doesn't heat up and every screen stays at 30 FPS, long trips included. Replaces `extended_carplay` and `better_icockpit_cp`. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](better_icockpit/README.md) · [Install](better_icockpit/README.md#installation) · [Config](better_icockpit/README.md#configuration-etcbetter_icockpitconf) |
| [`carplay_now_playing/`](carplay_now_playing/README.md) | Title, artist, album and cover of the CarPlay song in the instrument cluster, instead of "iPod" and an empty note (iPhone by cable or through a wireless CarPlay adapter). Not needed with `better_icockpit`. *Tested in an emulator only, not in a car yet.* | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](carplay_now_playing/README.md) · [Install](carplay_now_playing/README.md#installation) |
| [`enable-tmc/`](enable-tmc/README.md) | Turns Pay-TMC traffic information back on at every boot instead of letting the system disable it. Works wherever FM Pay-TMC is broadcast. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](enable-tmc/README.md) · [Install](enable-tmc/README.md#installation) · [Architecture](enable-tmc/ARCHITECTURE.md) |
| [`fix_carplay_sound/`](fix_carplay_sound/README.md) | Makes Siri and CarPlay navigation prompts louder at the same volume step, without changing CarPlay music or the car's own voice prompts. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](fix_carplay_sound/README.md) · [Install](fix_carplay_sound/README.md#installation) |
| [`new_radio_icons/`](new_radio_icons/README.md) | Adds 587 French radio station logos (dark transparent logos sit on a Graphite Dark Glass tile so they stay readable on the NAC's dark UI). Covers the 94 stock stations plus many more DAB+ and FM stations. | NAC Wave 4 | [README](new_radio_icons/README.md) · [Install](new_radio_icons/README.md#installation) · [Preview](new_radio_icons/preview.html) |

#### Legacy modules

`better_icockpit` does everything these two modules did, and adds Android Auto. They stay in the repository for existing installs and for firmware `42.03.33.42_NAC-r0`, which `better_icockpit` does not support yet. Don't install them alongside `better_icockpit`.

| Module | What it did | Firmware | Links |
|---|---|---|---|
| [`extended_carplay/`](extended_carplay/README.md) | Fullscreen CarPlay on the 10" screen (climate sidebars hidden), *Phone* button remapped to the CarPlay home screen. CarPlay only. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0`, `42.03.33.42_NAC-r0` | [README](extended_carplay/README.md) · [Architecture](extended_carplay/ARCHITECTURE.md) · [i-Cockpit Cluster Video](extended_carplay/ICOCKPIT_CLUSTER_VIDEO.md) |
| [`better_icockpit_cp/`](better_icockpit_cp/README.md) | CarPlay map and Turn-by-Turn in the i-Cockpit cluster. Required `extended_carplay`. CarPlay only. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](better_icockpit_cp/README.md) |

---

### Screenshots

Photos taken on a real NAC Wave 4:

| Preview | Module |
|---|---|
| <a href="screenshots/better_camera2.png"><img src="screenshots/better_camera2.png" alt="Better Camera fullscreen view" width="320"></a> | [`better_camera`](better_camera/README.md): fullscreen parking camera without climate sidebars, 360° panel on the right |
| <a href="screenshots/better-dab3.jpg"><img src="screenshots/better-dab3.jpg" alt="Better DAB redesigned Radio screen with MOT Slideshow and presets grid" width="320"></a> | [`better_dab`](better_dab/README.md): Radio screen with live MOT Slideshow cover, `DL+`/`SLS` pills and the full presets grid |
| <a href="screenshots/better-icockpit-aa-gmap1.jpg"><img src="screenshots/better-icockpit-aa-gmap1.jpg" alt="Better i-Cockpit Android Auto Navigation view" width="320"></a> | [`better_icockpit`](better_icockpit/README.md): Android Auto with Google Maps in the cluster *Navigation* view, guidance banner and ETA |
| <a href="screenshots/better-icockpit-cp-gmap2.jpg"><img src="screenshots/better-icockpit-cp-gmap2.jpg" alt="Better i-Cockpit CarPlay Navigation view" width="320"></a> | [`better_icockpit`](better_icockpit/README.md): CarPlay in the cluster *Navigation* view with native Turn-by-Turn and ETA |
| <a href="screenshots/new_radio_icons.jpeg"><img src="screenshots/new_radio_icons.jpeg" alt="New radio icons" width="320"></a> | [`new_radio_icons`](new_radio_icons/README.md): French radio station logos |

More images in [`screenshots/`](screenshots/), including the *Personal* and *Popup* cluster views.

---

### Changelog

- `carplay_now_playing` (2027-01-02): initial release (`44.07.33.32_NAC-r0` and `44.06.44.22_NAC-r0`). Title, artist, album and cover of the CarPlay song in the instrument cluster. Tested in an emulator only.
- `better_icockpit` (2026-12-30): initial release, `44.07.33.32_NAC-r0` and `44.06.44.22_NAC-r0` with automatic firmware detection. Merges `extended_carplay` and `better_icockpit_cp` into one module and adds Android Auto: fullscreen `1920x720`, cluster map on Cirocco and Visteon, native Turn-by-Turn and ETA, and `48 kHz` HD guidance audio. `extended_carplay` and `better_icockpit_cp` are now legacy.
- All modules (2026-12-29): `44.06.44.22_NAC-r0` support with automatic firmware detection (`enable-tmc`, `extended_carplay`, `fix_carplay_sound`, `better_camera`, `better_dab`, `better_icockpit_cp`), a `44.06` variant of `DRIVE_0158SkinLogic.qml` (without GSR2 properties), multi-firmware `better_icockpit_cp`, dedicated `44.06` `.prod` archives, and persistent `99_rollback.sh` scripts in `/Data/mnt-wt/`.
- `better_icockpit_cp` (2026-12-29): Visteon cluster support and auto-detection (`800x480` fullscreen, `155x87 mm`, `cluster_profile=auto`), plus `tbt_enabled`, `tbt_eta_enabled`, `carplay_cluster_url_notbt` and `safe_area_*` options, applied on iPhone replug without rebooting.
- `better_dab` (2026-12-28): initial release (`44.07.33.32_NAC-r0`, non-DS & DS, `800x480` & `1280x720`). In-RAM DL+ & DLS decoding with a 6-track history deduplicated by Levenshtein distance, optional Phase 2 live MOT Slideshow album art from the TI DRA416 DSP, redesigned Frequency & Presets tabs, and FM/RDS & `DAB -> FM` handover continuity.
- `better_camera` (2026-12-26): fixed black bars during Park Assist maneuvers (`DRIVE_0166`, `DRIVE_0167`, `DRIVE_3644`, `DRIVE_3783`), hid climate sidebars in Park Assist mode, and aligned the 360° panel and guidance overlays at `1920x720` (`fullscreen=2` & `fullscreen=1`).
- `new_radio_icons` (2026-12-26): transparent logos with dark areas now sit on a rounded Graphite Dark Glass tile (`#4B5563` to `#334155`) so they stay readable on dark backgrounds; `PI_Code_List.csv` is now bundled in `new_radio_icons/`.
- `better_icockpit_cp` (2026-12-24): initial release (`44.07.33.32_NAC-r0`, Cirocco cluster). Dual VPU H.264 + zero-copy Vivante GLES2 pipeline up to 60 FPS, *Navigation* / *Personal* / *Popup* / *Driving (Dials)* views, native Turn-by-Turn & ETA, and High-Fidelity Touch on the main screen.
- `better_camera` (2026-12-23): VisioPark 2 fullscreen went from 15-20 FPS to 30 FPS with sharpening and color grading on; new defaults (`fullscreen=2`, `shader=sharp`, `rcas=70`, `light_360=1`) and options (`fullscreen=2`, `light_360`, `rcas_taps=2|3`).
- `better_camera` (2026-12-22): wide-display fullscreen on VisioPark 1 & 2 (no cropping, aligned 360° panel), double-click on the Car piano key opens the front camera on VisioPark 2 (`double_click_camera=1`), fixed VisioPark 1 color artifacts on 360° and zoomed views.
- `better_camera` (2026-12-19): `sharp`, `easu` and `bicubic` now actually apply on VisioPark 1; luma-only sharpening/RCAS, optional edge-preserving denoise (`denoise=0..100`), limited-range expansion (`range=off|limited`), better split view, fixed `hires=1` zoomed rear sizing, and new `hires_zoom=0|1`.
- `extended_carplay` (2026-12-19): added `42.03.33.42_NAC-r0` firmware detection and offsets.
- `new_radio_icons` (2026-12-18): added MTI (`F83A`) and Radio Mega (`F8A8`) for Valence/Montélimar, updated the Virgin Radio and Tsugi Radio logos, and fixed several station mappings.
- `better_camera` (2026-12-16): new default fast high-quality mode, zero-cost sharpening bypass on VisioPark 2, and documented deinterlacing options.
- `enable-tmc` (2026-12-14): initial release.
- `fix_carplay_sound` (2026-12-14): initial release.
- `new_radio_icons` (2026-12-14): initial release (587 French station logos).

---

### Installation

> [!TIP]
> 🧰 **Guided installer:** if you'd rather not type commands over SSH, [**OpenMyNacWider**](https://github.com/smeukinou/OpenMyNacWider) (beta) copies, checks and installs the modules for you.

0. Download the ZIP from GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4), then **Code -> Download ZIP**) and extract it, or clone with `git clone https://github.com/smeukinou/AugmentedNacWave4.git`.
1. Copy the module folder to `/tmp` on the NAC via SCP/SFTP (WinSCP, for example).
2. Open a terminal on the NAC, `cd` into the module's `scripts` folder and run `chmod +x *`.
3. Run the scripts in order: `00_preflight_check.sh` (read-only compatibility check), then `01_backup.sh` if the module has one, then `02_apply_...sh`. Each module's README lists the exact steps.
4. To remove a module, run its rollback script from `/Data/mnt-wt/<module>_backup/99_rollback.sh`. It is copied there at install time because `/tmp` is wiped on reboot.

Modules are independent: install only the ones you want, in any order. The one exception is `better_icockpit`, which should not be combined with `carplay_now_playing` or the legacy `extended_carplay` or `better_icockpit_cp`.

---

### Documentation

Detailed technical references are in French:

- Camera: [`better_camera/README.md`](better_camera/README.md) · [`better_camera/USER_GUIDE.md`](better_camera/USER_GUIDE.md) · [`better_camera/ARCHITECTURE.md`](better_camera/ARCHITECTURE.md)
- DAB+ & Radio: [`better_dab/README.md`](better_dab/README.md)
- Fullscreen CarPlay / Android Auto & i-Cockpit: [`better_icockpit/README.md`](better_icockpit/README.md)
- Traffic: [`enable-tmc/README.md`](enable-tmc/README.md) · [`enable-tmc/ARCHITECTURE.md`](enable-tmc/ARCHITECTURE.md)
- CarPlay sound: [`fix_carplay_sound/README.md`](fix_carplay_sound/README.md)
- Radio logos: [`new_radio_icons/README.md`](new_radio_icons/README.md) · [`preview.html`](new_radio_icons/preview.html)
- Legacy: [`extended_carplay/README.md`](extended_carplay/README.md) · [`extended_carplay/ARCHITECTURE.md`](extended_carplay/ARCHITECTURE.md) · [`extended_carplay/ICOCKPIT_CLUSTER_VIDEO.md`](extended_carplay/ICOCKPIT_CLUSTER_VIDEO.md) · [`better_icockpit_cp/README.md`](better_icockpit_cp/README.md)

---

### Credits & Disclaimer

- Root access and tooling: [ludwig-v/open-my-nac](https://github.com/ludwig-v/open-my-nac)
- Provided as-is. Modifying your car's infotainment system is risky, so check compatibility and keep your backups.

### ☕ Support

> [!TIP]
> These mods are developed and tested on a real car in my spare time. If they make your drives better, you can buy me a coffee on Ko-fi: **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**. Thanks!

---

## Français

> ☕ **Soutenir le projet :** [m'offrir un café sur Ko-fi](https://ko-fi.com/smeukinou)
>
> 🧰 **Pas envie de SSH ?** Installez les mods en quelques clics avec [**OpenMyNacWider**](https://github.com/smeukinou/OpenMyNacWider), l'application compagnon pour ordinateur (bêta).

**AugmentedNacWave4** regroupe des modifications optionnelles et réversibles pour les systèmes multimédia **PSA / Stellantis Continental NAC Wave 4** (Peugeot, Citroën, DS Automobiles, Opel, Vauxhall, Toyota Proace et Fiat). Chaque module corrige un point précis dans la voiture : qualité de la caméra de stationnement, CarPlay et Android Auto en plein écran avec la carte sur le combiné i-Cockpit, volume des voix CarPlay, trafic Pay-TMC, écran radio DAB+ ou logos de stations. Le reste du système n'est pas modifié.

Chaque module vérifie la compatibilité avant d'agir, sauvegarde les fichiers d'origine et fournit un script de rollback pour revenir à l'état d'origine. Les mods sont légers pour le NAC : pas de chauffe supplémentaire, pas de ralentissement (le rendu caméra est même plus rapide qu'à l'origine). Navigation, radio, téléphone, caméras, climatisation et fonctions de conduite fonctionnent comme avant.

> [!NOTE]
> 🆕 **Nouveau : [`better_icockpit`](better_icockpit/README.md)**, CarPlay **et Android Auto** en plein écran avec la carte en direct sur le combiné i-Cockpit. La vidéo est décodée par le VPU matériel i.MX6 plutôt que par le CPU : le NAC reste froid et les deux écrans tiennent un 30 FPS stable, même après des heures de route avec la navigation sur les deux affichages.

> [!WARNING]
> **Avant de commencer**
>
> Votre NAC Wave 4 doit déjà être rooté avec un accès SSH/SFTP. Pour le rooter, utilisez [ludwig-v/open-my-nac](https://github.com/ludwig-v/open-my-nac).
>
> Tous les modules actuels sont vérifiés sur les firmwares **`44.07.33.32_NAC-r0`** et **`44.06.44.22_NAC-r0`**. L'ancien module `extended_carplay` fonctionne aussi sur **`42.03.33.42_NAC-r0`**. Lancez la vérification de compatibilité du module avant d'installer.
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
| [`better_camera/`](better_camera/README.md) | Caméra de stationnement en plein écran pour VisioPark 1 et VisioPark 2. Les deux bandeaux de climatisation disparaissent pendant la caméra et Park Assist sans rognage, l'image passe à 30 FPS (`fullscreen=2`, `sharp`, `rcas=70`) avec plus de contraste et moins d'entrelacement, la vue 360° reste affichée à l'arrêt, et un double-clic sur la touche piano Voiture ouvre la caméra avant (VisioPark 2). | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](better_camera/README.md) · [Guide utilisateur](better_camera/USER_GUIDE.md) · [Installation et config](better_camera/README.md#installation-et-configuration) · [Architecture](better_camera/ARCHITECTURE.md) |
| [`better_dab/`](better_dab/README.md) | Nouveaux écrans Radio DAB+ et FM (`800x480` et `1280x720`, non-DS et DS) : décodage DL+ et DLS complet avec historique de 6 titres, pochettes MOT Slideshow en direct (Phase 2 DSP optionnelle), onglets Fréquence et Mémoires refaits (logo/pochette plus grand, toutes les mémoires en grille `8x2`, pastilles sources) et historique conservé lors du passage `DAB -> FM`. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](better_dab/README.md) · [Installation](better_dab/README.md#installation-1) |
| [`better_icockpit/`](better_icockpit/README.md) | **Apple CarPlay et Android Auto** en plein écran `1920x720` sur l'écran central 10", avec la carte en direct sur le combiné i-Cockpit (Cirocco et Visteon, détection automatique) dans toutes les vues : *Navigation*, *Personnel*, *Popup* et *Conduite / Cadrans*. Turn-by-Turn natif sur le combiné (flèches, noms de rues, ETA) pour CarPlay comme pour Android Auto, son de guidage HD `48 kHz` sous Android Auto, tactile haute précision sous CarPlay et démarrage automatique d'Android Auto en USB. Les deux flux vidéo passent par le VPU matériel avec un rendu zero-copy, sans passer par le CPU : le NAC ne chauffe pas et chaque écran reste à 30 FPS, y compris sur les longs trajets. Remplace `extended_carplay` et `better_icockpit_cp`. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](better_icockpit/README.md) · [Installation](better_icockpit/README.md#installation-1) · [Configuration](better_icockpit/README.md#configuration-etcbetter_icockpitconf-1) |
| [`carplay_now_playing/`](carplay_now_playing/README.md) | Titre, artiste, album et pochette du morceau CarPlay sur le combiné, au lieu de « iPod » et d'une note vide (iPhone par câble ou par un adaptateur CarPlay sans fil). Inutile avec `better_icockpit`. *Testé uniquement dans un émulateur, pas encore dans une voiture.* | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](carplay_now_playing/README.md) · [Installation](carplay_now_playing/README.md#installation-1) |
| [`enable-tmc/`](enable-tmc/README.md) | Réactive les informations trafic Pay-TMC à chaque démarrage au lieu de laisser le système les couper. Fonctionne là où le Pay-TMC FM est diffusé. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](enable-tmc/README.md) · [Installation](enable-tmc/README.md#installation-1) · [Architecture](enable-tmc/ARCHITECTURE.md) |
| [`fix_carplay_sound/`](fix_carplay_sound/README.md) | Monte le volume de Siri et du guidage CarPlay au même cran de volume, sans toucher à la musique CarPlay ni aux annonces vocales de la voiture. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](fix_carplay_sound/README.md) · [Installation](fix_carplay_sound/README.md#installation-1) |
| [`new_radio_icons/`](new_radio_icons/README.md) | Ajoute 587 logos de radios françaises (les logos transparents sombres sont posés sur une tuile Graphite Dark Glass pour rester lisibles sur le fond noir du NAC). Couvre les 94 stations d'origine et beaucoup d'autres stations DAB+ et FM. | NAC Wave 4 | [README](new_radio_icons/README.md) · [Installation](new_radio_icons/README.md#installation-1) · [Aperçu](new_radio_icons/preview.html) |

#### Anciens modules

`better_icockpit` fait tout ce que faisaient ces deux modules, avec Android Auto en plus. Ils restent dans le dépôt pour les installations existantes et pour le firmware `42.03.33.42_NAC-r0`, que `better_icockpit` ne prend pas encore en charge. Ne les installez pas en même temps que `better_icockpit`.

| Module | Ce qu'il faisait | Firmware | Liens |
|---|---|---|---|
| [`extended_carplay/`](extended_carplay/README.md) | CarPlay plein écran sur l'écran 10" (bandeaux de climatisation masqués), bouton *Téléphone* redirigé vers l'accueil CarPlay. CarPlay uniquement. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0`, `42.03.33.42_NAC-r0` | [README](extended_carplay/README.md) · [Architecture](extended_carplay/ARCHITECTURE.md) · [Vidéo combiné i-Cockpit](extended_carplay/ICOCKPIT_CLUSTER_VIDEO.md) |
| [`better_icockpit_cp/`](better_icockpit_cp/README.md) | Carte CarPlay et Turn-by-Turn sur le combiné i-Cockpit. Nécessitait `extended_carplay`. CarPlay uniquement. | `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` | [README](better_icockpit_cp/README.md) |

---

### Captures d'écran

Photos prises dans un vrai NAC Wave 4 :

| Aperçu | Module |
|---|---|
| <a href="screenshots/better_camera2.png"><img src="screenshots/better_camera2.png" alt="Better Camera plein écran" width="320"></a> | [`better_camera`](better_camera/README.md) : caméra plein écran sans bandeaux de climatisation, panneau 360° à droite |
| <a href="screenshots/better-dab3.jpg"><img src="screenshots/better-dab3.jpg" alt="Better DAB écran Radio avec MOT Slideshow et grille de mémoires" width="320"></a> | [`better_dab`](better_dab/README.md) : écran Radio avec pochette MOT Slideshow en direct, pastilles `DL+`/`SLS` et grille complète des mémoires |
| <a href="screenshots/better-icockpit-aa-gmap1.jpg"><img src="screenshots/better-icockpit-aa-gmap1.jpg" alt="Better i-Cockpit Android Auto vue Navigation" width="320"></a> | [`better_icockpit`](better_icockpit/README.md) : Android Auto avec Google Maps sur le combiné en vue *Navigation*, bandeau de manœuvre et ETA |
| <a href="screenshots/better-icockpit-cp-gmap2.jpg"><img src="screenshots/better-icockpit-cp-gmap2.jpg" alt="Better i-Cockpit CarPlay vue Navigation" width="320"></a> | [`better_icockpit`](better_icockpit/README.md) : CarPlay sur le combiné en vue *Navigation* avec Turn-by-Turn et ETA natifs |
| <a href="screenshots/new_radio_icons.jpeg"><img src="screenshots/new_radio_icons.jpeg" alt="Nouveaux logos radio" width="320"></a> | [`new_radio_icons`](new_radio_icons/README.md) : logos des radios françaises |

Autres captures dans [`screenshots/`](screenshots/), dont les vues *Personnel* et *Popup* du combiné.

---

### Historique des versions

- `carplay_now_playing` (02/01/2027) : première version (`44.07.33.32_NAC-r0` et `44.06.44.22_NAC-r0`). Titre, artiste, album et pochette du morceau CarPlay sur le combiné. Testé uniquement dans un émulateur.
- `better_icockpit` (30/12/2026) : première version, `44.07.33.32_NAC-r0` et `44.06.44.22_NAC-r0` avec détection automatique du firmware. Réunit `extended_carplay` et `better_icockpit_cp` en un seul module et ajoute Android Auto : plein écran `1920x720`, carte sur combiné Cirocco et Visteon, Turn-by-Turn et ETA natifs, son de guidage HD `48 kHz`. `extended_carplay` et `better_icockpit_cp` passent en anciens modules.
- Tous les modules (29/12/2026) : prise en charge du firmware `44.06.44.22_NAC-r0` avec détection automatique (`enable-tmc`, `extended_carplay`, `fix_carplay_sound`, `better_camera`, `better_dab`, `better_icockpit_cp`), variante `44.06` de `DRIVE_0158SkinLogic.qml` (sans propriétés GSR2), `better_icockpit_cp` multi-firmwares, archives `.prod` dédiées `44.06` et copie persistante de `99_rollback.sh` dans `/Data/mnt-wt/`.
- `better_icockpit_cp` (29/12/2026) : prise en charge des combinés Visteon avec détection automatique (plein écran `800x480`, `155x87 mm`, `cluster_profile=auto`), et options `tbt_enabled`, `tbt_eta_enabled`, `carplay_cluster_url_notbt` et `safe_area_*` appliquées au rebranchement de l'iPhone sans redémarrer.
- `better_dab` (28/12/2026) : première version (`44.07.33.32_NAC-r0`, non-DS et DS, `800x480` et `1280x720`). Décodage DL+ et DLS en RAM avec historique de 6 titres dédoublonné par distance de Levenshtein, pochettes MOT Slideshow en direct depuis le DSP TI DRA416 (Phase 2 optionnelle), onglets Fréquence et Mémoires refaits, continuité FM/RDS et `DAB -> FM`.
- `better_camera` (26/12/2026) : suppression des bandes noires pendant les manœuvres Park Assist (`DRIVE_0166`, `DRIVE_0167`, `DRIVE_3644`, `DRIVE_3783`), bandeaux de climatisation masqués en mode Park Assist, panneau 360° et aides alignés en `1920x720` (`fullscreen=2` et `fullscreen=1`).
- `new_radio_icons` (26/12/2026) : les logos transparents avec des zones sombres sont posés sur une tuile arrondie Graphite Dark Glass (`#4B5563` vers `#334155`) pour rester lisibles sur fond noir ; `PI_Code_List.csv` est inclus dans `new_radio_icons/`.
- `better_icockpit_cp` (24/12/2026) : première version (`44.07.33.32_NAC-r0`, combiné Cirocco). Pipeline matériel double VPU H.264 + Vivante GLES2 zero-copy jusqu'à 60 FPS, vues *Navigation* / *Personnel* / *Popup* / *Conduite (Cadrans)*, Turn-by-Turn et ETA natifs, tactile haute précision sur l'écran central.
- `better_camera` (23/12/2026) : passage de 15-20 FPS à 30 FPS en plein écran sur VisioPark 2 avec netteté et colorimétrie activées ; nouveaux réglages par défaut (`fullscreen=2`, `shader=sharp`, `rcas=70`, `light_360=1`) et options (`fullscreen=2`, `light_360`, `rcas_taps=2|3`).
- `better_camera` (22/12/2026) : plein écran sur dalle large pour VisioPark 1 et 2 (sans rognage, panneau 360° aligné), double-clic sur la touche piano Voiture pour ouvrir la caméra avant sur VisioPark 2 (`double_click_camera=1`), correction des défauts de couleur VisioPark 1 sur les vues 360° et zoomée.
- `better_camera` (19/12/2026) : `sharp`, `easu` et `bicubic` s'appliquent enfin sur VisioPark 1 ; netteté/RCAS sur la luminance seule, débruitage optionnel préservant les contours (`denoise=0..100`), extension de plage limitée (`range=off|limited`), vue split plus fidèle, correction du dimensionnement `hires=1` de la vue arrière zoomée et nouvelle option `hires_zoom=0|1`.
- `extended_carplay` (19/12/2026) : ajout de la détection et des offsets pour le firmware `42.03.33.42_NAC-r0`.
- `new_radio_icons` (18/12/2026) : ajout de MTI (`F83A`) et Radio Mega (`F8A8`) pour Valence/Montélimar, mise à jour des logos Virgin Radio et Tsugi Radio, correction de plusieurs associations.
- `better_camera` (16/12/2026) : nouveau mode rapide haute qualité par défaut, contournement de la netteté sans surcoût sur VisioPark 2, options de désentrelacement documentées.
- `enable-tmc` (14/12/2026) : première version.
- `fix_carplay_sound` (14/12/2026) : première version.
- `new_radio_icons` (14/12/2026) : première version (587 logos de radios françaises).

---

### Installation

> [!TIP]
> 🧰 **Installateur guidé :** si vous préférez éviter les commandes SSH, [**OpenMyNacWider**](https://github.com/smeukinou/OpenMyNacWider) (bêta) copie, vérifie et installe les modules à votre place.

0. Téléchargez le ZIP depuis GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4), puis **Code -> Download ZIP**) et extrayez-le, ou clonez le dépôt avec `git clone https://github.com/smeukinou/AugmentedNacWave4.git`.
1. Copiez le dossier du module dans `/tmp` sur le NAC via SCP/SFTP (avec WinSCP par exemple).
2. Ouvrez un terminal sur le NAC, placez-vous dans le sous-dossier `scripts` du module et exécutez `chmod +x *`.
3. Lancez les scripts dans l'ordre : `00_preflight_check.sh` (lecture seule), puis `01_backup.sh` si le module en a un, puis `02_apply_...sh`. Le README de chaque module donne le détail.
4. Pour désinstaller un module, lancez son script de rollback dans `/Data/mnt-wt/<module>_backup/99_rollback.sh`. Il y est copié à l'installation, puisque `/tmp` est vidé au redémarrage.

Les modules sont indépendants : installez seulement ceux qui vous intéressent, dans l'ordre de votre choix. Seule exception : `better_icockpit` ne doit pas être combiné avec `carplay_now_playing`, ni avec les anciens `extended_carplay` ou `better_icockpit_cp`.

---

### Documentation technique

Les références techniques détaillées sont en français :

- Caméra : [`better_camera/README.md`](better_camera/README.md) · [`better_camera/USER_GUIDE.md`](better_camera/USER_GUIDE.md) · [`better_camera/ARCHITECTURE.md`](better_camera/ARCHITECTURE.md)
- DAB+ et Radio : [`better_dab/README.md`](better_dab/README.md)
- CarPlay / Android Auto plein écran et i-Cockpit : [`better_icockpit/README.md`](better_icockpit/README.md)
- Trafic : [`enable-tmc/README.md`](enable-tmc/README.md) · [`enable-tmc/ARCHITECTURE.md`](enable-tmc/ARCHITECTURE.md)
- Son CarPlay : [`fix_carplay_sound/README.md`](fix_carplay_sound/README.md)
- Logos radio : [`new_radio_icons/README.md`](new_radio_icons/README.md) · [`preview.html`](new_radio_icons/preview.html)
- Anciens modules : [`extended_carplay/README.md`](extended_carplay/README.md) · [`extended_carplay/ARCHITECTURE.md`](extended_carplay/ARCHITECTURE.md) · [`extended_carplay/ICOCKPIT_CLUSTER_VIDEO.md`](extended_carplay/ICOCKPIT_CLUSTER_VIDEO.md) · [`better_icockpit_cp/README.md`](better_icockpit_cp/README.md)

---

### Crédits et avertissement

- Accès root et outillage : [ludwig-v/open-my-nac](https://github.com/ludwig-v/open-my-nac)
- Fourni tel quel. Modifier le système multimédia de votre voiture comporte des risques : vérifiez la compatibilité et gardez vos sauvegardes.

### ☕ Soutien

> [!TIP]
> Ces mods sont développés et testés sur une vraie voiture, sur mon temps libre. S'ils rendent vos trajets plus agréables, vous pouvez m'offrir un café sur Ko-fi : **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**. Merci !
