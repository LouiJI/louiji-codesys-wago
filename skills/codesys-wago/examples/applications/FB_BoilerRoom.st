// Boiler room: two on/off boilers in sequence, heating curve, circuit pump, frost protection.
// No WAGO library needed. Tested in the CODESYS simulation, 5 scenarios: stages, takeover
// on fault, safety chain, sensor faults, summer and frost.
// Not tested: the lead change by running time. No return temperature hold.
// Connect the safety chain of each burner in hardware. xSafetyOk only informs this block.
// With a faulty supply sensor one boiler stays on: it needs its own working thermostat.

FUNCTION_BLOCK FB_BoilerRoom
VAR_INPUT
    xEnable : BOOL;                     // Heating wanted
    xQuit : BOOL;                       // Rising edge: acknowledge
    xSafetyOk : BOOL;                   // Safety chain closed (healthy = TRUE)
    rOutside : REAL;                    // degC
    xOutsideFault : BOOL;
    rSupply : REAL;                     // Common supply, degC
    xSupplyFault : BOOL;
    xBoiler1Fault : BOOL;
    xBoiler2Fault : BOOL;
    rSlope : REAL := 1.4;               // Heating curve: 20 + slope * (20 - outside)
    rMinSupply : REAL := 30.0;
    rMaxSupply : REAL := 80.0;
    rSummerLimit : REAL := 17.0;        // Off above, back 2 K lower
    rFrostLimit : REAL := 3.0;          // Runs below, even when not enabled
    rOutsideDefault : REAL := 0.0;      // Used during a sensor fault
    rBand : REAL := 6.0;                // Full width around the setpoint, K
    tStageUp : TIME := T#5M;            // Too cold for this long: next boiler
    tStageDown : TIME := T#3M;          // Too warm for this long: one boiler less
    tPumpRunOn : TIME := T#5M;
    tLeadChange : TIME := T#24D;        // Running time before the lead changes, 24 days at most
END_VAR
VAR_OUTPUT
    xBoiler1 : BOOL;
    xBoiler2 : BOOL;
    xPump : BOOL;
    rSetpoint : REAL;                   // degC, 0 without demand
    usiStages : USINT;                  // Boilers wanted
    usiLead : USINT := 1;
    xFrost : BOOL;
    xLock1 : BOOL;                      // Boiler 1 locked until acknowledged
    xLock2 : BOOL;
    xSafetyLock : BOOL;
    xAlarm : BOOL;
END_VAR
VAR
    rOut : REAL;
    xSummer, xDemand : BOOL;
    fbQuit : R_TRIG;
    fbUp, fbDown : TON;
    fbPump : TOF;
    tRun : TIME;
    tLast, tDelta : TIME;
    xInit : BOOL;
    usiAvailable, usiWanted : USINT;
END_VAR

// ----- implementation -----
tDelta := TIME() - tLast;
tLast := TIME();
IF NOT xInit THEN
    tDelta := T#0S;
    xInit := TRUE;
END_IF

// Faults stay until the cause is gone and somebody acknowledges
fbQuit(CLK := xQuit);
xLock1 := xBoiler1Fault OR (xLock1 AND NOT fbQuit.Q);
xLock2 := xBoiler2Fault OR (xLock2 AND NOT fbQuit.Q);
xSafetyLock := NOT xSafetyOk OR (xSafetyLock AND NOT fbQuit.Q);

// Demand and setpoint
rOut := SEL(xOutsideFault, rOutside, rOutsideDefault);
IF rOut > rSummerLimit THEN
    xSummer := TRUE;
ELSIF rOut < rSummerLimit - 2.0 THEN
    xSummer := FALSE;
END_IF
xFrost := NOT xEnable AND (rOut < rFrostLimit OR (xFrost AND rOut < rFrostLimit + 2.0));
xDemand := (xEnable AND NOT xSummer) OR xFrost;
IF xFrost THEN
    rSetpoint := rMinSupply;
ELSIF xDemand THEN
    rSetpoint := LIMIT(rMinSupply, 20.0 + rSlope * (20.0 - rOut), rMaxSupply);
ELSE
    rSetpoint := 0.0;
END_IF

// Number of boilers
usiAvailable := BOOL_TO_USINT(NOT xLock1) + BOOL_TO_USINT(NOT xLock2);
IF NOT xDemand OR xSafetyLock THEN
    usiStages := 0;
    fbUp(IN := FALSE, PT := tStageUp);
    fbDown(IN := FALSE, PT := tStageDown);
ELSIF xSupplyFault THEN
    usiStages := 1;                     // Blind: one boiler on its own thermostat
    fbUp(IN := FALSE, PT := tStageUp);
    fbDown(IN := FALSE, PT := tStageDown);
ELSE
    fbUp(IN := rSupply < rSetpoint - rBand / 2.0 AND NOT fbUp.Q, PT := tStageUp);
    fbDown(IN := rSupply > rSetpoint + rBand / 2.0 AND NOT fbDown.Q, PT := tStageDown);
    IF usiStages = 0 AND rSupply < rSetpoint - rBand / 2.0 THEN
        usiStages := 1;                 // The first boiler does not wait
    ELSIF fbUp.Q AND usiStages < 2 THEN
        usiStages := usiStages + 1;
    ELSIF rSupply > rSetpoint + 2.0 * rBand THEN
        usiStages := 0;                 // Far too warm: no delay
    ELSIF fbDown.Q AND usiStages > 0 THEN
        usiStages := usiStages - 1;
    END_IF
END_IF
usiWanted := MIN(usiStages, usiAvailable);

// Lead change by running time
IF usiWanted > 0 THEN
    tRun := tRun + tDelta;
END_IF
IF tRun >= tLeadChange THEN
    usiLead := 3 - usiLead;
    tRun := T#0S;
END_IF

// Boilers: the lead first, the other one replaces it when it is locked
xBoiler1 := NOT xLock1 AND (usiWanted = 2 OR (usiWanted = 1 AND (usiLead = 1 OR xLock2)));
xBoiler2 := NOT xLock2 AND (usiWanted = 2 OR (usiWanted = 1 AND (usiLead = 2 OR xLock1)));

fbPump(IN := xDemand OR xBoiler1 OR xBoiler2, PT := tPumpRunOn, Q => xPump);
xAlarm := xLock1 OR xLock2 OR xSafetyLock OR xOutsideFault OR xSupplyFault;
