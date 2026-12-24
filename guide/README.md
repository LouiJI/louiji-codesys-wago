# Documentation

[← Back to the demos](../README.md) · [Français](../guide/README.fr.md)

[Applications](#applications) · [ST examples](#st-examples) · [Tools](#tools) · [Installation in detail](#installation-in-detail) · [Block cards](#block-cards) · [Compatibility](#compatibility) · [Reference](#reference)

## Applications

Five plants ready to adapt, 38 scenarios checked in simulation. [`FB_SupplyAirUnit`](../skills/codesys-wago/examples/applications/FB_SupplyAirUnit.st) is made of eight blocks of WagoAppBuildingHVAC, the four others of plain ST. [Test bench and use](../skills/codesys-wago/examples/applications/)

<p align="center"><a href="../screens/supply-air/"><img src="../assets/video/supply-air-en.webp" alt="Workshop supply air, with eight WAGO blocks" width="720"></a></p>

<table>
<tr>
<td width="50%" valign="top"><a href="../skills/codesys-wago/examples/applications/FB_BoilerRoom.st"><img src="../assets/screens/app-boilers.png" alt="FB_BoilerRoom"></a><br><b><a href="../skills/codesys-wago/examples/applications/FB_BoilerRoom.st">Boiler room</a></b><br>2 boilers in cascade, heating curve, pump, safety chain</td>
<td width="50%" valign="top"><a href="../skills/codesys-wago/examples/applications/FB_AirHandling.st"><img src="../assets/screens/app-air.png" alt="FB_AirHandling"></a><br><b><a href="../skills/codesys-wago/examples/applications/FB_AirHandling.st">Air handling unit</a></b><br>Damper, fans, cooling coil, heat recovery, heating coil, frost protection, fire</td>
</tr>
<tr>
<td width="50%" valign="top"><a href="../skills/codesys-wago/examples/applications/FB_LightZone.st"><img src="../assets/screens/app-light.png" alt="FB_LightZone"></a><br><b><a href="../skills/codesys-wago/examples/applications/FB_LightZone.st">Light zone</a></b><br>Presence, constant light control, push buttons, DALI</td>
<td width="50%" valign="top"><a href="../skills/codesys-wago/examples/applications/FB_EnergyLog.st"><img src="../assets/screens/app-energy.png" alt="FB_EnergyLog"></a><br><b><a href="../skills/codesys-wago/examples/applications/FB_EnergyLog.st">Energy log</a></b><br>Day, month, peak demand, buffer during a network outage, MQTT</td>
</tr>
</table>

DALI, 750-494 meter and MQTT connection: [`PRG_AppsBus.st`](../skills/codesys-wago/examples/applications/PRG_AppsBus.st), built only.

## ST examples

Small blocks to copy, each checked in simulation. Not machine safety functions.

<p align="center"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/demo-en.mp4"><img src="../assets/demo-en.gif" alt="FB_TwoPumps, FB_Shutter, FB_Alarm and FB_HeatingCircuit in simulation" width="820"></a></p>
<p align="center"><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/demo-en.mp4">▶ Watch the video</a></b></p>
<p align="center"><sub>Four examples of the repository. Values read from the CODESYS simulation, faster playback, screens in French.</sub></p>

| Trade | ST code of the repository |
| --- | --- |
| **Lighting** | [`PRG_Light`](../skills/codesys-wago/examples/PRG_Light.st) · [`PRG_StairLight`](../skills/codesys-wago/examples/PRG_StairLight.st) · [`FB_LightZone`](../skills/codesys-wago/examples/applications/FB_LightZone.st) |
| **Blinds** | [`FB_Shutter`](../skills/codesys-wago/examples/FB_Shutter.st) |
| **Heating, ventilation** | [`FB_HeatingCircuit`](../skills/codesys-wago/examples/FB_HeatingCircuit.st) · [`FB_BoilerRoom`](../skills/codesys-wago/examples/applications/FB_BoilerRoom.st) · [`FB_AirHandling`](../skills/codesys-wago/examples/applications/FB_AirHandling.st) |
| **Pumps** | [`FB_TwoPumps`](../skills/codesys-wago/examples/FB_TwoPumps.st) |
| **Access** | [`FB_Barrier`](../skills/codesys-wago/examples/FB_Barrier.st) · [`FB_BarrierAirlock`](../skills/codesys-wago/examples/FB_BarrierAirlock.st) |
| **Energy, communication** | [`FB_EnergyLog`](../skills/codesys-wago/examples/applications/FB_EnergyLog.st) · [`FB_ModbusTcpRead`](../skills/codesys-wago/examples/FB_ModbusTcpRead.st) · [`FB_CommWatchdog`](../skills/codesys-wago/examples/FB_CommWatchdog.st) |
| **Measurement, alarms, operation** | [`FB_AnalogInput`](../skills/codesys-wago/examples/FB_AnalogInput.st) · [`FB_RealGuard`](../skills/codesys-wago/examples/FB_RealGuard.st) · [`FB_Alarm`](../skills/codesys-wago/examples/FB_Alarm.st) · [`FB_HmiSetpoint`](../skills/codesys-wago/examples/FB_HmiSetpoint.st) · [`FB_EventLog`](../screens/FB_EventLog.st) |

<details>
<summary><b>The 13 examples: what was checked</b></summary>

| File | Checked in simulation | Screen |
| --- | --- | :-: |
| [`PRG_Light`](../skills/codesys-wago/examples/PRG_Light.st) | Latching relay, hold, central commands | [png](../assets/screens/light.png) |
| [`PRG_StairLight`](../skills/codesys-wago/examples/PRG_StairLight.st) | Switch-off warning at 30 %, restart during the warning | [png](../assets/screens/stairs.png) |
| [`FB_HeatingCircuit`](../skills/codesys-wago/examples/FB_HeatingCircuit.st) | Heating curve, summer shutdown, frost protection, sensor fault (5 cases) | [png](../assets/screens/heating.png) |
| [`FB_ModbusTcpRead`](../skills/codesys-wago/examples/FB_ModbusTcpRead.st) | Error path only (closed port) | [png](../assets/screens/modbus.png) |
| [`FB_Shutter`](../skills/codesys-wago/examples/FB_Shutter.st) | Position, lock, motor rest time ≥ 502 ms | [png](../assets/screens/shutter.png) |
| [`FB_TwoPumps`](../skills/codesys-wago/examples/FB_TwoPumps.st) | Changeover, standby, interlock, rest time ≥ 554 ms (8 cases) | [png](../assets/screens/pumps.png) |
| [`FB_AnalogInput`](../skills/codesys-wago/examples/FB_AnalogInput.st) | Scaling, filter, fault, substitute value (6 cases) | [png](../assets/screens/analog.png) |
| [`FB_Alarm`](../skills/codesys-wago/examples/FB_Alarm.st) | Delay, acknowledgement, return to normal (6 cases) | [png](../assets/screens/alarm.png) |
| [`FB_HmiSetpoint`](../skills/codesys-wago/examples/FB_HmiSetpoint.st) | Access rights, limits, maximum step change, NaN | [png](../assets/screens/setpoint.png) |
| [`FB_CommWatchdog`](../skills/codesys-wago/examples/FB_CommWatchdog.st) | Communication established, lost, restored | [png](../assets/screens/watchdog.png) |
| [`FB_Barrier`](../skills/codesys-wago/examples/FB_Barrier.st) | Travel, obstacle, blocked arm, motor protection, inconsistent limit switches, emergency opening | |
| [`FB_BarrierAirlock`](../skills/codesys-wago/examples/FB_BarrierAirlock.st) | Both directions, simultaneous requests, nobody comes, second check, fire alarm, forced barrier, restart. Random test: 6.7 h, 1152 passages, 1337 disturbances, 0 violation | [mp4](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-en.mp4) |
| [`FB_RealGuard`](../skills/codesys-wago/examples/FB_RealGuard.st) | NaN, infinite, out of range, substitute value, controller behind it undisturbed | |

Visualizations: [how to rebuild them](../skills/codesys-wago/examples/demo/README.md).

</details>

<details>
<summary><b>Extract: pump selection in FB_TwoPumps</b></summary>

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
<summary><b>Airlock: sequence and traffic lights</b></summary>

A barrier opens only while the closed switch of the other one is TRUE, whatever the step. `xEmergencyOpen` opens both.

```mermaid
stateDiagram-v2
    direction LR
    s0: 0 idle
    s10: 10 entry open
    s15: 15 entry closes, empty
    s20: 20 entry closes
    s30: 30 waits for release
    s40: 40 exit open
    s50: 50 exit closes
    [*] --> s0
    s0 --> s10: request A or B
    s0 --> s30: vehicle inside
    s10 --> s20: inside, loop free
    s10 --> s15: nobody, tWait
    s15 --> s0: closed switch
    s15 --> s20: vehicle inside
    s20 --> s30: closed switch
    s30 --> s40: xExitOk
    s40 --> s50: gone for 1 s
    s50 --> s0: closed switch
```

**Traffic lights.** One per barrier, two faces, all red at rest.

| Output | Face | Green when |
| --- | --- | --- |
| `xGreenA`, `xGreenB` | Outside | entry released by this barrier, arm up |
| `xGreenInA`, `xGreenInB` | Inside | exit released by this barrier, arm up. Both during an emergency opening: way out free, no entry |

</details>

## Tools

| Tool | Use |
| --- | --- |
| [`codesys_pins.py`](../skills/codesys-wago/scripts/codesys_pins.py) | Reads the pins of every WAGO block installed in your CODESYS |
| [`build_screen.py`](../screens/build_screen.py) | Builds an isometric screen in your project, in 1 to 2 minutes |
| [`FB_EventLog`](../screens/FB_EventLog.st) | Event history: 200 dated events, pages, alarm filter, CSV file |
| [`isoscene`](../tools/isoscene/) | Draws isometric pictures of your own plant, in C and Python |
| [Benchmark](../benchmark/) | 50 requests, with and without the skill, with the test benches |

## Installation in detail

| Step | What it adds | Needs |
| --- | --- | --- |
| **1. Skill** | Block selection, ST code, diagnosis, compatibility, visualization and cybersecurity advice | An agent that reads skills |
| **2. Pins** (recommended) | The exact interface of every block installed on your computer | CODESYS |
| **3. MCP bridge** (optional) | Build, error fixing, simulation, creation of visualizations | CODESYS, Node.js |

**1. Install the skill**

Claude app: **[download `codesys-wago.skill`](https://github.com/LouiJI/louiji-codesys-wago/raw/main/dist/codesys-wago.skill)** and import it in the skill settings, if the plan and organization allow it. No git needed.

Claude Code, as a plugin (2.1.275 or later; before, `/plugin marketplace add LouiJI/louiji-codesys-wago`, then `/plugin install codesys-wago@louiji`):

```text
/plugin install codesys-wago --marketplace LouiJI/louiji-codesys-wago
```

Claude Code, as a folder. **Choose this one if you add the pins of your blocks**: they are written in the skill folder, and a plugin update would erase them.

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

**2. Give it the pins of your blocks** (recommended, about 3 minutes)

The pins of a block are its inputs and outputs: `VAR_INPUT`, `VAR_OUTPUT` and `VAR_IN_OUT`. One wrong name, and the program does not build.

In CODESYS, open a small project with a WAGO controller, then `Tools > Scripting > Execute Script File` and choose `~/.claude/skills/codesys-wago/scripts/codesys_pins.py`.

Choose the second option: the script reads every WAGO library installed, 22,745 objects of 330 libraries on the test computer. No bridge and no documentation needed. The result stays in the skill on your computer, in `references/local/`, ignored by git. With the Claude app, run the script from any folder and attach the file it writes, `pins-codesys.txt`, to your conversation.

**3. Add the MCP bridge** (optional)

<details>
<summary><b>Install the bridge</b></summary>

Required: Windows, CODESYS V3.5 with the Scripting add-on (tested with 3.5.22.10), Node.js ≥ 20 and the WAGO Devices and Libraries package of the target controller. Bridge tested in version 2.16.1.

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

File location and other MCP clients: [bridge documentation](https://github.com/johannesPettersson80/codesys-mcp-toolkit#quick-start).

</details>

> [!WARNING]
> The bridge modifies and saves the open project. Work on a copy or under version control.

**4. Ask**

```text
Air handling unit, hot and cold coils, wheel, 2 fans on drives, frost protection. FB, tests, then simulate.
Vehicle airlock with two barriers: badge, ground loops, light beams, opening on fire alarm.
PFC200, 2 pumps, duty changeover every 24 h, standby pump on fault. Write the FB and the tests, then simulate.
BC100, Modbus TCP meter, FC3, 10 registers, MQTT publishing. Give the blocks and the code.
C32 on the aData input of FbPublishMQTT_2: cause and fix.
```

```text
need ─> block ─> ST ─> build ─> simulation ─> code + proof
                 ^      │         │
                 └──────┴─ error ─┘
```

The agent checks the pins or lists those to check, states the level of proof (compiled, simulated, bench, site) and does not act on a real controller without an explicit request.

## Block cards

Each card gives the use, a call that builds and the pitfalls:

```pascal
fbFan(xEnableFan := xRequest, xRepairSwitch := xRepairOk, xMotorProtection := xMotorOk,
    xV_Belt := xFlowOk, typConfigParameters := typFan, xQuit := xQuit,
    dwOperatingMinutes := dwFanMin, xLevel1 => xFan, xErrorFan => xFanFault);
```

- **Observed:** loss of flow → stop, `xErrorFan` held until a rising edge of `xQuit`.
- **Pitfall:** `xEnableFan` still TRUE → immediate restart on acknowledgement.

| Domain | Cards | Examples |
| --- | :-: | --- |
| Lighting, blinds, weather | 35 | `FbLatchingRelay` `FbDimDoubleButton` `FbMacroConstantLightControl` `FbLightControl_02_Segments` `FbSunshadeActuator` `FbWindAlarm` |
| HVAC | 62 | `FbSequenceController` `FbPIDController` `FbFan_FC` `FbVolumeFlowRegulator` `FbRotaryHeatExchanger` `FbHeatingCharacteristics` `FbDHWController` `FbModulatingBoiler` `FbRedundancyUnits` |
| Analog values, control elements, test signals | 41 | `Fu4Point` `FbLowPassFilterAI` `Fb_PID_01` `Fb_PWM_01` `FbHysteresis` `FbImpulseCounter` `FbSEQ_GEN` |
| Dates and schedules | 23 | `FbMultipleScheduleWeekly` `FbSpecialPeriod` `FuIsDaylightSavingTimeEU` `FuIsActiveTime` `FuWeekdayOfMonth` |
| Buses, sensors, energy | 32 | `FbMbMasterTcp` `FbDaliMaster` `FbDPT_Bool_pro` `FbMBusHeat` `FbSMI_Move_Pos` `FbGENIbusMagna3_Pump` `FbAC_Compact_495` |
| Network, files, text, colour | 31 | `FbHTTPs_Get_2` `FbSmtpSendMail` `Fb_JSON_ParseAndModify` `FbDatalogger` `FbMySql_Execute` `FuTEMP_to_RGB` |
| WAGO France | 16 | `FbTeleInfoBasic` `FbFilPilote` `FbPermut2Pumps` `FbCommandOpenVPN` `FbNTPconfig` |

183 cards give the behaviour seen in simulation, 48 the reaction when the device is missing, 9 a compiled call only.

**What the pin names do not tell.** Six findings of the simulations:

| Block | Observed | What to do |
| --- | --- | --- |
| `FbPIDController`, `FbLowPassFilter` | One NaN for 2 s blocks the output for good | [`FB_RealGuard`](../skills/codesys-wago/examples/FB_RealGuard.st) before the block |
| `FbMbMasterSerial` | `I_Port` not connected: the first `xTrigger` **stops the whole application** | Connect `I_Port` |
| `FbFan_FC`, `FbPumpFC` | Drive fault: bypass, but `xErrorFan` / `xErrorPump` stay FALSE | Build the alarm from the drive contact |
| `FbStartStop` | Restarts by itself when the fault clears | Latch the fault first |
| `FbPublishMQTT_2` | No connection: message lost, `xError` stays FALSE | Watch the connection apart |
| `FbMpBusRoomSensor` | No module: 0 °C, status "OK" | Use the values only when `xReady` |

<details>
<summary><b>Other pitfalls seen in simulation</b></summary>

| Block | Observed | What to do |
| --- | --- | --- |
| `FbPIDController`, `FbLowPassFilter`, `FbCascadeController`, `Fb_PID_01` | One NaN for 2 s → output blocked for good, `xEnable` does not free it | [`FB_RealGuard`](../skills/codesys-wago/examples/FB_RealGuard.st) before the block |
| `FbModulatingBoiler`, `Fb2LevelBoiler` | `bLeadBoiler` = own number → base load only; a cascade wired that way fell to 31 °C | Leave `bLeadBoiler` at 0 |
| `FbFan_FC`, `FbPumpFC` | `xErrorFC` → bypass after `tBypassDelay`, automatic return, `xErrorFan` / `xErrorPump` stay FALSE | Build the alarm from the drive contact |
| `FbStartStop` | Restarts by itself when `xSystemError` clears | Latch the fault first: `FbCollectiveMalfunction` |
| `FbValveAndPump` | Pump on while the valve is above 3 %, `xEnablePump` FALSE included | `xEnablePumpViaEnableAndValve := TRUE` |
| `FbSequenceCooling` | 100 % at `rX1`, 0 % at `rX2`: full cooling while `rY` is 0 | Release the valve with the run signal |
| `FbSequenceHeating` | `xErrorSequence` does not close the valve | Force the output on a fault |
| `FbPIDController2PIDSets` | `rDeviation` acts in % of the setpoint | Compute it from the setpoint |
| `FbLowPassFilter` | Beyond a limit, output = `rDefaultValue`, 0 by default | Set a safe substitute value |
| `FbWindAlarm` | Frozen sensor: `xError`, no `xWindAlarm` | Raise the shades on either |
| `FbCalculatedSupplyTemperature` | Ramp in K per minute: 41 min from 30 to 71 °C | Adapt `rStepRangeRamp` |
| `Fu10Point` | Extrapolates beyond the last point | `LIMIT` on the input |

`FbCalculateSunPosition`, `FbCalculateSunriseSunset`, `FbSunshadeSlatTracking` and `FbWeekend` give a wrong result in simulation: check them on the controller.

</details>

<details>
<summary><b>Module, bus or server missing: how the blocks react</b></summary>

| Block | Device missing | What to do |
| --- | --- | --- |
| `FbMbMasterSerial` | `I_Port` not connected: the first `xTrigger` **stops the whole application**. No build warning | Connect `I_Port` |
| `FbMpBusRoomSensor` | 0 °C, no fault, status "OK" | Use the values only when `xReady` |
| `FbEnoceanA50205_TempSensor` | 20.0 °C, never measured | Use the value only when `xValid` |
| `FbPublishMQTT_2` | `xTrigger` falls, `xError` stays FALSE: message lost | Watch the connection apart |
| `FbSnmpManager_Get` | `xDone` TRUE, `xError` FALSE | Check the data |
| `FbMBusHeat`, `Fb_DB_ReadWrite` | The trigger stays TRUE for good | Add a time limit |

</details>

<details>
<summary><b>Functions covered, by trade</b></summary>

| Trade | Functions covered by the cards | Tested ST code |
| --- | --- | --- |
| **Lighting** | Push button, dimming, constant light, presence, daylight, scenes, movable walls, stairwell, RGB, DALI | `FB_LightZone`, `PRG_StairLight` |
| **Blinds** | Priorities, slats, wind by facade, frost, dusk, heating and cooling support, SMI | `FB_Shutter` |
| **Air handling** | Sequence cooling / recovery / heating, 1 to 3-speed and FC fans, VAV, dampers, plate, wheel and glycol recovery, frost, filters, night cooling | `FB_AirHandling` |
| **Heating, cooling** | Heating curve, 2-boiler cascade, hot water, legionella, mixing circuits, start optimization, chilled water setpoint | `FB_BoilerRoom`, `FB_HeatingCircuit` |
| **Pumps, redundancy** | Duty changeover, standby on fault, running hours, exercise run | `FB_TwoPumps` |
| **Access** | Vehicle barrier, airlock with two interlocked barriers, [isometric screen](../screens/README.md) | `FB_Barrier`, `FB_BarrierAirlock` |
| **Energy** | Modbus, M-Bus, 750-494 / 495, French Linky meter, daily and monthly totals, MQTT | `FB_EnergyLog` |
| **Schedules** | Weekly, special periods, French public holidays, summer time | Cards |

</details>

Cards: [`blocks.md`](../skills/codesys-wago/references/blocks.md), [`blocks-building.md`](../skills/codesys-wago/references/blocks-building.md), [`blocks-more.md`](../skills/codesys-wago/references/blocks-more.md). All block names: [`library-index.md`](../skills/codesys-wago/references/library-index.md).

## Compatibility

One block per library, built with code generation under CODESYS 3.5.22.10.

| Libraries | BC100<br>750-8001 | CC100<br>751-9301 | PFC200<br>750-8212 |
| --- | :-: | :-: | :-: |
| Building, BuildingHVAC, Scheduler | ✅ | ✅ | ✅ |
| PlcModbus, DALI, KNX_02, M_Bus, MP_Bus, SMI | ✅ | ✅ | ✅ |
| Cloud (MQTT), JSON | ✅ | ✅ | ✅ |
| Teleinfo_FR, FilPilote_FR | ✅ | ✅ | ✅ |
| HTTP, Mail, FTP, SNMP (manager), ConfigTool | ❌ | ✅ | ✅ |

Extract. PFC100: not built. [25 libraries, versions and causes of the failures](../skills/codesys-wago/references/compatibility.md).

## Reference

<details>
<summary><b>Repository contents</b></summary>

| Item | Description |
| --- | --- |
| [`SKILL.md`](../skills/codesys-wago/SKILL.md) | Entry point, working rules, routing to the references |
| [`references/solutions.md`](../skills/codesys-wago/references/solutions.md) | Need → library → block table |
| [`references/blocks.md`](../skills/codesys-wago/references/blocks.md) | 32 cards: pins, compiled call, observed behaviour, pitfalls |
| [`references/blocks-more.md`](../skills/codesys-wago/references/blocks-more.md) | 98 cards: compiled call, observed behaviour for 50 of them, pitfalls |
| [`references/blocks-building.md`](../skills/codesys-wago/references/blocks-building.md) | 110 building cards: lighting, blinds, air handling, heating, control, dates. All built and simulated |
| [`references/library-index.md`](../skills/codesys-wago/references/library-index.md) | 79 libraries (1873 blocks and functions) and 42 WAGO France libraries, entry block of each |
| [`references/compatibility.md`](../skills/codesys-wago/references/compatibility.md) | 25 libraries × 3 controllers, migration 3.5.22.10 → 3.5.22.60 |
| [`references/controllers.md`](../skills/codesys-wago/references/controllers.md) | Memory, RETAIN, I/O, specifics of each controller |
| [`references/commissioning.md`](../skills/codesys-wago/references/commissioning.md) | IP, boot application, firmware, backup, LEDs, faults |
| [`references/st-and-tests.md`](../skills/codesys-wago/references/st-and-tests.md) | ST conventions, compiler error codes, simulation tests |
| [`references/visualization.md`](../skills/codesys-wago/references/visualization.md) | Page structure, alarms, access rights, WebVisu, scenes drawn by a script |
| [`references/security.md`](../skills/codesys-wago/references/security.md) | Security advisories, hardening, protocols, audit |
| [`references/working-method.md`](../skills/codesys-wago/references/working-method.md) | Method: scope, minimal change, proof |
| [`examples/`](../skills/codesys-wago/examples/) | 13 ST examples and 10 test visualizations |
| [`examples/applications/`](../skills/codesys-wago/examples/applications/) | 5 complete applications, 2 test benches, 4 visualizations |
| [`screens/`](../screens/) | 5 isometric screens, build script, `FB_EventLog` history block |
| [`tools/isoscene/`](../tools/isoscene/) | Renderer of the screens, and their scenes |
| [`benchmark/`](../benchmark/) | Comparison with and without the skill |
| [`scripts/codesys_pins.py`](../skills/codesys-wago/scripts/codesys_pins.py) | Pins of the installed WAGO blocks, read in CODESYS |
| [`dist/codesys-wago.skill`](../dist/codesys-wago.skill) | The skill in one file, built by [`build-skill.sh`](../scripts/build-skill.sh) |
| [`scripts/wago_docs.py`](../skills/codesys-wago/scripts/wago_docs.py) | Local search in the WAGO documentation |

</details>

<details>
<summary><b>Order used to check a block interface</b></summary>

1. with the bridge: `get_signature`, pins of the installed version;
2. pins read by `codesys_pins.py`;
3. card in `blocks.md`, `blocks-more.md` or `blocks-building.md`;
4. local documentation, with `wago_docs.py show <block>`;
5. otherwise, code marked "not compiled" with the pins to check.

</details>

<details>
<summary><b>Search in a local WAGO documentation</b></summary>

`wago_docs.py` searches a local documentation folder. No WAGO or CODESYS documentation is distributed in this repository.

| Command | Effect |
| --- | --- |
| `setup <folder>` | Stores the folder in `~/.codesys-wago.json` |
| `pack` | Copies the library documentation into the installed skill, for private use |
| `find <words>` | Finds a block by need |
| `show <block> [--example]` | Shows the interface of a block |
| `lib <name> [--all]` | Lists the content of a library |
| `libs [filter]` | Lists the documented libraries |
| `grep <pattern> [--file F]` | Searches `.txt`, `.md`, `.html`, `.pdf` |

```bash
python skills/codesys-wago/scripts/wago_docs.py setup "C:/docs/wago"
python skills/codesys-wago/scripts/wago_docs.py show FbLatchingRelay
```

- Library files expected: `<Library>_v<version>_Complete_Documentation`, as `.txt` or `.md`.
- `pack`: the copy is then read without `setup`, also where the original folder is out of reach. `references/local/` is ignored by git and must not be redistributed.
- PDF: needs `pdftotext` or `pypdf`.
- `grep` leaves out files marked internal or confidential when the marking is readable as text. `--include-internal` includes them.

</details>

<details>
<summary><b>Data and privacy</b></summary>

- `codesys_pins.py`: runs inside CODESYS, offline, and writes one text file. To read every installed library it adds them to a copy of the project, used for reading only. It relies on a CODESYS service that is not documented: tested with 3.5.22.10.
- `wago_docs.py`: reads the configured folder or the private copy in the skill, no network connection.
- The excerpts found are passed to the agent in use, like any file it reads.
- `codesys-mcp-toolkit`: third-party project, see its [Safety section](https://github.com/johannesPettersson80/codesys-mcp-toolkit#safety).

</details>
