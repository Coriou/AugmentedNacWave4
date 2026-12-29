# Better i-Cockpit CarPlay (`better_icockpit_cp`) — Dual-Screen CarPlay & Turn-by-Turn on NAC Wave4, the best Carplay extension for your Stellantis/Peugot car around

> *"This is what CarPlay should have looked like since the beginning."*

> **English** · [Français](#français)

## English

> ☕ **Support the project:** [Buy me a coffee on Ko-fi](https://ko-fi.com/smeukinou)

### Executive summary

**Better i-Cockpit CarPlay** unlocks true **dual-screen Apple CarPlay** and **native Turn-by-Turn (TBT)** on **Continental NAC Wave 4** (ideal alongside [`extended_carplay`](../extended_carplay/README.md) for a full `1920×720` central display). Your iPhone projects a dedicated CarPlay navigation stream directly into the **i-Cockpit instrument cluster** while keeping CarPlay on the main screen.

- **100% hardware-accelerated pipeline:** dual-stream H.264 video decoding runs on **two dedicated i.MX6 hardware VPU instances** (`libvpu.so.4`), paired with real-time stream decryption (`AES-128-CTR` / `ChaCha20-Poly1305`) and a **zero-copy DMA → Vivante GLES2 (`glTexDirectVIVMap`)** render path to `/dev/fb2`. Zero CPU video decoding, zero unnecessary memory copies, **ultra-low latency**.
- **Crazy smooth — your iPhone is the only FPS limit:** because every stage is hardware-accelerated and zero-copy, rendering is effortlessly fluid (up to **60 FPS** on the central display and configurable up to **60 FPS** on the cluster).
- **Reacts to your i-Cockpit setup:** dynamically adapts to every cluster view (*Navigation / Full*, *Personal*, *Popup*, and *Driving / Dials*), manages `viewAreas` / `safeArea` around notches and gauges, and automatically hides the secondary stream (`hideUI`) when you are in *Dials* view with no imminent maneuver (`<= 200 m`) so you keep your 3D cluster view.
- **Native i-Cockpit Turn-by-Turn (TBT):** full iAP2 `RouteGuidance` bridge to the NAC `ExportController` (`InfoNavMsg`, `NavNomRueMsg`, `NavZoomMsg`) — maneuver arrows, distances, street names, popups, ETA, and remaining distance appear natively in the cluster just like factory TomTom navigation.
- **No stock binary modified on disk:** all hooks are loaded in memory; preflight checks verify firmware compatibility first, and rollback cleanly removes the module so everything returns to stock (**100% reversible**).

### Latest changes

> **Last updated:** 2026-12-29

- **Firmware `44.06.44.22_NAC-r0` support:** automatic firmware profile detection (`44.07.33.32_NAC-r0` and `44.06.44.22_NAC-r0`), multi-firmware `mediahook.c` (`ExportController`, `ExportProtocol`, `libMediaAppLogic.so`), and dedicated `44.06` `.prod` archive.
- **Visteon cluster support & automatic detection:** Visteon instrument clusters are now properly supported and automatically detected (`cluster_profile=auto`), with dedicated `800×480` full-screen geometry (`155×87 mm`).
- **Configurable Turn-by-Turn & safe area options:** added `tbt_enabled`, `tbt_eta_enabled`, `carplay_cluster_url_notbt`, and `safe_area_*` overrides in `/etc/better_icockpit_cp.conf`, applied on iPhone replug without rebooting.
- **Improved Turn-by-Turn guidance & cluster behavior:** road-number-prefixed street names, more accurate roundabout/U-turn/sharp-turn arrows, clean arrival auto-clear, automatic hiding in *Dials* view when no maneuver is imminent, and High-Fidelity Touch.

### Screenshots

Photos taken in a real NAC Wave 4 (Cirocco i-Cockpit cluster):

![Better i-Cockpit CarPlay Navigation view in a real NAC Wave 4](../screenshots/better-icockpit-cp-gmap2.jpg)

![Better i-Cockpit CarPlay Personal view in a real NAC Wave 4](../screenshots/better-icockpit-cp-gmap1.jpg)

![Better i-Cockpit CarPlay Popup view in a real NAC Wave 4](../screenshots/better-icockpit-cp-gmap-popup.jpg)

- [screenshots/better-icockpit-cp-gmap2.jpg](../screenshots/better-icockpit-cp-gmap2.jpg) — *Navigation* (full) cluster view with CarPlay map, native Turn-by-Turn maneuver arrow, street name, and ETA.
- [screenshots/better-icockpit-cp-gmap1.jpg](../screenshots/better-icockpit-cp-gmap1.jpg) — *Personal* cluster view with CarPlay map in the right dial and native Turn-by-Turn maneuver.
- [screenshots/better-icockpit-cp-gmap-popup.jpg](../screenshots/better-icockpit-cp-gmap-popup.jpg) — *Popup* cluster view with CarPlay map and native Turn-by-Turn maneuver alongside the 3D driving view.
- See the shared [screenshots gallery](../screenshots/).

### What changes in the car

- **Dual-screen CarPlay (`MainScreen` + `AltScreen`):** CarPlay runs on the central screen (with **High-Fidelity Touch** enabled, and in full `1920×720` if paired with `extended_carplay`), while a second independent CarPlay stream runs live inside the i-Cockpit cluster (`/dev/fb2` / LVDS2).
- **Instant reaction to i-Cockpit views:** switching between *Navigation*, *Personal*, *Popup*, or *Driving / Dials* on the steering wheel immediately adapts the CarPlay cluster layout and `safeArea` (or restores the stock 3D dials view when no maneuver is imminent).
- **Native Turn-by-Turn guidance:** maneuver arrows, distances, street names, guidance popups, and ETA/remaining distance are pushed natively to the i-Cockpit cluster.
- **Media metadata & album art:** song titles, artists, albums, and cover art from CarPlay are properly exported to the cluster.
- **Customizable without rebooting:** cluster CarPlay URLs (`showETA`, `showSpeedLimit`, `showCompass`, `maneuverLayout`) can be tweaked in `/etc/better_icockpit_cp.conf` and take effect on the next iPhone plug/unplug.
- **Reversing camera unaffected:** parking and reversing cameras always keep priority over the cluster display.

### Good to know

- **Target firmware:** verified for **`44.07.33.32_NAC-r0`** and **`44.06.44.22_NAC-r0`**. Always run the compatibility check before installation.
- **Required companion (`extended_carplay`):** [`extended_carplay`](../extended_carplay/README.md) is required by `00_preflight_check.sh` (which verifies the `libCarPlayHMILib.so.1.0.0` checksum) and enables the full `1920×720` central display. Your i-Cockpit cluster must also have LVDS2 output enabled (`ERG_OVIP_DBZ_BTEL_ATT_DG_ECRAN_SECOND_000`).
- **Cluster compatibility (Cirocco & Visteon):** both **Cirocco** (`210×116 mm`) and **Visteon** (`155×87 mm`, `800×480` full-screen `1:1`) i-Cockpit clusters are supported, with **automatic detection** (`cluster_profile=auto`). Manual override remains available via `cluster_profile` (`cirocco` or `visteon`).
- **Wireless CarPlay adapter (Carlinkit):** dual-screen mode was **tested successfully on a Carlinkit 5.0 "2air"** adapter running firmware **`2025.12.29.1746`**. **Important:** **High Speed mode must be enabled** in the adapter settings for smooth dual-stream operation.
- **100% reversible:** no stock system library under `/usr` is modified on disk; rollback removes all module files and restores the original configuration.

### Installation

The module is installed from a computer connected to the same network as the NAC. You only need to copy the module folder to the NAC with a file-transfer client, then run the provided scripts in order.

> [!IMPORTANT]
> Your NAC Wave 4 must already be rooted with SSH/SFTP access. The first script checks that the firmware is `44.07.33.32_NAC-r0` or `44.06.44.22_NAC-r0` before changing anything.

> **Prefer a guided tool?** You can also install this mod using **[OpenMyNacWider](https://github.com/smeukinou/OpenMyNacWider)** instead of running the manual SSH commands below.

#### 1. Copy the `better_icockpit_cp` folder to the NAC (SCP/SFTP)

1. Get the project on your computer: either **download the ZIP** from GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) and extract it, or clone it with `git clone https://github.com/smeukinou/AugmentedNacWave4.git`. Keep the `better_icockpit_cp` folder and its `scripts` subfolder together.
2. Install and open [WinSCP](https://winscp.net/) (free, Windows). On macOS or Linux, use FileZilla or the `scp` command.
3. Create a session with:
   - **File protocol:** `SCP` (or `SFTP`)
   - **Host name:** the IP address of your NAC (normally `192.168.4.2`)
   - **Port number:** `22`
   - **User name:** `root`
   - **Password:** your NAC root password
4. Click **Login** and accept the host key if prompted.
5. On the right side (the NAC), open `/tmp`. On the left side (your computer), open the project folder, then drag and drop the `better_icockpit_cp` folder into `/tmp`. You should see `/tmp/better_icockpit_cp/scripts/` on the NAC.
   - Command-line equivalent: `scp -r better_icockpit_cp root@192.168.4.2:/tmp/`

#### 2. Open a terminal on the NAC

In WinSCP, use **Commands → Open Terminal** (or `Ctrl+T` and accept PuTTY), or connect with any SSH client to `root@192.168.4.2`.

#### 3. Run the installation steps in order

```sh
cd /tmp/better_icockpit_cp/scripts
chmod +x *
```

Then run the scripts one by one (no manual backup script is needed since no stock firmware binaries are patched on disk):

1. **Compatibility check (read-only):**
   ```sh
   ./00_preflight_check.sh
   ```
   Continue only if the preflight check succeeds.
2. **Installation:** deploys the daemon, hooks, configuration (`/etc/better_icockpit_cp.conf`), and systemd service:
   ```sh
   ./02_apply_better_icockpit_cp.sh
   ```
3. **Restart the NAC:**
   ```sh
   reboot
   ```
   The SSH connection closes; this is normal.

After the restart, connect an iPhone (or Carlinkit 5.0 "2air" with **High Speed** enabled) and start CarPlay, then check:
- CarPlay runs smoothly on both the `1920×720` central screen and the i-Cockpit cluster.
- Switching i-Cockpit views (*Navigation*, *Personal*, *Dials*) updates the cluster layout immediately.
- Active navigation displays Turn-by-Turn maneuvers and ETA natively on the cluster.
- Logs can be inspected in `/tmp/better_icockpit_cp.log` (or captured with `./03_diag_snapshot.sh`).

> [!NOTE]
> `/tmp` is cleared when the NAC restarts, but `02_apply_better_icockpit_cp.sh` automatically copies `99_rollback.sh` to `/Data/mnt-wt/better_icockpit_cp_backup/99_rollback.sh` for persistent access.

#### Rollback (undo everything)

Run the persistent rollback script stored during installation:

```sh
sh /Data/mnt-wt/better_icockpit_cp_backup/99_rollback.sh
reboot
```

This removes all module files, systemd services/drop-ins, and regenerates the stock `/etc/windowmanager.conf` and `/etc/wayland/compositor.conf` for `44.07.33.32_NAC-r0` / `44.06.44.22_NAC-r0`.

### Configuration (`/etc/better_icockpit_cp.conf`)

All runtime options can be adjusted in `/etc/better_icockpit_cp.conf`. Changes to `carplay_cluster_url`, `carplay_cluster_url_notbt`, `carplay_personal_cluster_url`, `safe_area_*`, `tbt_enabled`, and `tbt_eta_enabled` take effect simply by unplugging and replugging the iPhone (no reboot required); other options apply after restarting the service (`systemctl restart better-icockpit-cp.service`) or rebooting.

| Parameter | Default | Description |
|---|---|---|
| `log_level` | `2` | Log verbosity: `0` = ERROR, `1` = WARN, `2` = INFO, `3` = DEBUG. |
| `log_max_kb` | `512` | Maximum log file size in KB (minimum `16`) before `.1` rotation, applied to module logs (`/tmp/better_icockpit_cp.log`, `/tmp/better_icockpit_hook.log`, `/tmp/better_icockpit_navhook.log`). |
| `cluster_max_fps` | `30` | Maximum frame rate declared to CarPlay for the instrument cluster stream (`10`–`60` FPS). |
| `cluster_hide_when_inactive` | `1` | `1` = hides the cluster CarPlay stream in *Driving / Dials* view when no maneuver is imminent (`<= 200 m`) so the stock 3D view remains visible; `0` = always keeps the cluster CarPlay stream active. |
| `carplay_hifi_touch` | `1` | `1` = enables High-Fidelity Touch on the main screen; `0` = keeps stock Low-Fidelity Touch. |
| `cluster_profile` | `auto` | Cluster geometry profile (`auto`, `cirocco`, `visteon`). `auto` automatically detects Visteon clusters and falls back to `cirocco`. `visteon` uses the dedicated `155×87 mm` (`800×480` 1:1 full-screen) profile. |
| `safe_area_full` | *(commented: `200,130,600,346`)* | Optional override (`x,y,w,h` in `800×480` source coordinates) for the *Navigation / Full* view `safeArea`. Defaults shown are Cirocco's built-in values. |
| `safe_area_personal` | *(commented: `140,100,520,312`)* | Optional override (`x,y,w,h` in `800×480` source coordinates) for the *Personal* view `safeArea`. Defaults shown are Cirocco's built-in values. |
| `safe_area_popup` | *(commented: `204,150,392,255`)* | Optional override (`x,y,w,h` in `800×480` source coordinates) for the *Popup* view `safeArea`. Defaults shown are Cirocco's built-in values. |
| `carplay_cluster_url` | `maps:/car/instrumentcluster/map?showETA=$auto&showSpeedLimit=user&showCompass=user` | CarPlay URL for the *Navigation* (full) cluster view when `tbt_enabled=1` (defaults to map-only `/map` since native TBT handles maneuvers). Path: `maps:/car/instrumentcluster` (map + maneuver cards) or `maps:/car/instrumentcluster/map` (map only). Query options: `showETA=$auto\|yes\|no\|user` (`$auto` = `no` on Cirocco, `yes` on Visteon), `showSpeedLimit=yes\|no\|user`, `showCompass=yes\|no\|user`, `maneuverLayout=rightAligned\|leftAligned\|topAligned`. |
| `carplay_cluster_url_notbt` | `maps:/car/instrumentcluster?showETA=$auto&showSpeedLimit=user&showCompass=user&maneuverLayout=rightAligned` | CarPlay URL for the *Navigation* (full) cluster view when `tbt_enabled=0` (defaults to CarPlay maneuver cards on the right). Uses the same path and query options as `carplay_cluster_url`. |
| `carplay_personal_cluster_url` | `maps:/car/instrumentcluster/map?showETA=no&showSpeedLimit=no&showCompass=no` | CarPlay URL for the *Personal* and *Popup* (reduced) cluster views. Uses the same path and query options as `carplay_cluster_url`. |
| `tbt_enabled` | `auto` | Applies **only** to the *Navigation / Full* view (`auto` = `0` on Cirocco, `1` on Visteon; `1` = enables native Turn-by-Turn maneuver instructions; `0` = disables them in *Navigation / Full* view and switches CarPlay to `carplay_cluster_url_notbt`). All other views (*Personal*, *Popup*, *Driving / Dials*) **always** keep native Turn-by-Turn enabled. |
| `tbt_eta_enabled` | `1` | `1` = displays ETA and remaining distance to destination on the cluster (remains active even when `tbt_enabled=0`). |
| `tbt_min_interval_ms` | `200` | Minimum interval in milliseconds between Turn-by-Turn updates sent to the cluster. |

### Support

If you find this project useful and would like to support its development, you can buy me a coffee on Ko-fi: **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.

---

## Français

> ☕ **Soutenir le projet :** [M'offrir un café sur Ko-fi](https://ko-fi.com/smeukinou)

### Résumé exécutif

**Better i-Cockpit CarPlay** débloque le **véritable CarPlay double écran** et le **Turn-by-Turn (TBT) natif** sur **Continental NAC Wave 4** (idéal en complément d'[`extended_carplay`](../extended_carplay/README.md) pour profiter du plein écran `1920×720` sur l'écran central). Votre iPhone projette un second flux CarPlay dédié directement dans le **combiné i-Cockpit** tout en conservant CarPlay sur l'écran principal.

- **Pipeline 100 % accéléré en hardware :** le décodage vidéo multiflux H.264 tourne simultanément sur **deux instances matérielles du VPU i.MX6** (`libvpu.so.4`), couplé à un déchiffrement temps réel (`AES-128-CTR` / `ChaCha20-Poly1305`) et à une **architecture zero-copy DMA → Vivante GLES2 (`glTexDirectVIVMap`)** vers `/dev/fb2`. Zéro décodage CPU, zéro copie mémoire superflue, **latence ultra-faible (Low Latency)**.
- **Fluide à mort — la limite de FPS, c'est votre téléphone :** grâce à cette chaîne 100 % matérielle et zero-copy, l'affichage est d'une fluidité exemplaire (jusqu'à **60 FPS** sur l'écran central et configurable jusqu'à **60 FPS** sur le combiné).
- **Réactif au setup du i-Cockpit :** s'adapte en temps réel aux vues du combiné (*Navigation / Full*, *Personnel*, *Popup*, *Conduite / Cadrans*), gère les `viewAreas` / `safeArea` autour des encoches et compteurs, et masque automatiquement le second flux (`hideUI`) en vue *Cadrans* hors manœuvre imminente (`<= 200 m`) pour vous laisser la vue 3D d'origine.
- **Turn-by-Turn (TBT) du i-Cockpit géré nativement :** pont complet iAP2 `RouteGuidance` vers `ExportController` (`InfoNavMsg`, `NavNomRueMsg`, `NavZoomMsg`) — flèches de manœuvre, distances, noms de rues, popups, heure d'arrivée (ETA) et distance restante s'affichent dans le combiné exactement comme le GPS TomTom d'origine.
- **Aucun binaire stock modifié sur disque :** tous les hooks sont chargés en mémoire ; le preflight vérifie la compatibilité avant déploiement et le rollback supprime proprement le module pour tout remettre à l'état d'origine (**100 % réversible**).

### Derniers changements

> **Dernière mise à jour :** 29/12/2026

- **Support des combinés Visteon & détection automatique :** les combinés Visteon sont désormais correctement supportés et détectés automatiquement (`cluster_profile=auto`) avec leur calibration plein écran `800×480` (`155×87 mm`).
- **Options Turn-by-Turn et `safeArea` configurables :** ajout de `tbt_enabled`, `tbt_eta_enabled`, `carplay_cluster_url_notbt` et des surcharges `safe_area_*` dans `/etc/better_icockpit_cp.conf`, pris en compte au simple rebranchement de l'iPhone sans redémarrage.
- **Guidage Turn-by-Turn et affichage combiné améliorés :** noms de rues préfixés par le numéro de route, flèches plus précises (ronds-points, demi-tours, virages serrés), effacement propre à l'arrivée, masquage automatique en vue *Cadrans* hors manœuvre imminente et tactile haute précision.

### Captures d'écran

Photos prises dans un vrai NAC Wave 4 (combiné i-Cockpit Cirocco) :

![Better i-Cockpit CarPlay vue Navigation dans un vrai NAC Wave 4](../screenshots/better-icockpit-cp-gmap2.jpg)

![Better i-Cockpit CarPlay vue Personnel dans un vrai NAC Wave 4](../screenshots/better-icockpit-cp-gmap1.jpg)

![Better i-Cockpit CarPlay vue Popup dans un vrai NAC Wave 4](../screenshots/better-icockpit-cp-gmap-popup.jpg)

- [screenshots/better-icockpit-cp-gmap2.jpg](../screenshots/better-icockpit-cp-gmap2.jpg) — vue *Navigation* (plein écran) sur le combiné avec carte CarPlay, flèche Turn-by-Turn native, nom de rue et ETA.
- [screenshots/better-icockpit-cp-gmap1.jpg](../screenshots/better-icockpit-cp-gmap1.jpg) — vue *Personnel* avec carte CarPlay dans le cadran droit et manœuvre Turn-by-Turn native.
- [screenshots/better-icockpit-cp-gmap-popup.jpg](../screenshots/better-icockpit-cp-gmap-popup.jpg) — vue *Popup* avec carte CarPlay et manœuvre Turn-by-Turn native aux côtés de la vue conduite 3D.
- Voir la [galerie de captures](../screenshots/) partagée.

### Ce qui change dans la voiture

- **CarPlay double écran (`MainScreen` + `AltScreen`) :** CarPlay s'affiche sur l'écran central (avec le **tactile haute précision**, et en plein écran `1920×720` s'il est associé à `extended_carplay`), tandis qu'un second flux CarPlay indépendant s'affiche en direct dans le combiné i-Cockpit (`/dev/fb2` / LVDS2).
- **Réaction instantanée aux vues i-Cockpit :** changer de mode au volant (*Navigation*, *Personnel*, *Popup*, *Conduite / Cadrans*) adapte immédiatement le cadrage et la `safeArea` CarPlay du combiné (ou restaure les cadrans 3D d'origine hors manœuvre imminente).
- **Guidage Turn-by-Turn natif :** les flèches de direction, distances, noms de rues, popups de guidage et l'ETA s'affichent nativement sur le combiné i-Cockpit.
- **Métadonnées média & pochettes :** les titres, artistes, albums et pochettes CarPlay remontent correctement sur le combiné.
- **Personnalisable sans redémarrer :** les URLs CarPlay du combiné (`showETA`, `showSpeedLimit`, `showCompass`, `maneuverLayout`) se règlent dans `/etc/better_icockpit_cp.conf` et s'appliquent dès le prochain branchement de l'iPhone.
- **Caméra de recul inchangée :** les caméras de stationnement et de recul conservent toujours la priorité sur l'affichage du combiné.

### Bon à savoir

- **Firmware cible :** vérifié pour **`44.07.33.32_NAC-r0`** et **`44.06.44.22_NAC-r0`**. Lancez toujours la vérification de compatibilité avant l'installation.
- **Compagnon requis (`extended_carplay`) :** [`extended_carplay`](../extended_carplay/README.md) est requis par `00_preflight_check.sh` (qui vérifie l'empreinte de `libCarPlayHMILib.so.1.0.0`) et permet de profiter du plein écran `1920×720` sur l'écran central. Le combiné i-Cockpit doit également avoir la sortie LVDS2 active (`ERG_OVIP_DBZ_BTEL_ATT_DG_ECRAN_SECOND_000`).
- **Compatibilité combiné (Cirocco & Visteon) :** les combinés i-Cockpit **Cirocco** (`210×116 mm`) et **Visteon** (`155×87 mm`, plein écran `800×480` 1:1) sont tous deux supportés, avec **détection automatique** (`cluster_profile=auto`). Un forçage manuel reste possible via `cluster_profile` (`cirocco` ou `visteon`).
- **Adaptateur CarPlay sans fil (Carlinkit) :** le double écran a été **testé avec succès sur un adaptateur Carlinkit 5.0 "2air"** avec le firmware **`2025.12.29.1746`**. **Impératif :** le mode **High Speed** doit être activé dans les réglages de l'adaptateur pour assurer la fluidité du double flux.
- **100 % réversible :** aucune bibliothèque système sur `/usr` n'est modifiée sur disque ; le rollback supprime tous les fichiers du module et restaure la configuration d'origine.

### Installation

Le module s'installe depuis un ordinateur connecté au même réseau que le NAC. Il suffit de copier le dossier du module sur le NAC avec un client de transfert de fichiers, puis d'exécuter les scripts fournis dans l'ordre.

> [!IMPORTANT]
> Votre NAC Wave 4 doit déjà être rooté avec un accès SSH/SFTP. Le premier script vérifie que le firmware est bien `44.07.33.32_NAC-r0` ou `44.06.44.22_NAC-r0` avant toute modification.

> **Vous préférez un outil guidé ?** Vous pouvez également utiliser **[OpenMyNacWider](https://github.com/smeukinou/OpenMyNacWider)** pour l'installation au lieu des commandes SSH manuelles ci-dessous.

#### 1. Copier le dossier `better_icockpit_cp` sur le NAC (SCP/SFTP)

1. Récupérez le projet sur votre ordinateur : soit **téléchargez le ZIP** depuis GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) puis décompressez-le, soit clonez-le avec `git clone https://github.com/smeukinou/AugmentedNacWave4.git`. Gardez le dossier `better_icockpit_cp` et son sous-dossier `scripts` ensemble.
2. Installez et ouvrez [WinSCP](https://winscp.net/) (gratuit, Windows). Sous macOS ou Linux, utilisez FileZilla ou la commande `scp`.
3. Créez une session avec :
   - **Protocole de fichier :** `SCP` (ou `SFTP`)
   - **Nom d'hôte :** l'adresse IP de votre NAC (normalement `192.168.4.2`)
   - **Numéro de port :** `22`
   - **Nom d'utilisateur :** `root`
   - **Mot de passe :** le mot de passe root de votre NAC
4. Cliquez sur **Connexion** et acceptez la clé d'hôte si demandé.
5. À droite (le NAC), ouvrez `/tmp`. À gauche (votre ordinateur), ouvrez le dossier du projet, puis faites glisser le dossier `better_icockpit_cp` dans `/tmp`. Vous devez voir `/tmp/better_icockpit_cp/scripts/` sur le NAC.
   - Équivalent en ligne de commande : `scp -r better_icockpit_cp root@192.168.4.2:/tmp/`

#### 2. Ouvrir un terminal sur le NAC

Dans WinSCP, utilisez **Commandes → Ouvrir un terminal** (ou `Ctrl+T` puis acceptez PuTTY), ou connectez-vous avec n'importe quel client SSH sur `root@192.168.4.2`.

#### 3. Exécuter les étapes d'installation dans l'ordre

```sh
cd /tmp/better_icockpit_cp/scripts
chmod +x *
```

Puis exécutez les scripts un par un (aucun script de sauvegarde manuelle n'est nécessaire car aucun binaire du firmware n'est patché sur disque) :

1. **Vérification de compatibilité (lecture seule) :**
   ```sh
   ./00_preflight_check.sh
   ```
   Ne continuez que si la vérification de compatibilité réussit.
2. **Installation :** déploie le démon, les hooks, la configuration (`/etc/better_icockpit_cp.conf`) et le service systemd :
   ```sh
   ./02_apply_better_icockpit_cp.sh
   ```
3. **Redémarrer le NAC :**
   ```sh
   reboot
   ```
   La connexion SSH se ferme, c'est normal.

Après le redémarrage, branchez un iPhone (ou un Carlinkit 5.0 "2air" avec le mode **High Speed** activé) et lancez CarPlay, puis vérifiez :
- CarPlay s'affiche de façon fluide à la fois sur l'écran central `1920×720` et sur le combiné i-Cockpit.
- Le changement de vue au volant (*Navigation*, *Personnel*, *Cadrans*) adapte immédiatement l'affichage sur le combiné.
- Un guidage actif affiche nativement les instructions Turn-by-Turn et l'ETA sur le combiné.
- Les journaux sont consultables dans `/tmp/better_icockpit_cp.log` (ou exportables via `./03_diag_snapshot.sh`).

> [!NOTE]
> `/tmp` est vidé lorsque le NAC redémarre, mais `02_apply_better_icockpit_cp.sh` copie automatiquement `99_rollback.sh` dans `/Data/mnt-wt/better_icockpit_cp_backup/99_rollback.sh` pour le conserver de manière persistante.

#### Rollback (annuler toute l'installation)

Exécutez le script de rollback persistant stocké lors de l'installation :

```sh
sh /Data/mnt-wt/better_icockpit_cp_backup/99_rollback.sh
reboot
```

Le script supprime tous les fichiers, services et drop-ins systemd du module, puis régénère les fichiers d'origine `/etc/windowmanager.conf` et `/etc/wayland/compositor.conf` des firmwares `44.07.33.32_NAC-r0` / `44.06.44.22_NAC-r0`.

### Configuration (`/etc/better_icockpit_cp.conf`)

Tous les réglages sont centralisés dans `/etc/better_icockpit_cp.conf`. Les modifications sur `carplay_cluster_url`, `carplay_cluster_url_notbt`, `carplay_personal_cluster_url`, `safe_area_*`, `tbt_enabled` et `tbt_eta_enabled` sont prises en compte en débranchant puis rebranchant simplement l'iPhone (sans reboot) ; les autres paramètres s'appliquent après redémarrage du service (`systemctl restart better-icockpit-cp.service`) ou reboot.

| Paramètre | Défaut | Description |
|---|---|---|
| `log_level` | `2` | Niveau de détail des journaux : `0` = ERROR, `1` = WARN, `2` = INFO, `3` = DEBUG. |
| `log_max_kb` | `512` | Taille maximale en Ko (minimum `16`) avant rotation `.1`, appliquée aux journaux du module (`/tmp/better_icockpit_cp.log`, `/tmp/better_icockpit_hook.log`, `/tmp/better_icockpit_navhook.log`). |
| `cluster_max_fps` | `30` | Fréquence maximale déclarée à CarPlay pour le flux du combiné (`10`–`60` FPS). |
| `cluster_hide_when_inactive` | `1` | `1` = masque le second écran CarPlay en vue *Conduite / Cadrans* hors manœuvre imminente (`<= 200 m`) pour retrouver la vue 3D d'origine ; `0` = laisse toujours le second écran CarPlay actif. |
| `carplay_hifi_touch` | `1` | `1` = active le tactile haute précision sur l'écran central ; `0` = conserve le mode tactile d'origine. |
| `cluster_profile` | `auto` | Profil de géométrie du combiné (`auto`, `cirocco`, `visteon`). `auto` détecte automatiquement les combinés Visteon puis retombe sur `cirocco`. `visteon` utilise le profil dédié `155×87 mm` (plein écran `800×480` 1:1). |
| `safe_area_full` | *(commenté : `200,130,600,346`)* | Surcharge optionnelle (`x,y,w,h` en repère source `800×480`) de la `safeArea` en vue *Navigation / Full*. Les valeurs indiquées sont les défauts Cirocco. |
| `safe_area_personal` | *(commenté : `140,100,520,312`)* | Surcharge optionnelle (`x,y,w,h` en repère source `800×480`) de la `safeArea` en vue *Personnel*. Les valeurs indiquées sont les défauts Cirocco. |
| `safe_area_popup` | *(commenté : `204,150,392,255`)* | Surcharge optionnelle (`x,y,w,h` en repère source `800×480`) de la `safeArea` en vue *Popup*. Les valeurs indiquées sont les défauts Cirocco. |
| `carplay_cluster_url` | `maps:/car/instrumentcluster/map?showETA=$auto&showSpeedLimit=user&showCompass=user` | URL CarPlay utilisée en vue *Navigation* (plein écran) lorsque `tbt_enabled=1` (carte seule `/map` par défaut car le TBT natif gère les manœuvres). Chemin : `maps:/car/instrumentcluster` (carte + manœuvres) ou `maps:/car/instrumentcluster/map` (carte seule). Paramètres : `showETA=$auto\|yes\|no\|user` (`$auto` = `no` sur Cirocco, `yes` sur Visteon), `showSpeedLimit=yes\|no\|user`, `showCompass=yes\|no\|user`, `maneuverLayout=rightAligned\|leftAligned\|topAligned`. |
| `carplay_cluster_url_notbt` | `maps:/car/instrumentcluster?showETA=$auto&showSpeedLimit=user&showCompass=user&maneuverLayout=rightAligned` | URL CarPlay utilisée en vue *Navigation* (plein écran) lorsque `tbt_enabled=0` (manœuvres CarPlay à droite par défaut). Accepte les mêmes chemins et paramètres que `carplay_cluster_url`. |
| `carplay_personal_cluster_url` | `maps:/car/instrumentcluster/map?showETA=no&showSpeedLimit=no&showCompass=no` | URL CarPlay utilisée en vues *Personnel* et *Popup* (fenêtre réduite). Accepte les mêmes chemins et paramètres que `carplay_cluster_url`. |
| `tbt_enabled` | `auto` | Ne concerne **que** la vue *Navigation / Full* (`auto` = `0` sur Cirocco, `1` sur Visteon ; `1` = active les instructions Turn-by-Turn natives ; `0` = les désactive en vue *Navigation / Full* et bascule CarPlay sur `carplay_cluster_url_notbt`). Les autres vues (*Personnel*, *Popup*, *Conduite / Cadrans*) conservent **toujours** le Turn-by-Turn natif actif. |
| `tbt_eta_enabled` | `1` | `1` = affiche l'heure d'arrivée (ETA) et la distance restante jusqu'à destination (reste actif même si `tbt_enabled=0`). |
| `tbt_min_interval_ms` | `200` | Intervalle minimum en millisecondes entre deux rafraîchissements des trames Turn-by-Turn. |

### Soutien

Si vous trouvez ce projet utile et souhaitez soutenir son développement, vous pouvez m'offrir un café sur Ko-fi : **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.
