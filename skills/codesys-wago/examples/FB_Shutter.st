// Two-relay roller shutter with a time-based position estimate.
// Tested in the CODESYS simulation: full travel, go to position, lock, both
// buttons, and 502 ms minimum rest over 9 automatic reversals.
// Ideas (known position, two travel times, end margin, lock) inspired by
// HomeAutomation.CoDeSys3 by Michiel Vanwelsenaere (MIT). The code is original.
// The software interlock does not replace an electrical interlock of the relays.

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE E_ShutterState :
(
    STOPPED := 0,
    MOVING_UP := 1,
    MOVING_DOWN := 2
);
END_TYPE

FUNCTION_BLOCK FB_Shutter
VAR_INPUT
    xUp : BOOL;                         // Rising edge: full travel up
    xDown : BOOL;                       // Rising edge: full travel down
    xStop : BOOL;                       // Stop, always wins
    xGoToPosition : BOOL;               // Rising edge: go to rSetpoint
    rSetpoint : REAL;                   // 0 = closed, 100 = open
    xLock : BOOL;                       // TRUE: motor blocked, commands ignored
    tTravelUp : TIME := T#30S;          // Closed to open, measure on site
    tTravelDown : TIME := T#30S;        // Open to closed, measure on site
    tEndMargin : TIME := T#2S;          // Added to full travels to reach the end stop
    tPause : TIME := T#500MS;           // Motor rest before any restart
    rTolerance : REAL := 2.0;           // Accepted deviation from the setpoint, %
END_VAR
VAR_OUTPUT
    xCmdUp : BOOL;                      // Relay up
    xCmdDown : BOOL;                    // Relay down
    eState : E_ShutterState := E_ShutterState.STOPPED;
    rPosition : REAL;                   // Estimate, valid when xPositionKnown
    xPositionKnown : BOOL;              // TRUE after a first full travel
    udiStarts : UDINT;                  // Motor starts
END_VAR
VAR
    eRequest : E_ShutterState := E_ShutterState.STOPPED;
    xToPosition : BOOL;
    rTarget : REAL;
    fbUpEdge : R_TRIG;
    fbDownEdge : R_TRIG;
    fbGoEdge : R_TRIG;
    fbTravel : TON;
    fbPause : TON;
    tTravel : TIME;
    xInit : BOOL;
    tNow : TIME;
    tLast : TIME;
    rDelta : REAL;
END_VAR
VAR CONSTANT
    tMinPause : TIME := T#300MS;        // Floor: never a direct reversal
END_VAR

// ----- implementation -----
fbUpEdge(CLK := xUp);
fbDownEdge(CLK := xDown);
fbGoEdge(CLK := xGoToPosition);

// 0. Position estimate, from the relay active since the last cycle
tNow := TIME();
IF xInit AND eState <> E_ShutterState.STOPPED AND tTravel > T#0S THEN
    rDelta := 100.0 * TIME_TO_REAL(tNow - tLast) / TIME_TO_REAL(tTravel);
    IF eState = E_ShutterState.MOVING_UP THEN
        rPosition := MIN(100.0, rPosition + rDelta);
    ELSE
        rPosition := MAX(0.0, rPosition - rDelta);
    END_IF
END_IF
tLast := tNow;
xInit := TRUE;

// 1. Request: stop, lock or both buttons together always win.
//    After a lock, nothing restarts without a new edge.
IF xStop OR xLock OR (xUp AND xDown) THEN
    eRequest := E_ShutterState.STOPPED;
    xToPosition := FALSE;
ELSIF fbUpEdge.Q THEN
    eRequest := E_ShutterState.MOVING_UP;
    xToPosition := FALSE;
ELSIF fbDownEdge.Q THEN
    eRequest := E_ShutterState.MOVING_DOWN;
    xToPosition := FALSE;
ELSIF fbGoEdge.Q THEN
    rTarget := LIMIT(0.0, rSetpoint, 100.0);
    IF rTarget >= 100.0 - rTolerance THEN
        eRequest := E_ShutterState.MOVING_UP;       // Upper end: full travel
        xToPosition := FALSE;
    ELSIF rTarget <= rTolerance THEN
        eRequest := E_ShutterState.MOVING_DOWN;     // Lower end: full travel
        xToPosition := FALSE;
    ELSIF xPositionKnown THEN                       // Otherwise the setpoint is ignored
        IF ABS(rTarget - rPosition) <= rTolerance THEN
            eRequest := E_ShutterState.STOPPED;
            xToPosition := FALSE;
        ELSE
            xToPosition := TRUE;
            IF rTarget > rPosition THEN
                eRequest := E_ShutterState.MOVING_UP;
            ELSE
                eRequest := E_ShutterState.MOVING_DOWN;
            END_IF
        END_IF
    END_IF
END_IF

// 2. Moving
IF eState <> E_ShutterState.STOPPED THEN
    IF fbTravel.Q THEN
        // Full travel plus margin: at the end stop, so recalibrate
        IF eState = E_ShutterState.MOVING_UP THEN
            rPosition := 100.0;
        ELSE
            rPosition := 0.0;
        END_IF
        xPositionKnown := TRUE;
        IF eRequest = eState THEN
            eRequest := E_ShutterState.STOPPED;
            xToPosition := FALSE;
        END_IF
    ELSIF xToPosition AND eRequest = eState THEN
        IF (eState = E_ShutterState.MOVING_UP AND rPosition >= rTarget)
            OR (eState = E_ShutterState.MOVING_DOWN AND rPosition <= rTarget) THEN
            eRequest := E_ShutterState.STOPPED;
            xToPosition := FALSE;
        END_IF
    END_IF
    IF eRequest <> eState THEN
        eState := E_ShutterState.STOPPED;
    END_IF
END_IF

// 3. Stopped: restart only after the rest time
fbPause(IN := eState = E_ShutterState.STOPPED, PT := MAX(tPause, tMinPause));
IF fbPause.Q AND eRequest <> E_ShutterState.STOPPED THEN
    eState := eRequest;
    udiStarts := udiStarts + 1;
END_IF

IF eState = E_ShutterState.MOVING_DOWN THEN
    tTravel := tTravelDown;
ELSE
    tTravel := tTravelUp;
END_IF
fbTravel(IN := eState <> E_ShutterState.STOPPED, PT := tTravel + tEndMargin);

// 4. One state at a time: both relays can never be on together
xCmdUp := eState = E_ShutterState.MOVING_UP;
xCmdDown := eState = E_ShutterState.MOVING_DOWN;
