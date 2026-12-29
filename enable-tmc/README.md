# Enable Pay-TMC — Re-enable Pay-TMC on NAC Wave 4

> **English** · [Français](#français)

## English

> ☕ **Support the project:** [Buy me a coffee on Ko-fi](https://ko-fi.com/smeukinou)

**Enable Pay-TMC** restores **Pay-TMC traffic information** on a **Continental NAC Wave 4** after every boot. At stock, the unit disables the traffic data file on startup, leaving Pay-TMC unavailable. This module removes that startup disablement and restores the data file so navigation can use it.

No extra background process is added. Navigation, radio, phone, cameras, and climate controls stay unchanged, and a rollback script restores the original state.

### Changelog

- **2026-12-29:** added automatic profile detection for `44.06.44.22_NAC-r0` alongside `44.07.33.32_NAC-r0`, plus persistent `99_rollback.sh` backup in `/Data/mnt-wt/enable_tmc_backup/`.
- **2026-12-14:** initial release.

### Notes

- Traffic display depends on active FM Pay-TMC transmitters in your area and on traffic source priority (for example when TomTom HD Traffic is connected).
- Verified on firmwares **`44.07.33.32_NAC-r0`** and **`44.06.44.22_NAC-r0`**. Run the preflight check before installing.
- Screenshot: none yet — see [screenshots/](../screenshots/).

### Installation

> [!IMPORTANT]
> Your NAC Wave 4 must already be rooted with SSH/SFTP access. The first script verifies firmware `44.07.33.32_NAC-r0` or `44.06.44.22_NAC-r0` before changing anything.
>
> **Prefer a guided tool?** You can also install this mod using **[OpenMyNacWider](https://github.com/smeukinou/OpenMyNacWider)** instead of running the manual SSH commands below.

#### 1. Copy `enable-tmc` to the NAC (SCP/SFTP)

1. Download the ZIP from GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) and extract it, or clone with `git clone https://github.com/smeukinou/AugmentedNacWave4.git`. Keep `enable-tmc` and its `scripts` subfolder together.
2. Open [WinSCP](https://winscp.net/) (Windows), or FileZilla / `scp` on macOS or Linux.
3. Connect with:
   - File protocol: `SCP` (or `SFTP`)
   - Host name: your NAC IP (usually `192.168.4.2`)
   - Port: `22`
   - User: `root`
   - Password: your NAC root password
4. Copy the `enable-tmc` folder into `/tmp` on the NAC so you have `/tmp/enable-tmc/scripts/`.
   - CLI equivalent: `scp -r enable-tmc root@192.168.4.2:/tmp/`

#### 2. Open a terminal on the NAC

In WinSCP, use **Commands → Open Terminal** (`Ctrl+T`), or SSH into `root@192.168.4.2`.

#### 3. Run the installation scripts in order

```sh
cd /tmp/enable-tmc/scripts
chmod +x *
```

1. Compatibility check (read-only):
   ```sh
   ./00_preflight_check.sh
   ```
   Continue only if the last line is `PREFLIGHT OK`.
2. Backup (saved to `/Data/mnt-wt/enable_tmc_backup`):
   ```sh
   ./01_backup.sh
   ```
3. Install:
   ```sh
   ./02_apply_enable_tmc.sh
   ```
   Wait for `Patch Pay-TMC appliqué avec succès` and the expected SHA-256 value.
4. Reboot the NAC:
   ```sh
   reboot
   ```

> [!NOTE]
> `/tmp` is cleared on reboot. To roll back later, copy `enable-tmc` to `/tmp` again first; the backup stays in `/Data/mnt-wt/enable_tmc_backup`.

#### Rollback

```sh
cd /tmp/enable-tmc/scripts
chmod +x *
./99_rollback.sh
reboot
```

### Documentation

- [ARCHITECTURE.md](ARCHITECTURE.md) — technical details (French).

### Support

If this mod is useful to you, you can support the project on Ko-fi: **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.

---

## Français

> ☕ **Soutenir le projet :** [M'offrir un café sur Ko-fi](https://ko-fi.com/smeukinou)

**Enable Pay-TMC** réactive l'**information trafic Pay-TMC** sur un **Continental NAC Wave 4** après chaque démarrage. À l'origine, le système désactive le fichier de données trafic au boot. Ce module supprime cette désactivation et restaure le fichier pour que la navigation l'utilise normalement.

Aucun processus supplémentaire ne tourne en arrière-plan. La navigation, la radio, le téléphone, les caméras et la climatisation restent inchangés, et le rollback remet le système à l'état d'origine.

### Historique

- **29/12/2026 :** détection automatique du profil `44.06.44.22_NAC-r0` en plus de `44.07.33.32_NAC-r0`, et copie persistante de `99_rollback.sh` dans `/Data/mnt-wt/enable_tmc_backup/`.
- **14/12/2026 :** première version.

### À savoir

- L'affichage effectif dépend de la présence d'émetteurs Pay-TMC FM actifs dans votre zone et de la priorité du service trafic (par exemple lorsque TomTom HD Traffic est connecté).
- Vérifié sur les firmwares **`44.07.33.32_NAC-r0`** et **`44.06.44.22_NAC-r0`**. Lancez la vérification de compatibilité avant l'installation.
- Capture d'écran : aucune pour l'instant — voir [screenshots/](../screenshots/).

### Installation

> [!IMPORTANT]
> Votre NAC Wave 4 doit déjà être rooté avec un accès SSH/SFTP. Le premier script vérifie que le firmware est bien `44.07.33.32_NAC-r0` ou `44.06.44.22_NAC-r0` avant toute modification.
>
> **Vous préférez un outil guidé ?** Vous pouvez également utiliser **[OpenMyNacWider](https://github.com/smeukinou/OpenMyNacWider)** pour l'installation au lieu des commandes SSH manuelles ci-dessous.

#### 1. Copier `enable-tmc` sur le NAC (SCP/SFTP)

1. Téléchargez le ZIP depuis GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) puis décompressez-le, ou clonez avec `git clone https://github.com/smeukinou/AugmentedNacWave4.git`. Gardez `enable-tmc` et son sous-dossier `scripts` ensemble.
2. Ouvrez [WinSCP](https://winscp.net/) (Windows), ou FileZilla / `scp` sous macOS ou Linux.
3. Connectez-vous avec :
   - Protocole : `SCP` (ou `SFTP`)
   - Hôte : l'IP de votre NAC (normalement `192.168.4.2`)
   - Port : `22`
   - Utilisateur : `root`
   - Mot de passe : le mot de passe root de votre NAC
4. Copiez le dossier `enable-tmc` dans `/tmp` sur le NAC pour obtenir `/tmp/enable-tmc/scripts/`.
   - Équivalent en ligne de commande : `scp -r enable-tmc root@192.168.4.2:/tmp/`

#### 2. Ouvrir un terminal sur le NAC

Dans WinSCP, utilisez **Commandes → Ouvrir un terminal** (`Ctrl+T`), ou connectez-vous en SSH sur `root@192.168.4.2`.

#### 3. Exécuter les scripts d'installation dans l'ordre

```sh
cd /tmp/enable-tmc/scripts
chmod +x *
```

1. Vérification de compatibilité (lecture seule) :
   ```sh
   ./00_preflight_check.sh
   ```
   Ne continuez que si la dernière ligne affiche `PREFLIGHT OK`.
2. Sauvegarde (enregistrée dans `/Data/mnt-wt/enable_tmc_backup`) :
   ```sh
   ./01_backup.sh
   ```
3. Installation :
   ```sh
   ./02_apply_enable_tmc.sh
   ```
   Attendez `Patch Pay-TMC appliqué avec succès` et la valeur SHA-256 attendue.
4. Redémarrer le NAC :
   ```sh
   reboot
   ```

> [!NOTE]
> `/tmp` est vidé au redémarrage. Pour un rollback ultérieur, recopiez d'abord `enable-tmc` dans `/tmp` ; la sauvegarde reste dans `/Data/mnt-wt/enable_tmc_backup`.

#### Rollback

```sh
cd /tmp/enable-tmc/scripts
chmod +x *
./99_rollback.sh
reboot
```

### Documentation

- [ARCHITECTURE.md](ARCHITECTURE.md) — détails techniques (en français).

### Soutien

Si ce mod vous est utile, vous pouvez soutenir le projet sur Ko-fi : **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.
