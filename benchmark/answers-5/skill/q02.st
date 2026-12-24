// 0 to 100 % to the raw value 0 to 32767 of an analog output module.
PROGRAM Q02
VAR_INPUT
    rPercent : REAL;
END_VAR
VAR_OUTPUT
    wOut : WORD;
END_VAR

wOut := WagoAppBuildingHVAC.FuAO(rAO := LIMIT(0.0, rPercent, 100.0));
