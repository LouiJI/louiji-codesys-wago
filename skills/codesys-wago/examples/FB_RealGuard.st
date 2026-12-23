// Keeps an invalid REAL (NaN, infinite, out of range) away from controllers and filters.
// One NaN of 2 s blocked FbPIDController, FbLowPassFilter, FbPIDSingleRoomController, FbCascadeController
// and Fb_PID_01 for good in the CODESYS simulation. Put this block before them on every REAL that
// comes from a bus, a file, a network or a division.
// Tested in the CODESYS simulation: NaN for 2 s, infinite, out of range, NaN that lasts, NaN at start-up.
// Behind it FbPIDController went on without a step.

FUNCTION_BLOCK FB_RealGuard
VAR_INPUT
    rIn : REAL;
    rMin : REAL := -50.0;               // Physical range of the measurement
    rMax : REAL := 150.0;
    rDefault : REAL := 20.0;            // Safe value for the plant, not for the display
    tHold : TIME := T#10S;              // The last good value is held this long
END_VAR
VAR_OUTPUT
    rOut : REAL;                        // Always a valid number
    xOk : BOOL;                         // This cycle's value is good
    xFault : BOOL;                      // rDefault is in use
END_VAR
VAR
    dwBits : DWORD;
    prBits : POINTER TO DWORD;
    rCopy : REAL;
    fbHold : TON;
    xSeen : BOOL;                       // One good value received since the start
END_VAR

// ----- implementation -----
// Exponent all ones: NaN or infinite. Tested on the bits, before any comparison with the number
rCopy := rIn;
prBits := ADR(rCopy);
dwBits := prBits^;
xOk := (dwBits AND 16#7F800000) <> 16#7F800000;
IF xOk THEN
    xOk := rCopy >= rMin AND rCopy <= rMax;
END_IF

fbHold(IN := NOT xOk, PT := tHold);
IF xOk THEN
    rOut := rCopy;
    xSeen := TRUE;
ELSIF fbHold.Q OR NOT xSeen THEN
    rOut := rDefault;
END_IF
xFault := NOT xOk AND (fbHold.Q OR NOT xSeen);
