// Ice on the blinds: comes with rain below 0 degC, goes after 10 s above 3 degC.
PROGRAM Q07
VAR_INPUT
    xRain : BOOL;
    rOutside : REAL;                    // degC
END_VAR
VAR_OUTPUT
    xFrost : BOOL;
END_VAR
VAR
    fbThaw : TON;
END_VAR

fbThaw(IN := rOutside > 3.0, PT := T#10S);
IF xRain AND rOutside < 0.0 THEN
    xFrost := TRUE;
ELSIF fbThaw.Q THEN
    xFrost := FALSE;
END_IF
