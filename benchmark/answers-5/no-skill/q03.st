PROGRAM Q03
VAR_INPUT
    rOhm : REAL;
END_VAR
VAR_OUTPUT
    rTemp : REAL;
END_VAR
VAR CONSTANT
    R25 : REAL := 2000.0;       // ohm at 25 °C
    A : REAL := 0.007874;       // 1/K, KTY81-2xx
    B : REAL := 0.00001874;     // 1/K²
END_VAR
VAR
    rRatio : REAL;
END_VAR

// R = R25 * (1 + A*dT + B*dT²), solved for dT = T - 25 °C.
// The limits (900 to 4500 ohm) keep the root valid with a broken or shorted sensor.
rRatio := LIMIT(900.0, rOhm, 4500.0) / R25;
rTemp := 25.0 + (SQRT(A * A - 4.0 * B * (1.0 - rRatio)) - A) / (2.0 * B);
