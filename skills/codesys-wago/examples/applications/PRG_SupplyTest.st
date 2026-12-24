// Test bench of FB_SupplyAirUnit: a simulated duct plays the field, 18 checks run by themselves in about
// two minutes. Simulation only. Call it from a 50 ms task, then read iPassed, abOk and udiBad.
// Library WagoAppBuildingHVAC, FB_SupplyAirUnit and FB_RealGuard.

PROGRAM PRG_SupplyTest
VAR
    fbUnit : FB_SupplyAirUnit := (typDamper := (tMaxRuntime := T#4S), typFan := (tStartUpPeriod := T#3S, tPressureVariation := T#2S),
        typPump := (tOffDelay := T#3S, xPumpWinter := FALSE), typPid := (rKp := 4.0, rTn := 6.0), tFilter := T#2S);
    iStep : INT;
    fbStep : TON;
    tLen : TIME := T#1S;
    aiOk : ARRAY[1..18] OF INT;         // 0 not run, 1 passed, -1 failed
    iPassed : INT;
    iFailed : INT;
    udiBad : UDINT;                     // Cycles where the fan ran without an open damper: must stay 0
    xDone : BOOL;
    // Field
    xEnable, xQuit, xFire, xFrost, xBelt, xStuck, xDirty, xNan, xPumpTrip, xFanTrip : BOOL;
    rDamper : REAL;
    rSupply : REAL := 15.0;
    rOutside : REAL := 3.0;
    fbRuns : TON;
    dwNan : DWORD := 16#7FC00000;
    prNan : POINTER TO REAL;
    tNow, tLast : TIME;
    rDt : REAL;
    i : INT;
END_VAR

// ----- implementation -----
tNow := TIME();
rDt := MIN(TIME_TO_REAL(tNow - tLast) / 1000.0, 0.25);
tLast := tNow;

// Field: damper 2 s, flow 1 s after the fan, a duct that warms and cools
IF fbUnit.xDamper AND NOT xStuck THEN
    rDamper := MIN(100, rDamper + 50 * rDt);
ELSIF NOT fbUnit.xDamper THEN
    rDamper := MAX(0, rDamper - 50 * rDt);
END_IF
fbRuns(IN := fbUnit.xFan, PT := T#1S);
IF fbUnit.xFan THEN
    rSupply := rSupply + (rOutside + SEL(fbUnit.xPump, 0.1, 0.35) * fbUnit.rValve - rSupply) * rDt / 2.5;
ELSE
    rSupply := rSupply + (15 - rSupply) * rDt / 20;
END_IF
prNan := ADR(dwNan);
fbUnit(xEnable := xEnable, xQuit := xQuit, xNoFire := NOT xFire, xNoFrost := NOT xFrost, xDamperOpen := rDamper >= 99,
    xAirFlow := fbRuns.Q AND NOT xBelt, xFanOk := NOT xFanTrip, xPumpOk := NOT xPumpTrip, xFilterDirty := xDirty,
    rSupply := SEL(xNan, rSupply, prNan^), rOutside := rOutside);
xQuit := FALSE;
IF fbUnit.xFan AND rDamper < 95 THEN
    udiBad := udiBad + 1;
END_IF

// Scenario: at the end of each step, one check, then the next change
fbStep(IN := NOT fbStep.Q AND NOT xDone, PT := tLen);
IF fbStep.Q THEN
    iStep := iStep + 1;
    CASE iStep OF
        1:  aiOk[1] := SEL(NOT (fbUnit.xFan OR fbUnit.xDamper OR fbUnit.xFault), -1, 1);           // Rest
            xEnable := TRUE; tLen := T#6S;
        2:  aiOk[2] := SEL(fbUnit.xFan AND fbUnit.xDamper AND NOT fbUnit.xFault, -1, 1);           // Start
            tLen := T#40S;
        3:  aiOk[3] := SEL(ABS(rSupply - 20) < 1 AND fbUnit.xPump, -1, 1);                         // Control
            xBelt := TRUE; tLen := T#5S;
        4:  aiOk[4] := SEL(fbUnit.xFanFault AND fbUnit.xFault AND NOT fbUnit.xFan, -1, 1);         // Belt
            xBelt := FALSE; tLen := T#4S;
        5:  aiOk[5] := SEL(fbUnit.xFault AND NOT fbUnit.xFan, -1, 1);                              // Fault kept
            xQuit := TRUE; tLen := T#1S;
        6:  aiOk[6] := SEL(NOT fbUnit.xFault AND fbUnit.xDamper AND NOT fbUnit.xFan, -1, 1);       // Damper first after the acknowledgement
            tLen := T#6S;
        7:  aiOk[7] := SEL(fbUnit.xFan, -1, 1);                                                    // Back
            xFrost := TRUE; tLen := T#1S;
        8:  aiOk[8] := SEL(fbUnit.rValve > 99 AND fbUnit.xPump AND NOT fbUnit.xFan AND NOT fbUnit.xDamper, -1, 1);   // Frost
            xFrost := FALSE; tLen := T#3S;
        9:  aiOk[9] := SEL(fbUnit.xFrostAlarm AND fbUnit.xFault AND NOT fbUnit.xFan, -1, 1);       // Frost kept
            xQuit := TRUE; tLen := T#7S;
        10: aiOk[10] := SEL(fbUnit.xFan AND NOT fbUnit.xFault, -1, 1);                             // Back
            xFire := TRUE; tLen := T#1S;
        11: aiOk[11] := SEL(fbUnit.xFireLock AND NOT fbUnit.xFan AND NOT fbUnit.xDamper, -1, 1);   // Fire
            xFire := FALSE; tLen := T#3S;
        12: aiOk[12] := SEL(fbUnit.xFireLock AND NOT fbUnit.xFan, -1, 1);                          // Fire kept
            xQuit := TRUE; xStuck := TRUE; tLen := T#6S;
        13: aiOk[13] := SEL(fbUnit.xDamperFault AND fbUnit.xFault AND NOT fbUnit.xFan, -1, 1);     // Stuck damper
            xStuck := FALSE; xQuit := TRUE; tLen := T#7S;
        14: aiOk[14] := SEL(fbUnit.xFan, -1, 1);                                                   // Back
            xDirty := TRUE; tLen := T#3S;
        15: aiOk[15] := SEL(fbUnit.xFilterAlarm AND fbUnit.xFan AND NOT fbUnit.xFault, -1, 1);     // Filter: the unit goes on
            xDirty := FALSE; xNan := TRUE; xQuit := TRUE; tLen := T#2S;
        16: xNan := FALSE; tLen := T#25S;
        17: aiOk[16] := SEL(ABS(rSupply - 20) < 1 AND fbUnit.xFan, -1, 1);                         // The controller survived the NaN
            xPumpTrip := TRUE; tLen := T#1S;
        18: aiOk[17] := SEL(fbUnit.xPumpFault AND NOT fbUnit.xPump AND NOT fbUnit.xFan, -1, 1);    // Pump
            xPumpTrip := FALSE; xQuit := TRUE; tLen := T#7S;
        19: xEnable := FALSE; tLen := T#5S;
        20: aiOk[18] := SEL(NOT (fbUnit.xFan OR fbUnit.xDamper OR fbUnit.xPump OR fbUnit.xFault) AND fbUnit.rValve < 1, -1, 1);   // Stop
            xDone := TRUE;
    END_CASE
END_IF
iPassed := 0;
iFailed := 0;
FOR i := 1 TO 18 DO
    iPassed := iPassed + SEL(aiOk[i] = 1, 0, 1);
    iFailed := iFailed + SEL(aiOk[i] = -1, 0, 1);
END_FOR
