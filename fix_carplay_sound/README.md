# Fix CarPlay Sound — Siri & CarPlay guidance volume on NAC Wave 4

> **English** · [Français](#français)

## English

> ☕ **Support the project:** [Buy me a coffee on Ko-fi](https://ko-fi.com/smeukinou)

**Fix CarPlay Sound** raises the **Siri and CarPlay navigation voice volume** on **Continental NAC Wave 4** (`44.07.33.32_NAC-r0` and `44.06.44.22_NAC-r0`). At the same volume step, Siri and guidance prompts become audible without making CarPlay music louder or changing the car's built-in voice volume.

No background process is added: the module adjusts the existing audio gain configuration and includes a rollback script to restore the stock balance.

### Changelog

- **2026-12-29:** added automatic profile detection and offsets for `44.06.44.22_NAC-r0`, plus persistent `99_rollback.sh` backup in `/Data/mnt-wt/fix_carplay_sound_backup/`.
- **2026-12-14:** initial release.

### Volume changes

| Voice / sound | Before | After |
|---|---|---|
| Siri | Very quiet at mid volume | ~14.5 dB louder at the same volume setting |
| CarPlay navigation guidance | Quiet at mid volume | ~10 dB louder at the same volume setting |
| CarPlay music | Normal | Unchanged |
| Car's built-in voice | Normal | Unchanged |

### Notes

- Verified on firmwares **`44.07.33.32_NAC-r0`** and **`44.06.44.22_NAC-r0`**. Run the preflight check before installing.
- Takes effect after rebooting the NAC.
- Screenshot: none yet — see [screenshots/](../screenshots/).

### Installation

> [!IMPORTANT]
> Your NAC Wave 4 must already be rooted with SSH/SFTP access. The first script verifies firmware `44.07.33.32_NAC-r0` or `44.06.44.22_NAC-r0` before changing anything.
>
> **Prefer a guided tool?** You can also install this mod using **[OpenMyNacWider](https://github.com/smeukinou/OpenMyNacWider)** instead of running the manual SSH commands below.

#### 1. Copy `fix_carplay_sound` to the NAC (SCP/SFTP)

1. Download the ZIP from GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) and extract it, or clone with `git clone https://github.com/smeukinou/AugmentedNacWave4.git`. Keep `fix_carplay_sound` and its `scripts` subfolder together.
2. Open [WinSCP](https://winscp.net/) (Windows), or FileZilla / `scp` on macOS or Linux.
3. Connect with:
   - File protocol: `SCP` (or `SFTP`)
   - Host name: your NAC IP (usually `192.168.4.2`)
   - Port: `22`
   - User: `root`
   - Password: your NAC root password
4. Copy the `fix_carplay_sound` folder into `/tmp` on the NAC so you have `/tmp/fix_carplay_sound/scripts/`.
   - CLI equivalent: `scp -r fix_carplay_sound root@192.168.4.2:/tmp/`

#### 2. Open a terminal on the NAC

In WinSCP, use **Commands → Open Terminal** (`Ctrl+T`), or SSH into `root@192.168.4.2`.

#### 3. Run the installation scripts in order

```sh
cd /tmp/fix_carplay_sound/scripts
chmod +x *
```

1. Compatibility check (read-only):
   ```sh
   ./00_preflight_check.sh
   ```
   Continue only if the last line is `PREFLIGHT OK`.
2. Backup (saved to `/Data/mnt-wt/fix_carplay_sound_backup`):
   ```sh
   ./01_backup.sh
   ```
3. Install:
   ```sh
   ./02_apply_fix_carplay_sound.sh
   ```
   Wait for `[OK] Patch appliqué avec succès` and the expected SHA-256 value.
4. Reboot the NAC:
   ```sh
   reboot
   ```

> [!NOTE]
> `/tmp` is cleared on reboot. To roll back later, copy `fix_carplay_sound` to `/tmp` again first; the backup stays in `/Data/mnt-wt/fix_carplay_sound_backup`.

#### Rollback

```sh
cd /tmp/fix_carplay_sound/scripts
chmod +x *
./99_rollback.sh
reboot
```

### Support

If this mod is useful to you, you can support the project on Ko-fi: **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.

---

## Français

> ☕ **Soutenir le projet :** [M'offrir un café sur Ko-fi](https://ko-fi.com/smeukinou)

**Fix CarPlay Sound** augmente le **volume de Siri et du guidage CarPlay** sur **Continental NAC Wave 4** (`44.07.33.32_NAC-r0` et `44.06.44.22_NAC-r0`). Au même cran de volume, Siri et les instructions deviennent bien audibles sans monter le volume de la musique CarPlay ni celui de la voix interne de la voiture.

Aucun processus supplémentaire ne tourne en arrière-plan : le module ajuste uniquement la configuration de gain audio existante et inclut un script de rollback.

### Historique

- **29/12/2026 :** détection automatique du profil `44.06.44.22_NAC-r0` avec ses offsets dédiés, et copie persistante de `99_rollback.sh` dans `/Data/mnt-wt/fix_carplay_sound_backup/`.
- **14/12/2026 :** première version.

### Niveaux audio

| Voix / son | Avant | Après |
|---|---|---|
| Siri | Très faible à volume moyen | ~14,5 dB plus fort au même réglage |
| Guidage CarPlay | Faible à volume moyen | ~10 dB plus fort au même réglage |
| Musique CarPlay | Normal | Inchangée |
| Voix interne de la voiture | Normale | Inchangée |

### À savoir

- Vérifié sur les firmwares **`44.07.33.32_NAC-r0`** et **`44.06.44.22_NAC-r0`**. Lancez la vérification de compatibilité avant l'installation.
- Prend effet après redémarrage du NAC.
- Capture d'écran : aucune pour l'instant — voir [screenshots/](../screenshots/).

### Installation

> [!IMPORTANT]
> Votre NAC Wave 4 doit déjà être rooté avec un accès SSH/SFTP. Le premier script vérifie que le firmware est bien `44.07.33.32_NAC-r0` ou `44.06.44.22_NAC-r0` avant toute modification.
>
> **Vous préférez un outil guidé ?** Vous pouvez également utiliser **[OpenMyNacWider](https://github.com/smeukinou/OpenMyNacWider)** pour l'installation au lieu des commandes SSH manuelles ci-dessous.

#### 1. Copier `fix_carplay_sound` sur le NAC (SCP/SFTP)

1. Téléchargez le ZIP depuis GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) puis décompressez-le, ou clonez avec `git clone https://github.com/smeukinou/AugmentedNacWave4.git`. Gardez `fix_carplay_sound` et son sous-dossier `scripts` ensemble.
2. Ouvrez [WinSCP](https://winscp.net/) (Windows), ou FileZilla / `scp` sous macOS ou Linux.
3. Connectez-vous avec :
   - Protocole : `SCP` (ou `SFTP`)
   - Hôte : l'IP de votre NAC (normalement `192.168.4.2`)
   - Port : `22`
   - Utilisateur : `root`
   - Mot de passe : le mot de passe root de votre NAC
4. Copiez le dossier `fix_carplay_sound` dans `/tmp` sur le NAC pour obtenir `/tmp/fix_carplay_sound/scripts/`.
   - Équivalent en ligne de commande : `scp -r fix_carplay_sound root@192.168.4.2:/tmp/`

#### 2. Ouvrir un terminal sur le NAC

Dans WinSCP, utilisez **Commandes → Ouvrir un terminal** (`Ctrl+T`), ou connectez-vous en SSH sur `root@192.168.4.2`.

#### 3. Exécuter les scripts d'installation dans l'ordre

```sh
cd /tmp/fix_carplay_sound/scripts
chmod +x *
```

1. Vérification de compatibilité (lecture seule) :
   ```sh
   ./00_preflight_check.sh
   ```
   Ne continuez que si la dernière ligne affiche `PREFLIGHT OK`.
2. Sauvegarde (enregistrée dans `/Data/mnt-wt/fix_carplay_sound_backup`) :
   ```sh
   ./01_backup.sh
   ```
3. Installation :
   ```sh
   ./02_apply_fix_carplay_sound.sh
   ```
   Attendez `[OK] Patch appliqué avec succès` et la valeur SHA-256 attendue.
4. Redémarrer le NAC :
   ```sh
   reboot
   ```

> [!NOTE]
> `/tmp` est vidé au redémarrage. Pour un rollback ultérieur, recopiez d'abord `fix_carplay_sound` dans `/tmp` ; la sauvegarde reste dans `/Data/mnt-wt/fix_carplay_sound_backup`.

#### Rollback

```sh
cd /tmp/fix_carplay_sound/scripts
chmod +x *
./99_rollback.sh
reboot
```

### Soutien

Si ce mod vous est utile, vous pouvez soutenir le projet sur Ko-fi : **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.
