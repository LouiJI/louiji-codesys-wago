PROGRAM Q02
VAR_INPUT
    rPercent : REAL;
END_VAR
VAR_OUTPUT
    wOut : WORD;
END_VAR
VAR
    rLimited : REAL;
END_VAR

rLimited := LIMIT(0.0, rPercent, 100.0);
wOut := REAL_TO_WORD(rLimited / 100.0 * 32767.0);
