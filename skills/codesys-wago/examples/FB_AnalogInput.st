// Analog input: scaling, filter, fault delay and replacement value.
// The raw range depends on the module: read it in the module manual.
// Tested in the CODESYS simulation (6 cases): scaling, short and lasting fault, return,
// wrong configuration, filter at 64 % after one time constant. No module was connected.

FUNCTION_BLOCK FB_AnalogInput
VAR_INPUT
    iRaw : INT;                         // Value from the module
    xModuleError : BOOL;                // Wire break or range error bit of the module, if it has one
    iRawMin : INT := 0;                 // Raw value for rMin
    iRawMax : INT := 32767;             // Raw value for rMax
    iRawLow : INT := -1000;             // Below: fault
    iRawHigh : INT := 32767;            // Above: fault
    rMin : REAL := 0.0;
    rMax : REAL := 100.0;
    tFilter : TIME := T#2S;             // Filter time constant, T#0S: no filter
    tFaultDelay : TIME := T#3S;         // The last good value is kept during this time
    rReplacement : REAL;                // Value used during a fault: choose the safe side
END_VAR
VAR_OUTPUT
    rValue : REAL;
    xFault : BOOL;
END_VAR
VAR
    xBad : BOOL;
    xValid : BOOL;                      // rValue comes from the sensor
    fbFault : TON;
    rScaled : REAL;
    tNow : TIME;
    tLast : TIME;
    rDt : REAL;
END_VAR

// ----- implementation -----
tNow := TIME();
rDt := TIME_TO_REAL(tNow - tLast);
tLast := tNow;

xBad := xModuleError OR iRaw < iRawLow OR iRaw > iRawHigh OR iRawMax <= iRawMin;
fbFault(IN := xBad, PT := tFaultDelay);
xFault := fbFault.Q OR (xBad AND NOT xValid);   // Bad since power-up: no value to keep

IF xFault THEN
    rValue := rReplacement;
    xValid := FALSE;
ELSIF NOT xBad THEN
    // INT_TO_REAL first: INT - INT could overflow
    rScaled := rMin + (INT_TO_REAL(iRaw) - INT_TO_REAL(iRawMin)) * (rMax - rMin)
        / (INT_TO_REAL(iRawMax) - INT_TO_REAL(iRawMin));
    IF NOT xValid OR tFilter = T#0S THEN
        rValue := rScaled;                      // First value: no ramp from zero
    ELSE
        rValue := rValue + (rScaled - rValue) * rDt / (TIME_TO_REAL(tFilter) + rDt);
    END_IF
    xValid := TRUE;
END_IF
