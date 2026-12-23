# With and without the skill

Does the skill make a difference? Three sets of ten requests were given to fresh agents running the same model. Each answer was then built as written in CODESYS 3.5.22.10 for a PFC200 750-8212, December 2026. Nobody could compile before answering, except in the case with the bridge.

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
- None of the programs of set 3 was simulated or run.
- Requests were written by the author of the skill.
