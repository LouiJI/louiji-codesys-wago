<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/img/title-dark.svg"><img src="assets/img/title-light.svg" alt="codesys-wago" width="700"></picture></p>

<p align="center">
<a href="README.md"><img src="assets/img/lang-en.svg" alt="English"></a>&nbsp;
<a href="README.fr.md"><img src="assets/img/lang-fr-on.svg" alt="Français"></a>
</p>

<p align="center"><b>Skill pour agents IA : choix des blocs WAGO, code ST, compilation et simulation CODESYS V3.5</b></p>

<p align="center">
<img src="assets/img/b-codesys.svg" alt="CODESYS V3.5">
<img src="assets/img/b-wago.svg" alt="BC100, CC100, PFC">
<a href="https://github.com/johannesPettersson80/codesys-mcp-toolkit"><img src="assets/img/b-mcp-fr.svg" alt="codesys-mcp-toolkit"></a>
<a href="LICENSE"><img src="assets/img/b-lic-fr.svg" alt="Licence MIT"></a>
</p>

<p align="center"><a href="#résultat">Résultat</a> · <a href="#démarrage">Démarrage</a> · <a href="#applications">Applications</a> · <a href="#exemples">Exemples</a> · <a href="#fiches-de-blocs">Fiches</a> · <a href="#compatibilité">Compatibilité</a> · <a href="#référence">Référence</a></p>

Décrivez un besoin d'automatisme : l'agent choisit la bibliothèque et le bloc WAGO, écrit le code ST et vérifie la compatibilité avec l'automate.

- **Avec `codesys_pins.py`**, il connaît l'interface exacte de chaque bloc WAGO installé dans votre CODESYS : nom, type et commentaire de ses entrées et sorties.
- **Avec le pont MCP [`codesys-mcp-toolkit`](https://github.com/johannesPettersson80/codesys-mcp-toolkit)**, il compile, corrige et simule lui-même dans CODESYS.

<p align="center"><img src="assets/demo-fr.gif" alt="FB_TwoPumps, FB_Shutter, FB_Alarm et FB_HeatingCircuit en simulation" width="820"></p>
<p align="center"><sub>Quatre exemples du dépôt. Valeurs lues dans la simulation CODESYS, lecture accélérée.</sub></p>

<table align="center">
<tr>
<td align="center" width="200"><h3>130</h3>fiches de blocs,<br>73 testées en simulation</td>
<td align="center" width="200"><h3>121</h3>bibliothèques indexées,<br>dont 42 WAGO France</td>
<td align="center" width="200"><h3>4</h3>applications complètes,<br>avec visualisation</td>
<td align="center" width="200"><h3>10</h3>exemples ST<br>simulés</td>
</tr>
</table>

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
- Un seul passage par cas : un ordre de grandeur, pas une statistique. Rien n'a été testé sur un automate réel.

[Méthode, demandes et résultats précédents](benchmark/README.md)

## Démarrage

| | Skill seul | + interfaces | + pont MCP |
| --- | :-: | :-: | :-: |
| Choix du bloc, code ST, diagnostic | ✅ | ✅ | ✅ |
| Compatibilité BC100, CC100, PFC200 | ✅ | ✅ | ✅ |
| Conseils de visualisation et de cybersécurité | ✅ | ✅ | ✅ |
| Interface exacte des blocs installés | 130 fiches | ✅ | ✅ |
| Compilation et correction des erreurs | ❌ | ❌ | ✅ |
| Tests en simulation | ❌ | ❌ | ✅ |
| Génération des visualisations | ❌ | ❌ | ✅ |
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
| Éclairage, stores, météo | 18 | `FbLatchingRelay` `FbDimDoubleButton` `FbMacroConstantLightControl` `FbSunshadeActuator` `FbWindAlarm` `FbCalculateSunriseSunset` |
| CVC | 39 | `FbHeatingCharacteristics` `FbPIDController` `FbPump` `FbFan_2Level` `FbModulatingBoiler` `FbDHWController` `FbPlateHeatExchanger` |
| Signaux, compteurs, programmes horaires | 7 | `Fu2Point` `FbHysteresis` `FbImpulseCounter` `FbOperatingHours_01` `FbScheduleWeekly` |
| Bus, capteurs, énergie | 32 | `FbMbMasterTcp` `FbDaliMaster` `FbDPT_Bool_pro` `FbMBusHeat` `FbSMI_Move_Pos` `FbEnoceanF60201_RockerSwitch_2_Rocker` `FbGENIbusMagna3_Pump` `FbAC_Compact_495` |
| Réseau, fichiers, système | 18 | `FbHTTPs_Get_2` `FbSmtpSendMail` `Fb_JSON_Writer_01` `FbDatalogger` `FbMySql_Execute` `Fb_DB_ReadWrite` |
| WAGO France | 16 | `FbTeleInfoBasic` `FbFilPilote` `FbPermut2Pumps` `FbCommandOpenVPN` `FbHttpsGet` `FbNTPconfig` |

73 fiches indiquent aussi ce que le bloc a fait en simulation : par exemple un ventilateur qui passe en bypass sans signaler son défaut, ou un capteur de vent figé qui ne donne pas d'alarme. Les 57 autres ont besoin d'un module, d'un bus, d'un serveur ou de fichiers : leur appel est seulement compilé. `FbCalculateSunPosition` et `FbCalculateSunriseSunset` donnent des valeurs fausses en simulation : à contrôler sur l'automate.

Fiches : [`blocks.md`](skills/codesys-wago/references/blocks.md), [`blocks-more.md`](skills/codesys-wago/references/blocks-more.md). Tous les noms de blocs : [`library-index.md`](skills/codesys-wago/references/library-index.md).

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
| [`references/library-index.md`](skills/codesys-wago/references/library-index.md) | 79 bibliothèques (1873 blocs et fonctions) et 42 bibliothèques WAGO France, bloc d'entrée de chacune |
| [`references/compatibility.md`](skills/codesys-wago/references/compatibility.md) | 25 bibliothèques × 3 automates, migration 3.5.22.10 → 3.5.22.60 |
| [`references/controllers.md`](skills/codesys-wago/references/controllers.md) | Mémoire, RETAIN, E/S, particularités par automate |
| [`references/commissioning.md`](skills/codesys-wago/references/commissioning.md) | IP, application de boot, firmware, sauvegarde, LED, défauts |
| [`references/st-and-tests.md`](skills/codesys-wago/references/st-and-tests.md) | Conventions ST, codes d'erreur du compilateur, tests en simulation |
| [`references/visualization.md`](skills/codesys-wago/references/visualization.md) | Structure des pages, alarmes, droits, WebVisu |
| [`references/security.md`](skills/codesys-wago/references/security.md) | Avis de sécurité, durcissement, protocoles, audit |
| [`references/working-method.md`](skills/codesys-wago/references/working-method.md) | Méthode : périmètre, modification minimale, preuve |
| [`examples/`](skills/codesys-wago/examples/) | 10 exemples ST et 10 visualisations de test |
| [`examples/applications/`](skills/codesys-wago/examples/applications/) | 4 applications complètes, banc de test, 4 visualisations |
| [`benchmark/`](benchmark/) | Comparaison avec et sans le skill |
| [`scripts/codesys_pins.py`](skills/codesys-wago/scripts/codesys_pins.py) | Interface des blocs WAGO installés, lue dans CODESYS |
| [`dist/codesys-wago.skill`](dist/codesys-wago.skill) | Le skill en un seul fichier, produit par [`build-skill.sh`](scripts/build-skill.sh) |
| [`scripts/wago_docs.py`](skills/codesys-wago/scripts/wago_docs.py) | Recherche locale dans la documentation WAGO |

</details>

<details>
<summary><b>Ordre de vérification d'une interface de bloc</b></summary>

1. avec le pont : `get_signature`, interface de la version installée ;
2. interface lue par `codesys_pins.py` ;
3. fiche dans `blocks.md` ou `blocks-more.md` ;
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
