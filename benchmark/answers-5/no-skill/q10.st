PROGRAM Q10
VAR_INPUT
    xGo : BOOL;
END_VAR
VAR_OUTPUT
    rSet : REAL;
    xBusy : BOOL;
END_VAR
VAR CONSTANT
    START_VALUE : REAL := 10.0;
    END_VALUE : REAL := 50.0;
    RAMP_TIME : TIME := T#8S;
END_VAR
VAR
    tonRamp : TON;
END_VAR

// ET is 0 while xGo is FALSE, then counts up to RAMP_TIME and stays there
tonRamp(IN := xGo, PT := RAMP_TIME);
rSet := START_VALUE + (END_VALUE - START_VALUE) * TIME_TO_REAL(tonRamp.ET) / TIME_TO_REAL(RAMP_TIME);
xBusy := xGo AND NOT tonRamp.Q;
