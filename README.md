<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/img/title-dark.svg"><img src="assets/img/title-light.svg" alt="codesys-wago" width="700"></picture></p>

<p align="center">
<a href="README.md"><img src="assets/img/lang-en-on.svg" alt="English"></a>&nbsp;
<a href="README.fr.md"><img src="assets/img/lang-fr.svg" alt="Français"></a>
</p>

<p align="center"><b>Building automation on WAGO: the agent writes the ST code,<br>builds it and simulates it in CODESYS V3.5</b></p>

<p align="center">
<img src="assets/img/b-codesys.svg" alt="CODESYS V3.5">
<img src="assets/img/b-wago.svg" alt="BC100, CC100, PFC">
<a href="https://github.com/johannesPettersson80/codesys-mcp-toolkit"><img src="assets/img/b-mcp-en.svg" alt="codesys-mcp-toolkit"></a>
<a href="LICENSE"><img src="assets/img/b-lic-en.svg" alt="MIT license"></a>
</p>

<p align="center"><a href="#the-skill">The skill</a> · <a href="#demos">Demos</a> · <a href="#install">Install</a> · <a href="#results">Results</a> · <a href="guide/README.md">Documentation</a></p>

A skill is a folder of instructions and knowledge that an AI agent reads. This one covers WAGO controllers (BC100, CC100, PFC200): 240 block cards, the pitfalls seen in simulation, and a working method.

## The skill

### What it knows

| Topic | Content |
| --- | --- |
| **WAGO blocks** | [240 cards](guide/README.md#block-cards): use, a call that builds, pitfalls. 183 were run in the CODESYS simulation, with the real WAGO libraries |
| **Choice of the block** | [From the need to the library and block](skills/codesys-wago/references/solutions.md), and an [index of 121 libraries](skills/codesys-wago/references/library-index.md), 42 of them from WAGO France |
| **Trades** | Lighting, blinds, heating, air handling, pumps, access, energy, schedules |
| **Buses and network** | Modbus, DALI, KNX, M-Bus, SMI, MP-Bus, MQTT, HTTP, SNMP |
| **Controllers** | [Limits and I/O](skills/codesys-wago/references/controllers.md), [compatibility](skills/codesys-wago/references/compatibility.md) of 25 libraries, [commissioning and LEDs](skills/codesys-wago/references/commissioning.md) |
| **CODESYS** | [ST, compile errors, simulation tests](skills/codesys-wago/references/st-and-tests.md), [visualization](skills/codesys-wago/references/visualization.md), [cybersecurity](skills/codesys-wago/references/security.md) |
| **Code to start from** | [13 examples and 5 applications](guide/README.md#st-examples) |

### How it works

<p align="center"><img src="assets/img/flow-en.svg" alt="From the need to proven code: WAGO block or plain ST, exact pins, ST code, build, simulation. An error or a failed check leads back to the ST code." width="800"></p>

Build and simulation need the CODESYS bridge. Without it, the agent gives the list of checks to run and says that nothing was run.

### An example

*"One-speed supply fan with belt monitoring, on a PFC200."* The skill leads to `FbFan_1Level`, library WagoAppBuildingHVAC:

```pascal
fbFan(xEnableFan := xRequest, xRepairSwitch := xRepairOk, xMotorProtection := xMotorOk,
    xV_Belt := xFlowOk, typConfigParameters := typFan, xQuit := xQuit,
    dwOperatingMinutes := dwFanMin, xLevel1 => xFan, xErrorFan => xFanFault);
```

And to what the pin names do not tell: if the request is still there, acknowledging a fault **restarts the fan at once**.

### Its rules

- **Never invent** a block or a pin: read it, or say that it is not verified.
- **Say what is proven**: compiled, simulated, or run on the controller.
- **Do not act on a real controller** without an explicit request, and work on a copy of the project.
- **Stay simple**: plain ST when a few lines are enough.
- **A program is not a safety function**: emergency stop and fire stay in hardware.

### What to ask

```text
Two pumps, changeover every 24 h, standby on fault. FB, tests, then simulate.
Modbus TCP meter on a BC100, 10 registers, sent by MQTT. Which blocks?
Error C32 on the aData input of FbPublishMQTT_2: cause and fix.
Constant light with presence and DALI, 500 lx.
The RUN LED of my PFC200 blinks: what does it mean?
Review the cybersecurity of this WebVisu.
```

## Demos

Five plants written, built and simulated by an AI agent through the bridge, with their CODESYS screens. **The first one uses the real WAGO blocks.** The four others are plain ST and run in any CODESYS project.

**Click a picture: 30 s video**, drawn from the values recorded in the simulation, playback twice as fast.

### Workshop supply air, with eight WAGO blocks

<p align="center"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/supply-air-en.mp4"><img src="assets/video/supply-air-en.webp" alt="Workshop supply air, with eight WAGO blocks" width="820"></a></p>

**[▶ Watch the video](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/supply-air-en.mp4)** · [`FB_SupplyAirUnit`](skills/codesys-wago/examples/applications/FB_SupplyAirUnit.st) · [screen](screens/supply-air/)

`FbStartStop`, `Fb2PointDamper`, `FbFilterMonitoring`, `FbFan_1Level`, `FbPIDController`, `FbAntifreezeAir`, `FbPump` and `FbCollectiveMalfunction`, from the library WagoAppBuildingHVAC. In the video, start, broken belt, frost, then a NaN on the sensor. The fan waits for the damper, so an acknowledgement never starts it at once. **18 checks out of 18** in the simulation of a PFC200.

```pascal
fbFan(xEnableSystem := xRelease, xEnableFan := xRelease AND xDamper AND xDamperOpen,
    xMotorProtection := xFanOk, xV_Belt := xAirFlow,
    typConfigParameters := typFan, xQuit := fbQuit.Q,
    dwOperatingMinutes := dwFanMin, xLevel1 => xFan, xErrorFan => xFanFault);
fbFrost(xFrostMonitor := xNoFrost, rY_Heating := rController, xQuit := fbQuit.Q,
    rY => rValve, xFrostAlarmAir => xFrostAlarm);
```

### Vehicle airlock

<p align="center"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-en.mp4"><img src="assets/video/vehicle-airlock-en.webp" alt="Vehicle airlock" width="820"></a></p>

**[▶ Watch the video](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-en.mp4)** · [`FB_BarrierAirlock`](skills/codesys-wago/examples/FB_BarrierAirlock.st) · [screen](screens/vehicle-airlock/)

Two barriers, never both open except in an emergency: each one waits for the closed limit switch of the other. In the video, a car goes through, then the emergency opening raises both arms and lets a van out. 40 airlocks at once with random faults, 6.7 h in all: 0 violation.

```pascal
xCmdA := ((iStep = 10 AND NOT xFromB) OR (iStep = 40 AND xFromB)) AND fbB.xIsClosed;
xCmdB := ((iStep = 10 AND xFromB) OR (iStep = 40 AND NOT xFromB)) AND fbA.xIsClosed;
```

### Boiler room

<p align="center"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/boiler-room-en.mp4"><img src="assets/video/boiler-room-en.webp" alt="Boiler room" width="820"></a></p>

**[▶ Watch the video](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/boiler-room-en.mp4)** · [`FB_BoilerRoom`](skills/codesys-wago/examples/applications/FB_BoilerRoom.st) · [screen](screens/boiler-room/)

Two boilers in cascade on a heating curve. In the video, a cold start, a burner fault, the other boiler takes over, then the supply sensor is cut. A fault stays locked until it is acknowledged.

```pascal
xBoiler1 := NOT xLock1 AND (usiWanted = 2 OR (usiWanted = 1 AND (usiLead = 1 OR xLock2)));
xBoiler2 := NOT xLock2 AND (usiWanted = 2 OR (usiWanted = 1 AND (usiLead = 2 OR xLock1)));
```

### Air handling unit

<p align="center"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/air-handling-en.mp4"><img src="assets/video/air-handling-en.webp" alt="Air handling unit" width="820"></a></p>

**[▶ Watch the video](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/air-handling-en.mp4)** · [`FB_AirHandling`](skills/codesys-wago/examples/applications/FB_AirHandling.st) · [screen](screens/air-handling/)

One PI controller, three actuators in sequence: cooling, heat recovery, heating. In the video, start, cold outside, frost protection, restart. The fans wait for the open dampers.

```pascal
rY := LIMIT(-100.0, rKp * rError + rInt, 200.0);
rCooling := LIMIT(0.0, -rY, 100.0);
rHeating := LIMIT(0.0, rY - 100.0, 100.0);
```

### Office floor

<p align="center"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/office-floor-en.mp4"><img src="assets/video/office-floor-en.webp" alt="Office floor" width="820"></a></p>

**[▶ Watch the video](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/office-floor-en.mp4)** · [`FB_LightZone`](skills/codesys-wago/examples/applications/FB_LightZone.st) · [`FB_Shutter`](skills/codesys-wago/examples/FB_Shutter.st) · [screen](screens/office-floor/)

Three zones over a whole day: constant light at 500 lx, presence, blinds against the sun. The light goes down when daylight comes in.

```pascal
rLevel := rLevel + LIMIT(-5.0, (rLuxSet - rLux) * rGain, 5.0)
    * TIME_TO_REAL(tDelta) / 1000.0;
rLevel := LIMIT(rMin, rLevel, 100.0);
```

**Put a screen in your project**, no agent needed: download the repository, open a copy of your project, then `Tools > Scripting > Execute Script File` and [`build_screen.py`](screens/build_screen.py). One to two minutes. [Steps](screens/README.md)

<sub>The four plain ST plants were also tested in simulation by a random operator: 689 actions, 0 violation. Nothing was tested on a real controller.</sub>

## Install

**1. The skill.** [Download `codesys-wago.skill`](https://github.com/LouiJI/louiji-codesys-wago/raw/main/dist/codesys-wago.skill) and import it in the Claude app, or with Claude Code:

```powershell
git clone https://github.com/LouiJI/louiji-codesys-wago.git
New-Item -ItemType Directory -Force "$HOME\.claude\skills" | Out-Null
Copy-Item -Recurse -Force louiji-codesys-wago\skills\codesys-wago "$HOME\.claude\skills\"
```

<sub>Commands for Linux and macOS: [guide](guide/README.md#installation-in-detail)</sub>

**2. The pins of your blocks** (recommended). In CODESYS, run [`codesys_pins.py`](skills/codesys-wago/scripts/codesys_pins.py): it reads the exact inputs and outputs of every WAGO block installed. [How to](guide/README.md#installation-in-detail)

**3. The CODESYS bridge** (optional). With [`codesys-mcp-toolkit`](https://github.com/johannesPettersson80/codesys-mcp-toolkit), the agent builds and simulates by itself. It modifies the open project: work on a copy. [How to](guide/README.md#installation-in-detail)

Then ask:

```text
Vehicle airlock with two barriers: badge, ground loops, light beams,
opening on fire alarm. Write the FB and the tests, then simulate.
```

## Results

<p align="center"><img src="assets/img/results-en.svg" alt="Builds at the first draft: no skill 0 of 10, skill alone 2, skill and pins 10, skill and MCP bridge 9, then 10 after one correction. Does the job: first draft 7 of 10, after simulation 10. Simple needs: no skill 10 of 10, skill alone 9." width="800"></p>

The skill pays when the request needs a module, a bus or a server. On a simple need, it does not help. One run for each case, an order of magnitude. [Method and requests](benchmark/README.md)

## More

- **[Documentation](guide/README.md)**: applications, 13 ST examples, 240 block cards, pitfalls, compatibility
- **[Isometric screens](screens/README.md)**: installation, access rights, event history, tests
- **[`isoscene`](tools/isoscene/)**: draw your own plant
- **[Changelog](CHANGELOG.md)**

## Contributing

Issues and pull requests: fixes, block cards, build results for other controllers. Give the CODESYS, package and library versions. Do not submit vendor documentation, customer projects or confidential material.

## License

[MIT](LICENSE), excluding WAGO and CODESYS software and documentation. Unofficial project, not affiliated with WAGO or the CODESYS Group; trademarks belong to their owners. `FB_Shutter` is inspired by [HomeAutomation.CoDeSys3](https://github.com/MichielVanwelsenaere/HomeAutomation.CoDeSys3) (MIT), original code.
