# Documentation

[← Retour aux démos](../README.fr.md) · [English](../guide/README.md)

[Applications](#applications) · [Exemples ST](#exemples-st) · [Outils](#outils) · [Installation en détail](#installation-en-détail) · [Fiches de blocs](#fiches-de-blocs) · [Compatibilité](#compatibilité) · [Référence](#référence)

## Applications

Cinq installations prêtes à adapter, 38 scénarios vérifiés en simulation. [`FB_SupplyAirUnit`](../skills/codesys-wago/examples/applications/FB_SupplyAirUnit.st) est fait de huit blocs de WagoAppBuildingHVAC, les quatre autres de ST simple. [Banc de test et mise en œuvre](../skills/codesys-wago/examples/applications/)

<p align="center"><a href="../screens/supply-air/"><img src="../assets/video/supply-air-fr.webp" alt="Soufflage d'atelier, avec huit blocs WAGO" width="720"></a></p>

<table>
<tr>
<td width="50%" valign="top"><a href="../skills/codesys-wago/examples/applications/FB_BoilerRoom.st"><img src="../assets/screens/app-boilers.png" alt="FB_BoilerRoom"></a><br><b><a href="../skills/codesys-wago/examples/applications/FB_BoilerRoom.st">Chaufferie</a></b><br>2 chaudières en cascade, loi d'eau, pompe, chaîne de sécurité</td>
<td width="50%" valign="top"><a href="../skills/codesys-wago/examples/applications/FB_AirHandling.st"><img src="../assets/screens/app-air.png" alt="FB_AirHandling"></a><br><b><a href="../skills/codesys-wago/examples/applications/FB_AirHandling.st">CTA</a></b><br>Registre, ventilateurs, batterie froide, récupération, batterie chaude, antigel, incendie</td>
</tr>
<tr>
<td width="50%" valign="top"><a href="../skills/codesys-wago/examples/applications/FB_LightZone.st"><img src="../assets/screens/app-light.png" alt="FB_LightZone"></a><br><b><a href="../skills/codesys-wago/examples/applications/FB_LightZone.st">Éclairage par zone</a></b><br>Présence, éclairement constant, boutons-poussoirs, DALI</td>
<td width="50%" valign="top"><a href="../skills/codesys-wago/examples/applications/FB_EnergyLog.st"><img src="../assets/screens/app-energy.png" alt="FB_EnergyLog"></a><br><b><a href="../skills/codesys-wago/examples/applications/FB_EnergyLog.st">Suivi d'énergie</a></b><br>Jour, mois, pointe, tampon pendant une coupure réseau, MQTT</td>
</tr>
</table>

Raccordement DALI, compteur 750-494 et MQTT : [`PRG_AppsBus.st`](../skills/codesys-wago/examples/applications/PRG_AppsBus.st), compilé uniquement.

## Exemples ST

Petits blocs à copier, chacun vérifié en simulation. Sans fonction de sécurité machine.

<p align="center"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/demo-fr.mp4"><img src="../assets/demo-fr.gif" alt="FB_TwoPumps, FB_Shutter, FB_Alarm et FB_HeatingCircuit en simulation" width="820"></a></p>
<p align="center"><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/demo-fr.mp4">▶ Voir la vidéo</a></b></p>
<p align="center"><sub>Quatre exemples du dépôt. Valeurs lues dans la simulation CODESYS, lecture accélérée.</sub></p>

| Lot | Code ST du dépôt |
| --- | --- |
| **Éclairage** | [`PRG_Light`](../skills/codesys-wago/examples/PRG_Light.st) · [`PRG_StairLight`](../skills/codesys-wago/examples/PRG_StairLight.st) · [`FB_LightZone`](../skills/codesys-wago/examples/applications/FB_LightZone.st) |
| **Stores** | [`FB_Shutter`](../skills/codesys-wago/examples/FB_Shutter.st) |
| **Chauffage, ventilation** | [`FB_HeatingCircuit`](../skills/codesys-wago/examples/FB_HeatingCircuit.st) · [`FB_BoilerRoom`](../skills/codesys-wago/examples/applications/FB_BoilerRoom.st) · [`FB_AirHandling`](../skills/codesys-wago/examples/applications/FB_AirHandling.st) |
| **Pompes** | [`FB_TwoPumps`](../skills/codesys-wago/examples/FB_TwoPumps.st) |
| **Accès** | [`FB_Barrier`](../skills/codesys-wago/examples/FB_Barrier.st) · [`FB_BarrierAirlock`](../skills/codesys-wago/examples/FB_BarrierAirlock.st) |
| **Énergie, communication** | [`FB_EnergyLog`](../skills/codesys-wago/examples/applications/FB_EnergyLog.st) · [`FB_ModbusTcpRead`](../skills/codesys-wago/examples/FB_ModbusTcpRead.st) · [`FB_CommWatchdog`](../skills/codesys-wago/examples/FB_CommWatchdog.st) |
| **Mesure, alarmes, exploitation** | [`FB_AnalogInput`](../skills/codesys-wago/examples/FB_AnalogInput.st) · [`FB_RealGuard`](../skills/codesys-wago/examples/FB_RealGuard.st) · [`FB_Alarm`](../skills/codesys-wago/examples/FB_Alarm.st) · [`FB_HmiSetpoint`](../skills/codesys-wago/examples/FB_HmiSetpoint.st) · [`FB_EventLog`](../screens/FB_EventLog.st) |

<details>
<summary><b>Les 13 exemples : ce qui a été vérifié</b></summary>

| Fichier | Vérifié en simulation | Visu |
| --- | --- | :-: |
| [`PRG_Light`](../skills/codesys-wago/examples/PRG_Light.st) | Télérupteur, maintien, commandes centralisées | [png](../assets/screens/light.png) |
| [`PRG_StairLight`](../skills/codesys-wago/examples/PRG_StairLight.st) | Préavis d'extinction à 30 %, relance pendant le préavis | [png](../assets/screens/stairs.png) |
| [`FB_HeatingCircuit`](../skills/codesys-wago/examples/FB_HeatingCircuit.st) | Loi d'eau, arrêt été, antigel, défaut sonde (5 cas) | [png](../assets/screens/heating.png) |
| [`FB_ModbusTcpRead`](../skills/codesys-wago/examples/FB_ModbusTcpRead.st) | Chemin d'erreur uniquement (port fermé) | [png](../assets/screens/modbus.png) |
| [`FB_Shutter`](../skills/codesys-wago/examples/FB_Shutter.st) | Position, verrouillage, temps de repos moteur ≥ 502 ms | [png](../assets/screens/shutter.png) |
| [`FB_TwoPumps`](../skills/codesys-wago/examples/FB_TwoPumps.st) | Permutation, secours, interverrouillage, temps de repos ≥ 554 ms (8 cas) | [png](../assets/screens/pumps.png) |
| [`FB_AnalogInput`](../skills/codesys-wago/examples/FB_AnalogInput.st) | Mise à l'échelle, filtre, défaut, valeur de repli (6 cas) | [png](../assets/screens/analog.png) |
| [`FB_Alarm`](../skills/codesys-wago/examples/FB_Alarm.st) | Temporisation, acquittement, retour à la normale (6 cas) | [png](../assets/screens/alarm.png) |
| [`FB_HmiSetpoint`](../skills/codesys-wago/examples/FB_HmiSetpoint.st) | Droits d'accès, limites, variation maximale, NaN | [png](../assets/screens/setpoint.png) |
| [`FB_CommWatchdog`](../skills/codesys-wago/examples/FB_CommWatchdog.st) | Communication établie, perdue, rétablie | [png](../assets/screens/watchdog.png) |
| [`FB_Barrier`](../skills/codesys-wago/examples/FB_Barrier.st) | Course, obstacle, bras bloqué, protection moteur, fins de course incohérents, ouverture d'urgence | |
| [`FB_BarrierAirlock`](../skills/codesys-wago/examples/FB_BarrierAirlock.st) | Deux sens, demandes simultanées, personne n'entre, second contrôle, alarme feu, barrière forcée, reprise. Essai aléatoire : 6,7 h, 1152 passages, 1337 perturbations, 0 violation | [mp4](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-fr.mp4) |
| [`FB_RealGuard`](../skills/codesys-wago/examples/FB_RealGuard.st) | NaN, infini, hors plage, valeur de repli, régulateur en aval non perturbé | |

Visualisations : [reconstruction](../skills/codesys-wago/examples/demo/README.md).

</details>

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

## Outils

| Outil | Usage |
| --- | --- |
| [`codesys_pins.py`](../skills/codesys-wago/scripts/codesys_pins.py) | Lit l'interface de tous les blocs WAGO installés dans votre CODESYS |
| [`build_screen.py`](../screens/build_screen.py) | Crée un écran isométrique dans votre projet, en 1 à 2 minutes |
| [`FB_EventLog`](../screens/FB_EventLog.st) | Historique : 200 événements datés, pages, filtre alarmes, fichier CSV |
| [`isoscene`](../tools/isoscene/) | Dessine les images isométriques de votre propre installation, en C et Python |
| [Comparatif](../benchmark/) | 50 demandes, avec et sans le skill, avec les bancs de test |

## Installation en détail

| Étape | Ce qu'elle apporte | Nécessite |
| --- | --- | --- |
| **1. Skill** | Choix du bloc, code ST, diagnostic, compatibilité, conseils de visualisation et de cybersécurité | Un agent qui lit les skills |
| **2. Interfaces** (recommandé) | Les entrées et sorties exactes de chaque bloc installé sur votre poste | CODESYS |
| **3. Pont MCP** (facultatif) | Compilation, correction des erreurs, simulation, création des visualisations | CODESYS, Node.js |

**1. Installer le skill**

Application Claude : **[télécharger `codesys-wago.skill`](https://github.com/LouiJI/louiji-codesys-wago/raw/main/dist/codesys-wago.skill)** et l'importer dans les réglages des skills, si l'abonnement et l'organisation le permettent. Pas besoin de git.

Claude Code, en plugin (2.1.275 ou plus récent ; avant, `/plugin marketplace add LouiJI/louiji-codesys-wago`, puis `/plugin install codesys-wago@louiji`) :

```text
/plugin install codesys-wago --marketplace LouiJI/louiji-codesys-wago
```

Claude Code, en dossier. **À choisir si vous ajoutez l'interface de vos blocs** : elle est écrite dans le dossier du skill, une mise à jour du plugin l'effacerait.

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

## Fiches de blocs

Chaque fiche donne l'usage, un appel qui compile et les pièges :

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

183 fiches donnent le comportement vu en simulation, 48 la réaction quand le matériel manque, 9 un appel compilé seulement.

**Ce que le nom des entrées et sorties ne dit pas.** Six constats faits en simulation :

| Bloc | Observé | À faire |
| --- | --- | --- |
| `FbPIDController`, `FbLowPassFilter` | Un NaN de 2 s bloque la sortie définitivement | [`FB_RealGuard`](../skills/codesys-wago/examples/FB_RealGuard.st) avant le bloc |
| `FbMbMasterSerial` | `I_Port` non raccordé : le premier `xTrigger` **arrête toute l'application** | Raccorder `I_Port` |
| `FbFan_FC`, `FbPumpFC` | Défaut variateur : bypass, mais `xErrorFan` / `xErrorPump` restent à FALSE | Créer l'alarme depuis le contact du variateur |
| `FbStartStop` | Redémarre seul quand le défaut disparaît | Mémoriser le défaut avant |
| `FbPublishMQTT_2` | Sans connexion : message perdu, `xError` reste à FALSE | Surveiller la connexion à part |
| `FbMpBusRoomSensor` | Sans module : 0 °C, état « OK » | N'utiliser les valeurs que si `xReady` |

<details>
<summary><b>Autres pièges vus en simulation</b></summary>

| Bloc | Observé | À faire |
| --- | --- | --- |
| `FbPIDController`, `FbLowPassFilter`, `FbCascadeController`, `Fb_PID_01` | Un NaN de 2 s → sortie bloquée définitivement, `xEnable` ne la libère pas | [`FB_RealGuard`](../skills/codesys-wago/examples/FB_RealGuard.st) avant le bloc |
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

`FbCalculateSunPosition`, `FbCalculateSunriseSunset`, `FbSunshadeSlatTracking` et `FbWeekend` donnent un résultat faux en simulation : à contrôler sur l'automate.

</details>

<details>
<summary><b>Module, bus ou serveur absent : la réaction des blocs</b></summary>

| Bloc | Matériel absent | Que faire |
| --- | --- | --- |
| `FbMbMasterSerial` | `I_Port` non raccordé : le premier `xTrigger` **arrête toute l'application**. Aucun avertissement à la compilation | Raccorder `I_Port` |
| `FbMpBusRoomSensor` | 0 °C, aucun défaut, état « OK » | N'utiliser les valeurs que si `xReady` |
| `FbEnoceanA50205_TempSensor` | 20,0 °C, jamais mesurés | N'utiliser la valeur que si `xValid` |
| `FbPublishMQTT_2` | `xTrigger` retombe, `xError` reste à FALSE : message perdu | Surveiller la connexion à part |
| `FbSnmpManager_Get` | `xDone` à TRUE, `xError` à FALSE | Contrôler les données |
| `FbMBusHeat`, `Fb_DB_ReadWrite` | Le déclenchement reste à TRUE sans fin | Ajouter une limite de temps |

</details>

<details>
<summary><b>Fonctions couvertes, par lot</b></summary>

| Lot | Fonctions couvertes par les fiches | Code ST testé |
| --- | --- | --- |
| **Éclairage** | Bouton-poussoir, gradation, éclairement constant, présence, lumière du jour, scènes, cloisons mobiles, cage d'escalier, RGB, DALI | `FB_LightZone`, `PRG_StairLight` |
| **Stores** | Priorités, lamelles, vent par façade, gel, crépuscule, aide au chauffage et au froid, SMI | `FB_Shutter` |
| **CTA** | Séquence froid / récupération / chaud, ventilateurs 1 à 3 vitesses et variateur, VAV, registres, récupération à plaques, à roue et glycol, antigel, filtres, rafraîchissement nocturne | `FB_AirHandling` |
| **Chauffage, froid** | Loi d'eau, cascade de 2 chaudières, ECS, légionelles, circuits mélangés, optimisation de relance, consigne d'eau glacée | `FB_BoilerRoom`, `FB_HeatingCircuit` |
| **Pompes, redondance** | Permutation, secours sur défaut, heures de marche, dégommage | `FB_TwoPumps` |
| **Accès** | Barrière véhicules, sas à deux barrières interverrouillées, [écran isométrique](../screens/README.md) | `FB_Barrier`, `FB_BarrierAirlock` |
| **Énergie** | Modbus, M-Bus, 750-494 / 495, Linky, cumuls jour et mois, MQTT | `FB_EnergyLog` |
| **Programmes horaires** | Hebdomadaire, périodes spéciales, jours fériés français, heure d'été | Fiches |

</details>

Fiches : [`blocks.md`](../skills/codesys-wago/references/blocks.md), [`blocks-building.md`](../skills/codesys-wago/references/blocks-building.md), [`blocks-more.md`](../skills/codesys-wago/references/blocks-more.md). Tous les noms de blocs : [`library-index.md`](../skills/codesys-wago/references/library-index.md).

## Compatibilité

Un bloc par bibliothèque, compilé avec génération de code sous CODESYS 3.5.22.10.

| Bibliothèques | BC100<br>750-8001 | CC100<br>751-9301 | PFC200<br>750-8212 |
| --- | :-: | :-: | :-: |
| Building, BuildingHVAC, Scheduler | ✅ | ✅ | ✅ |
| PlcModbus, DALI, KNX_02, M_Bus, MP_Bus, SMI | ✅ | ✅ | ✅ |
| Cloud (MQTT), JSON | ✅ | ✅ | ✅ |
| Teleinfo_FR, FilPilote_FR | ✅ | ✅ | ✅ |
| HTTP, Mail, FTP, SNMP (manager), ConfigTool | ❌ | ✅ | ✅ |

Extrait. PFC100 : non compilé. [25 bibliothèques, versions et causes des échecs](../skills/codesys-wago/references/compatibility.md).

## Référence

<details>
<summary><b>Contenu du dépôt</b></summary>

| Élément | Description |
| --- | --- |
| [`SKILL.md`](../skills/codesys-wago/SKILL.md) | Point d'entrée, règles de travail, routage vers les références |
| [`references/solutions.md`](../skills/codesys-wago/references/solutions.md) | Table besoin → bibliothèque → bloc |
| [`references/blocks.md`](../skills/codesys-wago/references/blocks.md) | 32 fiches : entrées et sorties, appel compilé, comportement observé, pièges |
| [`references/blocks-more.md`](../skills/codesys-wago/references/blocks-more.md) | 98 fiches : appel compilé, comportement observé pour 50 d'entre elles, pièges |
| [`references/blocks-building.md`](../skills/codesys-wago/references/blocks-building.md) | 110 fiches bâtiment : éclairage, stores, CTA, chauffage, régulation, dates. Toutes compilées et simulées |
| [`references/library-index.md`](../skills/codesys-wago/references/library-index.md) | 79 bibliothèques (1873 blocs et fonctions) et 42 bibliothèques WAGO France, bloc d'entrée de chacune |
| [`references/compatibility.md`](../skills/codesys-wago/references/compatibility.md) | 25 bibliothèques × 3 automates, migration 3.5.22.10 → 3.5.22.60 |
| [`references/controllers.md`](../skills/codesys-wago/references/controllers.md) | Mémoire, RETAIN, E/S, particularités par automate |
| [`references/commissioning.md`](../skills/codesys-wago/references/commissioning.md) | IP, application de boot, firmware, sauvegarde, LED, défauts |
| [`references/st-and-tests.md`](../skills/codesys-wago/references/st-and-tests.md) | Conventions ST, codes d'erreur du compilateur, tests en simulation |
| [`references/visualization.md`](../skills/codesys-wago/references/visualization.md) | Structure des pages, alarmes, droits, WebVisu, scènes dessinées par script |
| [`references/security.md`](../skills/codesys-wago/references/security.md) | Avis de sécurité, durcissement, protocoles, audit |
| [`references/working-method.md`](../skills/codesys-wago/references/working-method.md) | Méthode : périmètre, modification minimale, preuve |
| [`examples/`](../skills/codesys-wago/examples/) | 13 exemples ST et 10 visualisations de test |
| [`examples/applications/`](../skills/codesys-wago/examples/applications/) | 5 applications complètes, 2 bancs de test, 4 visualisations |
| [`screens/`](../screens/) | 5 écrans isométriques, script de création, bloc d'historique `FB_EventLog` |
| [`tools/isoscene/`](../tools/isoscene/) | Moteur de dessin des écrans, et leurs scènes |
| [`benchmark/`](../benchmark/) | Comparaison avec et sans le skill |
| [`scripts/codesys_pins.py`](../skills/codesys-wago/scripts/codesys_pins.py) | Interface des blocs WAGO installés, lue dans CODESYS |
| [`dist/codesys-wago.skill`](../dist/codesys-wago.skill) | Le skill en un seul fichier, produit par [`build-skill.sh`](../scripts/build-skill.sh) |
| [`scripts/wago_docs.py`](../skills/codesys-wago/scripts/wago_docs.py) | Recherche locale dans la documentation WAGO |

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
