# CarPlay Now Playing (`carplay_now_playing`) - the CarPlay song in the instrument cluster

> **English** · [Français](#français)

## English

With CarPlay, the instrument cluster of a stock NAC Wave 4 shows "iPod" and an empty music note. With this small module it shows the **title, artist, album and cover** of the song that is playing.

> [!WARNING]
> **Tested in an emulator only, with the factory programs of both firmwares. It has not run in a car yet.** What is still to be confirmed on the road is listed in [Status](#status).

- **Who it is for:** an iPhone connected to the NAC **by cable, or through a wireless CarPlay adapter** plugged into the USB port (to the NAC, the adapter should look like a cable).
- **Firmware:** `44.07.33.32_NAC-r0` and `44.06.44.22_NAC-r0`, detected automatically. Anything else is refused.
- **Do you already have `better_icockpit`?** Then you do not need this module: `better_icockpit` announces the song and cover itself. The check refuses to install next to it. If you install `better_icockpit` later, remove this module first.

### Good to know

- The source label most likely stays **"iPod"**: the cluster has no other name for this source. Only the song changes.
- CarPlay directly over the NAC's own Wi-Fi is not covered: the song does not reach the NAC by this path.
- Android Auto, radio, USB sticks and phone calls are shown as before. A real iPod uses the same cover code as CarPlay, so its covers benefit too.
- No factory file is changed, nothing stays running, and nothing is written to the flash while driving.

### Installation

The NAC must be rooted, with SSH access ([ludwig-v/open-my-nac](https://github.com/ludwig-v/open-my-nac)).

1. Copy the whole `carplay_now_playing` folder to `/tmp` on the NAC (WinSCP, FileZilla or `scp`).
2. In a terminal on the NAC, with the car parked:

```sh
cd /tmp/carplay_now_playing/scripts
sh 00_preflight_check.sh            # read-only: says whether your NAC is supported
sh 02_apply_carplay_now_playing.sh  # installs
reboot
```

`sh 03_status.sh` (read-only) tells whether the module is at work, once the iPhone is connected.

### Rollback

```sh
sh /Data/mnt-wt/carplay_now_playing_backup/99_rollback.sh
reboot
```

The installation saves this script there, because `/tmp` is emptied at each reboot. It removes the module's five files, also after an installation that was interrupted, and can be run again at any time. Only its own small folder stays.

### How it works

Three small faults of the factory software hide the song. Two libraries, loaded by systemd drop-ins (`LD_PRELOAD`), correct them in memory:

| Program | Fault | Correction |
|---|---|---|
| `ExportController` | CarPlay is announced to the cluster as source 9, while the song leaves as source 3 (iPod). | One instruction of the source table: 9 becomes 3. |
| `ExportProtocol` | It drops pictures whose file name has no extension, and the iPhone's covers have none. It also never closes the picture files it opens. | The missing extension is accepted for the iPhone's covers only; the previous picture is closed when the next one is opened. |
| `ipod-player` (`libiap.so`) | A new cover can get the name of an old one, in a file that is never written again. | Two instructions: the covers that follow are named by their transfer number, and always written. They stay in `/tmp` (memory) until the NAC restarts, as before, but there can be more of them. |

Safety, because these services can restart the NAC when they fail repeatedly:

- the code is changed only if the bytes around it are exactly the known ones; otherwise the program runs as from the factory;
- the NAC restarts after the third failure of these services, so the module works for the first two starts of each Export program only; from the third, it stands aside until the NAC restarts. For `ipod-player`, which starts at each connection of the phone, it stands aside after four starts close together, for one quiet minute;
- a library that is missing, or that the system rejects, is ignored: the factory program starts alone. A library cut short would crash the program instead, so the installer writes each file under a temporary name and checks it before putting it in place.

`src/` contains the whole source code; `src/build.sh` rebuilds the two libraries of `bin/`.

### Status

Checked on 1 and 2 January 2027 **in an emulator**, with the factory programs of both firmwares and a simulated cluster display; nothing was run on a real NAC.

- `ExportController` and `ipod-player` start with the corrected instructions in memory; with a single different byte around them, nothing is changed. Only their start was tested, without an iPhone.
- `ExportProtocol`, run for real: the iPhone's covers reach the picture sent to the cluster (never with the factory program); covers of USB sticks are sent as before. After 25 more covers no extra file is left open, where the factory program leaves 25.
- Failures: unreadable, missing or oversized cover, `convert` failing or missing, library missing, empty or unreadable, repeated starts: the program goes on, without the cover or as from the factory.
- Installation stopped at each of its commands, by a kill or an interruption, or cut by a lost terminal; rollback stopped at each of its commands: the next rollback always gives back the exact starting state. Unknown, modified or mixed firmware files are refused without any change. A real power cut was not simulated.

Cost: one run of the factory tool `convert` each time a cover is announced, as the factory already does for USB sticks. In the emulator: 0.3 s of processor for a 300×300 cover, 0.7 s for 600×600, 1.2 s for 1000×1000. It also takes about 20 to 70 MB of memory during that time, depending on the size. On the real NAC we only *estimate* the same order, 0.2 to 2 s.

To confirm in a car:

- with the iPhone connected, `03_status.sh` says "module active" for the three programs;
- the song and the cover appear, with the adapter used;
- switching from radio to CarPlay and back: the cluster may keep the previous source's text until the song information arrives;
- CarPlay playing something without song information (some apps, some calls);
- Android Auto, radio, USB sticks and calls are unchanged: this was read in the factory code, only the USB covers were run.

### Credits

The cause of the missing song and cover was found and first corrected by **iharkh** and **Omelnyk55** in [nac_unchained](https://github.com/Omelnyk55/nac_unchained) (pull request 10). This module was written independently from these findings, without their code. Do not install both: the check refuses a NAC whose programs were modified by nac_unchained.

---

## Français

Avec CarPlay, le combiné d'un NAC Wave 4 d'origine affiche « iPod » et une note de musique vide. Avec ce petit module, il affiche le **titre, l'artiste, l'album et la pochette** du morceau en cours.

> [!WARNING]
> **Testé uniquement dans un émulateur, avec les programmes d'origine des deux firmwares. Il n'a pas encore tourné dans une voiture.** Ce qui reste à confirmer sur la route est listé dans [État](#état).

- **Pour qui :** un iPhone relié au NAC **par câble, ou par un adaptateur CarPlay sans fil** branché sur la prise USB (pour le NAC, l'adaptateur devrait se présenter comme un câble).
- **Firmware :** `44.07.33.32_NAC-r0` et `44.06.44.22_NAC-r0`, détectés automatiquement. Tout autre firmware est refusé.
- **Vous avez déjà `better_icockpit` ?** Ce module est alors inutile : `better_icockpit` annonce lui-même le morceau et la pochette. La vérification refuse de l'installer à côté. Si vous installez `better_icockpit` plus tard, retirez d'abord ce module.

### À savoir

- Le nom de la source reste très probablement **« iPod »** : le combiné n'a pas d'autre nom pour cette source. Seul le morceau change.
- CarPlay directement par le Wi-Fi du NAC n'est pas couvert : par ce chemin, le morceau n'arrive pas jusqu'au NAC.
- Android Auto, la radio, les clés USB et les appels sont affichés comme avant. Un vrai iPod utilise le même code de pochette que CarPlay : ses pochettes en profitent aussi.
- Aucun fichier d'origine n'est modifié, rien ne reste en fonctionnement, et rien n'est écrit en mémoire flash pendant la conduite.

### Installation

Le NAC doit être rooté, avec un accès SSH ([ludwig-v/open-my-nac](https://github.com/ludwig-v/open-my-nac)).

1. Copiez tout le dossier `carplay_now_playing` dans `/tmp` sur le NAC (WinSCP, FileZilla ou `scp`).
2. Dans un terminal sur le NAC, voiture à l'arrêt :

```sh
cd /tmp/carplay_now_playing/scripts
sh 00_preflight_check.sh            # lecture seule : dit si votre NAC est pris en charge
sh 02_apply_carplay_now_playing.sh  # installe
reboot
```

`sh 03_status.sh` (lecture seule) indique si le module est à l'œuvre, une fois l'iPhone connecté. Les messages des scripts sont en anglais.

### Retour à l'origine

```sh
sh /Data/mnt-wt/carplay_now_playing_backup/99_rollback.sh
reboot
```

L'installation enregistre ce script à cet endroit, car `/tmp` est vidé à chaque redémarrage. Il retire les cinq fichiers du module, même après une installation interrompue, et peut être relancé à tout moment. Seul son petit dossier reste.

### Fonctionnement

Trois petits défauts du logiciel d'origine cachent le morceau. Deux bibliothèques, chargées par des drop-ins systemd (`LD_PRELOAD`), les corrigent en mémoire :

| Programme | Défaut | Correction |
|---|---|---|
| `ExportController` | CarPlay est annoncé au combiné comme source 9, alors que le morceau part comme source 3 (iPod). | Une instruction de la table des sources : 9 devient 3. |
| `ExportProtocol` | Il abandonne les images dont le nom n'a pas d'extension, et les pochettes de l'iPhone n'en ont pas. Il ne referme jamais non plus les images qu'il ouvre. | L'absence d'extension est acceptée pour les pochettes de l'iPhone seulement ; l'image précédente est refermée à l'ouverture de la suivante. |
| `ipod-player` (`libiap.so`) | Une nouvelle pochette peut recevoir le nom d'une ancienne, dans un fichier qui n'est jamais réécrit. | Deux instructions : les pochettes suivantes portent leur numéro de transfert, et sont toujours écrites. Elles restent dans `/tmp` (mémoire) jusqu'au redémarrage du NAC, comme avant, mais peuvent être plus nombreuses. |

Sécurité, car ces services peuvent faire redémarrer le NAC s'ils échouent plusieurs fois :

- le code n'est modifié que si les octets autour sont exactement ceux attendus ; sinon le programme tourne comme à l'origine ;
- le NAC redémarre au troisième échec de ces services : le module n'agit donc que pour les deux premiers démarrages de chaque programme Export ; à partir du troisième, il s'efface jusqu'au redémarrage du NAC. Pour `ipod-player`, qui démarre à chaque connexion du téléphone, il s'efface après quatre démarrages rapprochés, jusqu'à une minute de calme ;
- une bibliothèque absente, ou refusée par le système, est ignorée : le programme d'origine démarre seul. Une bibliothèque tronquée ferait en revanche planter le programme ; l'installateur écrit donc chaque fichier sous un nom temporaire et le vérifie avant de le mettre en place.

`src/` contient tout le code source ; `src/build.sh` reconstruit les deux bibliothèques de `bin/`.

### État

Vérifié les 1er et 2 janvier 2027 **dans un émulateur**, avec les programmes d'origine des deux firmwares et un écran de combiné simulé ; rien n'a tourné sur un vrai NAC.

- `ExportController` et `ipod-player` démarrent avec les instructions corrigées en mémoire ; si un seul octet diffère autour, rien n'est modifié. Seul leur démarrage a été testé, sans iPhone.
- `ExportProtocol`, réellement exécuté : les pochettes de l'iPhone arrivent dans l'image envoyée au combiné (jamais avec le programme d'origine) ; celles des clés USB sont envoyées comme avant. Après 25 pochettes de plus, aucun fichier supplémentaire ne reste ouvert, contre 25 avec le programme d'origine.
- Pannes : pochette illisible, absente ou trop grosse, `convert` en échec ou absent, bibliothèque absente, vide ou illisible, démarrages répétés : le programme continue, sans la pochette ou comme à l'origine.
- Installation arrêtée à chacune de ses commandes, par un arrêt forcé ou une interruption, ou coupée par un terminal perdu ; retour à l'origine arrêté à chacune de ses commandes : le retour suivant redonne toujours exactement l'état de départ. Les fichiers de firmware inconnus, modifiés ou mélangés sont refusés sans aucun changement. Une vraie coupure de courant n'a pas été simulée.

Coût : une exécution de l'outil d'origine `convert` à chaque annonce de pochette, comme le firmware le fait déjà pour les clés USB. Dans l'émulateur : 0,3 s de processeur pour une pochette de 300×300, 0,7 s pour 600×600, 1,2 s pour 1000×1000. Elle prend aussi environ 20 à 70 Mo de mémoire pendant ce temps, selon la taille. Sur le vrai NAC, nous *estimons* seulement le même ordre de grandeur, 0,2 à 2 s.

À confirmer dans une voiture :

- iPhone connecté, `03_status.sh` indique « module active » pour les trois programmes ;
- le morceau et la pochette s'affichent, avec l'adaptateur utilisé ;
- passage de la radio à CarPlay et retour : le combiné peut garder le texte de la source précédente jusqu'à l'arrivée des informations du morceau ;
- CarPlay jouant quelque chose sans informations de morceau (certaines applications, certains appels) ;
- Android Auto, la radio, les clés USB et les appels sont inchangés : c'est ce que dit la lecture du code d'origine, seules les pochettes USB ont été exécutées.

### Crédits

La cause de l'absence du morceau et de la pochette a été trouvée et corrigée en premier par **iharkh** et **Omelnyk55** dans [nac_unchained](https://github.com/Omelnyk55/nac_unchained) (pull request 10). Ce module a été écrit indépendamment à partir de ces constats, sans leur code. N'installez pas les deux : la vérification refuse un NAC dont les programmes ont été modifiés par nac_unchained.
