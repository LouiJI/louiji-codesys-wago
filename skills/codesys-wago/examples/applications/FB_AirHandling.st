// Air handling unit: damper, two fans, cooling, heat recovery and heating in sequence.
// No WAGO library needed. Tested in the CODESYS simulation, 6 scenarios: start, sequence
// of the actuators, run-on, stuck damper, fan without feedback, frost and fire. Also 2 s of NaN on the supply temperature.
// Frost thermostat and fire contact must also act on the fans in hardware.
// Tune rKp and tTn on site. No room cascade, no humidity: see FbCascadeController, FbHxControl.

FUNCTION_BLOCK FB_AirHandling
VAR_INPUT
    xEnable : BOOL;                     // Ventilation wanted
    xQuit : BOOL;                       // Rising edge: acknowledge
    xNoFire : BOOL;                     // Fire contact closed (healthy = TRUE)
    xNoFrost : BOOL;                    // Frost thermostat closed (healthy = TRUE)
    xDamperOpen : BOOL;                 // Limit switch
    xSupplyFanRuns : BOOL;              // Pressure switch or converter feedback
    xExtractFanRuns : BOOL;
    xFilterDirty : BOOL;
    rSupply : REAL;                     // degC
    rExtract : REAL;
    rOutside : REAL;
    rSetpoint : REAL := 20.0;           // Supply air, degC
    rKp : REAL := 4.0;                  // % per K
    tTn : TIME := T#2M;                 // Integral time
    tDamper : TIME := T#2M30S;          // Longest opening time
    tFanProof : TIME := T#15S;          // Longest time without feedback
    tRunOn : TIME := T#2M;              // Fans after a stop
END_VAR
VAR_OUTPUT
    xDamper : BOOL;
    xSupplyFan : BOOL;
    xExtractFan : BOOL;
    xHeatingPump : BOOL;
    rCooling : REAL;                    // 0..100 %
    rRecovery : REAL;
    rHeating : REAL;
    usiState : USINT;                   // 0 off, 1 damper, 2 running, 3 run-on, 9 locked
    xDamperFault : BOOL;
    xFanFault : BOOL;
    xFrostLock : BOOL;
    xFireLock : BOOL;
    xFilterAlarm : BOOL;                // Warning only, the plant goes on
    xSupplyFault : BOOL;                // Supply temperature invalid: the actuators hold
    xAlarm : BOOL;
END_VAR
VAR
    fbQuit : R_TRIG;
    fbDamper, fbSupplyProof, fbExtractProof, fbRunOn, fbFilter : TON;
    rY : REAL;                          // -100..0 cooling, 0..100 recovery, 100..200 heating
    rInt : REAL;
    rError : REAL;
    tLast, tDelta : TIME;
    xInit, xLocked : BOOL;
END_VAR

// ----- implementation -----
tDelta := TIME() - tLast;
tLast := TIME();
IF NOT xInit THEN
    tDelta := T#0S;
    xInit := TRUE;
END_IF
fbQuit(CLK := xQuit);

// Supervision
fbDamper(IN := usiState = 1 AND NOT xDamperOpen, PT := tDamper);
fbSupplyProof(IN := xSupplyFan AND NOT xSupplyFanRuns, PT := tFanProof);
fbExtractProof(IN := xExtractFan AND NOT xExtractFanRuns, PT := tFanProof);
fbFilter(IN := xFilterDirty, PT := T#10S);
xDamperFault := fbDamper.Q OR (xDamperFault AND NOT fbQuit.Q);
xFanFault := fbSupplyProof.Q OR fbExtractProof.Q OR (xFanFault AND NOT fbQuit.Q);
xFrostLock := NOT xNoFrost OR (xFrostLock AND NOT fbQuit.Q);
xFireLock := NOT xNoFire OR (xFireLock AND NOT fbQuit.Q);
xFilterAlarm := fbFilter.Q;
xLocked := xDamperFault OR xFanFault OR xFrostLock OR xFireLock;

// Sequence
IF xLocked THEN
    usiState := 9;
END_IF
fbRunOn(IN := usiState = 3, PT := tRunOn);
CASE usiState OF
    0: IF xEnable THEN usiState := 1; END_IF
    1: IF NOT xEnable THEN
            usiState := 0;
        ELSIF xDamperOpen THEN
            usiState := 2;
        END_IF
    2: IF NOT xEnable THEN usiState := 3; END_IF
    3: IF xEnable THEN
            usiState := 2;
        ELSIF fbRunOn.Q THEN
            usiState := 0;
        END_IF
ELSE
    IF NOT xLocked THEN usiState := 0; END_IF
END_CASE

xDamper := usiState = 1 OR usiState = 2 OR usiState = 3;
xSupplyFan := usiState = 2 OR usiState = 3;
xExtractFan := xSupplyFan;

// Supply temperature: one PI, three actuators in sequence.
// An invalid REAL (NaN) must not reach rInt: it would never leave it.
xSupplyFault := NOT (rSupply > -50.0 AND rSupply < 100.0);
IF usiState = 2 AND NOT xSupplyFault THEN
    rError := rSetpoint - rSupply;
    rInt := LIMIT(-100.0, rInt + rKp * rError * TIME_TO_REAL(tDelta) / MAX(TIME_TO_REAL(tTn), 1.0), 200.0);
    rY := LIMIT(-100.0, rKp * rError + rInt, 200.0);
    rCooling := LIMIT(0.0, -rY, 100.0);
    rHeating := LIMIT(0.0, rY - 100.0, 100.0);
    IF rExtract > rOutside + 1.0 THEN
        rRecovery := LIMIT(0.0, rY, 100.0);         // Recovers heat
    ELSIF rOutside > rExtract + 1.0 AND rY < 0.0 THEN
        rRecovery := 100.0;                         // Recovers cold
    ELSE
        rRecovery := 0.0;
    END_IF
ELSIF usiState <> 2 THEN
    rInt := 0.0;
    rCooling := 0.0;
    rRecovery := 0.0;
    rHeating := 0.0;
END_IF
IF xFrostLock AND NOT xFireLock THEN
    rHeating := 100.0;                              // Warm water into the coil, fans stopped
END_IF
xHeatingPump := rHeating > 1.0 OR rOutside < 5.0;
xAlarm := xLocked OR xFilterAlarm OR xSupplyFault;
