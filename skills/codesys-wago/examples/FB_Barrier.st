// One vehicle barrier: two relays, two limit switches, light beam, loop under the arm.
// Tested in the CODESYS simulation, alone and in FB_BarrierAirlock: travel, vehicle on the loop,
// beam cut while closing (opens again), blocked arm, motor protection, both limit switches on,
// reset refused while the cause is present, emergency opening. Never both relays together.
// Not a safety function: the safety edge and the force limit stay in the barrier's own controller.

FUNCTION_BLOCK FB_Barrier
VAR_INPUT
    xOpen : BOOL;                       // TRUE: open and stay open, FALSE: close when free
    xEmergencyOpen : BOOL;              // Fire alarm: opens, also after a run time fault
    xOpenSw : BOOL;                     // Limit switch, arm up
    xCloseSw : BOOL;                    // Limit switch, arm down
    xBeamOk : BOOL;                     // Light beam, TRUE: free. A cut wire reads as an obstacle
    xLoop : BOOL;                       // Vehicle on the loop under the arm
    xMotorOk : BOOL := TRUE;            // Motor protection, TRUE: healthy
    xReset : BOOL;                      // Rising edge: acknowledges
    tMaxRun : TIME := T#10S;            // Longest travel
    tFree : TIME := T#1S;               // Free time before closing
    tReverse : TIME := T#500MS;         // Both relays off before any start
END_VAR
VAR_OUTPUT
    xMoveUp : BOOL;
    xMoveDown : BOOL;
    xIsOpen : BOOL;
    xIsClosed : BOOL;
    xObstacle : BOOL;
    xFault : BOOL;
    usiFault : USINT;                   // 1 run time, 2 motor protection, 3 both limit switches on
END_VAR
VAR
    fbReset : R_TRIG;
    fbFree : TON;
    fbPause : TON;
    fbRun : TON;
    xWantUp : BOOL;
    xWantDown : BOOL;
END_VAR

// ----- implementation -----
fbReset(CLK := xReset);
IF fbReset.Q THEN
    usiFault := 0;
END_IF
IF NOT xMotorOk THEN
    usiFault := 2;
ELSIF xOpenSw AND xCloseSw THEN
    usiFault := 3;
END_IF

xIsOpen := xOpenSw AND NOT xCloseSw;
xIsClosed := xCloseSw AND NOT xOpenSw;
fbFree(IN := xBeamOk AND NOT xLoop, PT := tFree);
xObstacle := NOT fbFree.Q;

// An obstacle opens an arm that is not down
xWantUp := (xOpen OR xEmergencyOpen OR (xObstacle AND NOT xCloseSw)) AND NOT xOpenSw;
xWantDown := NOT xOpen AND NOT xEmergencyOpen AND NOT xObstacle AND NOT xCloseSw;
IF usiFault <> 0 THEN
    xWantDown := FALSE;
    xWantUp := xWantUp AND xEmergencyOpen AND usiFault = 1;
END_IF

// Stop at once, start after the pause
IF NOT xWantUp THEN
    xMoveUp := FALSE;
END_IF
IF NOT xWantDown THEN
    xMoveDown := FALSE;
END_IF
fbPause(IN := NOT xMoveUp AND NOT xMoveDown, PT := tReverse);
IF fbPause.Q THEN
    xMoveUp := xWantUp;
    xMoveDown := xWantDown;
END_IF

fbRun(IN := xMoveUp OR xMoveDown, PT := tMaxRun);
IF fbRun.Q THEN
    usiFault := 1;
    xMoveUp := FALSE;
    xMoveDown := FALSE;
END_IF
xFault := usiFault <> 0;
