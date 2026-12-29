# Better i-Cockpit CarPlay (`better_icockpit_cp`) — Dual-Screen CarPlay & Turn-by-Turn on NAC Wave 4

> **English** · [Français](#français)

## English

> ☕ **Support the project:** [Buy me a coffee on Ko-fi](https://ko-fi.com/smeukinou)

**Better i-Cockpit CarPlay** adds **dual-screen Apple CarPlay** and **native Turn-by-Turn (TBT)** on **Continental NAC Wave 4** (best paired with [`extended_carplay`](../extended_carplay/README.md) for a `1920×720` central display). Your iPhone sends a second CarPlay navigation stream to the **i-Cockpit instrument cluster** while CarPlay stays on the main screen.

- **Hardware-accelerated pipeline:** dual H.264 decoding runs on two i.MX6 hardware VPU instances (`libvpu.so.4`) with `AES-128-CTR` / `ChaCha20-Poly1305` decryption and zero-copy DMA → Vivante GLES2 (`glTexDirectVIVMap`) rendering to `/dev/fb2`. No CPU video decoding.
- **High frame rate:** runs up to 60 FPS on the main display and up to 60 FPS (configurable) on the cluster.
- **Follows i-Cockpit views:** adapts to *Navigation / Full*, *Personal*, *Popup*, and *Driving / Dials*, applies `viewAreas` / `safeArea` around gauges, and hides the cluster stream (`hideUI`) in *Dials* view when no maneuver is within `200 m` so the stock 3D view stays visible.
- **Native Turn-by-Turn (TBT):** bridges iAP2 `RouteGuidance` to `ExportController` (`InfoNavMsg`, `NavNomRueMsg`, `NavZoomMsg`) for maneuver arrows, distances, street names, popups, ETA, and remaining distance in the cluster.
- **No stock binary patched on disk:** hooks are loaded in memory; preflight checks verify compatibility, and rollback removes all module files.

### Changelog

- **2026-12-29:**
  - Added `44.06.44.22_NAC-r0` firmware detection, multi-firmware `mediahook.c` (`ExportController`, `ExportProtocol`, `libMediaAppLogic.so`), and dedicated `44.06` `.prod` archive.
  - Added Visteon cluster support and auto-detection (`cluster_profile=auto`, `800×480` full-screen `155×87 mm` geometry).
  - Added `tbt_enabled`, `tbt_eta_enabled`, `carplay_cluster_url_notbt`, and `safe_area_*` overrides in `/etc/better_icockpit_cp.conf` (applied on iPhone replug without rebooting).
  - Improved Turn-by-Turn guidance (road-number-prefixed street names, roundabout/U-turn/sharp-turn arrows, arrival auto-clear, *Dials* auto-hide, High-Fidelity Touch).

### Screenshots

Photos taken on a real NAC Wave 4 (Cirocco i-Cockpit cluster):

![Better i-Cockpit CarPlay Navigation view in a real NAC Wave 4](../screenshots/better-icockpit-cp-gmap2.jpg)

![Better i-Cockpit CarPlay Personal view in a real NAC Wave 4](../screenshots/better-icockpit-cp-gmap1.jpg)

![Better i-Cockpit CarPlay Popup view in a real NAC Wave 4](../screenshots/better-icockpit-cp-gmap-popup.jpg)

- [screenshots/better-icockpit-cp-gmap2.jpg](../screenshots/better-icockpit-cp-gmap2.jpg) — *Navigation* (full) cluster view with CarPlay map, native Turn-by-Turn arrow, street name, and ETA.
- [screenshots/better-icockpit-cp-gmap1.jpg](../screenshots/better-icockpit-cp-gmap1.jpg) — *Personal* view with CarPlay map in the right dial and native Turn-by-Turn.
- [screenshots/better-icockpit-cp-gmap-popup.jpg](../screenshots/better-icockpit-cp-gmap-popup.jpg) — *Popup* view with CarPlay map and native Turn-by-Turn alongside the 3D driving view.
- See the [screenshots gallery](../screenshots/).

### What changes in the car

- Dual-screen CarPlay (`MainScreen` + `AltScreen`): central screen runs with High-Fidelity Touch (in `1920×720` with `extended_carplay`), while the second stream renders on `/dev/fb2` / LVDS2.
- Switching between *Navigation*, *Personal*, *Popup*, and *Driving / Dials* on the steering wheel updates the cluster layout and `safeArea` immediately.
- Maneuver arrows, distances, street names, popups, ETA, and media metadata / album art are exported to the cluster.
- Cluster URLs (`showETA`, `showSpeedLimit`, `showCompass`, `maneuverLayout`) can be changed in `/etc/better_icockpit_cp.conf` and apply on iPhone replug.
- Parking and reversing cameras always keep priority over the cluster display.

### Notes

- Verified on firmwares **`44.07.33.32_NAC-r0`** and **`44.06.44.22_NAC-r0`**. Run the preflight check before installing.
- Requires [`extended_carplay`](../extended_carplay/README.md) (checked via `libCarPlayHMILib.so.1.0.0` checksum in `00_preflight_check.sh`). Your i-Cockpit cluster must also have LVDS2 output enabled (`ERG_OVIP_DBZ_BTEL_ATT_DG_ECRAN_SECOND_000`).
- Supports **Cirocco** (`210×116 mm`) and **Visteon** (`155×87 mm`, `800×480` 1:1) clusters with `cluster_profile=auto` (or manual `cirocco` / `visteon`).
- Tested on a **Carlinkit 5.0 "2air"** wireless adapter (firmware **`2025.12.29.1746`**). **High Speed mode must be enabled** in the adapter settings for smooth dual-stream playback.
- Reversible: no stock library under `/usr` is modified on disk.

### Installation

> [!IMPORTANT]
> Your NAC Wave 4 must already be rooted with SSH/SFTP access. The first script verifies firmware `44.07.33.32_NAC-r0` or `44.06.44.22_NAC-r0` before changing anything.
>
> **Prefer a guided tool?** You can also install this mod using **[OpenMyNacWider](https://github.com/smeukinou/OpenMyNacWider)** instead of running the manual SSH commands below.

#### 1. Copy `better_icockpit_cp` to the NAC (SCP/SFTP)

1. Download the ZIP from GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) and extract it, or clone with `git clone https://github.com/smeukinou/AugmentedNacWave4.git`. Keep `better_icockpit_cp` and its `scripts` subfolder together.
2. Open [WinSCP](https://winscp.net/) (Windows), or FileZilla / `scp` on macOS or Linux.
3. Connect with:
   - File protocol: `SCP` (or `SFTP`)
   - Host name: your NAC IP (usually `192.168.4.2`)
   - Port: `22`
   - User: `root`
   - Password: your NAC root password
4. Copy the `better_icockpit_cp` folder into `/tmp` on the NAC so you have `/tmp/better_icockpit_cp/scripts/`.
   - CLI equivalent: `scp -r better_icockpit_cp root@192.168.4.2:/tmp/`

#### 2. Open a terminal on the NAC

In WinSCP, use **Commands → Open Terminal** (`Ctrl+T`), or SSH into `root@192.168.4.2`.

#### 3. Run the installation scripts in order

```sh
cd /tmp/better_icockpit_cp/scripts
chmod +x *
```

(No separate backup script is needed since no stock firmware binary is patched on disk.)

1. Compatibility check (read-only):
   ```sh
   ./00_preflight_check.sh
   ```
   Continue only if the preflight check succeeds.
2. Install daemon, hooks, `/etc/better_icockpit_cp.conf`, and systemd service:
   ```sh
   ./02_apply_better_icockpit_cp.sh
   ```
3. Reboot the NAC:
   ```sh
   reboot
   ```

After rebooting, plug in an iPhone (or Carlinkit 5.0 "2air" with **High Speed** enabled) and start CarPlay. Check that both displays work, steering-wheel view changes update the cluster, and Turn-by-Turn maneuvers / ETA appear during navigation. Logs are in `/tmp/better_icockpit_cp.log` (or exportable via `./03_diag_snapshot.sh`).

> [!NOTE]
> `/tmp` is cleared on reboot, but `02_apply_better_icockpit_cp.sh` saves a copy of `99_rollback.sh` to `/Data/mnt-wt/better_icockpit_cp_backup/99_rollback.sh`.

#### Rollback

```sh
sh /Data/mnt-wt/better_icockpit_cp_backup/99_rollback.sh
reboot
```

This removes all module files, systemd services/drop-ins, and regenerates the stock `/etc/windowmanager.conf` and `/etc/wayland/compositor.conf` for `44.07.33.32_NAC-r0` / `44.06.44.22_NAC-r0`.

### Configuration (`/etc/better_icockpit_cp.conf`)

Changes to `carplay_cluster_url`, `carplay_cluster_url_notbt`, `carplay_personal_cluster_url`, `safe_area_*`, `tbt_enabled`, and `tbt_eta_enabled` apply on iPhone replug without rebooting. Other options require `systemctl restart better-icockpit-cp.service` or a reboot.

| Parameter | Default | Description |
|---|---|---|
| `log_level` | `2` | Log verbosity: `0` = ERROR, `1` = WARN, `2` = INFO, `3` = DEBUG. |
| `log_max_kb` | `512` | Max log size in KB (minimum `16`) before `.1` rotation (`/tmp/better_icockpit_cp.log`, `/tmp/better_icockpit_hook.log`, `/tmp/better_icockpit_navhook.log`). |
| `cluster_max_fps` | `30` | Max FPS declared to CarPlay for the cluster stream (`10`–`60`). |
| `cluster_hide_when_inactive` | `1` | `1` = hides the cluster CarPlay stream in *Driving / Dials* view when no maneuver is within `200 m`; `0` = always keep active. |
| `carplay_hifi_touch` | `1` | `1` = High-Fidelity Touch on the main screen; `0` = stock Low-Fidelity Touch. |
| `cluster_profile` | `auto` | Cluster geometry (`auto`, `cirocco`, `visteon`). `auto` detects Visteon and falls back to `cirocco`. |
| `safe_area_full` | *(commented: `200,130,600,346`)* | Optional `x,y,w,h` override (`800×480` source) for *Navigation / Full* `safeArea`. Defaults shown are Cirocco's. |
| `safe_area_personal` | *(commented: `140,100,520,312`)* | Optional `x,y,w,h` override (`800×480` source) for *Personal* `safeArea`. Defaults shown are Cirocco's. |
| `safe_area_popup` | *(commented: `204,150,392,255`)* | Optional `x,y,w,h` override (`800×480` source) for *Popup* `safeArea`. Defaults shown are Cirocco's. |
| `carplay_cluster_url` | `maps:/car/instrumentcluster/map?showETA=$auto&showSpeedLimit=user&showCompass=user` | CarPlay URL in *Navigation* (full) view when `tbt_enabled=1`. Path: `maps:/car/instrumentcluster` (map + maneuvers) or `maps:/car/instrumentcluster/map` (map only). Options: `showETA=$auto\|yes\|no\|user` (`$auto` = `no` on Cirocco, `yes` on Visteon), `showSpeedLimit=yes\|no\|user`, `showCompass=yes\|no\|user`, `maneuverLayout=rightAligned\|leftAligned\|topAligned`. |
| `carplay_cluster_url_notbt` | `maps:/car/instrumentcluster?showETA=$auto&showSpeedLimit=user&showCompass=user&maneuverLayout=rightAligned` | CarPlay URL in *Navigation* (full) view when `tbt_enabled=0`. Uses the same path and options as `carplay_cluster_url`. |
| `carplay_personal_cluster_url` | `maps:/car/instrumentcluster/map?showETA=no&showSpeedLimit=no&showCompass=no` | CarPlay URL for *Personal* and *Popup* (reduced) cluster views. |
| `tbt_enabled` | `auto` | Applies only to *Navigation / Full* (`auto` = `0` on Cirocco, `1` on Visteon; `1` = native TBT maneuvers; `0` = switch to `carplay_cluster_url_notbt`). *Personal*, *Popup*, and *Driving / Dials* always keep native TBT enabled. |
| `tbt_eta_enabled` | `1` | `1` = show ETA and remaining distance on the cluster (stays active even when `tbt_enabled=0`). |
| `tbt_min_interval_ms` | `200` | Minimum interval in ms between Turn-by-Turn updates sent to the cluster. |

### Support

If this mod is useful to you, you can support the project on Ko-fi: **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.

---

## Français

> ☕ **Soutenir le projet :** [M'offrir un café sur Ko-fi](https://ko-fi.com/smeukinou)

**Better i-Cockpit CarPlay** ajoute le **CarPlay double écran** et le **Turn-by-Turn (TBT) natif** sur **Continental NAC Wave 4** (à utiliser idéalement avec [`extended_carplay`](../extended_carplay/README.md) pour le plein écran `1920×720`). L'iPhone envoie un second flux CarPlay dédié vers le **combiné i-Cockpit** tout en gardant CarPlay sur l'écran central.

- **Pipeline matériel :** le double décodage H.264 tourne sur deux instances matérielles du VPU i.MX6 (`libvpu.so.4`), avec déchiffrement temps réel (`AES-128-CTR` / `ChaCha20-Poly1305`) et rendu zero-copy DMA → Vivante GLES2 (`glTexDirectVIVMap`) vers `/dev/fb2`. Aucun décodage CPU.
- **Fluidité :** jusqu'à 60 FPS sur l'écran central et jusqu'à 60 FPS (configurable) sur le combiné.
- **Suit les vues i-Cockpit :** s'adapte aux vues *Navigation / Full*, *Personnel*, *Popup* et *Conduite / Cadrans*, gère les `viewAreas` / `safeArea` autour des compteurs et masque le flux du combiné (`hideUI`) en vue *Cadrans* hors manœuvre imminente (`<= 200 m`) pour conserver la vue 3D d'origine.
- **Turn-by-Turn (TBT) natif :** pont iAP2 `RouteGuidance` vers `ExportController` (`InfoNavMsg`, `NavNomRueMsg`, `NavZoomMsg`) pour afficher flèches, distances, noms de rues, popups, ETA et distance restante dans le combiné.
- **Aucun binaire stock modifié sur disque :** hooks chargés en mémoire, vérification preflight avant déploiement et rollback complet.

### Historique

- **29/12/2026 :**
  - Détection du firmware `44.06.44.22_NAC-r0`, `mediahook.c` multi-firmwares (`ExportController`, `ExportProtocol`, `libMediaAppLogic.so`) et archive `.prod` dédiée `44.06`.
  - Support des combinés Visteon et détection automatique (`cluster_profile=auto`, calibration plein écran `800×480`, `155×87 mm`).
  - Ajout de `tbt_enabled`, `tbt_eta_enabled`, `carplay_cluster_url_notbt` et des surcharges `safe_area_*` dans `/etc/better_icockpit_cp.conf` (appliqués au rebranchement de l'iPhone sans redémarrage).
  - Amélioration du guidage Turn-by-Turn (noms de rues préfixés par le numéro de route, flèches plus précises, effacement à l'arrivée, masquage auto en vue *Cadrans*, tactile haute précision).

### Captures d'écran

Photos prises dans un vrai NAC Wave 4 (combiné i-Cockpit Cirocco) :

![Better i-Cockpit CarPlay vue Navigation dans un vrai NAC Wave 4](../screenshots/better-icockpit-cp-gmap2.jpg)

![Better i-Cockpit CarPlay vue Personnel dans un vrai NAC Wave 4](../screenshots/better-icockpit-cp-gmap1.jpg)

![Better i-Cockpit CarPlay vue Popup dans un vrai NAC Wave 4](../screenshots/better-icockpit-cp-gmap-popup.jpg)

- [screenshots/better-icockpit-cp-gmap2.jpg](../screenshots/better-icockpit-cp-gmap2.jpg) — vue *Navigation* (plein écran) sur le combiné avec carte CarPlay, flèche Turn-by-Turn native, nom de rue et ETA.
- [screenshots/better-icockpit-cp-gmap1.jpg](../screenshots/better-icockpit-cp-gmap1.jpg) — vue *Personnel* avec carte CarPlay dans le cadran droit et manœuvre Turn-by-Turn native.
- [screenshots/better-icockpit-cp-gmap-popup.jpg](../screenshots/better-icockpit-cp-gmap-popup.jpg) — vue *Popup* avec carte CarPlay et manœuvre Turn-by-Turn native aux côtés de la vue conduite 3D.
- Voir la [galerie de captures](../screenshots/).

### Ce qui change dans la voiture

- CarPlay double écran (`MainScreen` + `AltScreen`) : écran central avec tactile haute précision (en `1920×720` avec `extended_carplay`) et second flux indépendant sur `/dev/fb2` / LVDS2.
- Le changement de vue au volant (*Navigation*, *Personnel*, *Popup*, *Conduite / Cadrans*) adapte immédiatement le cadrage et la `safeArea` du combiné.
- Flèches de manœuvre, distances, noms de rues, popups, ETA et métadonnées média / pochettes s'affichent nativement sur le combiné.
- Les URLs CarPlay (`showETA`, `showSpeedLimit`, `showCompass`, `maneuverLayout`) sont réglables dans `/etc/better_icockpit_cp.conf` et s'appliquent au rebranchement de l'iPhone.
- Les caméras de stationnement et de recul gardent toujours la priorité sur le combiné.

### À savoir

- Vérifié sur les firmwares **`44.07.33.32_NAC-r0`** et **`44.06.44.22_NAC-r0`**. Lancez la vérification de compatibilité avant l'installation.
- Requiert [`extended_carplay`](../extended_carplay/README.md) (vérifié via l'empreinte de `libCarPlayHMILib.so.1.0.0` dans `00_preflight_check.sh`). La sortie LVDS2 du combiné doit aussi être active (`ERG_OVIP_DBZ_BTEL_ATT_DG_ECRAN_SECOND_000`).
- Compatible avec les combinés **Cirocco** (`210×116 mm`) et **Visteon** (`155×87 mm`, plein écran `800×480` 1:1) avec `cluster_profile=auto` (ou forçage manuel `cirocco` / `visteon`).
- Testé avec un adaptateur sans fil **Carlinkit 5.0 "2air"** (firmware **`2025.12.29.1746`**). Le mode **High Speed** doit être activé dans les réglages de l'adaptateur pour assurer la fluidité du double flux.
- Réversible : aucune bibliothèque sur `/usr` n'est modifiée sur disque.

### Installation

> [!IMPORTANT]
> Votre NAC Wave 4 doit déjà être rooté avec un accès SSH/SFTP. Le premier script vérifie que le firmware est bien `44.07.33.32_NAC-r0` ou `44.06.44.22_NAC-r0` avant toute modification.
>
> **Vous préférez un outil guidé ?** Vous pouvez également utiliser **[OpenMyNacWider](https://github.com/smeukinou/OpenMyNacWider)** pour l'installation au lieu des commandes SSH manuelles ci-dessous.

#### 1. Copier `better_icockpit_cp` sur le NAC (SCP/SFTP)

1. Téléchargez le ZIP depuis GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) puis décompressez-le, ou clonez avec `git clone https://github.com/smeukinou/AugmentedNacWave4.git`. Gardez `better_icockpit_cp` et son sous-dossier `scripts` ensemble.
2. Ouvrez [WinSCP](https://winscp.net/) (Windows), ou FileZilla / `scp` sous macOS ou Linux.
3. Connectez-vous avec :
   - Protocole : `SCP` (ou `SFTP`)
   - Hôte : l'IP de votre NAC (normalement `192.168.4.2`)
   - Port : `22`
   - Utilisateur : `root`
   - Mot de passe : le mot de passe root de votre NAC
4. Copiez le dossier `better_icockpit_cp` dans `/tmp` sur le NAC pour obtenir `/tmp/better_icockpit_cp/scripts/`.
   - Équivalent en ligne de commande : `scp -r better_icockpit_cp root@192.168.4.2:/tmp/`

#### 2. Ouvrir un terminal sur le NAC

Dans WinSCP, utilisez **Commandes → Ouvrir un terminal** (`Ctrl+T`), ou connectez-vous en SSH sur `root@192.168.4.2`.

#### 3. Exécuter les scripts d'installation dans l'ordre

```sh
cd /tmp/better_icockpit_cp/scripts
chmod +x *
```

(Aucun script de sauvegarde séparé n'est nécessaire car aucun binaire du firmware n'est patché sur disque.)

1. Vérification de compatibilité (lecture seule) :
   ```sh
   ./00_preflight_check.sh
   ```
   Ne continuez que si la vérification réussit.
2. Installation du démon, des hooks, de `/etc/better_icockpit_cp.conf` et du service systemd :
   ```sh
   ./02_apply_better_icockpit_cp.sh
   ```
3. Redémarrer le NAC :
   ```sh
   reboot
   ```

Après le redémarrage, branchez un iPhone (ou un Carlinkit 5.0 "2air" avec **High Speed** activé) et lancez CarPlay. Vérifiez que les deux écrans fonctionnent, que le changement de vue au volant met à jour le combiné et que les manœuvres Turn-by-Turn / ETA s'affichent en guidage. Journaux dans `/tmp/better_icockpit_cp.log` (exportables via `./03_diag_snapshot.sh`).

> [!NOTE]
> `/tmp` est vidé au redémarrage, mais `02_apply_better_icockpit_cp.sh` copie automatiquement `99_rollback.sh` dans `/Data/mnt-wt/better_icockpit_cp_backup/99_rollback.sh`.

#### Rollback

```sh
sh /Data/mnt-wt/better_icockpit_cp_backup/99_rollback.sh
reboot
```

Le script supprime tous les fichiers, services et drop-ins systemd du module, puis régénère les fichiers d'origine `/etc/windowmanager.conf` et `/etc/wayland/compositor.conf` des firmwares `44.07.33.32_NAC-r0` / `44.06.44.22_NAC-r0`.

### Configuration (`/etc/better_icockpit_cp.conf`)

Les modifications de `carplay_cluster_url`, `carplay_cluster_url_notbt`, `carplay_personal_cluster_url`, `safe_area_*`, `tbt_enabled` et `tbt_eta_enabled` s'appliquent au simple rebranchement de l'iPhone (sans reboot). Les autres paramètres nécessitent `systemctl restart better-icockpit-cp.service` ou un reboot.

| Paramètre | Défaut | Description |
|---|---|---|
| `log_level` | `2` | Verbosité des journaux : `0` = ERROR, `1` = WARN, `2` = INFO, `3` = DEBUG. |
| `log_max_kb` | `512` | Taille max en Ko (minimum `16`) avant rotation `.1` (`/tmp/better_icockpit_cp.log`, `/tmp/better_icockpit_hook.log`, `/tmp/better_icockpit_navhook.log`). |
| `cluster_max_fps` | `30` | Fréquence max déclarée à CarPlay pour le flux du combiné (`10`–`60` FPS). |
| `cluster_hide_when_inactive` | `1` | `1` = masque le second écran CarPlay en vue *Conduite / Cadrans* hors manœuvre à `<= 200 m` ; `0` = toujours actif. |
| `carplay_hifi_touch` | `1` | `1` = tactile haute précision sur l'écran central ; `0` = mode tactile d'origine. |
| `cluster_profile` | `auto` | Profil de géométrie (`auto`, `cirocco`, `visteon`). `auto` détecte Visteon et retombe sur `cirocco`. |
| `safe_area_full` | *(commenté : `200,130,600,346`)* | Surcharge optionnelle (`x,y,w,h` en repère `800×480`) de la `safeArea` en vue *Navigation / Full*. Défauts Cirocco indiqués. |
| `safe_area_personal` | *(commenté : `140,100,520,312`)* | Surcharge optionnelle (`x,y,w,h` en repère `800×480`) de la `safeArea` en vue *Personnel*. Défauts Cirocco indiqués. |
| `safe_area_popup` | *(commenté : `204,150,392,255`)* | Surcharge optionnelle (`x,y,w,h` en repère `800×480`) de la `safeArea` en vue *Popup*. Défauts Cirocco indiqués. |
| `carplay_cluster_url` | `maps:/car/instrumentcluster/map?showETA=$auto&showSpeedLimit=user&showCompass=user` | URL CarPlay en vue *Navigation* (plein écran) quand `tbt_enabled=1`. Chemin : `maps:/car/instrumentcluster` (carte + manœuvres) ou `maps:/car/instrumentcluster/map` (carte seule). Paramètres : `showETA=$auto\|yes\|no\|user` (`$auto` = `no` sur Cirocco, `yes` sur Visteon), `showSpeedLimit=yes\|no\|user`, `showCompass=yes\|no\|user`, `maneuverLayout=rightAligned\|leftAligned\|topAligned`. |
| `carplay_cluster_url_notbt` | `maps:/car/instrumentcluster?showETA=$auto&showSpeedLimit=user&showCompass=user&maneuverLayout=rightAligned` | URL CarPlay en vue *Navigation* (plein écran) quand `tbt_enabled=0`. Mêmes chemins et paramètres que `carplay_cluster_url`. |
| `carplay_personal_cluster_url` | `maps:/car/instrumentcluster/map?showETA=no&showSpeedLimit=no&showCompass=no` | URL CarPlay pour les vues *Personnel* et *Popup* (fenêtre réduite). |
| `tbt_enabled` | `auto` | Ne concerne que la vue *Navigation / Full* (`auto` = `0` sur Cirocco, `1` sur Visteon ; `1` = TBT natif actif ; `0` = bascule sur `carplay_cluster_url_notbt`). Les autres vues (*Personnel*, *Popup*, *Conduite / Cadrans*) gardent toujours le TBT natif actif. |
| `tbt_eta_enabled` | `1` | `1` = affiche l'ETA et la distance restante sur le combiné (actif même si `tbt_enabled=0`). |
| `tbt_min_interval_ms` | `200` | Intervalle minimum en ms entre deux rafraîchissements Turn-by-Turn. |

### Soutien

Si ce mod vous est utile, vous pouvez soutenir le projet sur Ko-fi : **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.
