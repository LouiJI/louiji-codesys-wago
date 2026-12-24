# Airlock screen, isometric view

One CODESYS visualization, 1920 x 1080, driven by `FB_BarrierAirlock`: arms, traffic lights, ground loops, light beams, vehicle, sequence, commands, events. A traffic simulator plays the site.

![Airlock screen](../../../../assets/airlock-en.gif)

## Install it in a project

1. Work on a copy. The project needs a task named `MainTask`, 50 ms or faster, and CODESYS Visualization.
2. Choose the language: `LANGUAGE = "fr"` or `"en"` at the top of `build_airlock_screen.py`.
3. *Tools > Scripting > Execute Script File*, choose `build_airlock_screen.py`. About one minute.
4. Turn on *Online > Simulation* **before** logging in, log in, start, open `Visu_Airlock`.

The script creates `FB_Barrier`, `FB_BarrierAirlock`, `PRG_AirlockScene`, the image pool `AirlockImages` and `Visu_Airlock`, and calls the program in `MainTask`. **Objects with these names are replaced.** It does not go online and does not save.

Pictures changed and script run again: restart CODESYS, the editor keeps the old ones in memory.

## Traffic lights

One light per barrier, with two faces and four outputs of `FB_BarrierAirlock`. Everything is red at rest.

| Output | Face | Green when |
| --- | --- | --- |
| `xGreenA`, `xGreenB` | outside | the airlock lets a vehicle in by this barrier, arm up |
| `xGreenInA`, `xGreenInB` | inside | the vehicle may leave by this barrier, arm up. Both during an emergency opening |

The picture shows the face the vehicle looks at. The two barrier cards show both.

## What to try

| Button | Expected |
| --- | --- |
| Vehicle, side A / B | badge, entry opens, closes behind the vehicle, exit opens |
| Hold the exit | the vehicle waits at step 30, state in amber |
| Emergency opening | second press within 5 s to confirm, both arms rise, the vehicle inside leaves, the one outside stays at red |
| Obstacle 3 s | the closing arm goes up again |
| Motor A tripped | barrier A stops, alarm. Remove the cause, then acknowledge |
| Lift B by hand | "Barrier forced" after 2 s, no entry accepted |

## On a real site

Keep parts 2 and 3 of `PRG_AirlockScene`, replace part 1 (the simulator) by your inputs and outputs. A real barrier has no position signal: set `rPosA` and `rPosB` to 0, 100, or an estimate from the travel time. Remove the simulator card, limit the emergency opening and the acknowledgement to a user group, and keep the fire alarm wired to the barriers.

## Files

| File | Content |
| --- | --- |
| `PRG_AirlockScene.st` | simulator, call of the airlock, values for the drawing |
| `airlock_screen.json` | the 212 elements: position, text in both languages, colour, variable |
| `img/` | 62 pictures: the site, 19 positions of each arm, vehicles, lights, loops, beams |
| `build_airlock_screen.py` | builds it all in CODESYS |

## Tested

CODESYS 3.5.22.10 in French, 750-8212 project, CODESYS simulation, French texts. Script run on a new copy of a project, 0 error. Buttons clicked in the online editor, their states seen on screen ("Motor A tripped" and "Acknowledge faults" on the build before the last one).

Then 10 minutes of simulation with 69 random actions, 5 of them emergency openings: 18 complete passages and 44 stop lines crossed, all at green. Never a green light on an arm that is not up, never two directions at green, never an entry at green during an emergency, never both arms up outside one, never an arm coming down on a vehicle, never stuck.

Not tested: WebVisu and TargetVisu, the English texts in CODESYS, a real controller. Seen in the online editor: some letters look clipped.

The pictures come from a small renderer written for this example. The animation above is redrawn from values recorded in the simulation.
