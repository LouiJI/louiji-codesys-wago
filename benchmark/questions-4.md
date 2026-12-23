# Ten requests, fourth set

Target: WAGO PFC200 750-8212, CODESYS V3.5 SP22. For each request write one PROGRAM in Structured Text, Q01 to Q10, that does what is asked. Use the function block of the WAGO library made for the job when there is one, with your own code around it if needed. The needed libraries are in the project, each with its library name as namespace.

Rules, the same for everybody:
- One file per request: q01.st to q10.st. Full text: `PROGRAM Q01 VAR_INPUT ... END_VAR` and so on, then the body. At most 60 lines.
- Declare the inputs and outputs with exactly the names and types given: `VAR_INPUT` and `VAR_OUTPUT` of the program. A bench writes the inputs and reads the outputs. Add internal variables as you like.
- Each program is called once per cycle, every 50 ms. It must work from the first start, without any setting by hand.
- What counts is the behaviour: the program is run in simulation, against criteria that you do not see. They only check what the request says.

1. Square wave. Out: `rWave : REAL`. It alternates between 10.0 and 30.0. One full cycle lasts 4 s: 2 s low, 2 s high.
2. Damped outside temperature. In: `rOutside : REAL`. Out: `rDamped : REAL`. Average of the outside temperature over the last 10 s, refreshed at least every second. At the start, it takes the actual temperature at once: no climb from 0.
3. Summer weekends. In: `dtNow : DT`. Out: `xOn : BOOL`. On from 10:00 to 16:00, Saturdays and Sundays only, from 1 July to 31 August included, every year.
4. Clock pulse. Out: `xPulse : BOOL`. TRUE for exactly one cycle, every 3 s.
5. One-speed fan. In: `xStart`, `xContactor` (feedback, TRUE when the contactor is closed), `xMotorOk` (TRUE = protection healthy), `xAck : BOOL`. Out: `xFan`, `xFault : BOOL`. The fan runs while `xStart` is TRUE. Fault when the protection trips, or when the feedback is missing for 5 s while the fan is commanded. A fault stops the fan and stays until it is acknowledged, even when its cause is gone.
6. Sensor on a bus. In: `rBusValue : REAL`, `xNew : BOOL` (TRUE for one cycle with each new value). Out: `rFiltered : REAL`, `xSensorFault : BOOL`. First-order filter with a time constant of 2 s. Fault when no new value has come for 10 s, or when the value has been above 60.0 for 10 s: the output is then 21.0. The fault goes away by itself when the values are good again.
7. Presence. In: `xDetector`, `xButton : BOOL`. Out: `xPresent : BOOL`, `tLeft : TIME`. Present as soon as the detector or the button is TRUE. After the detector falls, presence holds for 5 s, and `tLeft` gives the time left.
8. Stopwatch. In: `xMeasure : BOOL`. Out: `rSeconds : REAL`. Seconds since `xMeasure` became TRUE, updated in every cycle. The value freezes when `xMeasure` falls, and starts again from 0 at the next rise.
9. Moving average. In: `rIn : REAL`. Out: `rAvg : REAL`. Average of the last 5 samples, one sample every second.
10. JSON message. In: `rTemp : REAL`, `xAlarm`, `xSend : BOOL`. Out: `sJson : STRING(255)`, `xDone : BOOL`. On the rising edge of `xSend`, build a valid JSON object with `room` ("101", text), `temp` (number) and `alarm` (true or false, without quotes) from the values of the moment. `xDone` becomes TRUE when the text is ready.

## How the requests were chosen

Blocks that work without hardware only, so that the behaviour can be checked. 191 function blocks of 12 libraries (lighting, HVAC, control, schedules, time, maths, JSON) were put in a random order, Python `random.Random(20261224)`. The first ten usable ones were kept: FbRectangle, FbDampedTemperature, FbMultipleSpecialPeriod, FbPulseGenerator, FbFan_1Level, FbLowPassFilterBus, FbPresenceSensor, FbElapsedTime, FbAverageMovingFilter, Fb_JSON_Writer_02. Left out: base, internal and screen blocks, and a controller whose auto-tuning takes too long for the bench.

The checks are in [bench-4.st](bench-4.st). A reference in plain ST passes the ten, and wrong versions of nine programs (all but the JSON one) fail. This file and the bench were published before the skill was changed for this set.
