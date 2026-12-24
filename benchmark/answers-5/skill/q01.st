// Seconds from dtStart to dtNow, negative when dtNow comes first.
PROGRAM Q01
VAR_INPUT
    dtStart : DT;
    dtNow : DT;
END_VAR
VAR_OUTPUT
    diSeconds : DINT;
END_VAR

// The function gives the first time minus the second
diSeconds := WagoAppTime.FuDifferenceDT(dtDateTime1 := dtNow, dtDateTime2 := dtStart);
