# Working method

Four habits prevent most wasted work: understand first, keep it small, touch little, prove the result. A PLC adds a fifth: something physical moves at the end.

Scale it to the job. A one-line fix needs none of the ceremony. A change on a running plant needs all of it.

## 1. Understand before writing

- Restate the need in one sentence, with the controller, the I/O and the bus.
- List what you assume. Ask only if a wrong guess would change the design, damage equipment or be expensive to undo. Otherwise choose, say what you chose, and go on.
- If two readings are possible, show both briefly instead of picking one in silence.
- If a simpler solution exists, including "a WAGO block already does this" or "no code is needed", say it first.
- If a figure is missing (travel time, sensor range, register address), name it. Never fill it in quietly.

## 2. Smallest thing that works

- No option, mode or parameter that nobody asked for.
- No framework for one motor. No generic block before the second real use.
- One block, one responsibility, a few clear pins.
- Handle the faults that can really happen here: broken wire, lost bus, power cycle, both buttons pressed. Skip the impossible ones.
- When the code grows past what a colleague can read on site at 3 a.m., shorten it.

## 3. Touch only what is needed

- Read the existing code and copy its naming, its language and its structure, even if you would do otherwise.
- Do not reformat, rename or "improve" neighbouring code. Mention it instead.
- Remove only what your own change made useless.
- Do not change library versions, task intervals or the device type as a side effect.
- Each changed line must answer the request. Finish with the list of modified objects.

## 4. Define done, then loop until it is

Turn the request into a check before writing:

| Request | Check |
| --- | --- |
| "Add a lock" | while locked, no output; after release, nothing starts by itself |
| "Fix the wrong temperature" | reproduce it with the raw value first, then see it corrected |
| "Clean this block" | same tests pass before and after |

For several steps, write each one with its check:

```
1. Scale the sensor      -> 0, mid, full scale and broken wire give the expected values
2. Add the PID           -> output limited, no jump between manual and automatic
3. Link the screen       -> each control clicked, each refusal seen
```

A failing test is a result. Explain it: is the block wrong, or the test?

## 5. Something moves at the end

- What happens at power-up, on STOP, on a lost link, on a stuck sensor? Decide it on purpose.
- Keep a way back: archive the project before changing it.
- Never go online, force or download as a shortcut to find out.
- Say which proof you have:

| Level | It shows |
| --- | --- |
| Compiled | names and types are right |
| Simulated | the logic is right |
| On the bench | the modules and the bus are right |
| On site | the installation is right |

Announce the highest level reached, and what remains.
