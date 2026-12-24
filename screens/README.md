# Isometric screens

Five native CODESYS visualizations, 1920 x 1080, each driven by a block of this repository. A simulator plays the plant, so that they run without any hardware.

| Screen | Block | What it shows | Video |
| --- | --- | --- | --- |
| [`supply-air`](supply-air/) | `FB_SupplyAirUnit`, eight blocks of WagoAppBuildingHVAC | Workshop with its unit cut open: damper, filter, coil, fan, duct, and the state of each WAGO block | [mp4](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/supply-air-en.mp4) |
| [`vehicle-airlock`](vehicle-airlock/) | `FB_BarrierAirlock` | Arms, vehicles, lights, ground loops, beams, sequence | [mp4](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/vehicle-airlock-en.mp4) |
| [`boiler-room`](boiler-room/) | `FB_BoilerRoom` | Flames, water flow, heating curve, outside weather, faults | [mp4](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/boiler-room-en.mp4) |
| [`air-handling`](air-handling/) | `FB_AirHandling` | Cut-away unit: dampers, fans, wheel, coils, air paths and their temperatures | [mp4](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/air-handling-en.mp4) |
| [`office-floor`](office-floor/) | `FB_LightZone`, `FB_Shutter` | Three zones: light, daylight, blinds, presence, one simulated day in 96 s | [mp4](https://cdn.jsdelivr.net/gh/LouiJI/louiji-codesys-wago@main/assets/video/office-floor-en.mp4) |

![Air handling unit](../assets/video/air-handling-en.webp)

## Install one in a project

1. Download the whole repository: the script also takes the blocks in `skills/codesys-wago/examples/`.
2. Open a **copy** of a project with a task named `MainTask`, 50 ms or faster. CODESYS Visualization must be installed.
3. *Tools > Scripting > Execute Script File*, choose [`build_screen.py`](build_screen.py). It asks for the screen, the language (English or French) and whether to protect the commands. One to two minutes.
4. Turn on *Online > Simulation* **before** logging in, log in, start, open the `Visu_...` page.

The script creates the blocks, the program, the image pool and the page, and calls the program in `MainTask`. **Objects of the same names are replaced.** It does not go online and does not save. `supply-air` needs the library WagoAppBuildingHVAC, the script adds it. The four others need no WAGO library: the script also builds the airlock for a CODESYS Control Win PC controller.

**Close the page before you run the script again**, or it stops halfway: close the project without saving, open it and run it again. Pictures changed: restart CODESYS, the editor keeps the old ones in memory.

## Access rights

With protection, the script creates two user groups, `Operator` and `Maintenance`, and a login button. Without login the page can be read and no command works.

| Group | May |
| --- | --- |
| `Operator` | commands of the plant, setpoints, emergency opening |
| `Maintenance` | the same, and acknowledge the faults |

**The groups are empty: add your users** in *Visualization Manager > User Management*, with your own passwords. The simulator card and the history stay open to all: remove that card on a real site. CODESYS then gives about 100 warnings "configured image does not exist". They come from its own login dialogs with some styles, the dialogs work.

## Event history

[`FB_EventLog`](FB_EventLog.st), used by the five screens, works in any project: last 200 events with date and time, 12 per page, filter on alarms, optional CSV file.

```pascal
fbLog(xWrite := xNew, wsText := "Boiler 1 locked", usiKind := 2, xToFile := xToFile);
```

- `usiKind`: 0 information, 1 warning, 2 alarm. One event for each cycle with `xWrite` at TRUE.
- `tZone` is the local time minus UTC, 1 h by default: change it in summer.
- Declare it `RETAIN` to keep the events after a power cut. File: prefer the SD card, flash memory wears out.

## What to try

| Screen | Button | Expected |
| --- | --- | --- |
| Airlock | Vehicle, side A / B | badge, entry opens, closes behind the vehicle, exit opens |
| | Emergency opening | second press within 5 s to confirm, both arms rise, the vehicle inside leaves, the one outside stays at red |
| | Motor A tripped | barrier A stops, alarm. Remove the cause, then acknowledge |
| Boiler room | Burner 1 fails | locked, boiler 2 takes over, back after acknowledgement |
| | Supply sensor | dashes instead of a value, one boiler stays on, on its own thermostat |
| | Open the safety chain | both burners off, gas valve red, acknowledgement needed |
| Air handling | Outside − 3 °C, several times | wheel to 100 %, then the heating coil |
| | Frost thermostat | fans off, dampers closed, heating coil at 100 % |
| | Broken belt | fan fault after 4 s without feedback |
| Supply air | Broken belt | fan fault after about 2 s, kept until acknowledged, then the damper opens before the fan |
| | Frost thermostat | fan off, damper closed, valve at 100 %, pump on |
| | Sensor: NaN | dashes, the valve keeps its position, the control goes on afterwards |
| Office floor | Meeting, Office | light comes on up to 500 lx, less with more daylight |
| | Clouds, One hour later | sun protection, dusk, blinds closed at night |

## On a real site

In each `PRG_...Scene`, part 1 is the simulator, part 2 the call of the block, part 3 the values for the page. Keep parts 2 and 3, replace part 1 by your inputs and outputs, and remove the simulator card. The delays are short for the demonstration: use those of the block. A safety function stays in hardware.

## Files

| File | Content |
| --- | --- |
| `build_screen.py` | builds a screen in CODESYS |
| `FB_EventLog.st` | event history |
| `<screen>/PRG_...Scene.st` | simulator, block, values for the page |
| `<screen>/screen.json` | elements: position, texts in both languages, colour, variable, group |
| `<screen>/img/`, `pictures.json` | pictures and their positions |

The pictures are drawn by [`tools/isoscene`](../tools/isoscene/), which you can use for your own plant.

## Tested

CODESYS 3.5.22.10 in French, 24 December 2026.

| | Result |
| --- | --- |
| Script on a new copy of a 750-8212 project, four screens, both languages | 0 error, 0 warning. With protection, about 100 warnings from the login dialogs of CODESYS |
| Script on a CODESYS Control Win V3 x64 project (airlock) | 0 error, 0 warning. Built only |
| Pages in the online editor, simulation | the four screens in French, the airlock in English, their buttons clicked |
| `supply-air` on a 750-8212 project, in French | 0 error, 0 warning. In the online editor: page seen, setpoint, frost and acknowledgement clicked. English texts recorded in simulation, page not built |
| `FB_SupplyAirUnit` | its test bench [`PRG_SupplyTest`](../skills/codesys-wago/examples/applications/PRG_SupplyTest.st): 18 checks out of 18 |
| Protection | without login the commands are refused, the login dialog opens |
| History | pages, filter, dates. CSV file read back: 11 events, right dates, kinds and accents |
| Random operator, two runs, 24 minutes in all, the four screens without WAGO blocks | 689 actions, 0 violation |

The random runs check in each cycle, among others: never both arms up outside an emergency or a fault, no burner with a fault or an open safety chain, no heating with cooling, no fan in a fire or frost, no start before the dampers are open, no reset without acknowledgement, no light left on in an empty zone. The second run used the published programs, except two texts changed since: the unit of the supply temperature, and the line that says why the office lights are off, checked apart in simulation. In the first one the boiler simulator heated faster and the supply went up to 8 K away from the setpoint.

**Not tested**: WebVisu in a browser, a panel, a login with a real user, a real controller. The editor clips a few letters online, on some zoom levels.

The videos are drawn from every value of the pages, recorded ten times a second in the simulation while a program pressed the buttons.
