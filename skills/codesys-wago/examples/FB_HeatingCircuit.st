// Heating circuit: supply setpoint from the WAGO heating curve, pump, summer stop,
// frost protection, and operation with a faulty outside sensor.
// Library: WagoAppBuildingHVAC (tested with 1.0.5.20).
// Tested in the CODESYS simulation (5 cases): summer stop, frost protection, sensor fault.
// With the default curve (radiators): 72, 58 and 43 degC supply at -10, 0 and 10 degC outside.
// Underfloor: set rGradient 0.8, rCurve 1.1 and lower rMaxSupplyTemperature, 90 degC by default.
// It does not replace the limit thermostat of an underfloor circuit.

FUNCTION_BLOCK FB_HeatingCircuit
VAR_INPUT
    xEnable : BOOL;                     // Heating wanted (schedule, operator)
    rOutside : REAL;                    // Outside temperature, degC
    xOutsideFault : BOOL;               // TRUE: rOutside is not reliable
    rRoomSetpoint : REAL := 20.0;       // degC
    rSummerLimit : REAL := 16.0;        // Heating stops above, degC
    rSummerHyst : REAL := 2.0;          // Heating returns below limit - hysteresis
    rFrostLimit : REAL := 3.0;          // Frost protection starts below, even when disabled
    rFrostHyst : REAL := 2.0;           // and ends above limit + hysteresis
    rFrostRoom : REAL := 8.0;           // Room setpoint during frost protection, degC
    rOutsideDefault : REAL := 0.0;      // Outside temperature used during a sensor fault
    typCurve : WagoAppBuildingHVAC.typConfigHeatingCharacteristics;
END_VAR
VAR_OUTPUT
    xPump : BOOL;
    rSupplySetpoint : REAL;             // degC, 0 when the circuit is off
    xFrost : BOOL;                      // Frost protection is what keeps the circuit on
    xSummer : BOOL;
END_VAR
VAR
    fbCurve : WagoAppBuildingHVAC.FbHeatingCharacteristics;
    rOut : REAL;
    xCold : BOOL;
    rRoom : REAL;
END_VAR

// ----- implementation -----
IF xOutsideFault THEN
    rOut := rOutsideDefault;            // Cold by default: a sensor fault must not freeze the circuit
ELSE
    rOut := rOutside;
END_IF

IF rOut > rSummerLimit THEN
    xSummer := TRUE;
ELSIF rOut < rSummerLimit - rSummerHyst THEN
    xSummer := FALSE;
END_IF

IF rOut < rFrostLimit THEN
    xCold := TRUE;
ELSIF rOut > rFrostLimit + rFrostHyst THEN
    xCold := FALSE;
END_IF

xFrost := xCold AND NOT xEnable;
xPump := (xEnable AND NOT xSummer) OR xFrost;

IF xFrost THEN
    rRoom := rFrostRoom;
ELSE
    rRoom := rRoomSetpoint;
END_IF

fbCurve(xEnable := TRUE, rOutsideTemperature := rOut, rReferenceValueRoom := rRoom,
    typConfigParameters := typCurve);
IF xPump THEN
    rSupplySetpoint := fbCurve.rReferenceSupplyTemperature;
ELSE
    rSupplySetpoint := 0.0;
END_IF
