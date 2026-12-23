// Light zone: presence, constant light, two buttons, standby level, daylight stop.
// No WAGO library needed. Tested in the CODESYS simulation, 4 scenarios, and 2 s of NaN on rLux.
// Send rLevel to DALI or to an analog output: see PRG_AppsBus.st.
// A manual setting lasts until the room is empty. Central off lasts until somebody comes in.

FUNCTION_BLOCK FB_LightZone
VAR_INPUT
    xPresence : BOOL;
    rLux : REAL;                        // Light sensor
    xLuxFault : BOOL;
    xUp : BOOL;                         // Button: on and brighter
    xDown : BOOL;                       // Button: darker, down to off
    xCentralOff : BOOL;                 // Rising edge
    rLuxSet : REAL := 500.0;
    rStep : REAL := 10.0;               // % for each press
    rMin : REAL := 5.0;                 // Lowest level of the control gear, %
    rStart : REAL := 60.0;              // Level at switch-on, %
    rStandby : REAL := 10.0;            // %
    rGain : REAL := 0.02;               // % per second for each lux of error
    tOffDelay : TIME := T#10M;          // Without presence: standby
    tStandby : TIME := T#5M;            // then off
    tDaylight : TIME := T#10M;          // Enough daylight for this long: off
    tDusk : TIME := T#1M;               // Too dark for this long with presence: on
END_VAR
VAR_OUTPUT
    rLevel : REAL;                      // 0..100 %
    usiState : USINT;                   // 0 off, 1 automatic, 2 manual, 3 standby
    xOn : BOOL;
END_VAR
VAR
    fbUp, fbDown, fbOff, fbCome : R_TRIG;
    fbEmpty, fbStandby, fbBright, fbDark : TON;
    tLast, tDelta : TIME;
    xInit, xDaylight : BOOL;
    xLuxBad : BOOL;                     // Fault or invalid value: NaN must not reach rLevel
    xBlocked : BOOL;                    // Central off: no automatic start before a new arrival
END_VAR

// ----- implementation -----
tDelta := TIME() - tLast;
tLast := TIME();
IF NOT xInit THEN
    tDelta := T#0S;
    xInit := TRUE;
END_IF
xLuxBad := xLuxFault OR NOT (rLux >= 0.0 AND rLux < 200000.0);
fbUp(CLK := xUp);
fbDown(CLK := xDown);
fbOff(CLK := xCentralOff);
fbCome(CLK := xPresence);
fbEmpty(IN := NOT xPresence AND (usiState = 1 OR usiState = 2), PT := tOffDelay);
fbStandby(IN := NOT xPresence AND usiState = 3, PT := tStandby);
fbBright(IN := usiState = 1 AND NOT xLuxBad AND rLevel <= rMin AND rLux > rLuxSet * 1.2, PT := tDaylight);
IF fbCome.Q THEN
    xBlocked := FALSE;
END_IF
fbDark(IN := usiState = 0 AND xPresence AND NOT xBlocked AND NOT xLuxBad AND rLux < rLuxSet * 0.8, PT := tDusk);
xDaylight := NOT xLuxBad AND rLux >= rLuxSet;

IF fbOff.Q THEN
    usiState := 0;
    xBlocked := TRUE;
ELSIF fbUp.Q THEN
    IF usiState = 0 THEN
        rLevel := rStart;
    ELSE
        rLevel := MIN(rLevel + rStep, 100.0);
    END_IF
    usiState := 2;
ELSIF fbDown.Q AND usiState <> 0 THEN
    rLevel := rLevel - rStep;
    usiState := 2;                                  // Off by hand is manual too: it stays off
ELSIF usiState = 0 AND ((fbCome.Q AND NOT xDaylight) OR fbDark.Q) THEN
    rLevel := rStart;
    usiState := 1;
ELSIF usiState = 3 AND xPresence THEN
    rLevel := rStart;
    usiState := 1;
ELSIF fbEmpty.Q THEN
    usiState := SEL(rLevel < rMin, 3, 0);           // The hand setting ends with the presence
ELSIF fbStandby.Q OR fbBright.Q THEN
    usiState := 0;
END_IF

CASE usiState OF
    0: rLevel := 0.0;
    1: IF NOT xLuxBad THEN
            rLevel := rLevel + LIMIT(-5.0, (rLuxSet - rLux) * rGain, 5.0) * TIME_TO_REAL(tDelta) / 1000.0;
        END_IF
        rLevel := LIMIT(rMin, rLevel, 100.0);
    2: IF rLevel < rMin THEN rLevel := 0.0; END_IF
    3: rLevel := rStandby;
END_CASE
xOn := rLevel > 0.0;
