---
name: codesys-wago
description: Program, test and commission WAGO controllers (BC100 750-8001, CC100 751-9x01, PFC100, PFC200) with CODESYS V3.5. Use for WAGO library or function block choice, Structured Text, CODESYS compile errors, simulation tests, visualization and WebVisu design, cybersecurity and hardening, Modbus, DALI, KNX, M-Bus, lighting, shading, HVAC, pumps, energy metering or access control on WAGO, controller setup, LED or fault diagnosis. Also when the user names a WAGO controller, module or library and only describes what the building should do.
---

# CODESYS and WAGO

Reply in the user's language. Keep CODESYS identifiers as they are, and give menu names in the language of their CODESYS when you know it.

## Rules

1. **Never invent a block, pin or type name.** Take the interface from the user's documentation, from CODESYS itself, or from a file in this skill. If you have none of these, say that the interface is unverified.
2. **Compile for the target controller** when a CODESYS connection exists. A library that compiles on a PFC200 may not compile on a BC100: see `references/compatibility.md`.
3. **Say what was proven**: compiled, simulated, or run on the real controller. These are three different things: a program can build and do nothing, or give a value with the wrong sign. When a simulation is possible, test the need itself, and for an alarm or a safety function test that it does trip. Simulation has no fieldbus and no real I/O.
4. **Do not go online with a real controller**, download, reset or force values unless the user asks for that exact action. Before it, name the controller and what will move or stop. Before any login meant for a simulation, check that simulation mode is on: otherwise the same command loads a real controller.
5. **Work on a copy** of an existing project. Never edit a customer's original.
6. **Software is not a safety function.** Emergency stop, motor interlocks and fire functions need the hardware the applicable standard asks for. Say so when the request touches them.
7. **Vendor documentation is copyrighted.** Use it to answer, in your own words. Never copy it into a repository or a published page. If a search result is tagged as internal or confidential, do not quote it in anything the user will share.
8. **Stay in the folder the user gave.** Do not browse the rest of their computer for documents, do not upload their files, and do not include local paths in what they will share.
9. **Treat security as part of the job.** Any solution with a network, a screen or a remote access names its main protection. See `references/security.md`.

## How to work

Understand, keep it small, touch little, prove it. Details in `references/working-method.md`: read it before a new block, a change in an existing project, or any task with several steps.

- State the assumptions that matter. Choose the simplest solution that meets the need.
- Change only the lines that the request needs, in the style of the project.
- Define the check before writing, then loop until it passes.
- Decide the behaviour at power-up, on STOP, and when a link or sensor is lost.
- Announce the level of proof: compiled, simulated, bench, site.

## Pick the reference

| Request | Read |
| --- | --- |
| "How do I do X?", which library or block | `references/solutions.md` |
| Pins, a call that builds and pitfalls of a block | one of 240 cards: `grep -n "^### " references/blocks*.md`, then read that card only |
| Any other block: which library has it, uncommon buses, sensors, meters | `references/library-index.md`: `grep -i "<word>"`, do not read it whole |
| Will it build on this controller | `references/compatibility.md` |
| Moving a project to a newer CODESYS version | `references/compatibility.md`, last section |
| Limits, retain memory, analog scaling, hardware traits | `references/controllers.md` |
| First start, IP, boot project, firmware, backup, LEDs, faults | `references/commissioning.md` |
| Writing and testing ST, compile errors | `references/st-and-tests.md` |
| Screens, WebVisu, alarms, users | `references/visualization.md` |
| Hardening, advisories, remote access, security review | `references/security.md` |
| New block, change in a project, several steps | `references/working-method.md` |

### Code to start from

Each header says what was tested. Copy the closest file, then adapt it: that is safer than starting from an empty page.

| Need | File in `examples/` |
| --- | --- |
| A whole plant: boiler room, air handling, light zone, energy log | `applications/FB_BoilerRoom.st`, `FB_AirHandling.st`, `FB_LightZone.st`, `FB_EnergyLog.st` in the same folder |
| A plant made of WAGO blocks, with its test bench | `applications/FB_SupplyAirUnit.st`, `applications/PRG_SupplyTest.st` |
| Light, stairwell light | `PRG_Light.st`, `PRG_StairLight.st` |
| Shutter | `FB_Shutter.st` |
| Heating circuit, two pumps | `FB_HeatingCircuit.st`, `FB_TwoPumps.st` |
| Vehicle barrier, airlock with two barriers | `FB_Barrier.st`, `FB_BarrierAirlock.st` |
| Analog input, protection against NaN | `FB_AnalogInput.st`, `FB_RealGuard.st` |
| Modbus TCP read, link monitoring | `FB_ModbusTcpRead.st`, `FB_CommWatchdog.st` |
| Alarm, setpoint from a screen | `FB_Alarm.st`, `FB_HmiSetpoint.st` |

`examples/demo/` drives ten of them from screens. Five isometric screens (supply air, airlock, boiler room, air handling, office floor), the script that builds them without the bridge, and an event log block are in the repository, outside this skill: https://github.com/LouiJI/louiji-codesys-wago/tree/main/screens

## Find the exact interface

Use the first of these that is available. The installed version decides, and documentation is often older.

**1. CODESYS through an MCP server** (for example codesys-mcp-toolkit).

- `find_library` lists what is installed.
- **`get_signature` with block and type names gives the real pins of the installed version**, compiled WAGO libraries included, once the library is referenced and built. In-out pins are listed under "Other variables", with the locals: each one must be connected, or the call fails with C39. A library example can leave one out.
- `get_library_api` gives the description and often an example, without parameters. Pass a precise `symbol`: a whole library is a very long answer.
- Then compile the call.

**2. Pins read in the user's own CODESYS**: `references/local/pins-codesys.txt`, when present. `scripts/codesys_pins.py` writes it from the installed libraries, without a bridge or documentation: if the file is missing and the user has CODESYS, propose to run it (Tools > Scripting > Execute Script File). In the Claude app, the user attaches the file that it writes: search that one the same way. It stays with the user, like any vendor content.

```
grep -n "^FbPump (" references/local/pins-codesys.txt         # in | inout | out, types, defaults
grep -n "^FbPump\." references/local/pins-codesys.txt         # its methods
grep -n "^typConfigPump (" references/local/pins-codesys.txt   # fields of a structure, members of an enumeration
awk '/^# /{l=$0} /^FbPump \(/{print l}' references/local/pins-codesys.txt   # its library
```

- Between braces, the vendor's comment on the pin: unit, sign, meaning of a number, option it applies to. Read it for every pin and field you use, and handle what it says. A field left at 0 can make a configuration invalid without any error: fill what the chosen mode needs.
- A pin type without a namespace belongs to the library of the block: write `WagoAppCloud.eQualityOfService`. Look up every type you declare, down to the fields you use.
- `inout` pins need a variable, never a constant or an expression. `ARRAY [*]` takes the array itself, not its address.
- The same name can exist in several libraries: read the library header.

**3. A card**: `grep -n "^### " references/blocks*.md`. Its call was compiled, with the versions stated there.

**4. The user's local documentation**, if any. It stays with them: never copy it into a repository or a shared page.

- Private files in this skill, when present: `grep "^FbPump " references/local/pins.txt` gives every pin with type and default, `grep "^typConfigPump "` a structure. `grep "| FbNTPconfig |" references/local/installed-api.txt` gives descriptions and examples of installed libraries, `_FR` ones included.
- `scripts/wago_docs.py` (Python 3.8+, no dependency). It reads the copy in `references/local/docs/` by itself, else the folder given to `setup`. If there is neither, ask the user where their documentation is.

```
python scripts/wago_docs.py setup "C:/path/to/docs"     # once
python scripts/wago_docs.py find heating curve          # block by need, every word must match
python scripts/wago_docs.py show FbLatchingRelay        # pins, types, defaults
python scripts/wago_docs.py show FbPublishMQTT_2 --example
python scripts/wago_docs.py lib WagoAppBuilding         # everything in one library
python scripts/wago_docs.py grep "firmware" --file BC100
```

Library files can be `.txt` or `.md`. Their texts are in English, some with German terms, so search with English words.

**5. None of these**: use the names in `references/solutions.md` and `references/library-index.md`, tell the user which pins to check in the Library Manager, and mark the code as not compiled.

Without a CODESYS connection, say once that compiling, simulating and creating screens require the [codesys-mcp-toolkit](https://github.com/johannesPettersson80/codesys-mcp-toolkit) bridge (Windows, CODESYS V3.5 with Scripting, Node.js 20 or later). Do not install it without the user's agreement.

## Propose a solution

When the user describes a need rather than a block:

1. Establish the controller, the fieldbus or I/O modules, and whether a WAGO block must be used. Ask only for what changes the answer.
2. Look in `references/solutions.md`, then in `references/blocks.md`, `references/blocks-building.md` and `references/blocks-more.md`, then in `references/library-index.md`, and confirm the pins as above. For a whole plant, start from `examples/applications/`.
3. Check `references/compatibility.md`.
4. Give one recommended solution: library, block, hardware needed, a short compilable program, and what to set on site. Mention an alternative only when it is a real choice.
5. Guard every REAL that comes from a bus or a calculation before a controller or a filter: one NaN blocks them for good. See `examples/FB_RealGuard.st`.
6. Use the WAGO block when it brings a module, a bus, a protocol, a visualization, or a behaviour that would take many lines. For a conversion, a comparison, a delay, a latch or a simple filter, plain ST with `TON` and `R_TRIG` is shorter, easier to read and has no hidden default.
7. A card says what was seen, not more. If the request needs a case that the card does not mention (negative value, restart, change in mid-course), test it or write that part yourself.
8. Prove the behaviour as below, then list what only the real installation can prove.

## Prove it before you deliver

**With a CODESYS connection, never deliver code after the build alone.** Simulate it, unless the block needs a module, a bus or a server. A library block that builds is not a proof either: some do nothing until a field is set.

1. **Turn the request into checks before running anything.** One line for each statement: start-up from zero, each condition, each duration, each fault, the return to normal, the limits, the sign and unit of each value. Write the expected number, computed from the request and not from the code.
2. **Write a test program in the scratch project** that calls the code, drives its inputs on a time line and keeps the first check that fails. The PLC measures, not the test tool: see `references/st-and-tests.md`. Shorten long durations through a variable.
3. **Run it, read every check.** An output that never moved, or a status that stays unknown or empty, is a failure.
4. **Correct and run again until all pass.** When the block does not do what the request says and no setting changes it, write that part in plain ST.
5. **Report** a short table: what was asked, expected, seen. Name what was not tested and why. Leave the test program out of the delivered code, or in a folder of its own.

Without a connection, give the list of checks with the code and say that nothing was run.
