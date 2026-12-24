PROGRAM Q07
VAR_INPUT
    xRain : BOOL;
    rOutside : REAL;
END_VAR
VAR_OUTPUT
    xFrost : BOOL;
END_VAR
VAR
    tonWarm : TON;
END_VAR

tonWarm(IN := rOutside > 3.0, PT := T#10S);

IF xRain AND rOutside < 0.0 THEN
    xFrost := TRUE;
ELSIF tonWarm.Q THEN
    xFrost := FALSE;
END_IF
