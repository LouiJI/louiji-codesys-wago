<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/img/title-dark.svg"><img src="assets/img/title-light.svg" alt="codesys-wago" width="700"></picture></p>

<p align="center">
<a href="README.md"><img src="assets/img/lang-en.svg" alt="English"></a>&nbsp;
<a href="README.fr.md"><img src="assets/img/lang-fr-on.svg" alt="Français"></a>
</p>

<p align="center"><b>GTB et automatisme du bâtiment sur WAGO : éclairage, stores, CVC, accès, énergie<br>Skill pour agents IA : choix des blocs, code ST, compilation et simulation CODESYS V3.5</b></p>

<p align="center">
<img src="assets/img/b-codesys.svg" alt="CODESYS V3.5">
<img src="assets/img/b-wago.svg" alt="BC100, CC100, PFC">
<a href="https://github.com/johannesPettersson80/codesys-mcp-toolkit"><img src="assets/img/b-mcp-fr.svg" alt="codesys-mcp-toolkit"></a>
<a href="LICENSE"><img src="assets/img/b-lic-fr.svg" alt="Licence MIT"></a>
</p>

<p align="center"><a href="#projets">Projets</a> · <a href="#écrans-isométriques">Écrans</a> · <a href="#applications">Applications</a> · <a href="#exemples">Exemples</a> · <a href="#démarrage">Démarrage</a> · <a href="#résultat">Résultat</a> · <a href="#bâtiment">Bâtiment</a> · <a href="#fiches-de-blocs">Fiches</a> · <a href="#compatibilité">Compatibilité</a> · <a href="#référence">Référence</a></p>

Décrivez un besoin d'automatisme : l'agent choisit la bibliothèque et le bloc WAGO, écrit le code ST et vérifie la compatibilité avec l'automate.

- **Avec `codesys_pins.py`**, il connaît l'interface exacte de chaque bloc WAGO installé dans votre CODESYS : nom, type et commentaire de ses entrées et sorties.
- **Avec le pont MCP [`codesys-mcp-toolkit`](https://github.com/johannesPettersson80/codesys-mcp-toolkit)**, il compile, corrige et simule lui-même dans CODESYS.

<table>
<tr>
<td width="50%" valign="top"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-fr.mp4"><img src="assets/video/vehicle-airlock-fr.webp" alt="Sas véhicules"></a><br><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-fr.mp4">▶ Sas véhicules</a></b><br>Une voiture traverse, puis ouverture d’urgence avec un fourgon dans le sas</td>
<td width="50%" valign="top"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/boiler-room-fr.mp4"><img src="assets/video/boiler-room-fr.webp" alt="Chaufferie"></a><br><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/boiler-room-fr.mp4">▶ Chaufferie</a></b><br>Démarrage à froid, défaut brûleur, relève, sonde de départ coupée</td>
</tr>
<tr>
<td width="50%" valign="top"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/air-handling-fr.mp4"><img src="assets/video/air-handling-fr.webp" alt="Centrale de traitement d’air"></a><br><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/air-handling-fr.mp4">▶ Centrale de traitement d’air</a></b><br>Démarrage, froid dehors, antigel, redémarrage</td>
<td width="50%" valign="top"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/office-floor-fr.mp4"><img src="assets/video/office-floor-fr.webp" alt="Étage de bureaux"></a><br><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/office-floor-fr.mp4">▶ Étage de bureaux</a></b><br>Une journée entière : lumière, soleil, nuages, stores, nuit</td>
</tr>
</table>
<p align="center"><sub>Cliquer sur une image pour la vidéo, 30 s. Dessiné à partir de toutes les valeurs de la page, enregistrées dix fois par seconde dans la simulation CODESYS, lecture deux fois plus rapide.</sub></p>

<table align="center">
<tr>
<td align="center" width="200"><h3>240</h3>fiches de blocs,<br>183 testées en simulation,<br>48 sans leur matériel</td>
<td align="center" width="200"><h3>121</h3>bibliothèques indexées,<br>dont 42 WAGO France</td>
<td align="center" width="200"><h3>4</h3>applications complètes,<br>avec visualisation</td>
<td align="center" width="200"><h3>13</h3>exemples ST<br>simulés</td>
</tr>
</table>

## Projets

| Projet | Contenu | Contrôlé en simulation CODESYS |
| --- | --- | --- |
| **[Sas véhicules](screens/vehicle-airlock/)** | Écran isométrique de `FB_BarrierAirlock` · [vidéo](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-fr.mp4) | Opérateur aléatoire, 96 actions |
| **[Chaufferie](screens/boiler-room/)** | Écran isométrique de `FB_BoilerRoom` · [vidéo](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/boiler-room-fr.mp4) | Opérateur aléatoire, 90 actions |
| **[Centrale de traitement d’air](screens/air-handling/)** | Écran isométrique de `FB_AirHandling` · [vidéo](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/air-handling-fr.mp4) | Opérateur aléatoire, 102 actions |
| **[Étage de bureaux](screens/office-floor/)** | Écran isométrique de `FB_LightZone` et `FB_Shutter` · [vidéo](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/office-floor-fr.mp4) | Opérateur aléatoire, 401 actions |
| **[Historique d’événements](screens/FB_EventLog.st)** | `FB_EventLog` : 200 événements datés, pages, filtre alarmes, fichier CSV | Dates, filtre, fichier relu |
| **[4 applications](#applications)** | Chaufferie, traitement d’air, zone d’éclairage, énergie avec MQTT | 20 scénarios |
| **[13 exemples ST](#exemples)** | Pompes, volet, alarme, Modbus, barrières, consigne... · [vidéo](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/demo-fr.mp4) | Chacun ses cas |
| **[240 fiches de blocs](#fiches-de-blocs)** | Blocs WAGO : appel qui compile, comportement observé, pièges | 183 testées, 48 sans leur matériel |
| **[`codesys_pins.py`](skills/codesys-wago/scripts/codesys_pins.py)** | Lit les interfaces de tous les blocs WAGO installés dans votre CODESYS | 330 bibliothèques lues |
| **[`build_screen.py`](screens/build_screen.py)** | Crée un écran complet dans votre projet, en 1 à 2 minutes | 4 écrans, 2 langues |
| **[`isoscene`](tools/isoscene/)** | Moteur de dessin des images isométriques, en C et Python | Exemple exécuté |
| **[Comparatif](benchmark/)** | 50 demandes, avec et sans le skill, réponses jugées par un banc | 2 séries sur 5 avec un banc |

## Écrans isométriques

Quatre visualisations CODESYS natives, pilotées par les blocs de ce dépôt. Un seul script les crée dans votre projet, en français ou en anglais, avec historique des événements et droits d'accès.

**En installer un.** Sur une copie d'un projet qui a une tâche `MainTask` :

1. `Outils > Script > Exécuter le fichier script`, choisir [`screens/build_screen.py`](screens/build_screen.py), puis l'écran, la langue et la protection. Une à deux minutes. Ni agent ni pont nécessaires.
2. Activer `En ligne > Simulation`, se connecter, démarrer, ouvrir la page `Visu_...`.

Les objets de même nom sont remplacés. Avec la protection, les commandes demandent une connexion : les groupes `Operator` et `Maintenance` sont créés vides, ajoutez vos utilisateurs.

**Testé** en simulation CODESYS, un opérateur appuyant sur les boutons au hasard :

| | Durée | Actions | Contrôles | Violations |
| --- | :-: | :-: | --- | :-: |
| Sas | 24 min | 96 | deux bras levés hors urgence ou défaut | 0 |
| Chaufferie | 24 min | 90 | brûleur en marche avec un défaut ou la chaîne de sécurité ouverte, pompe arrêtée, réarmement sans acquittement, plus de 90 °C | 0 |
| Centrale de traitement d’air | 24 min | 102 | chaud et froid ensemble, ventilateur en marche en incendie ou antigel, départ avant l’ouverture des registres | 0 |
| Étage de bureaux | 24 min | 401 | montée et descente ensemble, lumière restée allumée dans une zone vide, zone occupée dans le noir | 0 |
| Bloc du sas, 40 en parallèle | 6,7 h au total | 1337 | deux barrières ouvertes, bras qui descend sur un véhicule, vert sur un bras fermé | 0 |

Non testés : WebVisu, écran tactile, connexion d'un vrai utilisateur, automate réel. Avant un vrai site, remplacer le simulateur par vos entrées et sorties. [Détails](screens/README.md)

Les images sont dessinées par [`isoscene`](tools/isoscene/), un petit moteur en C et Python : utilisez-le pour votre propre installation.

<details>
<summary><b>Sas : grafcet et feux de signalisation</b></summary>

Une barrière ne s'ouvre que si le fin de course fermé de l'autre est à TRUE, quelle que soit l'étape. `xEmergencyOpen` ouvre les deux.

```mermaid
stateDiagram-v2
    direction LR
    s0: 0 repos
    s10: 10 entrée ouverte
    s15: 15 entrée se ferme, vide
    s20: 20 entrée se ferme
    s30: 30 attente accord
    s40: 40 sortie ouverte
    s50: 50 sortie se ferme
    [*] --> s0
    s0 --> s10: demande A ou B
    s0 --> s30: véhicule dedans
    s10 --> s20: dedans, boucle libre
    s10 --> s15: personne, tWait
    s15 --> s0: fin de course fermé
    s15 --> s20: véhicule dedans
    s20 --> s30: fin de course fermé
    s30 --> s40: xExitOk
    s40 --> s50: parti depuis 1 s
    s50 --> s0: fin de course fermé
```

**Feux de signalisation.** Un par barrière, deux faces, tout au rouge au repos.

| Sortie | Face | Vert quand |
| --- | --- | --- |
| `xGreenA`, `xGreenB` | Extérieure | entrée autorisée par cette barrière, bras levé |
| `xGreenInA`, `xGreenInB` | Intérieure | sortie autorisée par cette barrière, bras levé. Les deux en ouverture d'urgence : sortie libre, aucune entrée |

</details>

## Applications

Quatre installations prêtes à adapter, 20 scénarios vérifiés en simulation.

<table>
<tr>
<td width="50%" valign="top"><a href="skills/codesys-wago/examples/applications/FB_BoilerRoom.st"><img src="assets/screens/app-boilers.png" alt="FB_BoilerRoom"></a><br><b><a href="skills/codesys-wago/examples/applications/FB_BoilerRoom.st">Chaufferie</a></b><br>2 chaudières en cascade, loi d'eau, pompe, chaîne de sécurité</td>
<td width="50%" valign="top"><a href="skills/codesys-wago/examples/applications/FB_AirHandling.st"><img src="assets/screens/app-air.png" alt="FB_AirHandling"></a><br><b><a href="skills/codesys-wago/examples/applications/FB_AirHandling.st">CTA</a></b><br>Registre, ventilateurs, batterie froide, récupération, batterie chaude, antigel, incendie</td>
</tr>
<tr>
<td width="50%" valign="top"><a href="skills/codesys-wago/examples/applications/FB_LightZone.st"><img src="assets/screens/app-light.png" alt="FB_LightZone"></a><br><b><a href="skills/codesys-wago/examples/applications/FB_LightZone.st">Éclairage par zone</a></b><br>Présence, éclairement constant, boutons-poussoirs, DALI</td>
<td width="50%" valign="top"><a href="skills/codesys-wago/examples/applications/FB_EnergyLog.st"><img src="assets/screens/app-energy.png" alt="FB_EnergyLog"></a><br><b><a href="skills/codesys-wago/examples/applications/FB_EnergyLog.st">Suivi d'énergie</a></b><br>Jour, mois, pointe, tampon pendant une coupure réseau, MQTT</td>
</tr>
</table>

Banc de test et mise en œuvre : [`examples/applications/`](skills/codesys-wago/examples/applications/). Raccordement DALI, compteur 750-494 et MQTT : [`PRG_AppsBus.st`](skills/codesys-wago/examples/applications/PRG_AppsBus.st), compilé uniquement.

## Exemples

<p align="center"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/demo-fr.mp4"><img src="assets/demo-fr.gif" alt="FB_TwoPumps, FB_Shutter, FB_Alarm et FB_HeatingCircuit en simulation" width="820"></a></p>
<p align="center"><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/demo-fr.mp4">▶ Voir la vidéo</a></b></p>
<p align="center"><sub>Quatre exemples du dépôt. Valeurs lues dans la simulation CODESYS, lecture accélérée.</sub></p>

| Fichier | Vérifié en simulation | Visu |
| --- | --- | :-: |
| [`PRG_Light`](skills/codesys-wago/examples/PRG_Light.st) | Télérupteur, maintien, commandes centralisées | [png](assets/screens/light.png) |
| [`PRG_StairLight`](skills/codesys-wago/examples/PRG_StairLight.st) | Préavis d'extinction à 30 %, relance pendant le préavis | [png](assets/screens/stairs.png) |
| [`FB_HeatingCircuit`](skills/codesys-wago/examples/FB_HeatingCircuit.st) | Loi d’eau, arrêt été, antigel, défaut sonde (5 cas) | [png](assets/screens/heating.png) |
| [`FB_ModbusTcpRead`](skills/codesys-wago/examples/FB_ModbusTcpRead.st) | Chemin d’erreur uniquement (port fermé) | [png](assets/screens/modbus.png) |
| [`FB_Shutter`](skills/codesys-wago/examples/FB_Shutter.st) | Position, verrouillage, temps de repos moteur ≥ 502 ms | [png](assets/screens/shutter.png) |
| [`FB_TwoPumps`](skills/codesys-wago/examples/FB_TwoPumps.st) | Permutation, secours, interverrouillage, temps de repos ≥ 554 ms (8 cas) | [png](assets/screens/pumps.png) |
| [`FB_AnalogInput`](skills/codesys-wago/examples/FB_AnalogInput.st) | Mise à l'échelle, filtre, défaut, valeur de repli (6 cas) | [png](assets/screens/analog.png) |
| [`FB_Alarm`](skills/codesys-wago/examples/FB_Alarm.st) | Temporisation, acquittement, retour à la normale (6 cas) | [png](assets/screens/alarm.png) |
| [`FB_HmiSetpoint`](skills/codesys-wago/examples/FB_HmiSetpoint.st) | Droits d'accès, limites, variation maximale, NaN | [png](assets/screens/setpoint.png) |
| [`FB_CommWatchdog`](skills/codesys-wago/examples/FB_CommWatchdog.st) | Communication établie, perdue, rétablie | [png](assets/screens/watchdog.png) |
| [`FB_Barrier`](skills/codesys-wago/examples/FB_Barrier.st) | Course, obstacle, bras bloqué, protection moteur, fins de course incohérents, ouverture d'urgence | |
| [`FB_BarrierAirlock`](skills/codesys-wago/examples/FB_BarrierAirlock.st) | Deux sens, demandes simultanées, personne n'entre, second contrôle, alarme feu, barrière forcée, reprise. Essai aléatoire : 6,7 h, 1152 passages, 1337 perturbations, 0 violation | [mp4](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-fr.mp4) |
| [`FB_RealGuard`](skills/codesys-wago/examples/FB_RealGuard.st) | NaN, infini, hors plage, valeur de repli, régulateur en aval non perturbé | |

Vérifiés en simulation, sans fonction de sécurité machine. Visualisations : [reconstruction](skills/codesys-wago/examples/demo/README.md).

<details>
<summary><b>Extrait : sélection de la pompe dans FB_TwoPumps</b></summary>

```pascal
usiNext := usiDuty;
IF usiDuty = 1 AND xFault1 AND NOT xFault2 THEN
    usiNext := 2;
ELSIF usiDuty = 2 AND xFault2 AND NOT xFault1 THEN
    usiNext := 1;
ELSIF tRun >= tChangeover AND NOT xFault1 AND NOT xFault2 THEN
    usiNext := 3 - usiDuty;
END_IF
```

</details>

## Démarrage

| | Skill seul | + interfaces | + pont MCP |
| --- | :-: | :-: | :-: |
| Choix du bloc, code ST, diagnostic | ✅ | ✅ | ✅ |
| Compatibilité BC100, CC100, PFC200 | ✅ | ✅ | ✅ |
| Conseils de visualisation et de cybersécurité | ✅ | ✅ | ✅ |
| Interface exacte des blocs installés | 240 fiches | ✅ | ✅ |
| Compilation et correction des erreurs | ❌ | ❌ | ✅ |
| Tests en simulation | ❌ | ❌ | ✅ |
| Génération des visualisations | ❌ | ❌ | ✅ |
| [Écrans isométriques](#écrans-isométriques), installés par un script | avec CODESYS | ✅ | ✅ |
| Nécessite | | CODESYS | CODESYS, Node.js |

**1. Installer le skill**

Application Claude : **[télécharger `codesys-wago.skill`](https://github.com/LouiJI/louiji-codesys-wago/raw/main/dist/codesys-wago.skill)** et l'importer dans les réglages des skills, si l'abonnement et l'organisation le permettent. Pas besoin de git.

Claude Code :

```bash
git clone https://github.com/LouiJI/louiji-codesys-wago.git
mkdir -p ~/.claude/skills
cp -r louiji-codesys-wago/skills/codesys-wago ~/.claude/skills/
```

<details>
<summary>PowerShell</summary>

```powershell
git clone https://github.com/LouiJI/louiji-codesys-wago.git
New-Item -ItemType Directory -Force "$HOME\.claude\skills" | Out-Null
Copy-Item -Recurse -Force louiji-codesys-wago\skills\codesys-wago "$HOME\.claude\skills\"
```

</details>

**2. Lui donner l'interface de vos blocs** (recommandé, environ 3 minutes)

L'interface d'un bloc, ce sont ses entrées et ses sorties : `VAR_INPUT`, `VAR_OUTPUT` et `VAR_IN_OUT`. Un seul nom faux, et le programme ne compile pas.

Dans CODESYS, ouvrir un petit projet avec un automate WAGO, puis `Outils > Script > Exécuter le fichier script` et choisir `~/.claude/skills/codesys-wago/scripts/codesys_pins.py`.

Choisir la deuxième option : le script lit toutes les bibliothèques WAGO installées, soit 22 745 objets de 330 bibliothèques sur le poste de test. Ni pont ni documentation nécessaires. Le résultat reste dans le skill, sur votre poste, dans `references/local/`, ignoré par git. Avec l'application Claude, lancer le script depuis n'importe quel dossier et joindre à la conversation le fichier obtenu, `pins-codesys.txt`.

**3. Ajouter le pont MCP** (facultatif)

<details>
<summary><b>Installer le pont</b></summary>

Requis : Windows, CODESYS V3.5 avec l'add-on Scripting (testé avec 3.5.22.10), Node.js ≥ 20 et le package WAGO Devices and Libraries de l'automate cible. Pont testé en version 2.16.1.

```bash
npm install -g @codesys/mcp-toolkit
```

```json
{
  "mcpServers": {
    "codesys": {
      "command": "codesys-mcp-tool",
      "args": ["--workspace", "C:\\PLC\\Projects"]
    }
  }
}
```

Emplacement du fichier et autres clients MCP : [documentation du pont](https://github.com/johannesPettersson80/codesys-mcp-toolkit#quick-start).

</details>

> [!WARNING]
> Le pont modifie et enregistre le projet ouvert. Travailler sur une copie ou sous gestion de versions.

**4. Demander**

```text
CTA double flux, batterie chaude et froide, roue, 2 ventilateurs sur variateur, antigel. FB, tests, puis simuler.
Sas véhicules à deux barrières : badge, boucles au sol, photocellules, ouverture sur alarme feu.
PFC200, 2 pompes, permutation toutes les 24 h, secours sur défaut. Écrire le FB et les tests, puis simuler.
BC100, compteur Modbus TCP, FC3, 10 registres, publication MQTT. Donner les blocs et le code.
C32 sur l'entrée aData de FbPublishMQTT_2 : cause et correction.
```

```text
besoin ─> bloc ─> ST ─> compilation ─> simulation ─> code + preuve
                  ^         │               │
                  └─────────┴──── erreur ───┘
```

L'agent vérifie l'interface des blocs ou liste les entrées et sorties à contrôler, annonce le niveau de preuve (compilé, simulé, banc, site) et n'agit pas sur un automate réel sans demande explicite.

## Résultat

**Est-ce que ça compile ?** Dix demandes sur des blocs WAGO tirés au sort, souvent rares. Programmes qui compilent du premier jet :

| Sans skill | Skill seul | Skill + interfaces lues dans CODESYS | Skill + pont MCP |
| :-: | :-: | :-: | :-: |
| 0 / 10 | 2 / 10 | **10 / 10** | 9 / 10, puis 10 / 10 après une correction |

**Est-ce que ça fait le travail ?** Dix autres demandes, tirées au sort parmi les blocs simulables, jugées par un [banc de test](benchmark/bench-4.st) écrit avant toute réponse. Skill, interfaces et pont MCP :

| | Compilent | Font le travail |
| --- | :-: | :-: |
| Premier jet | 10 / 10 | 7 / 10 |
| **Après simulation et correction par l'agent** | 10 / 10 | **10 / 10** |

- **Un programme qui compile n'est pas terminé.** Avec le pont, le skill demande maintenant à l'agent de simuler son code avant de le livrer. Sans le pont, testez-le vous-même.
- Sur des blocs plus rares, sans simulation, seuls 0 à 2 programmes sur les 4 testables faisaient le travail.
- **Sur des besoins simples, le skill n'aide pas.** Dix demandes du bâtiment dont tous les chiffres sont donnés : 10 / 10 sans le skill, tout en ST simple, 9 / 10 avec. L'échec vient d'une fiche incomplète, corrigée depuis. Le skill demande maintenant du ST simple dans ces cas. Il sert quand la demande passe par un module, un bus, un compteur ou un serveur.
- Un seul passage par cas : un ordre de grandeur, pas une statistique. Rien n'a été testé sur un automate réel.

[Méthode, demandes et résultats précédents](benchmark/README.md)

## Bâtiment

| Lot | Fonctions couvertes par les fiches | Code ST testé |
| --- | --- | --- |
| **Éclairage** | Bouton-poussoir, gradation, éclairement constant, présence, lumière du jour, scènes, cloisons mobiles, cage d'escalier, RGB, DALI | `FB_LightZone`, `PRG_StairLight` |
| **Stores** | Priorités, lamelles, vent par façade, gel, crépuscule, aide au chauffage et au froid, SMI | `FB_Shutter` |
| **CTA** | Séquence froid / récupération / chaud, ventilateurs 1 à 3 vitesses et variateur, VAV, registres, récupération à plaques, à roue et glycol, antigel, filtres, rafraîchissement nocturne | `FB_AirHandling` |
| **Chauffage, froid** | Loi d'eau, cascade de 2 chaudières, ECS, légionelles, circuits mélangés, optimisation de relance, consigne d'eau glacée | `FB_BoilerRoom`, `FB_HeatingCircuit` |
| **Pompes, redondance** | Permutation, secours sur défaut, heures de marche, dégommage | `FB_TwoPumps` |
| **Accès** | Barrière véhicules, sas à deux barrières interverrouillées, [écran isométrique](#écrans-isométriques) | `FB_Barrier`, `FB_BarrierAirlock` |
| **Énergie** | Modbus, M-Bus, 750-494 / 495, Linky, cumuls jour et mois, MQTT | `FB_EnergyLog` |
| **Programmes horaires** | Hebdomadaire, périodes spéciales, jours fériés français, heure d'été | Fiches |

## Fiches de blocs

Chaque fiche donne l'usage, un appel qui compile et les pièges. Exemple, `FbFan_1Level` :

```pascal
fbFan(xEnableFan := xRequest, xRepairSwitch := xRepairOk, xMotorProtection := xMotorOk,
    xV_Belt := xFlowOk, typConfigParameters := typFan, xQuit := xQuit,
    dwOperatingMinutes := dwFanMin, xLevel1 => xFan, xErrorFan => xFanFault);
```

- **Observé :** perte de débit → arrêt, `xErrorFan` maintenu jusqu'au front montant de `xQuit`.
- **Piège :** `xEnableFan` toujours à TRUE → redémarrage immédiat à l'acquittement.

| Domaine | Fiches | Exemples |
| --- | :-: | --- |
| Éclairage, stores, météo | 35 | `FbLatchingRelay` `FbDimDoubleButton` `FbMacroConstantLightControl` `FbLightControl_02_Segments` `FbSunshadeActuator` `FbWindAlarm` |
| CVC | 62 | `FbSequenceController` `FbPIDController` `FbFan_FC` `FbVolumeFlowRegulator` `FbRotaryHeatExchanger` `FbHeatingCharacteristics` `FbDHWController` `FbModulatingBoiler` `FbRedundancyUnits` |
| Valeurs analogiques, régulation, signaux de test | 41 | `Fu4Point` `FbLowPassFilterAI` `Fb_PID_01` `Fb_PWM_01` `FbHysteresis` `FbImpulseCounter` `FbSEQ_GEN` |
| Dates et programmes horaires | 23 | `FbMultipleScheduleWeekly` `FbSpecialPeriod` `FuIsDaylightSavingTimeEU` `FuIsActiveTime` `FuWeekdayOfMonth` |
| Bus, capteurs, énergie | 32 | `FbMbMasterTcp` `FbDaliMaster` `FbDPT_Bool_pro` `FbMBusHeat` `FbSMI_Move_Pos` `FbGENIbusMagna3_Pump` `FbAC_Compact_495` |
| Réseau, fichiers, texte, couleur | 31 | `FbHTTPs_Get_2` `FbSmtpSendMail` `Fb_JSON_ParseAndModify` `FbDatalogger` `FbMySql_Execute` `FuTEMP_to_RGB` |
| WAGO France | 16 | `FbTeleInfoBasic` `FbFilPilote` `FbPermut2Pumps` `FbCommandOpenVPN` `FbNTPconfig` |

**183 fiches sur 240 donnent le comportement observé en simulation.** Quelques écarts entre ce que le nom d'une entrée ou d'une sortie laisse croire et ce que fait le bloc :

| Bloc | Observé | À faire |
| --- | --- | --- |
| `FbPIDController`, `FbLowPassFilter`, `FbCascadeController`, `Fb_PID_01` | Un NaN de 2 s → sortie bloquée définitivement, `xEnable` ne la libère pas | [`FB_RealGuard`](skills/codesys-wago/examples/FB_RealGuard.st) avant le bloc |
| `FbModulatingBoiler`, `Fb2LevelBoiler` | `bLeadBoiler` = son propre numéro → allure de base seule ; une cascade câblée ainsi est tombée à 31 °C | Laisser `bLeadBoiler` à 0 |
| `FbFan_FC`, `FbPumpFC` | `xErrorFC` → bypass après `tBypassDelay`, retour automatique, `xErrorFan` / `xErrorPump` restent à FALSE | Créer l'alarme depuis le contact du variateur |
| `FbStartStop` | Redémarre seul quand `xSystemError` disparaît | Mémoriser le défaut avant : `FbCollectiveMalfunction` |
| `FbValveAndPump` | Pompe en marche tant que la vanne dépasse 3 %, même avec `xEnablePump` à FALSE | `xEnablePumpViaEnableAndValve := TRUE` |
| `FbSequenceCooling` | 100 % à `rX1`, 0 % à `rX2` : plein froid tant que `rY` vaut 0 | Autoriser la vanne par l'ordre de marche |
| `FbSequenceHeating` | `xErrorSequence` ne ferme pas la vanne | Forcer la sortie sur défaut |
| `FbPIDController2PIDSets` | `rDeviation` agit en % de la consigne | Le calculer depuis la consigne |
| `FbLowPassFilter` | Hors limite, sortie = `rDefaultValue`, 0 par défaut | Choisir une valeur de repli sûre |
| `FbWindAlarm` | Capteur figé : `xError`, sans `xWindAlarm` | Remonter les stores sur l'un ou l'autre |
| `FbCalculatedSupplyTemperature` | Rampe en K par minute : 41 min de 30 à 71 °C | Adapter `rStepRangeRamp` |
| `Fu10Point` | Extrapole après le dernier point | `LIMIT` sur l'entrée |

**48 autres blocs ont besoin d'un module, d'un bus ou d'un serveur.** Leur fiche dit comment ils réagissent quand il manque, souvent sans aucune erreur :

| Bloc | Matériel absent | Que faire |
| --- | --- | --- |
| `FbMbMasterSerial` | `I_Port` non raccordé : le premier `xTrigger` **arrête toute l'application**. Aucun avertissement à la compilation | Raccorder `I_Port` |
| `FbMpBusRoomSensor` | 0 °C, aucun défaut, état « OK » | N'utiliser les valeurs que si `xReady` |
| `FbEnoceanA50205_TempSensor` | 20,0 °C, jamais mesurés | N'utiliser la valeur que si `xValid` |
| `FbPublishMQTT_2` | `xTrigger` retombe, `xError` reste à FALSE : message perdu | Surveiller la connexion à part |
| `FbSnmpManager_Get` | `xDone` à TRUE, `xError` à FALSE | Contrôler les données |
| `FbMBusHeat`, `Fb_DB_ReadWrite` | Le déclenchement reste à TRUE sans fin | Ajouter une limite de temps |

Pour les 9 derniers, l'appel est seulement compilé. `FbCalculateSunPosition`, `FbCalculateSunriseSunset`, `FbSunshadeSlatTracking` et `FbWeekend` donnent un résultat faux en simulation : à contrôler sur l'automate.

Fiches : [`blocks.md`](skills/codesys-wago/references/blocks.md), [`blocks-building.md`](skills/codesys-wago/references/blocks-building.md), [`blocks-more.md`](skills/codesys-wago/references/blocks-more.md). Tous les noms de blocs : [`library-index.md`](skills/codesys-wago/references/library-index.md).

## Compatibilité

Un bloc par bibliothèque, compilé avec génération de code sous CODESYS 3.5.22.10.

| Bibliothèques | BC100<br>750-8001 | CC100<br>751-9301 | PFC200<br>750-8212 |
| --- | :-: | :-: | :-: |
| Building, BuildingHVAC, Scheduler | ✅ | ✅ | ✅ |
| PlcModbus, DALI, KNX_02, M_Bus, MP_Bus, SMI | ✅ | ✅ | ✅ |
| Cloud (MQTT), JSON | ✅ | ✅ | ✅ |
| Teleinfo_FR, FilPilote_FR | ✅ | ✅ | ✅ |
| HTTP, Mail, FTP, SNMP (manager), ConfigTool | ❌ | ✅ | ✅ |

Extrait. PFC100 : non compilé. [25 bibliothèques, versions et causes des échecs](skills/codesys-wago/references/compatibility.md).

## Référence

<details>
<summary><b>Contenu du dépôt</b></summary>

| Élément | Description |
| --- | --- |
| [`SKILL.md`](skills/codesys-wago/SKILL.md) | Point d'entrée, règles de travail, routage vers les références |
| [`references/solutions.md`](skills/codesys-wago/references/solutions.md) | Table besoin → bibliothèque → bloc |
| [`references/blocks.md`](skills/codesys-wago/references/blocks.md) | 32 fiches : entrées et sorties, appel compilé, comportement observé, pièges |
| [`references/blocks-more.md`](skills/codesys-wago/references/blocks-more.md) | 98 fiches : appel compilé, comportement observé pour 50 d'entre elles, pièges |
| [`references/blocks-building.md`](skills/codesys-wago/references/blocks-building.md) | 110 fiches bâtiment : éclairage, stores, CTA, chauffage, régulation, dates. Toutes compilées et simulées |
| [`references/library-index.md`](skills/codesys-wago/references/library-index.md) | 79 bibliothèques (1873 blocs et fonctions) et 42 bibliothèques WAGO France, bloc d'entrée de chacune |
| [`references/compatibility.md`](skills/codesys-wago/references/compatibility.md) | 25 bibliothèques × 3 automates, migration 3.5.22.10 → 3.5.22.60 |
| [`references/controllers.md`](skills/codesys-wago/references/controllers.md) | Mémoire, RETAIN, E/S, particularités par automate |
| [`references/commissioning.md`](skills/codesys-wago/references/commissioning.md) | IP, application de boot, firmware, sauvegarde, LED, défauts |
| [`references/st-and-tests.md`](skills/codesys-wago/references/st-and-tests.md) | Conventions ST, codes d'erreur du compilateur, tests en simulation |
| [`references/visualization.md`](skills/codesys-wago/references/visualization.md) | Structure des pages, alarmes, droits, WebVisu, scènes dessinées par script |
| [`references/security.md`](skills/codesys-wago/references/security.md) | Avis de sécurité, durcissement, protocoles, audit |
| [`references/working-method.md`](skills/codesys-wago/references/working-method.md) | Méthode : périmètre, modification minimale, preuve |
| [`examples/`](skills/codesys-wago/examples/) | 13 exemples ST et 10 visualisations de test |
| [`examples/applications/`](skills/codesys-wago/examples/applications/) | 4 applications complètes, banc de test, 4 visualisations |
| [`screens/`](screens/) | 4 écrans isométriques, script de création, bloc d’historique `FB_EventLog` |
| [`tools/isoscene/`](tools/isoscene/) | Moteur de dessin des écrans, et leurs scènes |
| [`benchmark/`](benchmark/) | Comparaison avec et sans le skill |
| [`scripts/codesys_pins.py`](skills/codesys-wago/scripts/codesys_pins.py) | Interface des blocs WAGO installés, lue dans CODESYS |
| [`dist/codesys-wago.skill`](dist/codesys-wago.skill) | Le skill en un seul fichier, produit par [`build-skill.sh`](scripts/build-skill.sh) |
| [`scripts/wago_docs.py`](skills/codesys-wago/scripts/wago_docs.py) | Recherche locale dans la documentation WAGO |

</details>

<details>
<summary><b>Ordre de vérification d'une interface de bloc</b></summary>

1. avec le pont : `get_signature`, interface de la version installée ;
2. interface lue par `codesys_pins.py` ;
3. fiche dans `blocks.md`, `blocks-more.md` ou `blocks-building.md` ;
4. documentation locale, via `wago_docs.py show <bloc>` ;
5. à défaut, code marqué « non compilé » et entrées et sorties à contrôler listées.

</details>

<details>
<summary><b>Recherche dans une documentation WAGO locale</b></summary>

`wago_docs.py` cherche dans une documentation locale. Aucune documentation WAGO ou CODESYS n'est distribuée dans ce dépôt.

| Commande | Effet |
| --- | --- |
| `setup <dossier>` | Enregistre le dossier dans `~/.codesys-wago.json` |
| `pack` | Copie les documentations de bibliothèques dans le skill installé, pour un usage privé |
| `find <mots>` | Cherche un bloc par besoin, en anglais |
| `show <bloc> [--example]` | Affiche l'interface d'un bloc |
| `lib <nom> [--all]` | Liste le contenu d'une bibliothèque |
| `libs [filtre]` | Liste les bibliothèques documentées |
| `grep <motif> [--file F]` | Cherche dans les `.txt`, `.md`, `.html`, `.pdf` |

```bash
python skills/codesys-wago/scripts/wago_docs.py setup "C:/docs/wago"
python skills/codesys-wago/scripts/wago_docs.py show FbLatchingRelay
```

- Fichiers de bibliothèque attendus : `<Bibliothèque>_v<version>_Complete_Documentation`, en `.txt` ou `.md`.
- `pack` : la copie est lue ensuite sans `setup`, y compris là où le dossier d'origine n'est pas accessible. `references/local/` est ignoré par git, à ne pas redistribuer.
- PDF : `pdftotext` ou `pypdf` requis.
- `grep` exclut les fichiers marqués internes ou confidentiels quand la mention est lisible en texte. `--include-internal` lève l'exclusion.

</details>

<details>
<summary><b>Données et confidentialité</b></summary>

- `codesys_pins.py` : s'exécute dans CODESYS, hors ligne, et écrit un seul fichier texte. Pour lire toutes les bibliothèques installées, il les ajoute à une copie du projet, qui ne sert qu'à la lecture. Il s'appuie sur un service de CODESYS non documenté : testé avec 3.5.22.10.
- `wago_docs.py` : lecture du dossier configuré ou de la copie privée du skill, aucune connexion réseau.
- Les extraits trouvés sont transmis à l'agent utilisé, comme tout fichier qu'il lit.
- `codesys-mcp-toolkit` : projet tiers, voir sa [section Safety](https://github.com/johannesPettersson80/codesys-mcp-toolkit#safety).

</details>

## Contribuer

Issues et pull requests : corrections, fiches de blocs, résultats de compilation sur d'autres automates. Indiquer les versions de CODESYS, du package et de la bibliothèque. Ne pas soumettre de documentation éditeur, de projet client ni de document confidentiel.

## Licence

[MIT](LICENSE), hors logiciels et documentations WAGO et CODESYS. Projet non officiel, sans lien avec WAGO ni CODESYS Group ; marques de leurs propriétaires respectifs. `FB_Shutter` s'inspire de [HomeAutomation.CoDeSys3](https://github.com/MichielVanwelsenaere/HomeAutomation.CoDeSys3) (MIT), code original.
