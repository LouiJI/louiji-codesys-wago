// Setpoint ramp from 10.0 to 50.0 in 8 s.
PROGRAM Q10
VAR_INPUT
    xGo : BOOL;
END_VAR
VAR_OUTPUT
    rSet : REAL;
    xBusy : BOOL;
END_VAR
VAR
    fbSlope : WagoAppControlSuite.FbRamp_01;
    rRamp : REAL;
    xActive : BOOL;
END_VAR

// tSampleRate must be a multiple of the task time, 50 ms
fbSlope(xEnable := xGo, tSampleRate := T#200MS, rRampStartValue := 10.0, rRampEndValue := 50.0,
    tRampDuration := T#8S, rY => rRamp, xRampActive => xActive);

// The block gives 0 while it is not enabled, not the start value
IF xGo THEN
    rSet := LIMIT(10.0, rRamp, 50.0);
ELSE
    rSet := 10.0;
END_IF
xBusy := xGo AND xActive;
