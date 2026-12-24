PROGRAM Q09
VAR_INPUT
    rRaw : REAL;
END_VAR
VAR_OUTPUT
    rOut : REAL;
    xFault : BOOL;
END_VAR
VAR CONSTANT
    CYCLE_S : REAL := 0.05;     // call interval, s
    TAU_S : REAL := 2.0;        // filter time constant, s
    T_MIN : REAL := 5.0;
    T_MAX : REAL := 50.0;
    T_SUBSTITUTE : REAL := 20.0;
END_VAR
VAR
    xInit : BOOL;
    rFiltered : REAL;
    xOutside : BOOL;
    tonFault : TON;
END_VAR

IF NOT xInit THEN
    rFiltered := rRaw;          // start on the measured value, not on 0
    xInit := TRUE;
END_IF
rFiltered := rFiltered + (rRaw - rFiltered) * CYCLE_S / (TAU_S + CYCLE_S);

xOutside := rRaw < T_MIN OR rRaw > T_MAX OR rFiltered < T_MIN OR rFiltered > T_MAX;
tonFault(IN := xOutside, PT := T#5S);
xFault := tonFault.Q;

IF xFault THEN
    rOut := T_SUBSTITUTE;
ELSE
    rOut := rFiltered;
END_IF
