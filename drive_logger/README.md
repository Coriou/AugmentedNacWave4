# drive_logger

> **English** · [Français](#français)

## English

Records the parking-related signals the NAC already receives (sensor zones, speed, steering, gear, camera and Park Assist status), to work out when the front camera should open and when it should not. It is a development tool: it changes nothing on the screens or in the car.

> [!WARNING]
> Tested against the original `SensorFramework` and system files of `44.07.33.32_NAC-r0` in an emulator, **not yet in a car**. Needs a rooted NAC with SSH and a laptop with Python 3.9 or later (macOS or Linux).

### Use

Join the NAC's Wi-Fi with the laptop (with [open-my-nac](https://github.com/ludwig-v/open-my-nac): network `OPEN-MY-NAC`), then:

```sh
./drivelog check       # can it be installed on this NAC? changes nothing
./drivelog install     # once: checks again, installs, starts
./drivelog status      # recording? processor time, memory, space used
./drivelog pull        # copies the new recordings, checks them, lists the drives
```

The laptop is not needed while driving: the logger starts with the NAC. Recordings stay on the NAC until they are the oldest and the 32 MB are full, so pull whenever convenient.

`./drivelog off` stops it for good, `on` starts it again, `uninstall` removes it (`--purge` deletes the recordings too). Another address: `--host ADDRESS`. Any firmware other than the tested one is refused, unless you add `--untested-firmware`.

`pull` lists every moment the front sensors saw something: time, duration, top speed, seconds stopped, whether reverse was used in the minute before. Copies go to `recordings/` (ignored by git): `raw/` as recorded, and one `.tsv` per drive that [psa-nac-emulator](https://github.com/DrumSlayers/psa-nac-emulator) can replay.

### What protects the NAC

| Risk | Answer |
|---|---|
| Disturbing the car | It only subscribes to 65 signals. It has no code to send one. |
| Flash wear | At most about one save a minute, and only while values change, to the large eMMC data partition and not to the one that holds the NAC's settings. Each save costs about 25 KB on top of the data (measured on ext4 in the emulator), so 1 to 3 MB per hour of slow driving. 32 MB kept at most, and it stops below 150 MB free. `status` shows the whole NAC's writes for comparison. |
| Load | A quarter of a normal service's share of the processor when it is busy, fixed 128 KB buffers, speed and steering sampled 5 times a second. It stops by itself above 300 messages a second, above 5 % of one core, or when the NAC is so busy that it cannot run for 10 seconds, three times. |
| Blocking `SensorFramework` | Messages are read at once by one thread; only the other one waits for the disk. |
| Crash or boot loop | Never restarted by systemd. After 5 runs in a row of less than 3 minutes, however they ended, it switches itself off. Very short trips count too: `pull` tells you, and `./drivelog on` starts it again. |
| Slowing the shutdown | Stopping takes under 3 seconds even if the disk hangs; systemd ends it after 5. |
| Stock files | None changed: one service file is added to the system partition, the rest is in `/mnt/mmc_ovip_rw/drive_logger`. |

A sudden power cut loses the last minute at most.

### Limits

- What the NAC sends is not visible: pressing the camera button or choosing a view does not appear as such, only what the car answers.
- Nothing is recorded above 35 km/h (it resumes below 30).
- No position, VIN or mileage, but the files hold the dates and times of your trips: do not publish them as they are.

### Build

`ZIG=/path/to/zig src/build.sh` (tested with zig 0.17.1; 0.13 makes a binary that crashes on the NAC's glibc 2.18). Laptop tests: `python3 -m unittest discover tests`.

---

## Français

Enregistre les signaux de stationnement que le NAC reçoit déjà (zones des radars, vitesse, volant, rapport engagé, état des caméras et du Park Assist), pour déterminer quand la caméra avant devrait s'ouvrir et quand elle ne le devrait pas. C'est un outil de développement : il ne change rien aux écrans ni à la voiture.

> [!WARNING]
> Testé avec le `SensorFramework` et les fichiers système d'origine de `44.07.33.32_NAC-r0` dans un émulateur, **pas encore dans une voiture**. Il faut un NAC rooté avec SSH et un ordinateur avec Python 3.9 ou plus (macOS ou Linux).

### Utilisation

Connecter l'ordinateur au Wi-Fi du NAC (avec [open-my-nac](https://github.com/ludwig-v/open-my-nac) : réseau `OPEN-MY-NAC`), puis :

```sh
./drivelog check       # peut-on l'installer sur ce NAC ? ne change rien
./drivelog install     # une fois : revérifie, installe, démarre
./drivelog status      # enregistre-t-il ? temps processeur, mémoire, place occupée
./drivelog pull        # copie les nouveaux enregistrements, les vérifie, liste les trajets
```

L'ordinateur est inutile pendant la conduite : l'enregistreur démarre avec le NAC. Les plus anciens enregistrements ne sont effacés du NAC que lorsque les 32 Mo sont pleins : récupérez-les quand cela vous arrange.

`./drivelog off` l'arrête durablement, `on` le relance, `uninstall` le retire (`--purge` efface aussi les enregistrements). Autre adresse : `--host ADRESSE`. Tout autre firmware que celui testé est refusé, sauf avec `--untested-firmware`.

`pull` liste chaque moment où les radars avant ont détecté quelque chose : heure, durée, vitesse maximale, secondes à l'arrêt, marche arrière ou non dans la minute précédente. Les copies vont dans `recordings/` (ignoré par git) : `raw/` tel qu'enregistré, et un `.tsv` par trajet que [psa-nac-emulator](https://github.com/DrumSlayers/psa-nac-emulator) peut rejouer.

### Ce qui protège le NAC

| Risque | Réponse |
|---|---|
| Perturber la voiture | Il s'abonne à 65 signaux, rien d'autre. Il ne contient aucun code pour en envoyer. |
| Usure de la mémoire flash | Au plus une sauvegarde par minute environ, et seulement quand des valeurs changent, sur la grande partition de données eMMC et non sur celle des réglages du NAC. Chacune coûte environ 25 Ko en plus des données (mesuré sur ext4 dans l'émulateur), soit 1 à 3 Mo par heure à basse vitesse. 32 Mo conservés au plus, et arrêt sous 150 Mo libres. `status` affiche les écritures de tout le NAC pour comparer. |
| Charge | Un quart de la part de processeur d'un service normal quand le NAC est occupé, tampons fixes de 128 Ko, vitesse et volant relevés 5 fois par seconde. Il s'arrête seul au-delà de 300 messages par seconde, de 5 % d'un cœur, ou si le NAC est occupé au point de ne pas le laisser tourner pendant 10 secondes, trois fois. |
| Bloquer `SensorFramework` | Un fil lit les messages aussitôt ; seul l'autre attend le disque. |
| Plantage ou redémarrages en boucle | systemd ne le relance jamais. Après 5 exécutions de suite de moins de 3 minutes, quelle qu'en soit la fin, il se désactive. Les trajets très courts comptent aussi : `pull` vous le signale et `./drivelog on` le relance. |
| Ralentir l'arrêt du NAC | Il s'arrête en moins de 3 secondes même si le disque bloque ; systemd y met fin après 5. |
| Fichiers d'origine | Aucun modifié : un fichier de service est ajouté à la partition système, le reste est dans `/mnt/mmc_ovip_rw/drive_logger`. |

Une coupure de courant fait perdre la dernière minute au plus.

### Limites

- Ce que le NAC envoie n'est pas visible : l'appui sur le bouton caméra ou le choix d'une vue n'apparaît pas en tant que tel, seulement la réponse de la voiture.
- Rien n'est enregistré au-dessus de 35 km/h (reprise sous 30).
- Ni position, ni VIN, ni kilométrage, mais les fichiers contiennent les dates et heures de vos trajets : ne les publiez pas tels quels.

### Compilation

`ZIG=/chemin/vers/zig src/build.sh` (testé avec zig 0.17.1 ; la 0.13 produit un binaire qui plante avec la glibc 2.18 du NAC). Tests côté ordinateur : `python3 -m unittest discover tests`.
