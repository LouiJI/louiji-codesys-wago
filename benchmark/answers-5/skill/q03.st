// Temperature of a KTY81-210 sensor, 2000 ohm at 25 degC.
PROGRAM Q03
VAR_INPUT
    rOhm : REAL;
END_VAR
VAR_OUTPUT
    rTemp : REAL;                       // degC
END_VAR

rTemp := WagoAppBuildingHVAC.FuKTY(rKTY := rOhm, rKTY25 := 2000.0);
