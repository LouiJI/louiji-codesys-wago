PROGRAM Q05
VAR_INPUT
    rSet : REAL;
    rSupply : REAL;
END_VAR
VAR_OUTPUT
    rCool : REAL;
    rRecovery : REAL;
    rHeat : REAL;
END_VAR
VAR CONSTANT
    CYCLE_S : REAL := 0.05;     // call interval, s
    KP : REAL := 1.5;           // K of demand per K of error
    TN : REAL := 10.0;          // s, equal to the time constant of the plant
    K_COOL : REAL := 0.15;      // K per %
    K_RECOVERY : REAL := 0.12;
    K_HEAT : REAL := 0.25;
    DEMAND_MIN : REAL := -15.0; // 100 % cooling
    DEMAND_MAX : REAL := 37.0;  // 100 % recovery (12 K) + 100 % heating (25 K)
END_VAR
VAR
    rError : REAL;
    rIntegral : REAL;
    rDemand : REAL;             // K: below 0 cooling, 0..12 recovery, above 12 heating
END_VAR

// One PI controller that works in kelvin, so the loop gain is the same in each sequence
rError := rSet - rSupply;
rDemand := KP * rError + rIntegral;

// Anti-windup: no integration further into the limit
IF (rDemand < DEMAND_MAX OR rError < 0.0) AND (rDemand > DEMAND_MIN OR rError > 0.0) THEN
    rIntegral := LIMIT(DEMAND_MIN, rIntegral + KP * rError * CYCLE_S / TN, DEMAND_MAX);
END_IF
rDemand := LIMIT(DEMAND_MIN, KP * rError + rIntegral, DEMAND_MAX);

// Split into the three sequences
rCool := LIMIT(0.0, -rDemand / K_COOL, 100.0);
rRecovery := LIMIT(0.0, rDemand / K_RECOVERY, 100.0);
rHeat := LIMIT(0.0, (rDemand - 100.0 * K_RECOVERY) / K_HEAT, 100.0);
