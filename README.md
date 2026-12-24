<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/img/title-dark.svg"><img src="assets/img/title-light.svg" alt="codesys-wago" width="700"></picture></p>

<p align="center">
<a href="README.md"><img src="assets/img/lang-en-on.svg" alt="English"></a>&nbsp;
<a href="README.fr.md"><img src="assets/img/lang-fr.svg" alt="Français"></a>
</p>

<p align="center"><b>Building automation on WAGO: lighting, blinds, HVAC, access, energy<br>Skill for AI agents: block selection, ST code, CODESYS V3.5 build and simulation</b></p>

<p align="center">
<img src="assets/img/b-codesys.svg" alt="CODESYS V3.5">
<img src="assets/img/b-wago.svg" alt="BC100, CC100, PFC">
<a href="https://github.com/johannesPettersson80/codesys-mcp-toolkit"><img src="assets/img/b-mcp-en.svg" alt="codesys-mcp-toolkit"></a>
<a href="LICENSE"><img src="assets/img/b-lic-en.svg" alt="MIT license"></a>
</p>

<p align="center"><a href="#projects">Projects</a> · <a href="#isometric-screens">Screens</a> · <a href="#applications">Applications</a> · <a href="#examples">Examples</a> · <a href="#quick-start">Quick start</a> · <a href="#results">Results</a> · <a href="#building">Building</a> · <a href="#block-cards">Block cards</a> · <a href="#compatibility">Compatibility</a> · <a href="#reference">Reference</a></p>

Describe an automation need: the agent picks the WAGO library and block, writes the ST code and checks that it fits the controller.

- **With `codesys_pins.py`**, it knows the exact interface of each WAGO block installed in your CODESYS: name, type and comment of its pins, the inputs and outputs.
- **With the [`codesys-mcp-toolkit`](https://github.com/johannesPettersson80/codesys-mcp-toolkit) MCP bridge**, it builds, fixes and simulates in CODESYS by itself.

<table>
<tr>
<td width="50%" valign="top"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-en.mp4"><img src="assets/video/vehicle-airlock-en.webp" alt="Vehicle airlock"></a><br><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-en.mp4">▶ Vehicle airlock</a></b><br>A car goes through, then an emergency opening with a van inside</td>
<td width="50%" valign="top"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/boiler-room-en.mp4"><img src="assets/video/boiler-room-en.webp" alt="Boiler room"></a><br><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/boiler-room-en.mp4">▶ Boiler room</a></b><br>Cold start, burner fault, takeover, supply sensor cut</td>
</tr>
<tr>
<td width="50%" valign="top"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/air-handling-en.mp4"><img src="assets/video/air-handling-en.webp" alt="Air handling unit"></a><br><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/air-handling-en.mp4">▶ Air handling unit</a></b><br>Start, cold outside, frost protection, restart</td>
<td width="50%" valign="top"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/office-floor-en.mp4"><img src="assets/video/office-floor-en.webp" alt="Office floor"></a><br><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/office-floor-en.mp4">▶ Office floor</a></b><br>A whole day: light, sun, clouds, blinds, night</td>
</tr>
</table>
<p align="center"><sub>Click a picture for the video, 30 s. Drawn from every value of the page, recorded ten times a second in the CODESYS simulation, playback twice as fast.</sub></p>

<table align="center">
<tr>
<td align="center" width="200"><h3>240</h3>block cards,<br>183 run in simulation,<br>48 without their device</td>
<td align="center" width="200"><h3>121</h3>libraries indexed,<br>42 from WAGO France</td>
<td align="center" width="200"><h3>4</h3>complete applications,<br>with screens</td>
<td align="center" width="200"><h3>13</h3>ST examples,<br>simulated</td>
</tr>
</table>

## Projects

| Project | What it is | Checked in the CODESYS simulation |
| --- | --- | --- |
| **[Vehicle airlock](screens/vehicle-airlock/)** | Isometric screen of `FB_BarrierAirlock` · [video](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-en.mp4) | Random operator, 96 actions |
| **[Boiler room](screens/boiler-room/)** | Isometric screen of `FB_BoilerRoom` · [video](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/boiler-room-en.mp4) | Random operator, 90 actions |
| **[Air handling unit](screens/air-handling/)** | Isometric screen of `FB_AirHandling` · [video](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/air-handling-en.mp4) | Random operator, 102 actions |
| **[Office floor](screens/office-floor/)** | Isometric screen of `FB_LightZone` and `FB_Shutter` · [video](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/office-floor-en.mp4) | Random operator, 401 actions |
| **[Event history](screens/FB_EventLog.st)** | `FB_EventLog`: 200 dated events, pages, alarm filter, CSV file | Dates, filter, file read back |
| **[4 applications](#applications)** | Boiler room, air handling, light zone, energy log with MQTT | 20 scenarios |
| **[13 ST examples](#examples)** | Pumps, shutter, alarm, Modbus, barriers, setpoint... · [video](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/demo-en.mp4) | Each its own cases |
| **[240 block cards](#block-cards)** | WAGO blocks: call that builds, behaviour seen, pitfalls | 183 run, 48 without their device |
| **[`codesys_pins.py`](skills/codesys-wago/scripts/codesys_pins.py)** | Reads the pins of every WAGO block installed in your CODESYS | 330 libraries read |
| **[`build_screen.py`](screens/build_screen.py)** | Builds a whole screen in your project, in 1 to 2 minutes | 4 screens, 2 languages |
| **[`isoscene`](tools/isoscene/)** | Renderer of the isometric pictures, in C and Python | Example run |
| **[Benchmark](benchmark/)** | 50 requests, with and without the skill, answers judged by a bench | 2 sets of 5 with a bench |

## Isometric screens

Four native CODESYS visualizations, driven by the blocks of this repository. One script builds them in your project, in English or French, with an event history and access rights.

**Install one.** On a copy of a project with a `MainTask` task:

1. `Tools > Scripting > Execute Script File`, choose [`screens/build_screen.py`](screens/build_screen.py), then the screen, the language and the protection. One to two minutes. No agent and no bridge needed.
2. Turn on `Online > Simulation`, log in, start, open the `Visu_...` page.

Objects of the same names are replaced. With protection, commands need a login: the groups `Operator` and `Maintenance` are created empty, add your users.

**Tested** in the CODESYS simulation, an operator pressing buttons at random:

| | Duration | Actions | Checks | Violations |
| --- | :-: | :-: | --- | :-: |
| Airlock | 24 min | 96 | both arms up outside an emergency or a fault | 0 |
| Boiler room | 24 min | 90 | burner on with a fault or an open safety chain, pump off, reset without acknowledgement, above 90 °C | 0 |
| Air handling | 24 min | 102 | heating with cooling, fan on in a fire or frost, start before the dampers are open | 0 |
| Office floor | 24 min | 401 | up and down together, light left on in an empty zone, dark with somebody in it | 0 |
| Airlock block, 40 at once | 6.7 h in all | 1337 | both barriers open, arm coming down on a vehicle, green on a closed arm | 0 |

Not tested: WebVisu, panel, login with a real user, real controller. Before a real site, replace the simulator by your I/O. [Details](screens/README.md)

The pictures are drawn by [`isoscene`](tools/isoscene/), a small renderer in C and Python: use it for your own plant.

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

## Applications

Four plants ready to adapt, 20 scenarios checked in simulation.

<table>
<tr>
<td width="50%" valign="top"><a href="skills/codesys-wago/examples/applications/FB_BoilerRoom.st"><img src="assets/screens/app-boilers.png" alt="FB_BoilerRoom"></a><br><b><a href="skills/codesys-wago/examples/applications/FB_BoilerRoom.st">Boiler room</a></b><br>2 boilers in cascade, heating curve, pump, safety chain</td>
<td width="50%" valign="top"><a href="skills/codesys-wago/examples/applications/FB_AirHandling.st"><img src="assets/screens/app-air.png" alt="FB_AirHandling"></a><br><b><a href="skills/codesys-wago/examples/applications/FB_AirHandling.st">Air handling unit</a></b><br>Damper, fans, cooling coil, heat recovery, heating coil, frost protection, fire</td>
</tr>
<tr>
<td width="50%" valign="top"><a href="skills/codesys-wago/examples/applications/FB_LightZone.st"><img src="assets/screens/app-light.png" alt="FB_LightZone"></a><br><b><a href="skills/codesys-wago/examples/applications/FB_LightZone.st">Light zone</a></b><br>Presence, constant light control, push buttons, DALI</td>
<td width="50%" valign="top"><a href="skills/codesys-wago/examples/applications/FB_EnergyLog.st"><img src="assets/screens/app-energy.png" alt="FB_EnergyLog"></a><br><b><a href="skills/codesys-wago/examples/applications/FB_EnergyLog.st">Energy log</a></b><br>Day, month, peak demand, buffer during a network outage, MQTT</td>
</tr>
</table>

Test bench and use: [`examples/applications/`](skills/codesys-wago/examples/applications/). DALI, 750-494 meter and MQTT connection: [`PRG_AppsBus.st`](skills/codesys-wago/examples/applications/PRG_AppsBus.st), built only.

## Examples

<p align="center"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/demo-en.mp4"><img src="assets/demo-en.gif" alt="FB_TwoPumps, FB_Shutter, FB_Alarm and FB_HeatingCircuit in simulation" width="820"></a></p>
<p align="center"><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/demo-en.mp4">▶ Watch the video</a></b></p>
<p align="center"><sub>Four examples of the repository. Values read from the CODESYS simulation, faster playback, screens in French.</sub></p>

| File | Checked in simulation | Screen |
| --- | --- | :-: |
| [`PRG_Light`](skills/codesys-wago/examples/PRG_Light.st) | Latching relay, hold, central commands | [png](assets/screens/light.png) |
| [`PRG_StairLight`](skills/codesys-wago/examples/PRG_StairLight.st) | Switch-off warning at 30 %, restart during the warning | [png](assets/screens/stairs.png) |
| [`FB_HeatingCircuit`](skills/codesys-wago/examples/FB_HeatingCircuit.st) | Heating curve, summer shutdown, frost protection, sensor fault (5 cases) | [png](assets/screens/heating.png) |
| [`FB_ModbusTcpRead`](skills/codesys-wago/examples/FB_ModbusTcpRead.st) | Error path only (closed port) | [png](assets/screens/modbus.png) |
| [`FB_Shutter`](skills/codesys-wago/examples/FB_Shutter.st) | Position, lock, motor rest time ≥ 502 ms | [png](assets/screens/shutter.png) |
| [`FB_TwoPumps`](skills/codesys-wago/examples/FB_TwoPumps.st) | Changeover, standby, interlock, rest time ≥ 554 ms (8 cases) | [png](assets/screens/pumps.png) |
| [`FB_AnalogInput`](skills/codesys-wago/examples/FB_AnalogInput.st) | Scaling, filter, fault, substitute value (6 cases) | [png](assets/screens/analog.png) |
| [`FB_Alarm`](skills/codesys-wago/examples/FB_Alarm.st) | Delay, acknowledgement, return to normal (6 cases) | [png](assets/screens/alarm.png) |
| [`FB_HmiSetpoint`](skills/codesys-wago/examples/FB_HmiSetpoint.st) | Access rights, limits, maximum step change, NaN | [png](assets/screens/setpoint.png) |
| [`FB_CommWatchdog`](skills/codesys-wago/examples/FB_CommWatchdog.st) | Communication established, lost, restored | [png](assets/screens/watchdog.png) |
| [`FB_Barrier`](skills/codesys-wago/examples/FB_Barrier.st) | Travel, obstacle, blocked arm, motor protection, inconsistent limit switches, emergency opening | |
| [`FB_BarrierAirlock`](skills/codesys-wago/examples/FB_BarrierAirlock.st) | Both directions, simultaneous requests, nobody comes, second check, fire alarm, forced barrier, restart. Random test: 6.7 h, 1152 passages, 1337 disturbances, 0 violation | [mp4](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-en.mp4) |
| [`FB_RealGuard`](skills/codesys-wago/examples/FB_RealGuard.st) | NaN, infinite, out of range, substitute value, controller behind it undisturbed | |

Checked in simulation, not machine safety functions. Visualizations: [how to rebuild them](skills/codesys-wago/examples/demo/README.md).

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

## Quick start

| | Skill alone | + pins | + MCP bridge |
| --- | :-: | :-: | :-: |
| Block selection, ST code, diagnosis | ✅ | ✅ | ✅ |
| BC100, CC100, PFC200 compatibility | ✅ | ✅ | ✅ |
| Visualization and cybersecurity advice | ✅ | ✅ | ✅ |
| Exact pins of the installed blocks | 240 cards | ✅ | ✅ |
| Build and error fixing | ❌ | ❌ | ✅ |
| Simulation tests | ❌ | ❌ | ✅ |
| Visualization generation | ❌ | ❌ | ✅ |
| [Isometric screens](#isometric-screens), installed by a script | with CODESYS | ✅ | ✅ |
| Needs | | CODESYS | CODESYS, Node.js |

**1. Install the skill**

Claude app: **[download `codesys-wago.skill`](https://github.com/LouiJI/louiji-codesys-wago/raw/main/dist/codesys-wago.skill)** and import it in the skill settings, if the plan and organization allow it. No git needed.

Claude Code:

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

## Results

**Does it build?** Ten requests on WAGO blocks drawn at random, many of them rare. Programs that build at the first draft:

| No skill | Skill alone | Skill + pins read in CODESYS | Skill + MCP bridge |
| :-: | :-: | :-: | :-: |
| 0 / 10 | 2 / 10 | **10 / 10** | 9 / 10, then 10 / 10 after one correction |

**Does it do the job?** Ten other requests, drawn at random among the blocks that can be simulated, judged by a [test bench](benchmark/bench-4.st) written before any answer. Skill, pins and MCP bridge:

| | Build | Do the job |
| --- | :-: | :-: |
| First draft | 10 / 10 | 7 / 10 |
| **After the agent has simulated and corrected it** | 10 / 10 | **10 / 10** |

- **A program that builds is not finished.** With the bridge, the skill now asks the agent to simulate its code before delivering it. Without the bridge, test it yourself.
- On rarer blocks, without simulation, only 0 to 2 programs of the 4 that can be tested did the job.
- **On simple needs, the skill does not help.** Ten building requests that state every number: 10 / 10 without the skill, all in plain ST, 9 / 10 with it. The failure came from an incomplete card, since corrected. The skill now asks for plain ST in such cases. It pays when the request needs a module, a bus, a meter or a server.
- One run for each case: an order of magnitude, not a statistic. Nothing was tested on a real controller.

[Method, requests and earlier results](benchmark/README.md)

## Building

| Trade | Functions covered by the cards | Tested ST code |
| --- | --- | --- |
| **Lighting** | Push button, dimming, constant light, presence, daylight, scenes, movable walls, stairwell, RGB, DALI | `FB_LightZone`, `PRG_StairLight` |
| **Blinds** | Priorities, slats, wind by facade, frost, dusk, heating and cooling support, SMI | `FB_Shutter` |
| **Air handling** | Sequence cooling / recovery / heating, 1 to 3-speed and FC fans, VAV, dampers, plate, wheel and glycol recovery, frost, filters, night cooling | `FB_AirHandling` |
| **Heating, cooling** | Heating curve, 2-boiler cascade, hot water, legionella, mixing circuits, start optimization, chilled water setpoint | `FB_BoilerRoom`, `FB_HeatingCircuit` |
| **Pumps, redundancy** | Duty changeover, standby on fault, running hours, exercise run | `FB_TwoPumps` |
| **Access** | Vehicle barrier, airlock with two interlocked barriers, [isometric screen](#isometric-screens) | `FB_Barrier`, `FB_BarrierAirlock` |
| **Energy** | Modbus, M-Bus, 750-494 / 495, French Linky meter, daily and monthly totals, MQTT | `FB_EnergyLog` |
| **Schedules** | Weekly, special periods, French public holidays, summer time | Cards |

## Block cards

Each card gives the use, a call that builds and the pitfalls. Example, `FbFan_1Level`:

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

**183 of the 240 cards give the behaviour observed in simulation.** Some gaps between what a pin name suggests and what the block does:

| Block | Observed | What to do |
| --- | --- | --- |
| `FbPIDController`, `FbLowPassFilter`, `FbCascadeController`, `Fb_PID_01` | One NaN for 2 s → output blocked for good, `xEnable` does not free it | [`FB_RealGuard`](skills/codesys-wago/examples/FB_RealGuard.st) before the block |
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

**48 other blocks need a module, a bus or a server.** Their cards say how they react when it is missing, often without any error:

| Block | Device missing | What to do |
| --- | --- | --- |
| `FbMbMasterSerial` | `I_Port` not connected: the first `xTrigger` **stops the whole application**. No build warning | Connect `I_Port` |
| `FbMpBusRoomSensor` | 0 °C, no fault, status "OK" | Use the values only when `xReady` |
| `FbEnoceanA50205_TempSensor` | 20.0 °C, never measured | Use the value only when `xValid` |
| `FbPublishMQTT_2` | `xTrigger` falls, `xError` stays FALSE: message lost | Watch the connection apart |
| `FbSnmpManager_Get` | `xDone` TRUE, `xError` FALSE | Check the data |
| `FbMBusHeat`, `Fb_DB_ReadWrite` | The trigger stays TRUE for good | Add a time limit |

For the last 9, the call is compiled only. `FbCalculateSunPosition`, `FbCalculateSunriseSunset`, `FbSunshadeSlatTracking` and `FbWeekend` give a wrong result in simulation: check them on the controller.

Cards: [`blocks.md`](skills/codesys-wago/references/blocks.md), [`blocks-building.md`](skills/codesys-wago/references/blocks-building.md), [`blocks-more.md`](skills/codesys-wago/references/blocks-more.md). All block names: [`library-index.md`](skills/codesys-wago/references/library-index.md).

## Compatibility

One block per library, built with code generation under CODESYS 3.5.22.10.

| Libraries | BC100<br>750-8001 | CC100<br>751-9301 | PFC200<br>750-8212 |
| --- | :-: | :-: | :-: |
| Building, BuildingHVAC, Scheduler | ✅ | ✅ | ✅ |
| PlcModbus, DALI, KNX_02, M_Bus, MP_Bus, SMI | ✅ | ✅ | ✅ |
| Cloud (MQTT), JSON | ✅ | ✅ | ✅ |
| Teleinfo_FR, FilPilote_FR | ✅ | ✅ | ✅ |
| HTTP, Mail, FTP, SNMP (manager), ConfigTool | ❌ | ✅ | ✅ |

Extract. PFC100: not built. [25 libraries, versions and causes of the failures](skills/codesys-wago/references/compatibility.md).

## Reference

<details>
<summary><b>Repository contents</b></summary>

| Item | Description |
| --- | --- |
| [`SKILL.md`](skills/codesys-wago/SKILL.md) | Entry point, working rules, routing to the references |
| [`references/solutions.md`](skills/codesys-wago/references/solutions.md) | Need → library → block table |
| [`references/blocks.md`](skills/codesys-wago/references/blocks.md) | 32 cards: pins, compiled call, observed behaviour, pitfalls |
| [`references/blocks-more.md`](skills/codesys-wago/references/blocks-more.md) | 98 cards: compiled call, observed behaviour for 50 of them, pitfalls |
| [`references/blocks-building.md`](skills/codesys-wago/references/blocks-building.md) | 110 building cards: lighting, blinds, air handling, heating, control, dates. All built and simulated |
| [`references/library-index.md`](skills/codesys-wago/references/library-index.md) | 79 libraries (1873 blocks and functions) and 42 WAGO France libraries, entry block of each |
| [`references/compatibility.md`](skills/codesys-wago/references/compatibility.md) | 25 libraries × 3 controllers, migration 3.5.22.10 → 3.5.22.60 |
| [`references/controllers.md`](skills/codesys-wago/references/controllers.md) | Memory, RETAIN, I/O, specifics of each controller |
| [`references/commissioning.md`](skills/codesys-wago/references/commissioning.md) | IP, boot application, firmware, backup, LEDs, faults |
| [`references/st-and-tests.md`](skills/codesys-wago/references/st-and-tests.md) | ST conventions, compiler error codes, simulation tests |
| [`references/visualization.md`](skills/codesys-wago/references/visualization.md) | Page structure, alarms, access rights, WebVisu, scenes drawn by a script |
| [`references/security.md`](skills/codesys-wago/references/security.md) | Security advisories, hardening, protocols, audit |
| [`references/working-method.md`](skills/codesys-wago/references/working-method.md) | Method: scope, minimal change, proof |
| [`examples/`](skills/codesys-wago/examples/) | 13 ST examples and 10 test visualizations |
| [`examples/applications/`](skills/codesys-wago/examples/applications/) | 4 complete applications, test bench, 4 visualizations |
| [`screens/`](screens/) | 4 isometric screens, build script, `FB_EventLog` history block |
| [`tools/isoscene/`](tools/isoscene/) | Renderer of the screens, and their scenes |
| [`benchmark/`](benchmark/) | Comparison with and without the skill |
| [`scripts/codesys_pins.py`](skills/codesys-wago/scripts/codesys_pins.py) | Pins of the installed WAGO blocks, read in CODESYS |
| [`dist/codesys-wago.skill`](dist/codesys-wago.skill) | The skill in one file, built by [`build-skill.sh`](scripts/build-skill.sh) |
| [`scripts/wago_docs.py`](skills/codesys-wago/scripts/wago_docs.py) | Local search in the WAGO documentation |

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

## Contributing

Issues and pull requests: fixes, block cards, build results for other controllers. Give the CODESYS, package and library versions. Do not submit vendor documentation, customer projects or confidential material.

## License

[MIT](LICENSE), excluding WAGO and CODESYS software and documentation. Unofficial project, not affiliated with WAGO or the CODESYS Group; trademarks belong to their owners. `FB_Shutter` is inspired by [HomeAutomation.CoDeSys3](https://github.com/MichielVanwelsenaere/HomeAutomation.CoDeSys3) (MIT), original code.
