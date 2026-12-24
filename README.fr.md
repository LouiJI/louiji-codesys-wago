<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/img/title-dark.svg"><img src="assets/img/title-light.svg" alt="codesys-wago" width="700"></picture></p>

<p align="center">
<a href="README.md"><img src="assets/img/lang-en.svg" alt="English"></a>&nbsp;
<a href="README.fr.md"><img src="assets/img/lang-fr-on.svg" alt="Français"></a>
</p>

<p align="center"><b>Automatisme du bâtiment sur WAGO : l'agent écrit le code ST,<br>le compile et le simule dans CODESYS V3.5</b></p>

<p align="center">
<img src="assets/img/b-codesys.svg" alt="CODESYS V3.5">
<img src="assets/img/b-wago.svg" alt="BC100, CC100, PFC">
<a href="https://github.com/johannesPettersson80/codesys-mcp-toolkit"><img src="assets/img/b-mcp-fr.svg" alt="codesys-mcp-toolkit"></a>
<a href="LICENSE"><img src="assets/img/b-lic-fr.svg" alt="Licence MIT"></a>
</p>

<p align="center"><a href="#démos">Démos</a> · <a href="#installation">Installation</a> · <a href="#résultats">Résultats</a> · <a href="guide/README.fr.md">Documentation</a></p>

Un skill pour agents IA. Décrivez un besoin : l'agent choisit le bloc WAGO, écrit le code ST et vérifie la compatibilité avec le BC100, le CC100 ou le PFC200. Relié à CODESYS, il compile, corrige et simule son code avant de le livrer.

## Démos

Quatre écrans CODESYS natifs, chacun piloté par un bloc de ce dépôt. **Cliquer sur une image : vidéo de 30 s.** Le code affiché est le cœur du bloc.

### Sas véhicules

<p align="center"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-fr.mp4"><img src="assets/video/vehicle-airlock-fr.webp" alt="Sas véhicules" width="820"></a></p>

**[▶ Voir la vidéo](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-fr.mp4)** · [`FB_BarrierAirlock`](skills/codesys-wago/examples/FB_BarrierAirlock.st) · [écran](screens/vehicle-airlock/)

Deux barrières, jamais ouvertes ensemble : chacune attend le fin de course fermé de l'autre, quelle que soit l'étape. Dans la vidéo, une voiture traverse, puis une ouverture d'urgence libère un fourgon. 40 sas en parallèle avec défauts aléatoires, 6,7 h au total : 0 violation.

```pascal
xCmdA := ((iStep = 10 AND NOT xFromB) OR (iStep = 40 AND xFromB)) AND fbB.xIsClosed;
xCmdB := ((iStep = 10 AND xFromB) OR (iStep = 40 AND NOT xFromB)) AND fbA.xIsClosed;
```

### Chaufferie

<p align="center"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/boiler-room-fr.mp4"><img src="assets/video/boiler-room-fr.webp" alt="Chaufferie" width="820"></a></p>

**[▶ Voir la vidéo](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/boiler-room-fr.mp4)** · [`FB_BoilerRoom`](skills/codesys-wago/examples/applications/FB_BoilerRoom.st) · [écran](screens/boiler-room/)

Deux chaudières en cascade sur une loi d'eau. Dans la vidéo, démarrage à froid, défaut brûleur, relève par l'autre chaudière, puis sonde de départ coupée. Un défaut reste mémorisé jusqu'à l'acquittement.

```pascal
xBoiler1 := NOT xLock1 AND (usiWanted = 2 OR (usiWanted = 1 AND (usiLead = 1 OR xLock2)));
xBoiler2 := NOT xLock2 AND (usiWanted = 2 OR (usiWanted = 1 AND (usiLead = 2 OR xLock1)));
```

### Centrale de traitement d'air

<p align="center"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/air-handling-fr.mp4"><img src="assets/video/air-handling-fr.webp" alt="Centrale de traitement d'air" width="820"></a></p>

**[▶ Voir la vidéo](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/air-handling-fr.mp4)** · [`FB_AirHandling`](skills/codesys-wago/examples/applications/FB_AirHandling.st) · [écran](screens/air-handling/)

Un seul régulateur PI, trois actionneurs en séquence : froid, récupération, chaud. Dans la vidéo, démarrage, froid dehors, antigel, redémarrage. Les ventilateurs attendent l'ouverture des registres.

```pascal
rY := LIMIT(-100.0, rKp * rError + rInt, 200.0);
rCooling := LIMIT(0.0, -rY, 100.0);
rHeating := LIMIT(0.0, rY - 100.0, 100.0);
```

### Étage de bureaux

<p align="center"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/office-floor-fr.mp4"><img src="assets/video/office-floor-fr.webp" alt="Étage de bureaux" width="820"></a></p>

**[▶ Voir la vidéo](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/office-floor-fr.mp4)** · [`FB_LightZone`](skills/codesys-wago/examples/applications/FB_LightZone.st) · [`FB_Shutter`](skills/codesys-wago/examples/FB_Shutter.st) · [écran](screens/office-floor/)

Trois zones sur une journée entière : éclairement constant à 500 lx, présence, stores contre le soleil. La lumière baisse quand le jour entre.

```pascal
rLevel := rLevel + LIMIT(-5.0, (rLuxSet - rLux) * rGain, 5.0)
    * TIME_TO_REAL(tDelta) / 1000.0;
rLevel := LIMIT(rMin, rLevel, 100.0);
```

**Mettre un écran dans votre projet.** Sur une copie : `Outils > Script > Exécuter le fichier script`, choisir [`build_screen.py`](screens/build_screen.py), puis `En ligne > Simulation`. Une à deux minutes, sans agent. [Étapes, en anglais](screens/README.md)

<sub>Les vidéos sont dessinées à partir des valeurs des pages, enregistrées dans la simulation CODESYS, lecture deux fois plus rapide. Un opérateur aléatoire a fait 689 actions sans violation. Non testé sur un automate réel.</sub>

## Installation

**1. Le skill.** [Télécharger `codesys-wago.skill`](https://github.com/LouiJI/louiji-codesys-wago/raw/main/dist/codesys-wago.skill) et l'importer dans l'application Claude, ou avec Claude Code :

```bash
git clone https://github.com/LouiJI/louiji-codesys-wago.git
mkdir -p ~/.claude/skills
cp -r louiji-codesys-wago/skills/codesys-wago ~/.claude/skills/
```

**2. L'interface de vos blocs** (recommandé). Dans CODESYS, lancer [`codesys_pins.py`](skills/codesys-wago/scripts/codesys_pins.py) : il lit les entrées et sorties exactes de chaque bloc WAGO installé. [Marche à suivre](guide/README.fr.md#installation-en-détail)

**3. Le pont CODESYS** (facultatif). Avec [`codesys-mcp-toolkit`](https://github.com/johannesPettersson80/codesys-mcp-toolkit), l'agent compile et simule lui-même. Il modifie le projet ouvert : travailler sur une copie. [Marche à suivre](guide/README.fr.md#installation-en-détail)

Puis demander :

```text
Sas véhicules à deux barrières : badge, boucles au sol, photocellules,
ouverture sur alarme feu. Écrire le FB et les tests, puis simuler.
```

## Résultats

<p align="center"><img src="assets/img/results-fr.svg" alt="Compilent du premier jet : sans skill 0 sur 10, skill seul 2, skill et interfaces 10, skill et pont MCP 9. Font le travail : premier jet 7 sur 10, après simulation 10. Besoins simples : sans skill 10 sur 10, skill seul 9." width="800"></p>

Le skill sert quand la demande passe par un module, un bus ou un serveur. Sur un besoin simple, il n'aide pas. Un seul passage par cas : un ordre de grandeur. [Méthode et demandes, en anglais](benchmark/README.md)

## Pour aller plus loin

- **[Documentation](guide/README.fr.md)** : applications, 13 exemples ST, 240 fiches de blocs, pièges, compatibilité
- **[Écrans isométriques](screens/README.md)** (en anglais) : installation, droits d'accès, historique, essais
- **[`isoscene`](tools/isoscene/)** (en anglais) : dessiner votre propre installation
- **[Changelog](CHANGELOG.md)** (en anglais)

## Contribuer

Issues et pull requests : corrections, fiches de blocs, résultats de compilation sur d'autres automates. Indiquer les versions de CODESYS, du package et de la bibliothèque. Ne pas soumettre de documentation éditeur, de projet client ni de document confidentiel.

## Licence

[MIT](LICENSE), hors logiciels et documentations WAGO et CODESYS. Projet non officiel, sans lien avec WAGO ni CODESYS Group ; marques de leurs propriétaires respectifs. `FB_Shutter` s'inspire de [HomeAutomation.CoDeSys3](https://github.com/MichielVanwelsenaere/HomeAutomation.CoDeSys3) (MIT), code original.
