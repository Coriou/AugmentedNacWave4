# net_check

> **English** · [Français](#français)

## English

Says which internet connections a NAC has, and how good they are: the built-in mobile link (the car's telematics box), Wi-Fi, and a phone over Bluetooth. Nothing is installed, and it only reads.

> [!WARNING]
> Tested against the original telematics service and system files of `44.07.33.32_NAC-r0` in an emulator, **not yet in a car**. Needs a rooted NAC with SSH and a laptop with Python 3.9 or later (macOS or Linux).

### Use

Join the NAC's Wi-Fi with the laptop (with [open-my-nac](https://github.com/ludwig-v/open-my-nac): network `OPEN-MY-NAC`), then:

```sh
./netcheck             # one report, on screen and in reports/
./netcheck --watch     # repeats it during a drive until Ctrl+C, then gives a summary
./netcheck --test      # also sends 5 pings through the Wi-Fi or phone connection
```

`--watch` reads every 30 seconds (`--every SECONDS`, 10 at least) and the laptop has to stay connected; the summary gives the share of the readings in each state. If the SSH login uses a password and the link drops, `--watch` does not ask for it again: an SSH key avoids that. Another address: `--host ADDRESS`. Reports go to `reports/` (ignored by git).

A report starts like this (made-up values):

```
SUMMARY
  Telematics box: present, mobile data channel open, type: HSPA (3G)
  Wi-Fi: connected on wlan0, signal 72 out of 100, internet checked by the NAC
  Phone by Bluetooth: not connected (1 paired)
  Way out to the internet: usb0 (telematics box)
```

"Data channel open" is what the box tells the NAC. It does not prove that the SIM still gives access to the internet. "No mobile data channel open now" does not prove the contrary either: a channel opens when the NAC asks for one, which this tool never does. The network type and the signal then tell more.

### What protects the NAC and the car

| Risk | Answer |
|---|---|
| Disturbing the telematics box, which makes the emergency calls | Nothing is ever sent to it. The NAC's own service is asked for five values it already holds, and the USB list is read. |
| Starting something | On the NAC, calling a service by name can start it. The tool first asks who holds the name, and calls only a process that already runs. |
| Using the box's SIM | The normal report and `--watch` send nothing to the internet. `--test` ties each ping to one Wi-Fi or Bluetooth interface, and refuses any other, the box's included. |
| Load and flash wear | The tool writes nothing on the NAC. One reading took 1.4 to 3 s, and 1.7 to 3.6 s of processor time, in the emulator (not measured on a real NAC), at the lowest priority. |
| A service that does not answer | Each call is given up after 2 seconds (4 if the whole message bus hangs), and the next ones to that service are not made. |
| Wi-Fi cut in the middle | What was started ends by itself within seconds, and the report is marked `INCOMPLETE`. |
| Private data | Network and phone names, MAC addresses, public addresses and IPv6 addresses are left out of the report. The VIN, IMEI, SIM, phone numbers, text messages and location are never read. |

### Limits

- Any firmware is accepted, since it only reads, but the meaning of the box's numbers was checked on `44.07.33.32` only. The report says so on another version.
- This firmware has names for GPRS, EDGE, UMTS, HSPA and HSPA+ only: a 4G box would show as type 0, like no connection type at all.
- The firmware does not state the units of the box's speed and signal: they are shown as they are.
- A phone connected only for CarPlay or Android Auto gives the NAC no internet connection, and does not appear.
- A network may block pings: no reply to `--test` does not prove that there is no internet.

Laptop tests: `python3 -m unittest discover tests`.

---

## Français

Indique quelles connexions internet possède un NAC, et ce qu'elles valent : la liaison mobile intégrée (le boîtier télématique de la voiture), le Wi-Fi, et un téléphone en Bluetooth. Rien n'est installé, et l'outil ne fait que lire.

> [!WARNING]
> Testé avec le service télématique et les fichiers système d'origine de `44.07.33.32_NAC-r0` dans un émulateur, **pas encore dans une voiture**. Il faut un NAC rooté avec SSH et un ordinateur avec Python 3.9 ou plus (macOS ou Linux).

### Utilisation

Connecter l'ordinateur au Wi-Fi du NAC (avec [open-my-nac](https://github.com/ludwig-v/open-my-nac) : réseau `OPEN-MY-NAC`), puis :

```sh
./netcheck             # un rapport, à l'écran et dans reports/
./netcheck --watch     # le répète pendant un trajet jusqu'à Ctrl+C, puis donne un résumé
./netcheck --test      # envoie aussi 5 pings par la connexion Wi-Fi ou téléphone
```

`--watch` lit toutes les 30 secondes (`--every SECONDES`, 10 au moins) et l'ordinateur doit rester connecté ; le résumé donne la part des lectures dans chaque état. Si la connexion SSH utilise un mot de passe et que la liaison tombe, `--watch` ne le redemande pas : une clé SSH évite cela. Autre adresse : `--host ADRESSE`. Les rapports vont dans `reports/` (ignoré par git). Ils sont en anglais.

Un rapport commence ainsi (valeurs inventées) :

```
SUMMARY
  Telematics box: present, mobile data channel open, type: HSPA (3G)
  Wi-Fi: connected on wlan0, signal 72 out of 100, internet checked by the NAC
  Phone by Bluetooth: not connected (1 paired)
  Way out to the internet: usb0 (telematics box)
```

« Data channel open » (canal de données ouvert) est ce que le boîtier dit au NAC. Cela ne prouve pas que la carte SIM donne encore accès à internet. « No mobile data channel open now » (aucun canal ouvert en ce moment) ne prouve pas non plus le contraire : un canal s'ouvre quand le NAC le demande, ce que cet outil ne fait jamais. Le type de réseau et le signal sont alors plus parlants.

### Ce qui protège le NAC et la voiture

| Risque | Réponse |
|---|---|
| Perturber le boîtier télématique, qui passe les appels d'urgence | Rien ne lui est jamais envoyé. L'outil demande au service du NAC cinq valeurs qu'il détient déjà, et lit la liste USB. |
| Démarrer quelque chose | Sur le NAC, appeler un service par son nom peut le démarrer. L'outil demande d'abord qui détient ce nom, et n'appelle qu'un processus déjà lancé. |
| Utiliser la carte SIM du boîtier | Le rapport normal et `--watch` n'envoient rien sur internet. `--test` attache chaque ping à une interface Wi-Fi ou Bluetooth, et refuse toute autre, dont celle du boîtier. |
| Charge et usure de la mémoire flash | L'outil n'écrit rien sur le NAC. Une lecture a pris de 1,4 à 3 s, et de 1,7 à 3,6 s de temps processeur, dans l'émulateur (pas mesuré sur un vrai NAC), à la priorité la plus basse. |
| Un service qui ne répond pas | Chaque appel est abandonné après 2 secondes (4 si tout le bus de messages est bloqué), et les suivants vers ce service ne sont pas faits. |
| Wi-Fi coupé au milieu | Ce qui était lancé se termine seul en quelques secondes, et le rapport porte la mention `INCOMPLETE`. |
| Données privées | Les noms de réseaux et de téléphones, les adresses MAC, les adresses publiques et les adresses IPv6 n'apparaissent pas dans le rapport. Le VIN, l'IMEI, la carte SIM, les numéros, les SMS et la position ne sont jamais lus. |

### Limites

- Tout firmware est accepté, puisque l'outil ne fait que lire, mais le sens des nombres du boîtier n'a été vérifié que sur `44.07.33.32`. Le rapport le signale sur une autre version.
- Ce firmware ne nomme que GPRS, EDGE, UMTS, HSPA et HSPA+ : un boîtier 4G apparaîtrait en type 0, comme l'absence de type.
- Le firmware n'indique pas l'unité du débit et du signal du boîtier : ils sont affichés tels quels.
- Un téléphone connecté seulement pour CarPlay ou Android Auto ne donne pas de connexion internet au NAC, et n'apparaît pas.
- Un réseau peut bloquer les pings : l'absence de réponse à `--test` ne prouve pas qu'il n'y a pas d'internet.

Tests côté ordinateur : `python3 -m unittest discover tests`.
