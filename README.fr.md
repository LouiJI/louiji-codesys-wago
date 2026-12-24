<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/img/title-dark.svg"><img src="assets/img/title-light.svg" alt="codesys-wago" width="700"></picture></p>

<p align="center">
<a href="README.md"><img src="assets/img/lang-en.svg" alt="English"></a>&nbsp;
<a href="README.fr.md"><img src="assets/img/lang-fr-on.svg" alt="Français"></a>
</p>

<p align="center"><b>Automatisme du bâtiment sur WAGO : l'agent écrit le code ST,<br>le compile et le simule dans CODESYS V3.5</b></p>

<p align="center">
<img src="assets/img/b-codesys.svg" alt="CODESYS V3.5">
<img src="assets/img/b-wago-fr.svg" alt="BC100, CC100, PFC">
<a href="https://github.com/johannesPettersson80/codesys-mcp-toolkit"><img src="assets/img/b-mcp-fr.svg" alt="codesys-mcp-toolkit"></a>
<a href="LICENSE"><img src="assets/img/b-lic-fr.svg" alt="Licence MIT"></a>
</p>

<p align="center"><a href="#le-skill">Le skill</a> · <a href="#démos">Démos</a> · <a href="#installation">Installation</a> · <a href="#résultats">Résultats</a> · <a href="guide/README.fr.md">Documentation</a></p>

Un skill est un dossier d'instructions et de connaissances que lit un agent IA. Celui-ci couvre les automates WAGO (BC100, CC100, PFC200) : 240 fiches de blocs, les pièges vus en simulation et une méthode de travail.

## Le skill

### Ce qu'il connaît

| Sujet | Contenu |
| --- | --- |
| **Blocs WAGO** | [240 fiches](guide/README.fr.md#fiches-de-blocs) : usage, appel qui compile, pièges. 183 ont tourné dans la simulation CODESYS, avec les vraies bibliothèques WAGO |
| **Choix du bloc** | [Du besoin à la bibliothèque et au bloc](skills/codesys-wago/references/solutions.md), et un [index de 121 bibliothèques](skills/codesys-wago/references/library-index.md), dont 42 WAGO France |
| **Métiers** | Éclairage, stores, chauffage, traitement d'air, pompes, accès, énergie, programmes horaires |
| **Bus et réseau** | Modbus, DALI, KNX, M-Bus, SMI, MP-Bus, MQTT, HTTP, SNMP |
| **Automates** | [Limites et entrées/sorties](skills/codesys-wago/references/controllers.md), [compatibilité](skills/codesys-wago/references/compatibility.md) de 25 bibliothèques, [mise en service et LED](skills/codesys-wago/references/commissioning.md) |
| **CODESYS** | [ST, erreurs de compilation, tests en simulation](skills/codesys-wago/references/st-and-tests.md), [visualisation](skills/codesys-wago/references/visualization.md), [cybersécurité](skills/codesys-wago/references/security.md) |
| **Code de départ** | [13 exemples et 5 applications](guide/README.fr.md#exemples-st) |

<sub>Les fichiers du skill sont en anglais, l'agent répond dans votre langue.</sub>

### Comment il travaille

<p align="center"><img src="assets/img/flow-fr.svg" alt="Du besoin au code prouvé : bloc WAGO ou ST simple, interface exacte, code ST, compilation, simulation. Une erreur ou un essai raté ramène au code ST." width="800"></p>

La compilation et la simulation demandent le pont CODESYS. Sans lui, l'agent donne la liste des essais à faire et précise que rien n'a été exécuté.

### Un exemple

*« Ventilateur de soufflage une vitesse avec contrôle de courroie, sur PFC200. »* Le skill mène à `FbFan_1Level`, bibliothèque WagoAppBuildingHVAC :

```pascal
fbFan(xEnableFan := xRequest, xRepairSwitch := xRepairOk, xMotorProtection := xMotorOk,
    xV_Belt := xFlowOk, typConfigParameters := typFan, xQuit := xQuit,
    dwOperatingMinutes := dwFanMin, xLevel1 => xFan, xErrorFan => xFanFault);
```

Et à ce que les noms ne disent pas : si la demande est toujours là, acquitter un défaut **relance le ventilateur aussitôt**.

### Ses règles

- **Ne jamais inventer** un bloc, une entrée ou une sortie : le lire, ou dire que ce n'est pas vérifié.
- **Dire ce qui est prouvé** : compilé, simulé ou essayé sur l'automate.
- **Ne pas agir sur un automate réel** sans demande explicite, et travailler sur une copie du projet.
- **Rester simple** : du ST simple quand quelques lignes suffisent.
- **Un programme n'est pas une fonction de sécurité** : arrêt d'urgence et incendie restent câblés.

### Que lui demander

```text
Deux pompes, permutation toutes les 24 h, secours sur défaut. FB, tests, puis simuler.
Compteur Modbus TCP sur BC100, 10 registres, envoi MQTT. Quels blocs ?
Erreur C32 sur l'entrée aData de FbPublishMQTT_2 : cause et correction.
Éclairement constant avec présence et DALI, 500 lx.
La LED RUN de mon PFC200 clignote : que veut-elle dire ?
Vérifier la cybersécurité de cette WebVisu.
```

## Démos

Cinq installations écrites, compilées et simulées par un agent IA via le pont, avec leurs écrans CODESYS. **La première utilise les vrais blocs WAGO.** Les quatre autres sont en ST simple et tournent dans n'importe quel projet CODESYS.

**Cliquer sur une image : vidéo de 30 s**, dessinée à partir des valeurs enregistrées dans la simulation, lecture deux fois plus rapide.

### Soufflage d'atelier, avec huit blocs WAGO

<p align="center"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/supply-air-fr.mp4"><img src="assets/video/supply-air-fr.webp" alt="Soufflage d'atelier, avec huit blocs WAGO" width="820"></a></p>

**[▶ Voir la vidéo](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/supply-air-fr.mp4)** · [`FB_SupplyAirUnit`](skills/codesys-wago/examples/applications/FB_SupplyAirUnit.st) · [écran](screens/supply-air/)

`FbStartStop`, `Fb2PointDamper`, `FbFilterMonitoring`, `FbFan_1Level`, `FbPIDController`, `FbAntifreezeAir`, `FbPump` et `FbCollectiveMalfunction`, de la bibliothèque WagoAppBuildingHVAC. Dans la vidéo, démarrage, courroie cassée, antigel, puis un NaN sur la sonde. Le ventilateur attend le registre : un acquittement ne le relance jamais aussitôt. **18 essais sur 18** dans la simulation d'un PFC200.

```pascal
fbFan(xEnableSystem := xRelease, xEnableFan := xRelease AND xDamper AND xDamperOpen,
    xMotorProtection := xFanOk, xV_Belt := xAirFlow,
    typConfigParameters := typFan, xQuit := fbQuit.Q,
    dwOperatingMinutes := dwFanMin, xLevel1 => xFan, xErrorFan => xFanFault);
fbFrost(xFrostMonitor := xNoFrost, rY_Heating := rController, xQuit := fbQuit.Q,
    rY => rValve, xFrostAlarmAir => xFrostAlarm);
```

### Sas véhicules

<p align="center"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-fr.mp4"><img src="assets/video/vehicle-airlock-fr.webp" alt="Sas véhicules" width="820"></a></p>

**[▶ Voir la vidéo](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-fr.mp4)** · [`FB_BarrierAirlock`](skills/codesys-wago/examples/FB_BarrierAirlock.st) · [écran](screens/vehicle-airlock/)

Deux barrières, jamais ouvertes ensemble sauf en urgence : chacune attend le fin de course fermé de l'autre. Dans la vidéo, une voiture traverse, puis l'ouverture d'urgence lève les deux bras et libère un fourgon. 40 sas en parallèle avec défauts aléatoires, 6,7 h au total : 0 violation.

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

**Mettre un écran dans votre projet**, sans agent : télécharger le dépôt, ouvrir une copie de votre projet, puis `Outils > Script > Exécuter le fichier script` et [`build_screen.py`](screens/build_screen.py). Une à deux minutes. [Étapes, en anglais](screens/README.md)

<sub>Les quatre installations en ST simple ont aussi été testées en simulation par un opérateur aléatoire : 689 actions, 0 violation. Rien n'a été testé sur un automate réel.</sub>

## Installation

**1. Le skill.** [Télécharger `codesys-wago.skill`](https://github.com/LouiJI/louiji-codesys-wago/raw/main/dist/codesys-wago.skill) et l'importer dans l'application Claude, ou avec Claude Code :

```powershell
git clone https://github.com/LouiJI/louiji-codesys-wago.git
New-Item -ItemType Directory -Force "$HOME\.claude\skills" | Out-Null
Copy-Item -Recurse -Force louiji-codesys-wago\skills\codesys-wago "$HOME\.claude\skills\"
```

<sub>Commandes pour Linux et macOS : [guide](guide/README.fr.md#installation-en-détail)</sub>

**2. L'interface de vos blocs** (recommandé). Dans CODESYS, lancer [`codesys_pins.py`](skills/codesys-wago/scripts/codesys_pins.py) : il lit les entrées et sorties exactes de chaque bloc WAGO installé. [Marche à suivre](guide/README.fr.md#installation-en-détail)

**3. Le pont CODESYS** (facultatif). Avec [`codesys-mcp-toolkit`](https://github.com/johannesPettersson80/codesys-mcp-toolkit), l'agent compile et simule lui-même. Il modifie le projet ouvert : travailler sur une copie. [Marche à suivre](guide/README.fr.md#installation-en-détail)

Puis demander :

```text
Sas véhicules à deux barrières : badge, boucles au sol, photocellules,
ouverture sur alarme feu. Écrire le FB et les tests, puis simuler.
```

## Résultats

<p align="center"><img src="assets/img/results-fr.svg" alt="Compilent du premier jet : sans skill 0 sur 10, skill seul 2, skill et interfaces 10, skill et pont MCP 9, puis 10 après une correction. Font le travail : premier jet 7 sur 10, après simulation 10. Besoins simples : sans skill 10 sur 10, skill seul 9." width="800"></p>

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
