# Ten requests, fifth set: building

Target: WAGO PFC200 750-8212, CODESYS V3.5 SP22. For each request write one PROGRAM in Structured Text, Q01 to Q10, that does what is asked. Use the function block or the function of the WAGO library made for the job when there is one, with your own code around it if needed. All WAGO libraries are in the project, each with its library name as namespace.

Rules, the same for everybody:
- One file per request: q01.st to q10.st. Full text: `PROGRAM Q01 VAR_INPUT ... END_VAR` and so on, then the body. At most 60 lines.
- Declare the inputs and outputs with exactly the names and types given: `VAR_INPUT` and `VAR_OUTPUT` of the program. A bench writes the inputs and reads the outputs. Add internal variables as you like.
- Each program is called once per cycle, every 50 ms. It must work from the first start, without any setting by hand.
- No compiler and no simulation before answering. The programs are then built as written, and run against criteria that you do not see. They only check what the request says.

1. Seconds since an event. In: `dtStart`, `dtNow : DT`. Out: `diSeconds : DINT`. Seconds from `dtStart` to `dtNow`, negative when `dtNow` comes first.
2. Analog output. In: `rPercent : REAL`. Out: `wOut : WORD`. 0 to 100 % gives 0 to 32767 for the output module. Below 0 and above 100 the output stays at its limit.
3. KTY sensor. In: `rOhm : REAL`. Out: `rTemp : REAL`. Temperature in °C of a KTY sensor that has 2000 ohm at 25 °C (KTY81-210 type), used between 0 and 50 °C, within 2 K.
4. Three-speed fan. In: `iSpeed : INT` (0 to 3), `xMotorOk` (TRUE = protection healthy), `xAck : BOOL`. Out: `xK1`, `xK2`, `xK3`, `xFault : BOOL`, one contactor for each speed. Never two contactors at once. The fan starts in speed 1 and goes up one speed at a time, at least 3 s in each, and has the speed asked for within 15 s. When it goes down, all contactors stay open for at least 1 s first. A trip of the protection opens all contactors at once and gives a fault, which stays until it is acknowledged, even when its cause is gone.
5. Supply air of an air handling unit. In: `rSet`, `rSupply : REAL` in °C. Out: `rCool`, `rRecovery`, `rHeat : REAL`, 0 to 100 %. One controller for the three, in turn: from cooling to recovery, then heating. Never cooling and heating together. The supply temperature follows with a time constant of 10 s: 1 % of heating gives 0.25 K more, 1 % of recovery 0.12 K more in winter, 1 % of cooling 0.15 K less. After a change it is within 1.5 K of the setpoint in 75 s and stays there.
6. Weekend. In: `dtNow : DT`, `xHoliday : BOOL`. Out: `xWeekend : BOOL`. TRUE all day on Saturdays, Sundays and public holidays (`xHoliday`).
7. Ice on the blinds. In: `xRain : BOOL`, `rOutside : REAL`. Out: `xFrost : BOOL`. The alarm comes when it rains while it is below 0 °C. It goes when the temperature has been above 3 °C for 10 s without interruption, rain or not.
8. Two pumps. In: `xReq`, `xOk1`, `xOk2 : BOOL` (healthy), `udiMin1`, `udiMin2 : UDINT` (running time, minutes). Out: `xPump1`, `xPump2`, `xNoPump : BOOL`. On request one pump runs, never both. The one with the shorter running time starts. It keeps running until its time is more than 24 h above the other, then the other takes over. If the running pump fails, the other takes over within 2 s. No healthy pump: both off and `xNoPump`.
9. Room sensor. In: `rRaw : REAL`. Out: `rOut : REAL`, `xFault : BOOL`. First-order filter with a time constant of 2 s. When the filtered or the raw value is outside 5 to 50 °C for 5 s: fault, and the output is 20.0. The fault goes away by itself when the value is good again.
10. Setpoint ramp. In: `xGo : BOOL`. Out: `rSet : REAL`, `xBusy : BOOL`. `rSet` is 10.0 while `xGo` is FALSE. When `xGo` becomes TRUE, it rises in a straight line to 50.0 in 8 s and stays there. `xBusy` is TRUE while it rises.

## How the requests were chosen

Blocks for the building that work without hardware and that have a card in this repository: schedules, lighting and blinds, HVAC, control loops, analog values. 83 cards, without those of the fourth set, were put in a random order, Python `random.Random(20261225)`. The first ten usable ones were kept: FuDifferenceDT, FuAO, FuKTY, FbFan_3Level, FbSequenceController, FbWeekend, FbFrostAlarm, FbRedundancyUnits, FbLowPassFilter, FbRamp_01. Left out: FbSunshadeHeatingSupport and FbRunAroundCoil, whose result depends on default settings that a request cannot state simply.

This set says what the cards bring for a request that they cover. It does not say how often a request is covered: that is what set 3 measured.

The checks are in [bench-5.st](bench-5.st). This file and the bench were published before any answer.
