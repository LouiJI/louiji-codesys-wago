# With and without the skill

Does the skill make a difference? Two sets of ten requests were given to fresh agents running the same model. Each answer was then built as written in CODESYS 3.5.22.10 for a PFC200 750-8212, December 2026. Nobody could compile before answering.

| First-draft programs that build | First 10 requests (32 cards) | 10 new requests (122 cards) |
| --- | :-: | :-: |
| No skill, no web access | 1 / 10 | 1 / 10 |
| This repository | 5 / 10 | 6 / 10 |
| This repository and a private copy of the library documentation (`wago_docs.py pack`) | not tested | 10 / 10 |

- [The first 10 requests](questions-1.md), called set 1 below, ran in the version with 32 block cards. Its failures chose part of the next cards.
- [The 10 new requests](questions-2.md), called set 2 below, ran in the version with 122 cards, before anyone saw the result. Seven of its ten requests had a card. Six of them built, and the seventh (TIC) failed on the name of a result field that the card did not give. The three without a card (S7, MySQL, DMX) failed. All four gaps were then filled, and set 2 was not run again.

## How to read it

- A build error shows an invented block or pin. A build without error does not prove that the program does the job.
- One run for each case, ten requests a set: an order of magnitude, not a statistic.
- The agents without the skill had no web access. With a search or a compiler they would do better.
- Without the skill, 9 of the 10 programs of set 2 were counted as failures without building them. Eight name blocks or libraries that are not in the list of names. The ninth uses a pin, `xEnable` of `FbDmxMaster`, that the compiler refused in another answer. The tenth builds.
- Request 10 of set 2 builds with the documentation, but returns the whole record instead of a number.
- In one failing answer of set 2, two quotes inside an SQL text were lost when it was copied into CODESYS. Its errors are elsewhere.
- The private copy also held a list of pins extracted from the same documentation, which `pack` does not make.
- Requests were written by the author of the skill.
