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

<p align="center"><a href="#what-it-changes">What it changes</a> · <a href="#demos">Demos</a> · <a href="#install">Install</a> · <a href="#results">Results</a> · <a href="guide/README.md">Documentation</a></p>

A skill is a folder of instructions and knowledge that an AI agent reads. This one covers WAGO controllers (BC100, CC100, PFC200): 240 block cards, the pitfalls seen in simulation, and a working method.

## What it changes

You ask: *"One-speed supply fan with belt monitoring, on a PFC200."*

| | |
| --- | --- |
| **1. Block** | `FbFan_1Level`, library WagoAppBuildingHVAC |
| **2. Code** | The call with the right pins, below |
| **3. Pitfall** | If the request is still there, acknowledging a fault **restarts the fan at once** |
| **4. Proof** | With the CODESYS bridge: built, then simulated. Without it: the list of checks to run |

```pascal
fbFan(xEnableFan := xRequest, xRepairSwitch := xRepairOk, xMotorProtection := xMotorOk,
    xV_Belt := xFlowOk, typConfigParameters := typFan, xQuit := xQuit,
    dwOperatingMinutes := dwFanMin, xLevel1 => xFan, xErrorFan => xFanFault);
```

If a few lines of plain ST are enough, it writes plain ST.

## Demos

Four plants written, built and simulated by an AI agent through the bridge, with their CODESYS screens. The blocks are plain ST, without a WAGO library, ready to reuse.

**Click a picture: 30 s video**, drawn from the values recorded in the simulation, playback twice as fast.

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

<sub>Tested in simulation by a random operator: 689 actions, 0 violation. Not tested on a real controller.</sub>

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
