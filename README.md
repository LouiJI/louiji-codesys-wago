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

<p align="center"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/supply-air-en.mp4"><img src="assets/video/supply-air-en.webp" alt="Workshop supply air, with eight WAGO blocks" width="820"></a></p>

<p align="center"><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/supply-air-en.mp4">▶ Watch the video</a></b> · 30 s · workshop supply air, eight real WAGO blocks, CODESYS simulation</p>

**codesys-wago** is a skill for AI agents that program WAGO controllers: BC100, CC100, PFC200. Describe a need. The agent picks the WAGO block, writes the Structured Text, builds it and simulates it in CODESYS. You get the code **and the proof that it ran in simulation**.

Ten programs on rare WAGO blocks: **none** built without the skill, **ten out of ten** with it and the pins of your libraries. [See the results](#results)

<p align="center"><a href="#install">Install</a> · <a href="#ask">Ask</a> · <a href="#demos">Demos</a> · <a href="#results">Results</a> · <a href="#what-it-knows">What it knows</a> · <a href="guide/README.md">Documentation</a></p>

## Install

**Claude Code**, one command:

```text
/plugin install codesys-wago --marketplace LouiJI/louiji-codesys-wago
```

**Claude app**: [download `codesys-wago.skill`](https://github.com/LouiJI/louiji-codesys-wago/raw/main/dist/codesys-wago.skill) and import it as a skill.

**Other agents**: `npx skills add LouiJI/louiji-codesys-wago --skill codesys-wago`, or copy [`skills/codesys-wago`](skills/codesys-wago) into the skills folder of your agent.

Two additions change the result:

| | What it adds | Needs |
| --- | --- | --- |
| **Pins of your blocks**, recommended | The exact inputs and outputs of every WAGO block installed on your computer, read by [`codesys_pins.py`](skills/codesys-wago/scripts/codesys_pins.py) | CODESYS, and the skill copied as a folder |
| **[CODESYS bridge](https://github.com/johannesPettersson80/codesys-mcp-toolkit)**, optional | The agent builds and simulates by itself. It modifies the open project: work on a copy | CODESYS, Node.js |

[Step by step](guide/README.md#installation-in-detail)

## Ask

```text
Supply fan, one speed, belt monitoring, PFC200. Write the code and the tests.
Two pumps, changeover every 24 h, standby on fault. FB, tests, then simulate.
Modbus TCP meter on a BC100, 10 registers, sent by MQTT. Which blocks?
Error C32 on the aData input of FbPublishMQTT_2: cause and fix.
The RUN LED of my PFC200 blinks: what does it mean?
```

For the fan, the skill leads to `FbFan_1Level` and gives the call that builds. It also says what the pin names do not tell: if the request is still there, acknowledging a fault **restarts the fan at once**.

### How it works

<p align="center"><img src="assets/img/flow-en.svg" alt="From the need to proven code: WAGO block or plain ST, exact pins, ST code, build, simulation. An error or a failed check leads back to the ST code." width="800"></p>

Without the bridge, the agent gives the list of checks to run and says that nothing was run. Its rules: never invent a block or a pin, say what is proven, do not act on a real controller without an explicit request, keep safety functions in hardware.

## Demos

Five plants written, built and simulated by an AI agent through the bridge. The videos are drawn from the values recorded in the simulation, playback twice as fast.

### With the WAGO blocks: workshop supply air

[`FB_SupplyAirUnit`](skills/codesys-wago/examples/applications/FB_SupplyAirUnit.st) joins eight blocks of WagoAppBuildingHVAC: start and stop, damper, filter, fan, controller, frost protection, pump, faults. The [screen](screens/supply-air/) shows the state of each one. **18 checks out of 18** in the simulation of a PFC200, among them a broken belt, frost and an invalid sensor.

```pascal
fbFan(xEnableSystem := xRelease, xEnableFan := xRelease AND xDamper AND xDamperOpen,
    xMotorProtection := xFanOk, xV_Belt := xAirFlow,
    typConfigParameters := typFan, xQuit := fbQuit.Q,
    dwOperatingMinutes := dwFanMin, xLevel1 => xFan, xErrorFan => xFanFault);
fbFrost(xFrostMonitor := xNoFrost, rY_Heating := rController, xQuit := fbQuit.Q,
    rY => rValve, xFrostAlarmAir => xFrostAlarm);
```

The fan waits for the damper, so an acknowledgement never starts it at once.

### In plain ST: for any CODESYS project

<table>
<tr>
<td width="50%" valign="top"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-en.mp4"><img src="assets/video/vehicle-airlock-en.webp" alt="Vehicle airlock"></a><br><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-en.mp4">▶ Vehicle airlock</a></b> · <a href="screens/vehicle-airlock/">screen</a> · <a href="skills/codesys-wago/examples/FB_BarrierAirlock.st"><code>FB_BarrierAirlock</code></a><br>Two barriers, never both open except in an emergency</td>
<td width="50%" valign="top"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/boiler-room-en.mp4"><img src="assets/video/boiler-room-en.webp" alt="Boiler room"></a><br><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/boiler-room-en.mp4">▶ Boiler room</a></b> · <a href="screens/boiler-room/">screen</a> · <a href="skills/codesys-wago/examples/applications/FB_BoilerRoom.st"><code>FB_BoilerRoom</code></a><br>Two boilers in cascade, a burner fault, the other takes over</td>
</tr>
<tr>
<td width="50%" valign="top"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/air-handling-en.mp4"><img src="assets/video/air-handling-en.webp" alt="Air handling unit"></a><br><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/air-handling-en.mp4">▶ Air handling unit</a></b> · <a href="screens/air-handling/">screen</a> · <a href="skills/codesys-wago/examples/applications/FB_AirHandling.st"><code>FB_AirHandling</code></a><br>Cooling, recovery and heating in sequence, frost protection</td>
<td width="50%" valign="top"><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/office-floor-en.mp4"><img src="assets/video/office-floor-en.webp" alt="Office floor"></a><br><b><a href="https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/office-floor-en.mp4">▶ Office floor</a></b> · <a href="screens/office-floor/">screen</a> · <a href="skills/codesys-wago/examples/applications/FB_LightZone.st"><code>FB_LightZone</code></a> · <a href="skills/codesys-wago/examples/FB_Shutter.st"><code>FB_Shutter</code></a><br>A whole day: constant light, presence, blinds against the sun</td>
</tr>
</table>

**Put a screen in your project**, no agent needed: download the repository, open a copy of your project, then `Tools > Scripting > Execute Script File` and [`build_screen.py`](screens/build_screen.py). [Steps](screens/README.md)

<sub>These four plants were also tested in simulation by a random operator: 689 actions, 0 violation. Nothing was tested on a real controller.</sub>

## Results

<p align="center"><img src="assets/img/results-en.svg" alt="Builds at the first draft: no skill 0 of 10, skill alone 2, skill and pins 10, skill and MCP bridge 9, then 10 after one correction. Does the job: first draft 7 of 10, after simulation 10. Simple needs: no skill 10 of 10, skill alone 9." width="800"></p>

The skill pays when the request needs a module, a bus or a server. On a simple need, it does not help. One run for each case, an order of magnitude. [Method and requests](benchmark/README.md)

## What it knows

| Topic | Content |
| --- | --- |
| **WAGO blocks** | [240 cards](guide/README.md#block-cards): use, a call that builds, pitfalls. 183 were run in the CODESYS simulation, with the real WAGO libraries |
| **Choice of the block** | [From the need to the library and block](skills/codesys-wago/references/solutions.md), and an [index of 121 libraries](skills/codesys-wago/references/library-index.md), 42 of them from WAGO France |
| **Trades** | Lighting, blinds, heating, air handling, pumps, access, energy, schedules |
| **Buses and network** | Modbus, DALI, KNX, M-Bus, SMI, MP-Bus, MQTT, HTTP, SNMP |
| **Controllers** | [Limits and I/O](skills/codesys-wago/references/controllers.md), [compatibility](skills/codesys-wago/references/compatibility.md) of 25 libraries, [commissioning and LEDs](skills/codesys-wago/references/commissioning.md) |
| **CODESYS** | [ST, compile errors, simulation tests](skills/codesys-wago/references/st-and-tests.md), [visualization](skills/codesys-wago/references/visualization.md), [cybersecurity](skills/codesys-wago/references/security.md) |
| **Code to start from** | [13 examples and 5 applications](guide/README.md#st-examples) |

## More

- **[Documentation](guide/README.md)**: applications, 13 ST examples, 240 block cards, pitfalls, compatibility
- **[Isometric screens](screens/README.md)**: installation, access rights, event history, tests
- **[`isoscene`](tools/isoscene/)**: draw your own plant
- **[Changelog](CHANGELOG.md)**

## Contributing

Issues and pull requests: fixes, block cards, build results for other controllers. Give the CODESYS, package and library versions. Do not submit vendor documentation, customer projects or confidential material.

## License

[MIT](LICENSE), excluding WAGO and CODESYS software and documentation. Unofficial project, not affiliated with WAGO or the CODESYS Group; trademarks belong to their owners. `FB_Shutter` is inspired by [HomeAutomation.CoDeSys3](https://github.com/MichielVanwelsenaere/HomeAutomation.CoDeSys3) (MIT), original code.
