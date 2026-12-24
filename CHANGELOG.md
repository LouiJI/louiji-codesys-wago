# Changelog

## Unreleased

- Audit of the whole skill: 1,157 pins of the cards and examples compared with the installed libraries, no error.
- `SKILL.md`: table of the code to start from, wider description, check that simulation mode is on before any login.
- `blocks.md`: every card names its library and declares its variables. The added declarations were compiled.
- Cards that only said "same as the previous one" now stand alone.
- Visualization: the rules and the isometric scenes no longer contradict each other. Security: the CODESYS version used for the tests is named as affected.
- English and French compared text by text: README, documentation, screens. Office floor screen: "blinds" in English as in the README, "Éclairement" for the lux in French. Both videos redrawn.

## 1.1.0, 24 December 2026

**A plant with the real WAGO blocks**
- `FB_SupplyAirUnit`: workshop supply air made of eight blocks of WagoAppBuildingHVAC. Its test bench `PRG_SupplyTest` runs 18 checks, all passed in the simulation of a PFC200 750-8212.
- Fifth isometric screen, `supply-air`, in English and French: it shows the state of each WAGO block.

**Installation**
- Claude Code, one command: `/plugin install codesys-wago --marketplace LouiJI/louiji-codesys-wago`.
- `build_screen.py` can add a WAGO library to the project.

**Documentation**
- README: video and installation first, then what to ask, the demos and the results. The details are in `guide/`, in English and French.
- MP4 videos of the five screens.
- Headers of the block cards brought in line with the cards run without their device.

**Corrected**
- Office floor screen: with the lights off, it says why (nobody in, daylight enough, or switched off). It said "daylight is enough" in empty, dark offices.
- Boiler room screen: the unit of the supply temperature is now in the page, a "°" in a `STRING` can show as two characters.
- `FB_EventLog`: the CSV file was read back, dates, kinds and accents are right. In simulation it is written in `%APPDATA%/CODESYS/Simulation/PlcLogic/`.

## 1.0.0, 24 December 2026

First numbered version.

**Screens**
- Four isometric CODESYS screens: vehicle airlock, boiler room, air handling unit, office floor. One script builds them, in English or French.
- Access rights by user group, event history with dates, filter and CSV file (`FB_EventLog`).
- `isoscene`, the renderer of the pictures, with its scenes.

**Block cards**
- 240 cards: 183 with the behaviour seen in simulation, 48 with the reaction when the module, bus or server is missing, 9 compiled only.
- Corrected: `FbMbMasterSerial`, whose call left out `I_Port`. Without it the first request stops the whole application.
- Corrected: `FuDifferenceDT` is never negative.
- Settings named in the cards of `FbFrostAlarm`, `FbLowPassFilter`, `FbLowPassFilterAI`, `FbFan_3Level` and `FbSequenceController`.

**Skill**
- Plain ST for a simple need, a WAGO block when it brings a module, a bus, a protocol or a long behaviour.
- A card says what was seen, not more: test the case it does not mention.

**Benchmark**
- Fifth set, ten simple building needs: 10 / 10 without the skill, 9 / 10 with it. Requests, bench and answers are published.

**Not tested on a real controller.** Neither are WebVisu in a browser and a panel.
