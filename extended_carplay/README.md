# Extended CarPlay — Full-screen CarPlay on NAC Wave 4 (Peugeot 10" WHD)

> **English** · [Français](#français)

## English

> ☕ **Support the project:** [Buy me a coffee on Ko-fi](https://ko-fi.com/smeukinou)

**Extended CarPlay** hides the two climate sidebars while **Apple CarPlay** is displayed on a **Continental NAC Wave 4** 10" Wide-HD screen (`1920×720`), and remaps the physical *Phone* button to open the CarPlay home/dashboard instead of forcing the phone app.

CarPlay rendering stays native with no extra background service. The climate sidebars reappear as soon as you leave CarPlay (or press the physical *Climate* button / Peugeot icon), and a rollback script restores the stock layout.

![Extended CarPlay screenshot](../screenshots/extended_carplay.jpeg)

### Changelog

- **2026-12-29:** added support for firmware **`44.06.44.22_NAC-r0`** alongside `44.07.33.32_NAC-r0` and `42.03.33.42_NAC-r0`, plus persistent `99_rollback.sh` backup in `/Data/mnt-wt/extended_carplay_backup/`. Scripts detect the firmware profile automatically from system libraries.

### Screenshots & video

- [screenshots/extended_carplay.jpeg](../screenshots/extended_carplay.jpeg) — full-screen CarPlay on the 10" Wide-HD display.
- [screenshots/extended-carplay2.mov](../screenshots/extended-carplay2.mov) — demo video on the 10" Wide-HD display.

### Notes

- Verified on firmwares **`44.07.33.32_NAC-r0`**, **`44.06.44.22_NAC-r0`**, and **`42.03.33.42_NAC-r0`**. Run the preflight check before installing.
- Built for Peugeot 10" Wide-HD displays where CarPlay normally shows climate sidebars.
- HD navigation, parking cameras, Android Auto, and the browser are unaffected.

### Installation

> [!IMPORTANT]
> Your NAC Wave 4 must already be rooted with SSH/SFTP access. The first script verifies firmware `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0`, or `42.03.33.42_NAC-r0` before changing anything.
>
> **Prefer a guided tool?** You can also install this mod using **[OpenMyNacWider](https://github.com/smeukinou/OpenMyNacWider)** instead of running the manual SSH commands below.

#### 1. Copy `extended_carplay` to the NAC (SCP/SFTP)

1. Download the ZIP from GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) and extract it, or clone with `git clone https://github.com/smeukinou/AugmentedNacWave4.git`. Keep `extended_carplay` and its `scripts` subfolder together.
2. Open [WinSCP](https://winscp.net/) (Windows), or FileZilla / `scp` on macOS or Linux.
3. Connect with:
   - File protocol: `SCP` (or `SFTP`)
   - Host name: your NAC IP (usually `192.168.4.2`)
   - Port: `22`
   - User: `root`
   - Password: your NAC root password
4. Copy the `extended_carplay` folder into `/tmp` on the NAC so you have `/tmp/extended_carplay/scripts/`.
   - CLI equivalent: `scp -r extended_carplay root@192.168.4.2:/tmp/`

#### 2. Open a terminal on the NAC

In WinSCP, use **Commands → Open Terminal** (`Ctrl+T`), or SSH into `root@192.168.4.2`.

#### 3. Run the installation scripts in order

```sh
cd /tmp/extended_carplay/scripts
chmod +x *
```

1. Compatibility check (read-only):
   ```sh
   ./00_preflight_check.sh
   ```
   Continue only if the last line is `PREFLIGHT OK`.
2. Backup (saved to `/Data/mnt-wt/extended_carplay_backup`):
   ```sh
   ./01_backup.sh
   ```
3. Install:
   ```sh
   ./02_apply_extended_carplay.sh
   ```
   Wait for `Patchs appliqués avec succès` and the expected SHA-256 values.
4. Reboot the NAC:
   ```sh
   reboot
   ```

After rebooting, plug in an iPhone and open CarPlay to check that it fills the 10" screen, touch works on the left dock and right edge, the *Climate* key opens climate controls, and the *Phone* key opens the CarPlay dashboard.

> [!NOTE]
> `/tmp` is cleared on reboot. To roll back later, copy `extended_carplay` to `/tmp` again first; the backup stays in `/Data/mnt-wt/extended_carplay_backup`.

#### Rollback

```sh
cd /tmp/extended_carplay/scripts
chmod +x *
./99_rollback.sh
reboot
```

### Documentation

- [ARCHITECTURE.md](ARCHITECTURE.md) — technical details (French).
- [ICOCKPIT_CLUSTER_VIDEO.md](ICOCKPIT_CLUSTER_VIDEO.md) — notes on i-Cockpit cluster video behaviour (French).

### Support

If this mod is useful to you, you can support the project on Ko-fi: **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.

---

## Français

> ☕ **Soutenir le projet :** [M'offrir un café sur Ko-fi](https://ko-fi.com/smeukinou)

**Extended CarPlay** masque les deux bandeaux de climatisation pendant l'affichage d'**Apple CarPlay** sur les écrans **Continental NAC Wave 4** 10" Wide-HD (`1920×720`), et associe la touche physique *Téléphone* à la page principale / au tableau de bord CarPlay au lieu de forcer l'application téléphone.

L'affichage CarPlay reste natif sans service supplémentaire en arrière-plan. Les bandeaux de climatisation reviennent dès que vous quittez CarPlay (ou via la touche physique *Clim* / l'icône Peugeot), et un script de rollback restaure l'affichage d'origine.

![Capture Extended CarPlay](../screenshots/extended_carplay.jpeg)

### Historique

- **29/12/2026 :** support du firmware **`44.06.44.22_NAC-r0`** en plus des `44.07.33.32_NAC-r0` et `42.03.33.42_NAC-r0`, et copie persistante de `99_rollback.sh` dans `/Data/mnt-wt/extended_carplay_backup/`. Les scripts détectent automatiquement le profil firmware à partir des bibliothèques système.

### Capture d'écran et vidéo

- [screenshots/extended_carplay.jpeg](../screenshots/extended_carplay.jpeg) — CarPlay plein écran sur l'écran 10" Wide-HD.
- [screenshots/extended-carplay2.mov](../screenshots/extended-carplay2.mov) — vidéo de démonstration sur l'écran 10" Wide-HD.

### À savoir

- Vérifié sur les firmwares **`44.07.33.32_NAC-r0`**, **`44.06.44.22_NAC-r0`** et **`42.03.33.42_NAC-r0`**. Lancez la vérification de compatibilité avant l'installation.
- Conçu pour les écrans Peugeot 10" Wide-HD sur lesquels CarPlay laisse normalement visibles les bandeaux de climatisation.
- La navigation HD, les caméras de stationnement, Android Auto et le navigateur ne sont pas affectés.

### Installation

> [!IMPORTANT]
> Votre NAC Wave 4 doit déjà être rooté avec un accès SSH/SFTP. Le premier script vérifie que le firmware est `44.07.33.32_NAC-r0`, `44.06.44.22_NAC-r0` ou `42.03.33.42_NAC-r0` avant toute modification.
>
> **Vous préférez un outil guidé ?** Vous pouvez également utiliser **[OpenMyNacWider](https://github.com/smeukinou/OpenMyNacWider)** pour l'installation au lieu des commandes SSH manuelles ci-dessous.

#### 1. Copier `extended_carplay` sur le NAC (SCP/SFTP)

1. Téléchargez le ZIP depuis GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) puis décompressez-le, ou clonez avec `git clone https://github.com/smeukinou/AugmentedNacWave4.git`. Gardez `extended_carplay` et son sous-dossier `scripts` ensemble.
2. Ouvrez [WinSCP](https://winscp.net/) (Windows), ou FileZilla / `scp` sous macOS ou Linux.
3. Connectez-vous avec :
   - Protocole : `SCP` (ou `SFTP`)
   - Hôte : l'IP de votre NAC (normalement `192.168.4.2`)
   - Port : `22`
   - Utilisateur : `root`
   - Mot de passe : le mot de passe root de votre NAC
4. Copiez le dossier `extended_carplay` dans `/tmp` sur le NAC pour obtenir `/tmp/extended_carplay/scripts/`.
   - Équivalent en ligne de commande : `scp -r extended_carplay root@192.168.4.2:/tmp/`

#### 2. Ouvrir un terminal sur le NAC

Dans WinSCP, utilisez **Commandes → Ouvrir un terminal** (`Ctrl+T`), ou connectez-vous en SSH sur `root@192.168.4.2`.

#### 3. Exécuter les scripts d'installation dans l'ordre

```sh
cd /tmp/extended_carplay/scripts
chmod +x *
```

1. Vérification de compatibilité (lecture seule) :
   ```sh
   ./00_preflight_check.sh
   ```
   Ne continuez que si la dernière ligne affiche `PREFLIGHT OK`.
2. Sauvegarde (enregistrée dans `/Data/mnt-wt/extended_carplay_backup`) :
   ```sh
   ./01_backup.sh
   ```
3. Installation :
   ```sh
   ./02_apply_extended_carplay.sh
   ```
   Attendez `Patchs appliqués avec succès` et les valeurs SHA-256 attendues.
4. Redémarrer le NAC :
   ```sh
   reboot
   ```

Après le redémarrage, branchez un iPhone et ouvrez CarPlay pour vérifier le plein écran 10", le tactile sur le dock gauche et le bord droit, la touche *Clim* et la touche *Téléphone*.

> [!NOTE]
> `/tmp` est vidé au redémarrage. Pour un rollback ultérieur, recopiez d'abord `extended_carplay` dans `/tmp` ; la sauvegarde reste dans `/Data/mnt-wt/extended_carplay_backup`.

#### Rollback

```sh
cd /tmp/extended_carplay/scripts
chmod +x *
./99_rollback.sh
reboot
```

### Documentation

- [ARCHITECTURE.md](ARCHITECTURE.md) — détails techniques (en français).
- [ICOCKPIT_CLUSTER_VIDEO.md](ICOCKPIT_CLUSTER_VIDEO.md) — comportement vidéo du combiné i-Cockpit (en français).

### Soutien

Si ce mod vous est utile, vous pouvez soutenir le projet sur Ko-fi : **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.
