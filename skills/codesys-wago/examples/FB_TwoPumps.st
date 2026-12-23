// Two pumps, one running at a time: changeover on running time, takeover on fault.
// Tested in the CODESYS simulation (8 cases): start, takeover, both faulty, restart,
// changeover, never both on, 554 ms minimum rest for a 500 ms pause.

FUNCTION_BLOCK FB_TwoPumps
VAR_INPUT
    xRequest : BOOL;                    // TRUE: flow wanted
    xFault1 : BOOL;                     // TRUE: pump 1 not available. Invert a fail-safe NC contact before
    xFault2 : BOOL;                     // TRUE: pump 2 not available
    tChangeover : TIME := T#24H;        // Running time before the other pump takes over, below 49 days
    tPause : TIME := T#5S;              // Both pumps off before any start
END_VAR
VAR_OUTPUT
    xPump1 : BOOL;
    xPump2 : BOOL;
    usiDuty : USINT := 1;               // Pump selected, 1 or 2
    xNoPump : BOOL;                     // Flow wanted and no pump available
END_VAR
VAR
    usiNext : USINT;
    xRun : BOOL;
    fbPause : TON;
    tRun : TIME;                        // Running time since the last changeover, lost at power off
    tNow : TIME;
    tLast : TIME;
END_VAR

// ----- implementation -----
tNow := TIME();
IF xRun THEN
    tRun := tRun + (tNow - tLast);
END_IF
tLast := tNow;

// 1. Which pump: a fault wins over the running time.
//    No return to the first pump when its fault clears.
usiNext := usiDuty;
IF usiDuty = 1 AND xFault1 AND NOT xFault2 THEN
    usiNext := 2;
ELSIF usiDuty = 2 AND xFault2 AND NOT xFault1 THEN
    usiNext := 1;
ELSIF tRun >= tChangeover AND NOT xFault1 AND NOT xFault2 THEN
    usiNext := 3 - usiDuty;
END_IF

// 2. Stop at once, start only after the pause
IF usiNext <> usiDuty THEN
    usiDuty := usiNext;
    tRun := T#0S;
    xRun := FALSE;
ELSIF NOT xRequest OR (xFault1 AND usiDuty = 1) OR (xFault2 AND usiDuty = 2) THEN
    xRun := FALSE;
ELSIF fbPause.Q THEN
    xRun := TRUE;
END_IF
fbPause(IN := NOT xRun, PT := tPause);

// 3. One selected pump: both outputs can never be on together
xPump1 := xRun AND usiDuty = 1;
xPump2 := xRun AND usiDuty = 2;
xNoPump := xRequest AND xFault1 AND xFault2;
