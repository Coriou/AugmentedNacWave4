# New Radio Icons — French radio station logos for NAC Wave 4

> **English** · [Français](#français)

## English

> ☕ **Support the project:** [Buy me a coffee on Ko-fi](https://ko-fi.com/smeukinou)

**New Radio Icons** adds **587 French radio station logos** to a **Continental NAC Wave 4**, covering the 94 stock stations plus extra DAB+ and FM stations (Lovely, Voltage, Antinéa Radio, France Maghreb 2, Radio Pitchoun, Radio Bonheur, FG Chic, Maxximum, Radio Monaco, Radio J, and more).

Each station has a PNG and a TGA file at the exact resolution the radio UI expects, so no extra code runs on the NAC. Only the French logo folder is replaced; reception, audio, navigation, phone, and cameras stay untouched.

![New radio icons screenshot](../screenshots/new_radio_icons.jpeg)

### Changelog

- **2026-12-26:** transparent logos with dark areas are now placed on a rounded Graphite Dark Glass tile (`#4B5563` → `#334155` with a subtle border) so they remain readable on the NAC's dark background without using a white box (opaque and already high-contrast logos stay unchanged). `PI_Code_List.csv` is now bundled in `new_radio_icons/` so scripts run without `extracted_firmware/`.
- **2026-12-18:** added MTI (`F83A`) and Radio Mega (`F8A8`) for Valence/Montélimar, updated Virgin Radio and Tsugi Radio logos, and fixed several station mappings.
- **2026-12-14:** initial release (587 French station logo pairs, browser preview, verification tools).

### Screenshot & preview

- [screenshots/new_radio_icons.jpeg](../screenshots/new_radio_icons.jpeg) — logos on the NAC radio screen (DAB Voltage).
- [preview.html](preview.html) — browser preview of all logos.

### Installation

Unlike the other modules, this one only replaces static image files (no install script to run). Because the radio logo partition is mounted read-only by default, you copy the folder to `/tmp` and move it from the terminal after backing up the stock logos.

> [!IMPORTANT]
> Your NAC Wave 4 must already be rooted with SSH/SFTP access.
>
> **Prefer a guided tool?** You can also install this mod using **[OpenMyNacWider](https://github.com/smeukinou/OpenMyNacWider)** instead of following the manual steps below.

#### 1. Copy the `FRA` logo folder to the NAC (SCP/SFTP)

1. Download the ZIP from GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) and extract it, or clone with `git clone https://github.com/smeukinou/AugmentedNacWave4.git`.
2. Open [WinSCP](https://winscp.net/) (Windows), or FileZilla / `sftp` / `scp` on macOS or Linux.
3. Connect with:
   - File protocol: `SCP` (or `SFTP`, faster for many small files)
   - Host name: your NAC IP (usually `192.168.4.2`)
   - Port: `22`
   - User: `root`
   - Password: your NAC root password
4. Create `/tmp/new_radio_icons` on the NAC, then copy `new_radio_icons/stationLogos/FRA` into `/tmp/new_radio_icons/` so you have 1174 files (587 `.png` + 587 `.tga`) in `/tmp/new_radio_icons/FRA/`.
   - CLI equivalent:
     ```sh
     ssh root@192.168.4.2 "mkdir -p /tmp/new_radio_icons"
     scp -r new_radio_icons/stationLogos/FRA root@192.168.4.2:/tmp/new_radio_icons/
     ```

#### 2. Open a terminal on the NAC

In WinSCP, use **Commands → Open Terminal** (`Ctrl+T`), or SSH into `root@192.168.4.2`.

#### 3. Back up stock logos and install the new ones

```sh
# 1. Check that all 1174 files arrived (expected: 1174)
ls -1 /tmp/new_radio_icons/FRA | wc -l

# 2. Back up the original logos once (persisted in /Data/mnt-wt/)
if [ ! -d /Data/mnt-wt/radio_logos_backup/FRA ]; then
    mkdir -p /Data/mnt-wt/radio_logos_backup/FRA
    cp -a /mnt/mmc_ovip/media/datastore/radio/stationLogos/FRA/* /Data/mnt-wt/radio_logos_backup/FRA/
fi

# 3. Remount the logo partition read-write
mount -o remount,rw /mnt/mmc_ovip

# 4. Copy the new logos and set permissions
cp -f /tmp/new_radio_icons/FRA/* /mnt/mmc_ovip/media/datastore/radio/stationLogos/FRA/
chmod 0644 /mnt/mmc_ovip/media/datastore/radio/stationLogos/FRA/*

# 5. Sync and remount read-only
sync
mount -o remount,ro /mnt/mmc_ovip

# 6. Clean up /tmp
rm -rf /tmp/new_radio_icons
```

#### 4. Reboot the NAC

```sh
reboot
```

> [!NOTE]
> `/tmp` is cleared on reboot; the backup of the stock logos stays in `/Data/mnt-wt/radio_logos_backup/FRA`.

#### Rollback

```sh
mount -o remount,rw /mnt/mmc_ovip
cp -f /Data/mnt-wt/radio_logos_backup/FRA/* /mnt/mmc_ovip/media/datastore/radio/stationLogos/FRA/
chmod 0644 /mnt/mmc_ovip/media/datastore/radio/stationLogos/FRA/*
sync
mount -o remount,ro /mnt/mmc_ovip
reboot
```

### Support

If this mod is useful to you, you can support the project on Ko-fi: **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.

---

## Français

> ☕ **Soutenir le projet :** [M'offrir un café sur Ko-fi](https://ko-fi.com/smeukinou)

**New Radio Icons** ajoute **587 logos de radios françaises** sur **Continental NAC Wave 4**, couvrant les 94 stations d'origine plus de nombreuses stations DAB+ et FM (Lovely, Voltage, Antinéa Radio, France Maghreb 2, Radio Pitchoun, Radio Bonheur, FG Chic, Maxximum, Radio Monaco, Radio J, etc.).

Chaque station dispose d'un PNG et d'un TGA exactement au format attendu par l'écran radio : aucun code supplémentaire ne s'exécute sur le NAC. Seul le dossier des logos français est remplacé ; la réception, le son, la navigation, le téléphone et les caméras restent inchangés.

![Capture nouveaux logos radio](../screenshots/new_radio_icons.jpeg)

### Historique

- **26/12/2026 :** les logos transparents contenant des zones sombres sont placés sur une tuile arrondie Graphite Dark Glass (`#4B5563` → `#334155` avec fin liseré) pour rester lisibles sur le fond noir du NAC sans fond blanc (les logos opaques ou déjà contrastés restent inchangés). `PI_Code_List.csv` est inclus dans `new_radio_icons/` pour que les scripts fonctionnent sans `extracted_firmware/`.
- **18/12/2026 :** ajout de MTI (`F83A`) et Radio Mega (`F8A8`) pour Valence/Montélimar, mise à jour Virgin Radio et Tsugi Radio, et correction de plusieurs associations.
- **14/12/2026 :** première version (587 paires de logos français, aperçu navigateur, scripts de vérification).

### Capture d'écran et aperçu

- [screenshots/new_radio_icons.jpeg](../screenshots/new_radio_icons.jpeg) — logos affichés sur l'écran radio du NAC (DAB Voltage).
- [preview.html](preview.html) — aperçu navigateur de tous les logos.

### Installation

Contrairement aux autres modules, celui-ci ne remplace que des images (pas de script d'installation à lancer). La partition des logos étant montée en lecture seule par défaut, vous copiez d'abord les fichiers dans `/tmp`, puis vous les installez depuis le terminal après sauvegarde.

> [!IMPORTANT]
> Votre NAC Wave 4 doit déjà être rooté avec un accès SSH/SFTP.
>
> **Vous préférez un outil guidé ?** Vous pouvez également utiliser **[OpenMyNacWider](https://github.com/smeukinou/OpenMyNacWider)** pour l'installation au lieu des étapes manuelles ci-dessous.

#### 1. Copier le dossier `FRA` sur le NAC (SCP/SFTP)

1. Téléchargez le ZIP depuis GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) puis décompressez-le, ou clonez avec `git clone https://github.com/smeukinou/AugmentedNacWave4.git`.
2. Ouvrez [WinSCP](https://winscp.net/) (Windows), ou FileZilla / `sftp` / `scp` sous macOS ou Linux.
3. Connectez-vous avec :
   - Protocole : `SCP` (ou `SFTP`, plus rapide pour beaucoup de petits fichiers)
   - Hôte : l'IP de votre NAC (normalement `192.168.4.2`)
   - Port : `22`
   - Utilisateur : `root`
   - Mot de passe : le mot de passe root de votre NAC
4. Créez `/tmp/new_radio_icons` sur le NAC, puis copiez `new_radio_icons/stationLogos/FRA` dans `/tmp/new_radio_icons/` pour obtenir 1174 fichiers (587 `.png` + 587 `.tga`) dans `/tmp/new_radio_icons/FRA/`.
   - Équivalent en ligne de commande :
     ```sh
     ssh root@192.168.4.2 "mkdir -p /tmp/new_radio_icons"
     scp -r new_radio_icons/stationLogos/FRA root@192.168.4.2:/tmp/new_radio_icons/
     ```

#### 2. Ouvrir un terminal sur le NAC

Dans WinSCP, utilisez **Commandes → Ouvrir un terminal** (`Ctrl+T`), ou connectez-vous en SSH sur `root@192.168.4.2`.

#### 3. Sauvegarder les logos d'origine et installer les nouveaux

```sh
# 1. Vérifier que les 1174 fichiers sont arrivés (attendu : 1174)
ls -1 /tmp/new_radio_icons/FRA | wc -l

# 2. Sauvegarder les logos d'origine une fois (conservés dans /Data/mnt-wt/)
if [ ! -d /Data/mnt-wt/radio_logos_backup/FRA ]; then
    mkdir -p /Data/mnt-wt/radio_logos_backup/FRA
    cp -a /mnt/mmc_ovip/media/datastore/radio/stationLogos/FRA/* /Data/mnt-wt/radio_logos_backup/FRA/
fi

# 3. Remonter la partition des logos en écriture
mount -o remount,rw /mnt/mmc_ovip

# 4. Copier les nouveaux logos et appliquer les droits
cp -f /tmp/new_radio_icons/FRA/* /mnt/mmc_ovip/media/datastore/radio/stationLogos/FRA/
chmod 0644 /mnt/mmc_ovip/media/datastore/radio/stationLogos/FRA/*

# 5. Synchroniser et repasser en lecture seule
sync
mount -o remount,ro /mnt/mmc_ovip

# 6. Nettoyer /tmp
rm -rf /tmp/new_radio_icons
```

#### 4. Redémarrer le NAC

```sh
reboot
```

> [!NOTE]
> `/tmp` est vidé au redémarrage ; la sauvegarde des logos d'origine reste dans `/Data/mnt-wt/radio_logos_backup/FRA`.

#### Rollback

```sh
mount -o remount,rw /mnt/mmc_ovip
cp -f /Data/mnt-wt/radio_logos_backup/FRA/* /mnt/mmc_ovip/media/datastore/radio/stationLogos/FRA/
chmod 0644 /mnt/mmc_ovip/media/datastore/radio/stationLogos/FRA/*
sync
mount -o remount,ro /mnt/mmc_ovip
reboot
```

### Soutien

Si ce mod vous est utile, vous pouvez soutenir le projet sur Ko-fi : **[ko-fi.com/smeukinou](https://ko-fi.com/smeukinou)**.
