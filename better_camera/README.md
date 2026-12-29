# Better Camera — Enhanced VisioPark 1 & VisioPark 2

> **English** · [Français](#français)

## English

> ☕ **Support the project:** [Buy me a coffee on Ko-fi](https://ko-fi.com/smeukinou)

**Better Camera** improves the reversing and parking camera image on **VisioPark 1 and VisioPark 2** units running **Continental NAC Wave 4**. It boosts contrast, vibrance, and black levels, cleans up interlacing, and unlocks fullscreen display on wide screens.

The original system files stay intact: the module checks firmware compatibility first, keeps a backup, and can be rolled back without rebooting the NAC. Its default fast mode uses less GPU power than earlier enhanced modes to hold 30 FPS, and factory menus, parking sensors, and driving functions keep working as usual.

![Better Camera split comparison in a real NAC Wave 4](../screenshots/better_camera.jpg)

### Changelog

- **2026-12-29:** added `44.06.44.22_NAC-r0` firmware detection and a `44.06` variant of `DRIVE_0158SkinLogic.qml` (without 44.07-only `gsrv2Presence` properties).
- **2026-12-26:** removed black bars during active Park Assist maneuvers (`DRIVE_0166`, `DRIVE_0167`, `DRIVE_3644`, `DRIVE_3783`), hid climate sidebars in Park Assist mode, and aligned the 360° panel and guidance overlays in `1920×720` (`fullscreen=2` & `fullscreen=1`).
- **2026-12-23:** raised VisioPark 2 fullscreen rendering from 15–20 FPS to 30 FPS with sharpening (`shader=sharp`, `rcas=70`) and color grading enabled; set new defaults (`fullscreen=2`, `shader=sharp`, `rcas=70`, `light_360=1`) and added `fullscreen=2`, `light_360`, and `rcas_taps` (`2` or `3`).
- **2026-12-22:** added wide-display fullscreen for VisioPark 1 & 2 (hides both climate sidebars with no cropping and keeps the 360° panel and trajectory lines aligned at 30 FPS), double-click Car piano key to open the front camera on VisioPark 2 (`double_click_camera=1`), fixed VisioPark 1 color artifacts on 360° and zoomed views, and updated defaults.

### Adjustable settings

- Picture mode: fast high-quality, sharp, detail-focused, or stock rendering.
- Sharpness: adaptive RCAS sharpening, or off for a softer look.
- Contrast, vibrance, and black level: tunable to taste.
- Denoising and range expansion: optional edge-preserving denoise and limited-range correction.
- Deinterlacing: several levels to clean up moving lines and comb artifacts.
- Side-by-side split view: compare the stock feed and the enhanced image live.
- VisioPark 1: higher-resolution view and 360° view kept active at standstill.
- VisioPark 2: improved external camera feed rendering.

### Screenshots

Live split comparison in a NAC Wave 4 (the yellow line separates the stock feed on the left from the enhanced image on the right):

![Better Camera split view in a real NAC Wave 4](../screenshots/better_camera.jpg)

Fullscreen mode on a wide display (climate sidebars hidden, 360° panel on the right):

![Better Camera fullscreen view in a real NAC Wave 4](../screenshots/better_camera2.png)

- [screenshots/better_camera.jpg](../screenshots/better_camera.jpg)
- [screenshots/better_camera2.png](../screenshots/better_camera2.png)
- See the [screenshots gallery](../screenshots/) and comparison boards in [`examples/`](examples/):
  - [vp1_comparison_grid.png](examples/vp1_comparison_grid.png)
  - [vp2_comparison_grid.png](examples/vp2_comparison_grid.png)
  - [vp2_grading_comparison.png](examples/vp2_grading_comparison.png)
  - [vp2_split_preview.png](examples/vp2_split_preview.png)

### Notes

- Verified on firmwares **`44.07.33.32_NAC-r0`** and **`44.06.44.22_NAC-r0`**. Run the preflight check before installing.
- Designed for VisioPark 1/2 parking camera systems; independent of single-camera tools.
- No stock system file is overwritten. Rollback restores the original camera immediately without a full reboot.

### Installation and Configuration

> [!IMPORTANT]
> Your NAC Wave 4 must already be rooted with SSH/SFTP access. The first script verifies that the firmware is `44.07.33.32_NAC-r0` or `44.06.44.22_NAC-r0` before changing anything.
>
> **Prefer a guided tool?** You can also install this mod using **[OpenMyNacWider](https://github.com/smeukinou/OpenMyNacWider)** instead of running the manual SSH commands below.

#### 1. Copy `better_camera` to the NAC (SCP/SFTP)

1. Download the ZIP from GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) and extract it, or clone with `git clone https://github.com/smeukinou/AugmentedNacWave4.git`. Keep `better_camera` and its `scripts` subfolder together.
2. Open [WinSCP](https://winscp.net/) (Windows), or FileZilla / `scp` on macOS or Linux.
3. Connect with:
   - File protocol: `SCP` (or `SFTP`)
   - Host name: your NAC IP (usually `192.168.4.2`)
   - Port: `22`
   - User: `root`
   - Password: your NAC root password
4. Copy the `better_camera` folder into `/tmp` on the NAC so you have `/tmp/better_camera/scripts/`.
   - CLI equivalent: `scp -r better_camera root@192.168.4.2:/tmp/`

#### 2. Open a terminal on the NAC

In WinSCP, use **Commands → Open Terminal** (`Ctrl+T`), or SSH into `root@192.168.4.2`.

#### 3. Run the installation scripts in order

```sh
cd /tmp/better_camera/scripts
chmod +x *
```

1. Compatibility check (read-only):
   ```sh
   ./00_preflight_check.sh
   ```
   Continue only if the last line is `PREFLIGHT OK`.
2. Backup (saved to `/Data/mnt-wt/better_camera_backup`):
   ```sh
   ./01_backup.sh
   ```
3. Install and restart the parking camera service (no reboot needed):
   ```sh
   ./02_apply_better_camera.sh
   ```
   Wait for `Better Camera installé avec succès`.

Engage reverse or the parking camera to check the image. You can also check the log:

```sh
cat /tmp/better_camera.log
```

#### 4. Configuration (optional)

Settings live in `/etc/better_camera.conf`. Edit the values below and paste the block into the terminal to apply them and restart the camera service:

```sh
mount -o remount,rw /
cat > /etc/better_camera.conf <<'EOF'
hires=1
hires_zoom=0
scale=1.6
shader=sharp
rcas=70
rcas_taps=3
contrast=90
vibrance=85
black=12
denoise=0
range=limited
split=0
deinterlace=low
keep_360=1
light_360=1
fullscreen=2
double_click_camera=1
double_click_ms=600
trace=0
EOF
sync
mount -o remount,ro /
systemctl restart ovip-parking-aid.service
```

Every setting and recommended profile is documented in [USER_GUIDE.md](USER_GUIDE.md) (French). Set `trace=0` when you no longer need `/tmp/better_camera.log`.

#### Rollback

`01_backup.sh` stores a persistent copy of `99_rollback.sh` in `/Data/mnt-wt/better_camera_backup/`, so you can roll back even after `/tmp` is cleared:

```sh
sh /Data/mnt-wt/better_camera_backup/99_rollback.sh
reboot
```

### Documentation

- [USER_GUIDE.md](USER_GUIDE.md) — picture settings and recommended profiles (French).
- [ARCHITECTURE.md](ARCHITECTURE.md) — technical details (French).

### Support

If this mod is useful to you, you can support the project on Ko-fi: **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.

---

## Français

> ☕ **Soutenir le projet :** [M'offrir un café sur Ko-fi](https://ko-fi.com/smeukinou)

**Better Camera** améliore l'image des caméras de recul et de stationnement **VisioPark 1 et VisioPark 2** sur **Continental NAC Wave 4**. Le module renforce le contraste, la vibrance et les noirs, réduit les artefacts d'entrelacement et active le plein écran sur dalle large.

Les fichiers système d'origine restent intacts : le module vérifie la compatibilité avant d'installer, conserve une sauvegarde et peut être retiré sans redémarrer tout le NAC. Le mode rapide par défaut consomme moins de ressources GPU que les modes précédents pour tenir 30 FPS, et les menus, radars et aides à la conduite restent inchangés.

![Comparaison Better Camera dans un vrai NAC Wave 4](../screenshots/better_camera.jpg)

### Historique

- **29/12/2026 :** détection automatique du firmware `44.06.44.22_NAC-r0` et variante `44.06` de `DRIVE_0158SkinLogic.qml` (sans les propriétés spécifiques à la `44.07`).
- **26/12/2026 :** suppression des bandes noires pendant les manœuvres Park Assist (`DRIVE_0166`, `DRIVE_0167`, `DRIVE_3644`, `DRIVE_3783`), masquage des bandeaux de climatisation en mode Park Assist et alignement du panneau 360° et des aides en `1920×720` (`fullscreen=2` et `fullscreen=1`).
- **23/12/2026 :** passage de 15–20 FPS à 30 FPS constants en plein écran sur VisioPark 2 avec netteté (`shader=sharp`, `rcas=70`) et colorimétrie activées ; nouveaux réglages par défaut (`fullscreen=2`, `shader=sharp`, `rcas=70`, `light_360=1`) et options `fullscreen=2`, `light_360` et `rcas_taps` (`2` ou `3`).
- **22/12/2026 :** plein écran sur dalle large pour VisioPark 1 et 2 (masquage des deux bandeaux de climatisation sans rognage, panneau 360° et lignes de trajectoire alignés à 30 FPS), double-clic sur la touche piano Voiture pour ouvrir la caméra avant sur VisioPark 2 (`double_click_camera=1`), correction des défauts de couleurs VisioPark 1 sur les vues 360° et zoomée.

### Réglages disponibles

- Mode d'image : rapide haute qualité, net, orienté détails, ou rendu d'origine.
- Netteté : RCAS adaptatif, ou désactivé pour une image plus douce.
- Contraste, vibrance et niveau de noir : ajustables selon vos préférences.
- Débruitage et extension de plage : débruitage adaptatif optionnel et correction de plage limitée.
- Désentrelacement : plusieurs niveaux pour atténuer les effets de peigne sur les lignes en mouvement.
- Comparaison côte à côte : affiche l'image d'origine et l'image traitée en direct.
- VisioPark 1 : vue en meilleure résolution et vue 360° maintenue active à l'arrêt.
- VisioPark 2 : meilleur rendu du flux de la caméra externe.

### Captures d'écran

Comparaison en direct en mode split (la ligne verticale jaune sépare le flux d'origine à gauche du rendu amélioré à droite) :

![Comparaison Better Camera dans un vrai NAC Wave 4](../screenshots/better_camera.jpg)

Mode plein écran sur dalle large (bandeaux de climatisation masqués, panneau 360° à droite) :

![Better Camera plein écran dans un vrai NAC Wave 4](../screenshots/better_camera2.png)

- [screenshots/better_camera.jpg](../screenshots/better_camera.jpg)
- [screenshots/better_camera2.png](../screenshots/better_camera2.png)
- Voir la [galerie de captures](../screenshots/) et les planches comparatives dans [`examples/`](examples/) :
  - [vp1_comparison_grid.png](examples/vp1_comparison_grid.png)
  - [vp2_comparison_grid.png](examples/vp2_comparison_grid.png)
  - [vp2_grading_comparison.png](examples/vp2_grading_comparison.png)
  - [vp2_split_preview.png](examples/vp2_split_preview.png)

### À savoir

- Vérifié sur les firmwares **`44.07.33.32_NAC-r0`** et **`44.06.44.22_NAC-r0`**. Lancez la vérification de compatibilité avant l'installation.
- Prévu pour les systèmes VisioPark 1/2 ; indépendant des outils pour caméra simple.
- Aucun fichier système d'origine n'est écrasé. Le rollback restaure le rendu d'origine immédiatement, sans redémarrage complet.

### Installation et configuration

> [!IMPORTANT]
> Votre NAC Wave 4 doit déjà être rooté avec un accès SSH/SFTP. Le premier script vérifie que le firmware est bien `44.07.33.32_NAC-r0` ou `44.06.44.22_NAC-r0` avant toute modification.
>
> **Vous préférez un outil guidé ?** Vous pouvez également utiliser **[OpenMyNacWider](https://github.com/smeukinou/OpenMyNacWider)** pour l'installation au lieu des commandes SSH manuelles ci-dessous.

#### 1. Copier `better_camera` sur le NAC (SCP/SFTP)

1. Téléchargez le ZIP depuis GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) puis décompressez-le, ou clonez avec `git clone https://github.com/smeukinou/AugmentedNacWave4.git`. Gardez `better_camera` et son sous-dossier `scripts` ensemble.
2. Ouvrez [WinSCP](https://winscp.net/) (Windows), ou FileZilla / `scp` sous macOS ou Linux.
3. Connectez-vous avec :
   - Protocole : `SCP` (ou `SFTP`)
   - Hôte : l'IP de votre NAC (normalement `192.168.4.2`)
   - Port : `22`
   - Utilisateur : `root`
   - Mot de passe : le mot de passe root de votre NAC
4. Copiez le dossier `better_camera` dans `/tmp` sur le NAC pour obtenir `/tmp/better_camera/scripts/`.
   - Équivalent en ligne de commande : `scp -r better_camera root@192.168.4.2:/tmp/`

#### 2. Ouvrir un terminal sur le NAC

Dans WinSCP, utilisez **Commandes → Ouvrir un terminal** (`Ctrl+T`), ou connectez-vous en SSH sur `root@192.168.4.2`.

#### 3. Exécuter les scripts d'installation dans l'ordre

```sh
cd /tmp/better_camera/scripts
chmod +x *
```

1. Vérification de compatibilité (lecture seule) :
   ```sh
   ./00_preflight_check.sh
   ```
   Ne continuez que si la dernière ligne affiche `PREFLIGHT OK`.
2. Sauvegarde (enregistrée dans `/Data/mnt-wt/better_camera_backup`) :
   ```sh
   ./01_backup.sh
   ```
3. Installation et redémarrage automatique du service caméra (sans reboot du NAC) :
   ```sh
   ./02_apply_better_camera.sh
   ```
   Attendez `Better Camera installé avec succès`.

Passez la marche arrière ou la caméra de stationnement pour vérifier l'image. Journal disponible dans :

```sh
cat /tmp/better_camera.log
```

#### 4. Configuration (facultative)

Les réglages se trouvent dans `/etc/better_camera.conf`. Ajustez les valeurs ci-dessous puis collez le bloc dans le terminal pour écrire le fichier et redémarrer le service caméra :

```sh
mount -o remount,rw /
cat > /etc/better_camera.conf <<'EOF'
hires=1
hires_zoom=0
scale=1.6
shader=sharp
rcas=70
rcas_taps=3
contrast=90
vibrance=85
black=12
denoise=0
range=limited
split=0
deinterlace=low
keep_360=1
light_360=1
fullscreen=2
double_click_camera=1
double_click_ms=600
trace=0
EOF
sync
mount -o remount,ro /
systemctl restart ovip-parking-aid.service
```

Chaque réglage et les profils recommandés sont détaillés dans [USER_GUIDE.md](USER_GUIDE.md). Mettez `trace=0` si vous n'avez plus besoin du journal `/tmp/better_camera.log`.

#### Rollback

`01_backup.sh` conserve une copie persistante de `99_rollback.sh` dans `/Data/mnt-wt/better_camera_backup/`, utilisable même après vidage de `/tmp` :

```sh
sh /Data/mnt-wt/better_camera_backup/99_rollback.sh
reboot
```

### Documentation

- [USER_GUIDE.md](USER_GUIDE.md) — guide des réglages et profils recommandés (en français).
- [ARCHITECTURE.md](ARCHITECTURE.md) — détails techniques (en français).

### Soutien

Si ce mod vous est utile, vous pouvez soutenir le projet sur Ko-fi : **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.
