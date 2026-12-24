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

<p align="center"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/supply-air-fr.mp4"><img src="assets/video/supply-air-fr.webp" alt="Soufflage d'atelier, avec huit blocs WAGO" width="820"></a></p>

<p align="center"><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/supply-air-fr.mp4">▶ Voir la vidéo</a></b> · 30 s · soufflage d'atelier, huit vrais blocs WAGO, simulation CODESYS</p>

**codesys-wago** est un skill pour les agents IA qui programment des automates WAGO : BC100, CC100, PFC200. Décrivez un besoin. L'agent choisit le bloc WAGO, écrit le code ST, le compile et le simule dans CODESYS. Vous recevez le code **et la preuve qu'il a tourné en simulation**.

Dix programmes sur des blocs WAGO rares : **aucun** ne compile sans le skill, **dix sur dix** avec lui et l'interface de vos bibliothèques. [Voir les résultats](#résultats)

<p align="center"><a href="#installation">Installation</a> · <a href="#demander">Demander</a> · <a href="#démos">Démos</a> · <a href="#résultats">Résultats</a> · <a href="#ce-quil-connaît">Ce qu'il connaît</a> · <a href="guide/README.fr.md">Documentation</a></p>

## Installation

**Claude Code**, une commande :

```text
/plugin install codesys-wago --marketplace LouiJI/louiji-codesys-wago
```

**Application Claude** : [télécharger `codesys-wago.skill`](https://github.com/LouiJI/louiji-codesys-wago/raw/main/dist/codesys-wago.skill) et l'importer comme skill.

**Autres agents** : `npx skills add LouiJI/louiji-codesys-wago --skill codesys-wago`, ou copier [`skills/codesys-wago`](skills/codesys-wago) dans le dossier des skills de votre agent.

Deux ajouts changent le résultat :

| | Ce que ça apporte | Nécessite |
| --- | --- | --- |
| **Interface de vos blocs**, recommandé | Les entrées et sorties exactes de chaque bloc WAGO installé sur votre poste, lues par [`codesys_pins.py`](skills/codesys-wago/scripts/codesys_pins.py) | CODESYS, et le skill copié en dossier |
| **[Pont CODESYS](https://github.com/johannesPettersson80/codesys-mcp-toolkit)**, facultatif | L'agent compile et simule lui-même. Il modifie le projet ouvert : travailler sur une copie | CODESYS, Node.js |

[Pas à pas](guide/README.fr.md#installation-en-détail)

## Demander

```text
Ventilateur de soufflage une vitesse, contrôle de courroie, PFC200. Écrire le code et les tests.
Deux pompes, permutation toutes les 24 h, secours sur défaut. FB, tests, puis simuler.
Compteur Modbus TCP sur BC100, 10 registres, envoi MQTT. Quels blocs ?
Erreur C32 sur l'entrée aData de FbPublishMQTT_2 : cause et correction.
La LED RUN de mon PFC200 clignote : que veut-elle dire ?
```

Pour le ventilateur, le skill mène à `FbFan_1Level` et donne l'appel qui compile. Il signale aussi ce que les noms ne disent pas : si la demande est toujours là, acquitter un défaut **relance le ventilateur aussitôt**.

### Comment il travaille

<p align="center"><img src="assets/img/flow-fr.svg" alt="Du besoin au code prouvé : bloc WAGO ou ST simple, interface exacte, code ST, compilation, simulation. Une erreur ou un essai raté ramène au code ST." width="800"></p>

Sans le pont, l'agent donne la liste des essais à faire et précise que rien n'a été exécuté. Ses règles : ne jamais inventer un bloc ou une entrée, dire ce qui est prouvé, ne pas agir sur un automate réel sans demande explicite, laisser les fonctions de sécurité câblées.

## Démos

Cinq installations écrites, compilées et simulées par un agent IA via le pont. Les vidéos sont dessinées à partir des valeurs enregistrées dans la simulation, lecture deux fois plus rapide.

### Avec les blocs WAGO : soufflage d'atelier

[`FB_SupplyAirUnit`](skills/codesys-wago/examples/applications/FB_SupplyAirUnit.st) réunit huit blocs de WagoAppBuildingHVAC : marche-arrêt, registre, filtre, ventilateur, régulateur, antigel, pompe, défauts. L'[écran](screens/supply-air/) montre l'état de chacun. **18 essais sur 18** dans la simulation d'un PFC200, dont une courroie cassée, l'antigel et une sonde invalide.

```pascal
fbFan(xEnableSystem := xRelease, xEnableFan := xRelease AND xDamper AND xDamperOpen,
    xMotorProtection := xFanOk, xV_Belt := xAirFlow,
    typConfigParameters := typFan, xQuit := fbQuit.Q,
    dwOperatingMinutes := dwFanMin, xLevel1 => xFan, xErrorFan => xFanFault);
fbFrost(xFrostMonitor := xNoFrost, rY_Heating := rController, xQuit := fbQuit.Q,
    rY => rValve, xFrostAlarmAir => xFrostAlarm);
```

Le ventilateur attend le registre : un acquittement ne le relance jamais aussitôt.

### En ST simple : pour tout projet CODESYS

<table>
<tr>
<td width="50%" valign="top"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-fr.mp4"><img src="assets/video/vehicle-airlock-fr.webp" alt="Sas véhicules"></a><br><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-fr.mp4">▶ Sas véhicules</a></b> · <a href="screens/vehicle-airlock/">écran</a> · <a href="skills/codesys-wago/examples/FB_BarrierAirlock.st"><code>FB_BarrierAirlock</code></a><br>Deux barrières, jamais ouvertes ensemble sauf en urgence</td>
<td width="50%" valign="top"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/boiler-room-fr.mp4"><img src="assets/video/boiler-room-fr.webp" alt="Chaufferie"></a><br><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/boiler-room-fr.mp4">▶ Chaufferie</a></b> · <a href="screens/boiler-room/">écran</a> · <a href="skills/codesys-wago/examples/applications/FB_BoilerRoom.st"><code>FB_BoilerRoom</code></a><br>Deux chaudières en cascade, un défaut brûleur, l'autre prend le relais</td>
</tr>
<tr>
<td width="50%" valign="top"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/air-handling-fr.mp4"><img src="assets/video/air-handling-fr.webp" alt="Centrale de traitement d'air"></a><br><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/air-handling-fr.mp4">▶ Centrale de traitement d'air</a></b> · <a href="screens/air-handling/">écran</a> · <a href="skills/codesys-wago/examples/applications/FB_AirHandling.st"><code>FB_AirHandling</code></a><br>Froid, récupération et chaud en séquence, antigel</td>
<td width="50%" valign="top"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/office-floor-fr.mp4"><img src="assets/video/office-floor-fr.webp" alt="Étage de bureaux"></a><br><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/office-floor-fr.mp4">▶ Étage de bureaux</a></b> · <a href="screens/office-floor/">écran</a> · <a href="skills/codesys-wago/examples/applications/FB_LightZone.st"><code>FB_LightZone</code></a> · <a href="skills/codesys-wago/examples/FB_Shutter.st"><code>FB_Shutter</code></a><br>Une journée entière : éclairement constant, présence, stores contre le soleil</td>
</tr>
</table>

**Mettre un écran dans votre projet**, sans agent : télécharger le dépôt, ouvrir une copie de votre projet, puis `Outils > Script > Exécuter le fichier script` et [`build_screen.py`](screens/build_screen.py). [Étapes, en anglais](screens/README.md)

<sub>Ces quatre installations ont aussi été testées en simulation par un opérateur aléatoire : 689 actions, 0 violation. Rien n'a été testé sur un automate réel.</sub>

## Résultats

<p align="center"><img src="assets/img/results-fr.svg" alt="Compilent du premier jet : sans skill 0 sur 10, skill seul 2, skill et interfaces 10, skill et pont MCP 9, puis 10 après une correction. Font le travail : premier jet 7 sur 10, après simulation 10. Besoins simples : sans skill 10 sur 10, skill seul 9." width="800"></p>

Le skill sert quand la demande passe par un module, un bus ou un serveur. Sur un besoin simple, il n'aide pas. Un seul passage par cas : un ordre de grandeur. [Méthode et demandes, en anglais](benchmark/README.md)

## Ce qu'il connaît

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

## Pour aller plus loin

- **[Documentation](guide/README.fr.md)** : applications, 13 exemples ST, 240 fiches de blocs, pièges, compatibilité
- **[Écrans isométriques](screens/README.md)** (en anglais) : installation, droits d'accès, historique, essais
- **[`isoscene`](tools/isoscene/)** (en anglais) : dessiner votre propre installation
- **[Changelog](CHANGELOG.md)** (en anglais)

## Contribuer

Issues et pull requests : corrections, fiches de blocs, résultats de compilation sur d'autres automates. Indiquer les versions de CODESYS, du package et de la bibliothèque. Ne pas soumettre de documentation éditeur, de projet client ni de document confidentiel.

## Licence

[MIT](LICENSE), hors logiciels et documentations WAGO et CODESYS. Projet non officiel, sans lien avec WAGO ni CODESYS Group ; marques de leurs propriétaires respectifs. `FB_Shutter` s'inspire de [HomeAutomation.CoDeSys3](https://github.com/MichielVanwelsenaere/HomeAutomation.CoDeSys3) (MIT), code original.
