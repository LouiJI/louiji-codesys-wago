# Structured Text and tests

## Style that fits WAGO code

Prefixes: `x` BOOL, `i` INT, `ui` UINT, `udi` UDINT, `r` REAL, `w` WORD, `b` BYTE, `s` STRING, `t` TIME, `a` array, `typ`/`ut` struct, `e` enum, `fb` instance, `o` object. Follow the project's own style if it has one.

- One state variable (enum) for a machine or an actuator, and outputs derived from it once at the end. Two contradictory outputs then cannot be on together.
- Write each output in one place only.
- Call timers and WAGO blocks every cycle, outside `IF`. Drive them with their inputs.
- Edges with `R_TRIG`. Durations with `TON` or `TIME()` differences, never with cycle counts.
- Name the library in the type, `WagoAppBuilding.FbLatchingRelay`: several libraries reuse the same names (`FbHysteresis`, `FbLowPassFilter`).
- Limit setpoints coming from a visualization or a bus with `LIMIT`.
- Do not write files or RETAIN values each cycle.

## Three patterns of WAGO blocks

**In-out pins must be connected**, or the build stops:

```
VAR
    fbShade : WagoAppBuilding.FbSunshadeActuator;
    typPos : WagoAppBuilding.typSunshadePosition;
END_VAR

fbShade(typSunshadePosition := typPos);
```

**Some instances take constructor arguments**, in parentheses after the type:

```
fbPub : WagoAppCloud.FbPublishMQTT_2(WagoAppCloud.eConnectionId.Connection1);
```

**`xTrigger` is often an in-out that you set and the block resets.** Set it once, wait for it to fall, then read `xError` and `oStatus`. Do not write FALSE yourself while the job runs, except to give it up together with the connection, as `examples/FB_ModbusTcpRead.st` does when `xEnable` falls.

`oStatus` is a `WagoSysErrorBase.FbResult`: `oStatus.IsError()`, `oStatus.GetID()`, `oStatus.GetDescription()`.

## Compile errors

| Error | Usual cause |
| --- | --- |
| C39, VAR_IN_OUT must be assigned | pass a variable to the in-out pin |
| C41, needs a variable with write access | a constant or `TRUE` on an in-out or reference pin: use a variable |
| C32 on an array or a port | `ADR(...)` where the pin takes the array itself, or a port type of another kind |
| C138, no matching FB_Init | constructor arguments missing in the declaration |
| C434, function block is ABSTRACT | base class: use a concrete block, e.g. `Fb_JSON_Writer_01` instead of `FbJsonCreate` |
| C37, not an input of the program | a program's local variable written from outside: declare it in `VAR_INPUT` |
| C9 and C189 in a burst, on an ordinary line | a variable named like an instruction or a type, for instance `r`, `s`, `st`, `ld` or `dt`: rename it |
| C4, not a component of a block | ST ignores the case: an instance `g` hides a variable list `G` |
| C46 or C77 on `WagoTypes...`, for a port or a module | put the library in front, `WagoAppPlcModbus.WagoTypesCom.I_WagoSysComBase`, or add the types library |
| C77, unknown type, in **your** code | name missing in the installed version, library or namespace missing |
| C77 or C46 **inside a library** | the library does not support this controller, see compatibility.md |
| Library could not be opened | version not installed: download it from the Library Manager |

One missing type can cause dozens of errors. Fix the first C77 and build again. Error messages follow the CODESYS language; the codes do not change.

## Invalid REAL values

A bus frame decoded wrong, a meter not read yet or a division 0/0 gives NaN. In simulation, 2 s of NaN blocked `FbPIDController`, `FbLowPassFilter`, `FbCascadeController`, `FbLimitController`, `FbPIDSingleRoomController`, `Fb_PID_01` and `Fb_PT1` for good: the output stays at 0, at its minimum or at NaN after the value is right again. `FbRamp` recovered.

- Put `examples/FB_RealGuard.st` before every controller or filter fed by a bus, a network, a file or a calculation.
- Test it: send one NaN, then a good value, and check that the output moves again.
- Do not write `MAX` or `LIMIT` alone as a protection: the result with NaN depends on the order of the comparison.

## Test in simulation

Simulation runs the logic, the timers and the WAGO blocks that need no device: 183 of the 240 cards say what was seen there. It has no Kbus, no modules and no fieldbus. Start it only on a test project or a copy.

1. Write the expected behaviour as a list first, including refusals: lock, both buttons, power-up, sensor fault, communication loss.
2. Shorten durations through inputs (`tTravelUp := T#2S`), never by editing the block.
3. Drive the inputs, check the outputs and the state.
4. **Measure short durations in the PLC, not with the test tool.** Remote reads and writes add an unpredictable delay. A check of a 500 ms rest failed by polling, while a small counter in the program measured 502 ms over 9 reversals.

```
IF xWasOn AND NOT xOn THEN tOff := TIME(); END_IF
IF xOn AND NOT xWasOn THEN udiMinRestMs := MIN(udiMinRestMs, TIME_TO_UDINT(TIME() - tOff)); END_IF
xWasOn := xOn;
```

A test program that judges by itself, one check for each statement of the request. `Fail` is a method of yours, with one line: `IF iFirstFail = 0 THEN iFirstFail := n; END_IF`.

```
IF NOT xInit THEN xInit := TRUE; tStart := TIME(); END_IF
rSec := TIME_TO_REAL(TIME() - tStart) / 1000;
fbUnderTest(xIn := rSec > 1 AND rSec < 20, xOut => xOut);           // the time line of the inputs
IF rSec > 11.2 AND rSec < 19.8 AND NOT xOut THEN Fail(1); END_IF    // here: on after a delay of 10 s
IF rSec < 10.8 AND xOut THEN Fail(2); END_IF                      // two checks, 1 and 2
```

Leave a margin of a few cycles around each edge. Check also that the test can fail: change one value and run it once.

5. Report passed, failed and not testable. A failed test is explained, not dropped.

### With codesys-mcp-toolkit

- Send related steps with `batch`. `compile` with `deep: true` also generates code and finds more errors.
- `codesys_sim_start` locks the project until `codesys_sim_stop`.
- `get_signature` gives the pins of a block, compiled libraries included.
- `codesys_sim_test` did not accept TIME literals as values: use numbers and booleans. DT literals were accepted.
- `add_device` cannot create the controller of an empty project. Create a standard project in the CODESYS window once, then keep it as a template.
- `find_library` shows installed versions. `pin_library` fixes them.
