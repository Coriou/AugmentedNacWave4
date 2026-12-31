# Better i-Cockpit (`better_icockpit`) - Fullscreen CarPlay & Android Auto + i-Cockpit on NAC Wave 4

> *One module to rule them all.*

> **English** · [Français](#français)

## English

> **Support the project:** [Buy me a coffee on Ko-fi](https://ko-fi.com/smeukinou)

**One module to rule them all.** This is how Apple CarPlay and Android Auto should have worked on Continental NAC Wave 4 from day one.

`better_icockpit` replaces both [`extended_carplay`](../extended_carplay/README.md) and [`better_icockpit_cp`](../better_icockpit_cp/README.md) with a single unified module. Install one package and you get true `1920x720` widescreen on the 10" central display alongside a live map on your i-Cockpit instrument cluster, for both **Apple CarPlay** and **Android Auto**.

- Fullscreen `1920x720` on the central screen for both CarPlay (with High-Fidelity Touch) and Android Auto (with USB autostart), plus dual-screen output to the i-Cockpit cluster (`/dev/fb2` / LVDS2).
- Full FPS, 100% hardware-accelerated pipeline: dual H.264 decoding runs on the i.MX6 hardware VPU (`libvpu.so.4`) with zero-copy DMA -> Vivante GLES2 (`glTexDirectVIVMap`) rendering. Zero CPU video decoding and zero double decryption on Android Auto, so the NAC stays cool even on long trips.
- Native Turn-by-Turn (TBT) in the cluster for both CarPlay and Android Auto: maneuver arrows, distances, street names, popups, ETA, and remaining distance, with automatic hiding in *Dials* view when no maneuver is within `200 m`.
- HD guidance audio in Android Auto (`48 kHz` mono via `aa_guidance_hd_audio=1`) for crisp navigation voice prompts instead of the stock low-bitrate audio.
- Adapts to all i-Cockpit views (*Navigation / Full*, *Personal*, *Popup*, *Driving / Dials*) with optional cluster vignette/tone-down shader (`cluster_tone_down=1`) and `safeArea` framing around gauges.
- 100% in-memory `LD_PRELOAD` hooks: no stock binary or QML file is patched on disk, preflight checks verify everything before install, and rollback removes all module files cleanly.

### Changelog

- **2026-12-30 — Multi-firmware (`44.06.44.22_NAC-r0`):** Added automatic firmware detection and `44.06.44.22_NAC-r0` support (`fshook`, `aahook`, `mediahook`), dedicated `better_icockpit_payload_44.06.tar.gz.prod` archive, and end-to-end validation under `nac_simu`.
- **2026-12-30 — Initial release:** *One module to rule them all.* Unified fullscreen `1920x720` + i-Cockpit dual-screen (`Cirocco` & `Visteon`), hardware-accelerated VPU + zero-copy GLES2 pipeline, native Turn-by-Turn, and Android Auto HD guidance audio (`44.07.33.32_NAC-r0`). Replaces `extended_carplay` and `better_icockpit_cp`.

### Screenshots

Photos taken on a real NAC Wave 4 (Cirocco i-Cockpit cluster):

![Better i-Cockpit Android Auto Navigation view in a real NAC Wave 4](../screenshots/better-icockpit-aa-gmap1.jpg)

![Better i-Cockpit Navigation view in a real NAC Wave 4](../screenshots/better-icockpit-cp-gmap2.jpg)

![Better i-Cockpit Personal view in a real NAC Wave 4](../screenshots/better-icockpit-cp-gmap1.jpg)

![Better i-Cockpit Popup view in a real NAC Wave 4](../screenshots/better-icockpit-cp-gmap-popup.jpg)

- [screenshots/better-icockpit-aa-gmap1.jpg](../screenshots/better-icockpit-aa-gmap1.jpg): Android Auto *Navigation* (full) cluster view with Google Maps, guidance banner, and ETA.
- [screenshots/better-icockpit-cp-gmap2.jpg](../screenshots/better-icockpit-cp-gmap2.jpg): *Navigation* (full) cluster view with map, native Turn-by-Turn arrow, street name, and ETA.
- [screenshots/better-icockpit-cp-gmap1.jpg](../screenshots/better-icockpit-cp-gmap1.jpg): *Personal* view with map in the right dial and native Turn-by-Turn.
- [screenshots/better-icockpit-cp-gmap-popup.jpg](../screenshots/better-icockpit-cp-gmap-popup.jpg): *Popup* view with map and native Turn-by-Turn alongside the 3D driving view.
- See the [screenshots gallery](../screenshots/).

### Notes

- Replaces `extended_carplay` and `better_icockpit_cp`: you do not need to install `extended_carplay` beforehand. If you already have `extended_carplay` installed, `00_preflight_check.sh` accepts both stock and previously patched libraries.
- Verified on firmwares **`44.07.33.32_NAC-r0`** and **`44.06.44.22_NAC-r0`**. Run `./00_preflight_check.sh` before installing.
- Your i-Cockpit cluster must have LVDS2 output enabled (`ERG_OVIP_DBZ_BTEL_ATT_DG_ECRAN_SECOND_000`).
- Supports **Cirocco** (`210x116 mm`) and **Visteon** (`155x87 mm`, `800x480` 1:1) clusters with `cluster_profile=auto` (or manual `cirocco` / `visteon`).
- Parking and reversing cameras always keep priority over the cluster display.
- Tested with wired USB and with a **Carlinkit 5.0 "2air"** wireless adapter (enable **High Speed** mode in the adapter settings for smooth dual-stream CarPlay).

### Installation

> [!IMPORTANT]
> Your NAC Wave 4 must already be rooted with SSH/SFTP access. The preflight script verifies firmware `44.07.33.32_NAC-r0` or `44.06.44.22_NAC-r0` before touching anything.
>
> **Prefer a guided tool?** You can also install this mod using **[OpenMyNacWider](https://github.com/smeukinou/OpenMyNacWider)** instead of running the manual SSH commands below.

#### 1. Copy `better_icockpit` to the NAC (SCP/SFTP)

1. Download the ZIP from GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) -> **Code -> Download ZIP**) and extract it, or clone with `git clone https://github.com/smeukinou/AugmentedNacWave4.git`. Keep `better_icockpit` and its `scripts` subfolder together.
2. Open [WinSCP](https://winscp.net/) (Windows), or FileZilla / `scp` on macOS or Linux.
3. Connect with:
   - File protocol: `SCP` (or `SFTP`)
   - Host name: your NAC IP (usually `192.168.4.2`)
   - Port: `22`
   - User: `root`
   - Password: your NAC root password
4. Copy the `better_icockpit` folder into `/tmp` on the NAC so you have `/tmp/better_icockpit/scripts/`.
   - CLI equivalent: `scp -r better_icockpit root@192.168.4.2:/tmp/`

#### 2. Open a terminal on the NAC

In WinSCP, use **Commands -> Open Terminal** (`Ctrl+T`), or SSH into `root@192.168.4.2`.

#### 3. Run the installation scripts in order

```sh
cd /tmp/better_icockpit/scripts
chmod +x *
```

1. Compatibility check (read-only):
   ```sh
   ./00_preflight_check.sh
   ```
   Continue only if the preflight check succeeds.
2. Install daemon, hooks, `/etc/better_icockpit.conf`, and systemd service:
   ```sh
   ./02_apply_better_icockpit.sh
   ```
3. Reboot the NAC:
   ```sh
   reboot
   ```

After rebooting, plug in an iPhone or Android phone and start CarPlay or Android Auto. Both screens should come up immediately, steering-wheel view changes update the cluster, and Turn-by-Turn maneuvers / ETA appear during navigation. Logs are in `/tmp/better_icockpit.log` (or exportable via `./03_diag_snapshot.sh`).

> [!NOTE]
> `/tmp` is cleared on reboot, so `02_apply_better_icockpit.sh` saves a copy of `99_rollback.sh` to `/Data/mnt-wt/better_icockpit_backup/99_rollback.sh`.

#### Rollback

```sh
sh /Data/mnt-wt/better_icockpit_backup/99_rollback.sh
reboot
```

This removes all module files, systemd services/drop-ins, and regenerates the stock `/etc/windowmanager.conf` and `/etc/wayland/compositor.conf` for `44.07.33.32_NAC-r0`.

### Configuration (`/etc/better_icockpit.conf`)

Changes to `carplay_cluster_url`, `carplay_cluster_url_notbt`, `carplay_personal_cluster_url`, `safe_area_*`, `aa_safe_area`, `tbt_enabled`, and `tbt_eta_enabled` apply on phone replug without rebooting. Other options require `systemctl restart better-icockpit.service` or a reboot.

| Parameter | Default | Description |
|---|---|---|
| `log_level` | `2` | Log verbosity: `0` = ERROR, `1` = WARN, `2` = INFO, `3` = DEBUG. |
| `log_max_kb` | `512` | Max log size in KB (minimum `16`) before `.1` rotation. |
| `cluster_profile` | `auto` | Cluster geometry (`auto`, `cirocco`, `visteon`). `auto` detects Visteon and falls back to `cirocco`. |
| `cluster_max_fps` | `30` | Max FPS declared for the cluster stream (`10`-`60`). |
| `cluster_hide_when_inactive` | `1` | `1` = hides the cluster stream (`stopUI` / `VIDEO_FOCUS_NATIVE`) in *Driving / Dials* view when no maneuver is within `200 m`; `0` = always active. |
| `cluster_tone_down` | `1` | `1` = applies a GLES2 shader on the cluster (darkened edges/vignette and slightly desaturated map background while preserving route/alert colors); `0` = raw rendering. |
| `vpu_bwb_off` | `1` | `1` = disables i.MX6 VPU bit 12 BWB to avoid freezes/macroblocking. |
| `tbt_enabled` | `auto` | Applies only to *Navigation / Full* (`auto` = `0` on Cirocco, `1` on Visteon; `1` = native TBT; `0` = CarPlay switches to `carplay_cluster_url_notbt`). *Personal*, *Popup*, and *Driving / Dials* always keep native TBT enabled. |
| `tbt_eta_enabled` | `1` | `1` = show ETA and remaining distance on the cluster (stays active even when `tbt_enabled=0`). |
| `tbt_min_interval_ms` | `200` | Minimum interval in ms between Turn-by-Turn updates sent to the cluster. |
| `safe_area_full` | *(commented: `200,130,600,346`)* | Optional `x,y,w,h` override (`800x480` source) for CarPlay *Navigation / Full* and Android Auto (unless `aa_safe_area` is set). On Peugeot 508 R8*, use `200,130,600,296`. |
| `safe_area_personal` | *(commented: `140,100,520,312`)* | Optional `x,y,w,h` override (`800x480` source) for CarPlay *Personal* `safeArea`. |
| `safe_area_popup` | *(commented: `204,150,392,255`)* | Optional `x,y,w,h` override (`800x480` source) for CarPlay *Popup* `safeArea`. |
| `carplay_hifi_touch` | `1` | `1` = High-Fidelity Touch (`features=0x08`) on the main screen; `0` = stock Low-Fidelity Touch (`0x04`). |
| `carplay_cluster_url` | `maps:/car/instrumentcluster/map?showETA=$auto&showSpeedLimit=user&showCompass=user` | CarPlay URL in *Navigation* (full) view when `tbt_enabled=1`. |
| `carplay_cluster_url_notbt` | `maps:/car/instrumentcluster?showETA=$auto&showSpeedLimit=user&showCompass=user&maneuverLayout=rightAligned` | CarPlay URL in *Navigation* (full) view when `tbt_enabled=0`. |
| `carplay_personal_cluster_url` | `maps:/car/instrumentcluster/map?showETA=no&showSpeedLimit=no&showCompass=no` | CarPlay URL for *Personal* and *Popup* cluster views. |
| `aa_autostart` | `1` | `1` = automatically start Android Auto when plugged in via USB. |
| `aa_gal_major_version` | `4` | GAL major version announced in `VersionRequest` (`4.7` unlocks `hidden_ui_elements` / cluster TurnCard; `1.7` = TBT v2 + ETA; `1.5` = stock). |
| `aa_gal_minor_version` | `7` | GAL minor version announced in `VersionRequest`. |
| `aa_gal_rewrite_version_resp` | `0` | Set to `1` if Cinemo rejects `major >= 4`. |
| `aa_cluster_show_maneuver` | `auto` | Android Auto `TurnCardOverlay`: `auto` hides it when native TBT is active on the current view, `0` = always hidden, `1` = always allowed during guidance. |
| `aa_guidance_hd_audio` | `1` | `1` = request HD guidance audio stream (`48000 Hz` mono) in `ServiceDiscoveryResponse`; `0` = stock. |
| `aa_safe_area` | *(commented)* | Optional `x,y,w,h` override (`800x480` source) for Android Auto `safeArea` (defaults to `safe_area_full`, Visteon default `160,60,480,360`). |

### Support

If this mod is useful to you, you can support the project on Ko-fi: **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.

---

## Français

> **Soutenir le projet :** [M'offrir un café sur Ko-fi](https://ko-fi.com/smeukinou)

**One module to rule them all.** C'est ainsi que CarPlay et Android Auto auraient dû fonctionner sur Continental NAC Wave 4 dès le début.

`better_icockpit` remplace les anciens modules [`extended_carplay`](../extended_carplay/README.md) et [`better_icockpit_cp`](../better_icockpit_cp/README.md) par un seul module unifié. Un seul paquet à installer pour profiter du vrai plein écran `1920x720` sur l'écran central 10" et de la carte sur le combiné i-Cockpit, aussi bien sous **Apple CarPlay** que sous **Android Auto**.

- Plein écran `1920x720` sur l'écran central pour CarPlay (avec tactile haute précision) et Android Auto (avec démarrage auto USB), plus second écran actif sur le combiné i-Cockpit (`/dev/fb2` / LVDS2).
- Fluidité maximale (full FPS) 100% accélérée matériellement : double décodage H.264 sur le VPU matériel i.MX6 (`libvpu.so.4`), rendu zero-copy DMA -> Vivante GLES2 (`glTexDirectVIVMap`), zéro décodage vidéo CPU et zéro double déchiffrement sur Android Auto. Le NAC ne chauffe pas, même sur long trajet.
- Turn-by-Turn (TBT) natif dans le combiné pour CarPlay et Android Auto : flèches de manœuvre, distances, noms de rues, popups, ETA et distance restante, avec masquage automatique en vue *Cadrans* hors manœuvre à `<= 200 m`.
- Son HD en Android Auto : flux audio de guidage `48 kHz` mono activé par défaut (`aa_guidance_hd_audio=1`) pour des annonces vocales nettes.
- Suit les vues i-Cockpit (*Navigation / Full*, *Personnel*, *Popup*, *Conduite / Cadrans*) avec shader optionnel d'atténuation/vignette sur le combiné (`cluster_tone_down=1`) et cadrage `safeArea` autour des compteurs.
- Hooks 100% en mémoire via `LD_PRELOAD` : aucun binaire stock ni fichier QML n'est modifié sur disque, le preflight vérifie la compatibilité avant déploiement et le rollback remet le système à neuf.

### Historique

- **30/12/2026 — Multi-firmwares (`44.06.44.22_NAC-r0`) :** Ajout de la détection automatique du firmware et du support `44.06.44.22_NAC-r0` (`fshook`, `aahook`, `mediahook`), archive dédiée `better_icockpit_payload_44.06.tar.gz.prod` et validation bout-en-bout sous `nac_simu`.
- **30/12/2026 — Version initiale :** *One module to rule them all.* Module unifié plein écran `1920x720` + double écran i-Cockpit (`Cirocco` & `Visteon`), pipeline matériel VPU + GLES2 zero-copy, Turn-by-Turn natif et son HD Android Auto (`44.07.33.32_NAC-r0`). Remplace `extended_carplay` et `better_icockpit_cp`.

### Captures d'écran

Photos prises dans un vrai NAC Wave 4 (combiné i-Cockpit Cirocco) :

![Better i-Cockpit Android Auto vue Navigation dans un vrai NAC Wave 4](../screenshots/better-icockpit-aa-gmap1.jpg)

![Better i-Cockpit vue Navigation dans un vrai NAC Wave 4](../screenshots/better-icockpit-cp-gmap2.jpg)

![Better i-Cockpit vue Personnel dans un vrai NAC Wave 4](../screenshots/better-icockpit-cp-gmap1.jpg)

![Better i-Cockpit vue Popup dans un vrai NAC Wave 4](../screenshots/better-icockpit-cp-gmap-popup.jpg)

- [screenshots/better-icockpit-aa-gmap1.jpg](../screenshots/better-icockpit-aa-gmap1.jpg) : vue *Navigation* (plein écran) sous Android Auto avec Google Maps, bandeau de manœuvre et ETA.
- [screenshots/better-icockpit-cp-gmap2.jpg](../screenshots/better-icockpit-cp-gmap2.jpg) : vue *Navigation* (plein écran) sur le combiné avec carte, flèche Turn-by-Turn native, nom de rue et ETA.
- [screenshots/better-icockpit-cp-gmap1.jpg](../screenshots/better-icockpit-cp-gmap1.jpg) : vue *Personnel* avec carte dans le cadran droit et manœuvre Turn-by-Turn native.
- [screenshots/better-icockpit-cp-gmap-popup.jpg](../screenshots/better-icockpit-cp-gmap-popup.jpg) : vue *Popup* avec carte et manœuvre Turn-by-Turn native aux côtés de la vue conduite 3D.
- Voir la [galerie de captures](../screenshots/).

### À savoir

- Remplace `extended_carplay` et `better_icockpit_cp` : inutile d'installer `extended_carplay` au préalable. Si vous l'aviez déjà installé, `00_preflight_check.sh` accepte aussi bien les bibliothèques d'origine que celles déjà patchées.
- Vérifié sur les firmwares **`44.07.33.32_NAC-r0`** et **`44.06.44.22_NAC-r0`**. Lancez `./00_preflight_check.sh` avant l'installation.
- La sortie LVDS2 du combiné doit être active (`ERG_OVIP_DBZ_BTEL_ATT_DG_ECRAN_SECOND_000`).
- Compatible avec les combinés **Cirocco** (`210x116 mm`) et **Visteon** (`155x87 mm`, plein écran `800x480` 1:1) avec `cluster_profile=auto` (ou forçage manuel `cirocco` / `visteon`).
- Les caméras de stationnement et de recul gardent toujours la priorité sur le combiné.
- Testé en USB filaire et avec un adaptateur sans fil **Carlinkit 5.0 "2air"** (activez le mode **High Speed** dans les réglages de l'adaptateur pour assurer la fluidité du double flux CarPlay).

### Installation

> [!IMPORTANT]
> Votre NAC Wave 4 doit déjà être rooté avec un accès SSH/SFTP. Le premier script vérifie que le firmware est bien `44.07.33.32_NAC-r0` ou `44.06.44.22_NAC-r0` avant toute modification.
>
> **Vous préférez un outil guidé ?** Vous pouvez également utiliser **[OpenMyNacWider](https://github.com/smeukinou/OpenMyNacWider)** pour l'installation au lieu des commandes SSH manuelles ci-dessous.

#### 1. Copier `better_icockpit` sur le NAC (SCP/SFTP)

1. Téléchargez le ZIP depuis GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) -> **Code -> Download ZIP**) puis décompressez-le, ou clonez avec `git clone https://github.com/smeukinou/AugmentedNacWave4.git`. Gardez `better_icockpit` et son sous-dossier `scripts` ensemble.
2. Ouvrez [WinSCP](https://winscp.net/) (Windows), ou FileZilla / `scp` sous macOS ou Linux.
3. Connectez-vous avec :
   - Protocole : `SCP` (ou `SFTP`)
   - Hôte : l'IP de votre NAC (normalement `192.168.4.2`)
   - Port : `22`
   - Utilisateur : `root`
   - Mot de passe : le mot de passe root de votre NAC
4. Copiez le dossier `better_icockpit` dans `/tmp` sur le NAC pour obtenir `/tmp/better_icockpit/scripts/`.
   - Équivalent en ligne de commande : `scp -r better_icockpit root@192.168.4.2:/tmp/`

#### 2. Ouvrir un terminal sur le NAC

Dans WinSCP, utilisez **Commandes -> Ouvrir un terminal** (`Ctrl+T`), ou connectez-vous en SSH sur `root@192.168.4.2`.

#### 3. Exécuter les scripts d'installation dans l'ordre

```sh
cd /tmp/better_icockpit/scripts
chmod +x *
```

1. Vérification de compatibilité (lecture seule) :
   ```sh
   ./00_preflight_check.sh
   ```
   Ne continuez que si la vérification réussit.
2. Installation du démon, des hooks, de `/etc/better_icockpit.conf` et du service systemd :
   ```sh
   ./02_apply_better_icockpit.sh
   ```
3. Redémarrer le NAC :
   ```sh
   reboot
   ```

Après le redémarrage, branchez votre iPhone ou téléphone Android et lancez CarPlay ou Android Auto. Les deux écrans s'activent directement, le changement de vue au volant met à jour le combiné et les manœuvres Turn-by-Turn / ETA s'affichent en guidage. Les journaux sont dans `/tmp/better_icockpit.log` (exportables via `./03_diag_snapshot.sh`).

> [!NOTE]
> `/tmp` est vidé au redémarrage, mais `02_apply_better_icockpit.sh` copie automatiquement `99_rollback.sh` dans `/Data/mnt-wt/better_icockpit_backup/99_rollback.sh`.

#### Rollback

```sh
sh /Data/mnt-wt/better_icockpit_backup/99_rollback.sh
reboot
```

Le script supprime tous les fichiers, services et drop-ins systemd du module, puis régénère `/etc/windowmanager.conf` et `/etc/wayland/compositor.conf` d'origine pour `44.07.33.32_NAC-r0`.

### Configuration (`/etc/better_icockpit.conf`)

Les modifications de `carplay_cluster_url`, `carplay_cluster_url_notbt`, `carplay_personal_cluster_url`, `safe_area_*`, `aa_safe_area`, `tbt_enabled` et `tbt_eta_enabled` s'appliquent au simple rebranchement du téléphone (sans reboot). Les autres paramètres nécessitent `systemctl restart better-icockpit.service` ou un reboot.

| Paramètre | Défaut | Description |
|---|---|---|
| `log_level` | `2` | Verbosité des journaux : `0` = ERROR, `1` = WARN, `2` = INFO, `3` = DEBUG. |
| `log_max_kb` | `512` | Taille max en Ko (minimum `16`) avant rotation `.1`. |
| `cluster_profile` | `auto` | Profil de géométrie (`auto`, `cirocco`, `visteon`). `auto` détecte Visteon et retombe sur `cirocco`. |
| `cluster_max_fps` | `30` | Fréquence max déclarée pour le flux du combiné (`10`-`60` FPS). |
| `cluster_hide_when_inactive` | `1` | `1` = masque le second écran (`stopUI` / `VIDEO_FOCUS_NATIVE`) en vue *Conduite / Cadrans* hors manœuvre à `<= 200 m` ; `0` = toujours actif. |
| `cluster_tone_down` | `1` | `1` = shader GLES2 sur le combiné (bords assombris en vignette et fond de carte légèrement désaturé tout en préservant les couleurs de guidage/alerte) ; `0` = rendu brut. |
| `vpu_bwb_off` | `1` | `1` = désactive le bit 12 BWB du VPU i.MX6 pour éviter gels et macroblocs. |
| `tbt_enabled` | `auto` | Ne concerne que la vue *Navigation / Full* (`auto` = `0` sur Cirocco, `1` sur Visteon ; `1` = TBT natif ; `0` = CarPlay bascule sur `carplay_cluster_url_notbt`). *Personnel*, *Popup* et *Conduite / Cadrans* gardent toujours le TBT natif actif. |
| `tbt_eta_enabled` | `1` | `1` = affiche l'ETA et la distance restante sur le combiné (actif même si `tbt_enabled=0`). |
| `tbt_min_interval_ms` | `200` | Intervalle minimum en ms entre deux rafraîchissements Turn-by-Turn. |
| `safe_area_full` | *(commenté : `200,130,600,346`)* | Surcharge optionnelle (`x,y,w,h` en repère `800x480`) pour CarPlay *Navigation / Full* et Android Auto (sauf si `aa_safe_area` est défini). Sur 508 R8* : `200,130,600,296`. |
| `safe_area_personal` | *(commenté : `140,100,520,312`)* | Surcharge optionnelle (`x,y,w,h` en repère `800x480`) de la `safeArea` CarPlay en vue *Personnel*. |
| `safe_area_popup` | *(commenté : `204,150,392,255`)* | Surcharge optionnelle (`x,y,w,h` en repère `800x480`) de la `safeArea` CarPlay en vue *Popup*. |
| `carplay_hifi_touch` | `1` | `1` = tactile haute précision (`features=0x08`) sur l'écran central ; `0` = mode tactile d'origine (`0x04`). |
| `carplay_cluster_url` | `maps:/car/instrumentcluster/map?showETA=$auto&showSpeedLimit=user&showCompass=user` | URL CarPlay en vue *Navigation* (plein écran) quand `tbt_enabled=1`. |
| `carplay_cluster_url_notbt` | `maps:/car/instrumentcluster?showETA=$auto&showSpeedLimit=user&showCompass=user&maneuverLayout=rightAligned` | URL CarPlay en vue *Navigation* (plein écran) quand `tbt_enabled=0`. |
| `carplay_personal_cluster_url` | `maps:/car/instrumentcluster/map?showETA=no&showSpeedLimit=no&showCompass=no` | URL CarPlay pour les vues *Personnel* et *Popup*. |
| `aa_autostart` | `1` | `1` = démarrage automatique d'Android Auto au branchement USB. |
| `aa_gal_major_version` | `4` | Version majeure GAL annoncée dans `VersionRequest` (`4.7` débloque `hidden_ui_elements` / TurnCard combiné ; `1.7` = TBT v2 + ETA ; `1.5` = stock). |
| `aa_gal_minor_version` | `7` | Version mineure GAL annoncée dans `VersionRequest`. |
| `aa_gal_rewrite_version_resp` | `0` | Passer à `1` si Cinemo rejette `major >= 4`. |
| `aa_cluster_show_maneuver` | `auto` | Panneau de manœuvre Android Auto (`TurnCardOverlay`) : `auto` le masque quand le TBT natif est actif sur la vue courante, `0` = toujours masqué, `1` = toujours autorisé en guidage. |
| `aa_guidance_hd_audio` | `1` | `1` = demande un flux audio de guidage HD (`48000 Hz` mono) dans `ServiceDiscoveryResponse` ; `0` = stock. |
| `aa_safe_area` | *(commenté)* | Surcharge optionnelle (`x,y,w,h` en repère `800x480`) pour Android Auto (par défaut alignée sur `safe_area_full`, défaut Visteon `160,60,480,360`). |

### Soutien

Si ce mod vous est utile, vous pouvez soutenir le projet sur Ko-fi : **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.
