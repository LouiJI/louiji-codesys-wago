// Supply air: one PI controller for cooling, recovery and heating in turn.
// rY is the temperature change wanted from the unit, in K. Each actuator takes its part of it,
// divided by its own gain, so that the loop answers alike in the three ranges.
PROGRAM Q05
VAR_INPUT
    rSet : REAL;                        // degC
    rSupply : REAL;                     // degC
END_VAR
VAR_OUTPUT
    rCool : REAL;                       // 0..100 %
    rRecovery : REAL;
    rHeat : REAL;
END_VAR
VAR CONSTANT
    GAIN_COOL : REAL := 0.15;           // K per %
    GAIN_RECOVERY : REAL := 0.12;
    GAIN_HEAT : REAL := 0.25;
    Y_MIN : REAL := -15.0;              // Full cooling, K
    Y_RECOVERY : REAL := 12.0;          // Full recovery, heating starts
    Y_MAX : REAL := 37.0;               // Full recovery and full heating
    KP : REAL := 1.5;                   // K per K
    TN : REAL := 10.0;                  // s, equal to the time constant of the supply air
END_VAR
VAR
    rError : REAL;
    rInt : REAL;
    rY : REAL;
    rStep : REAL;                       // s since the last call
    tNow : TIME;
    tLast : TIME;
    xInit : BOOL;
END_VAR

tNow := TIME();
IF xInit THEN
    rStep := MIN(TIME_TO_REAL(tNow - tLast) / 1000.0, 1.0);
END_IF
tLast := tNow;
xInit := TRUE;

// An invalid measurement must not reach the integral part: the outputs hold
IF rSupply > -50.0 AND rSupply < 100.0 AND rSet > -50.0 AND rSet < 100.0 THEN
    rError := rSet - rSupply;
    rY := KP * rError + rInt;
    // At a limit, the integral part moves only back towards the range
    IF (rY < Y_MAX OR rError < 0.0) AND (rY > Y_MIN OR rError > 0.0) THEN
        rInt := LIMIT(Y_MIN, rInt + KP * rError * rStep / TN, Y_MAX);
    END_IF
    rY := LIMIT(Y_MIN, KP * rError + rInt, Y_MAX);
END_IF

rCool := LIMIT(0.0, -rY / GAIN_COOL, 100.0);
rRecovery := LIMIT(0.0, rY / GAIN_RECOVERY, 100.0);
rHeat := LIMIT(0.0, (rY - Y_RECOVERY) / GAIN_HEAT, 100.0);
