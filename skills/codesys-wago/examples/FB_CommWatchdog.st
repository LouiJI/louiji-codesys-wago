// Tells whether the other side is still alive, from a counter that it increments.
// Tested in the CODESYS simulation: FALSE before the first change, alive, lost, back.

FUNCTION_BLOCK FB_CommWatchdog
VAR_INPUT
    uiCounter : UINT;                   // Counter written by the other side
    tTimeout : TIME := T#5S;
END_VAR
VAR_OUTPUT
    xAlive : BOOL;                      // FALSE until the counter has moved once
END_VAR
VAR
    uiLast : UINT;
    xInit : BOOL;
    fbTimeout : TON;
    xMoved : BOOL;
END_VAR

// ----- implementation -----
xMoved := xInit AND uiCounter <> uiLast;
uiLast := uiCounter;
xInit := TRUE;

fbTimeout(IN := NOT xMoved, PT := tTimeout);
IF xMoved THEN
    xAlive := TRUE;
ELSIF fbTimeout.Q THEN
    xAlive := FALSE;
END_IF
