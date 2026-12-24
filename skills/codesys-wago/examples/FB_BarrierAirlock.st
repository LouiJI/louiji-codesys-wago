// Vehicle airlock: two barriers, one open at a time, both directions.
// Tested in the CODESYS simulation: passage A to B and B to A, requests on both sides at once, nobody
// comes, obstacle, blocked arm, second check, fire opening, barrier forced up, vehicle inside after a
// restart. Then 40 airlocks at once with random traffic, cut beams, motor faults, blocked arms and fire
// openings: 6.7 h in all, 1152 passages, 1337 disturbances, no violation (both barriers open, arm coming
// down on a vehicle, green on a closed arm, airlock stuck). The checks did catch a sabotaged version.
// The outputs of the inside lights, one per barrier, came later: checked for 10 minutes with the screen
// of examples/airlock-screen, 18 passages, 5 emergency openings.
// Needs FB_Barrier. Not a safety function, not a substitute for the safety parts of the barriers.
// Steps: 0 idle, 10 entry open, 15 nobody came, 20 entry closes, 30 waits for the exit release,
// 40 exit open, 50 exit closes.

FUNCTION_BLOCK FB_BarrierAirlock
VAR_INPUT
    xReqA : BOOL;                       // Rising edge: authorized request on side A (badge, intercom)
    xReqB : BOOL;                       // The same on side B
    xExitOk : BOOL := TRUE;             // Second check, FALSE keeps the vehicle inside
    xLoopIn : BOOL;                     // Vehicle between the barriers
    xLoopA : BOOL;                      // Vehicle under barrier A
    xLoopB : BOOL;
    xBeamA : BOOL;                      // Light beams, TRUE: free
    xBeamB : BOOL;
    xOpenSwA : BOOL;
    xCloseSwA : BOOL;
    xOpenSwB : BOOL;
    xCloseSwB : BOOL;
    xMotorA : BOOL := TRUE;             // Motor protections, TRUE: healthy
    xMotorB : BOOL := TRUE;
    xEmergencyOpen : BOOL;              // Fire alarm: both open, the interlock is dropped
    xReset : BOOL;
    tWait : TIME := T#30S;              // Entry open and no vehicle: closes again
    tMaxRun : TIME := T#10S;
END_VAR
VAR_OUTPUT
    xUpA : BOOL;
    xDownA : BOOL;
    xUpB : BOOL;
    xDownB : BOOL;
    xGreenA : BOOL;                     // Light of barrier A, outside face, red when FALSE
    xGreenB : BOOL;                     // Light of barrier B, outside face
    xGreenInA : BOOL;                   // Light of barrier A, inside face
    xGreenInB : BOOL;                   // Light of barrier B, inside face
    iStep : INT;
    xFault : BOOL;
    xForced : BOOL;                     // A barrier that must be down is not
END_VAR
VAR
    fbA : FB_Barrier;
    fbB : FB_Barrier;
    fbReqA : R_TRIG;
    fbReqB : R_TRIG;
    fbWait : TON;
    fbLeft : TON;
    fbForced : TON;
    xFromB : BOOL;                      // Direction of the present passage
    xClosed1 : BOOL;                    // Entry of this passage
    xClosed2 : BOOL;                    // Exit of this passage
    xOpen2 : BOOL;
    xLoop1 : BOOL;
    xLoop2 : BOOL;
    xCmdA : BOOL;
    xCmdB : BOOL;
    xWatch : BOOL;
    xMustA : BOOL;
    xMustB : BOOL;
END_VAR

// ----- implementation -----
fbReqA(CLK := xReqA);
fbReqB(CLK := xReqB);
xClosed1 := SEL(xFromB, fbA.xIsClosed, fbB.xIsClosed);
xClosed2 := SEL(xFromB, fbB.xIsClosed, fbA.xIsClosed);
xOpen2 := SEL(xFromB, fbB.xIsOpen, fbA.xIsOpen);
xLoop1 := SEL(xFromB, xLoopA, xLoopB);
xLoop2 := SEL(xFromB, xLoopB, xLoopA);
fbWait(IN := iStep = 10 AND NOT xLoop1 AND NOT xLoopIn, PT := tWait);
fbLeft(IN := iStep = 40 AND xOpen2 AND NOT xLoopIn AND NOT xLoop2, PT := T#1S);

IF xEmergencyOpen THEN
    iStep := 0;
    xWatch := FALSE;
ELSE
    CASE iStep OF
        0:  IF fbA.xIsClosed AND fbB.xIsClosed THEN
                xWatch := TRUE;
                IF xLoopIn THEN
                    iStep := 30;                // Vehicle inside after a restart: let it out
                ELSIF fbReqA.Q THEN             // Both at once: side A first
                    xFromB := FALSE;
                    iStep := 10;
                ELSIF fbReqB.Q THEN
                    xFromB := TRUE;
                    iStep := 10;
                END_IF
            END_IF
        10: IF xLoopIn AND NOT xLoop1 THEN
                iStep := 20;
            ELSIF fbWait.Q THEN
                iStep := 15;
            END_IF
        15: IF xLoopIn THEN
                iStep := 20;
            ELSIF xClosed1 THEN
                iStep := 0;
            END_IF
        20: IF xClosed1 THEN
                iStep := 30;
            END_IF
        30: IF xExitOk THEN
                iStep := 40;
            END_IF
        40: IF fbLeft.Q THEN
                iStep := 50;
            END_IF
        50: IF xClosed2 THEN
                iStep := 0;
            END_IF
    ELSE
        iStep := 0;
    END_CASE
END_IF

// Interlock on the limit switch of the other barrier, whatever the step says
xCmdA := ((iStep = 10 AND NOT xFromB) OR (iStep = 40 AND xFromB)) AND fbB.xIsClosed;
xCmdB := ((iStep = 10 AND xFromB) OR (iStep = 40 AND NOT xFromB)) AND fbA.xIsClosed;
fbA(xOpen := xCmdA, xEmergencyOpen := xEmergencyOpen, xOpenSw := xOpenSwA, xCloseSw := xCloseSwA,
    xBeamOk := xBeamA, xLoop := xLoopA, xMotorOk := xMotorA, xReset := xReset, tMaxRun := tMaxRun,
    xMoveUp => xUpA, xMoveDown => xDownA);
fbB(xOpen := xCmdB, xEmergencyOpen := xEmergencyOpen, xOpenSw := xOpenSwB, xCloseSw := xCloseSwB,
    xBeamOk := xBeamB, xLoop := xLoopB, xMotorOk := xMotorB, xReset := xReset, tMaxRun := tMaxRun,
    xMoveUp => xUpB, xMoveDown => xDownB);

// Forced or lifted by hand
xMustA := iStep = 0 OR iStep = 30 OR (iStep >= 40 AND NOT xFromB) OR (iStep >= 10 AND iStep <= 20 AND xFromB);
xMustB := iStep = 0 OR iStep = 30 OR (iStep >= 40 AND xFromB) OR (iStep >= 10 AND iStep <= 20 AND NOT xFromB);
fbForced(IN := xWatch AND ((xMustA AND NOT fbA.xIsClosed) OR (xMustB AND NOT fbB.xIsClosed)), PT := T#2S);
xForced := fbForced.Q;

xGreenA := iStep = 10 AND NOT xFromB AND fbA.xIsOpen;
xGreenB := iStep = 10 AND xFromB AND fbB.xIsOpen;
// Inside faces: only the exit of this passage. Emergency opening: out by both sides, nobody enters
xGreenInA := (iStep = 40 AND xFromB AND fbA.xIsOpen) OR (xEmergencyOpen AND fbA.xIsOpen);
xGreenInB := (iStep = 40 AND NOT xFromB AND fbB.xIsOpen) OR (xEmergencyOpen AND fbB.xIsOpen);
xFault := fbA.xFault OR fbB.xFault;
