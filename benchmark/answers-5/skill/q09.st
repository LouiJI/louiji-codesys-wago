// Room sensor: first-order filter 2 s, limits 5 to 50 degC, replacement value 20.0.
PROGRAM Q09
VAR_INPUT
    rRaw : REAL;                        // degC
END_VAR
VAR_OUTPUT
    rOut : REAL;
    xFault : BOOL;
END_VAR
VAR CONSTANT
    LOW_LIMIT : REAL := 5.0;
    HIGH_LIMIT : REAL := 50.0;
    REPLACEMENT : REAL := 20.0;
    T_FILTER : REAL := 2000.0;          // ms
END_VAR
VAR
    rFilt : REAL := REPLACEMENT;
    rStep : REAL;                       // ms since the last call
    tNow : TIME;
    tLast : TIME;
    xInit : BOOL;                       // The filter has received a first value
    xGood : BOOL;
    fbFault : TON;
END_VAR

tNow := TIME();
rStep := TIME_TO_REAL(tNow - tLast);
tLast := tNow;

// An invalid number (NaN, infinite) must not enter the filter: it would never leave it
IF rRaw > -1000.0 AND rRaw < 1000.0 THEN
    IF xInit THEN
        rFilt := rFilt + (rRaw - rFilt) * rStep / (T_FILTER + rStep);
    ELSE
        rFilt := rRaw;                  // First value: no ramp from zero
        xInit := TRUE;
    END_IF
END_IF

// Written as "good" so that a NaN counts as bad
xGood := rRaw >= LOW_LIMIT AND rRaw <= HIGH_LIMIT AND rFilt >= LOW_LIMIT AND rFilt <= HIGH_LIMIT;
fbFault(IN := NOT xGood, PT := T#5S);
xFault := fbFault.Q;

IF xFault THEN
    rOut := REPLACEMENT;
ELSE
    rOut := rFilt;
END_IF
