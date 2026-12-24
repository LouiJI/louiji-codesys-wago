# With and without the skill

Does the skill make a difference? Five sets of ten requests were given to fresh agents running the same model. Each answer was then built as written in CODESYS 3.5.22.10 for a PFC200 750-8212, December 2026. Nobody could compile before answering, except in the case with the bridge.

| First-draft programs that build | Set 1 (32 cards) | Set 2 (122 cards) | Set 3, drawn at random (126 cards) |
| --- | :-: | :-: | :-: |
| No skill, no web access | 1 / 10 | 1 / 10 | 0 / 10 |
| This repository | 5 / 10 | 6 / 10 | 2 / 10 |
| This repository and the pins read in CODESYS (`codesys_pins.py`) | not tested | not tested | 10 / 10 |
| This repository and the CODESYS bridge | not tested | not tested | 9 / 10, 10 / 10 after one correction |
| This repository and a private copy of the library documentation (`wago_docs.py pack`) | not tested | 10 / 10 | not tested |

- [The first 10 requests](questions-1.md), called set 1 below, ran in the version with 32 block cards. Its failures chose part of the next cards.
- [The 10 new requests](questions-2.md), called set 2 below, ran in the version with 122 cards, before anyone saw the result. Seven of its ten requests had a card. Six of them built, and the seventh (TIC) failed on the name of a result field that the card did not give. The three without a card (S7, MySQL, DMX) failed. All four gaps were then filled, and set 2 was not run again.
- [The third set](questions-3.md), called set 3, was fixed before the script and the instructions about it were added to the skill. Its blocks were drawn at random, not chosen: one library after the other in a random order (Python `random.Random(20261223)`), one block in each. Two libraries of the draw were left out: WagoAppPvForecast, which does not build at all, and WagoAppCloudConfigurator_FR, whose block has to be extended and cannot be called as it is.

## Does it do the job? (set 3)

The programs of set 3 that built were then run in the CODESYS simulation, when the block works without hardware. The pass criteria were written before the first run.

| Request | Criterion | Skill alone | + pins | + pins with comments | + bridge |
| --- | --- | :-: | :-: | :-: | :-: |
| 1. Weekly schedule | on and off at the right times, minutes left correct | not built | ❌ -599 min while active | ✅ | ✅ |
| 7. Intrusion contact | after learning: closed, open and wire break told apart | ❌ detects nothing | ❌ detects nothing | ❌ detects nothing | ✅ |
| 9. Waveform over 24 h | values in order, one per 1/24 of the period, then again | not built | ❌ | ❌ | ❌ |
| 10. Temperature controller | within 1 °C of 50 in 10 minutes on a first-order model | ✅ 50.0 | ❌ around 60 | ❌ 45.0 | ❌ around 60 |

- The tests led to a change of `codesys_pins.py`: it now writes the vendor's comment of each pin (unit, sign, use). The column "with comments" is a new agent on the **same requests**, so it is not blind: 10 / 10 build again. In short, 0 to 2 of the 4 programs did the job, depending on the column.
- Request 9: the same block and call, tested with a period of 24 s. The first value lasts half as long as the others and the loop takes 23.5 s instead of 24. The defect is in the block, the four answers have it or would have it.
- Request 10: the gains were guesses in all cases. With `FbTemperatureControlContinous_01` the reason of the bad control was not found. This block is made for auto-tuning, which was not tried.
- Request 7: closed and open resistances of the test were computed from the values that the block shows. Short circuit was not told apart from wire break with the values used, and does not count here.
- For the test only, a few local variables of request 10 were declared as inputs.
- Not tested: requests 2, 4, 6 and 8 need a device. For 3 and 5, the simulation has no SD card and no `/home/codesys` folder.
- The cards were corrected after these runs, among them the card of the intrusion block, which had the same defect. The corrected call was simulated. The benchmark was not run again with them.

## Simulate before delivering (set 4)

[Ten requests](questions-4.md) on blocks that work without hardware, each with imposed inputs and outputs, judged by [one bench](bench-4.st) for all. Requests and bench were published before the skill was changed, see the history of the repository. Two fresh agents had the same tools: the pins with comments, the bridge, a scratch project.

| | Build | Pass the bench | Failed |
| --- | :-: | :-: | --- |
| First draft of the second agent, before its first simulation | 10 / 10 | 7 / 10 | season schedule, time left of the presence, moving average |
| First agent, skill **without** the obligation to simulate | 10 / 10 | 10 / 10 | |
| Second agent, skill **with** the obligation to simulate | 10 / 10 | 10 / 10 | |

- **Simulating is what makes the difference, not the new instruction.** The first agent simulated everything without being told to: the requests say that the behaviour will be judged. The instruction is there for the usual requests, which do not say it. That case was not measured.
- The two agents found, each on its own, defects or wrong descriptions in the same blocks: `FbAverageMovingFilter`, `tElapsedTime` of `FbPresenceSensor`, the extra cycles of `FbDampedTemperature`, the yearly special period. They are now in the cards. The card of `FbPresenceSensor` was wrong and is corrected.
- The bench checks what the requests say, at a few moments of a 46 s run. It does not see everything: the square wave of the first draft and of the first agent starts high, for instance, and the request does not say which level comes first.
- The first agent worked about 10 minutes and the second about 13, for the ten programs.
- These requests are not comparable with set 3: other blocks, more common, and all of them can be simulated.

## Building needs, plain ST or WAGO block (set 5)

[Ten requests](questions-5.md) on needs of the building that the cards cover, judged by [one bench](bench-5.st). Requests and bench were published before any answer. Two fresh agents, no compiler, no simulation, no bridge, no web access. [Their answers](answers-5/), as written.

| | Build | Pass the bench | WAGO blocks used |
| --- | :-: | :-: | :-: |
| **No skill** | 10 / 10 | **10 / 10** | 0 |
| This repository, 240 cards | 10 / 10 | 9 / 10 | 6 |

- **For these needs the skill brought nothing, and cost one failure.** The agent without the skill wrote everything in plain ST with `TON` and `R_TRIG`, because it did not know the pins. A request that states every number can be met that way: conversion, delay, latch, ramp, PI controller.
- The failure: request 1, `FuDifferenceDT`. The function never gives a negative result, and the card did not say so. The card is corrected.
- The agent with the skill left out `FbSequenceController`, `FbFrostAlarm` and `FbLowPassFilter` because their cards did not name the settings. They now do.
- The skill changed after this run: plain ST for a simple need, a WAGO block when it brings a module, a bus, a protocol or a long behaviour, and a warning that a card says only what was seen. Set 5 was not run again with it.
- Compare with sets 1 to 3: there the request needs a bus, a meter or a server, plain ST is not an answer, and without the pins nothing builds.
- The bench was checked with a reference program for each request, all pass, and with ten wrong versions: nine are refused. It does not see a changeover of the pumps after 24 minutes instead of 24 hours (request 8).

## How to read it

- A build error shows an invented block or pin. A build without error does not prove that the program does the job.
- One run for each case, ten requests a set: an order of magnitude, not a statistic.
- The agents without the skill had no web access. With a search or a compiler they would do better.
- Without the skill, 9 of the 10 programs of set 2 were counted as failures without building them. Eight name blocks or libraries that are not in the list of names. The ninth uses a pin, `xEnable` of `FbDmxMaster`, that the compiler refused in another answer. The tenth builds.
- Request 10 of set 2 builds with the documentation, but returns the whole record instead of a number.
- In one failing answer of set 2, two quotes inside an SQL text were lost when it was copied into CODESYS. Its errors are elsewhere.
- The private copy also held a list of pins extracted from the same documentation, which `pack` does not make.
- Set 3 is harder: only 3 of its 10 blocks had a card, and many are rare (RK512, GENIbus, barcode reader). It shows what the repository alone does not know, and why the pins matter.
- Set 3, no skill: the 10 programs were counted as failures without building them, 9 for a library or block that does not exist, 1 for unknown pins. Repository alone: 6 of the 8 failures were counted the same way, from pins that do not exist; the other 2 were refused by the compiler.
- Set 3, pins and bridge: the ten programs were built together, with code generation for the pins. With the bridge, the agent could read interfaces, wrote the ten programs, built, then corrected one missing in-out pin.
- Several blocks can answer one request. An answer with another suitable block counts.
- Requests, criteria and bench were written on the side of the skill, not by a third party.
