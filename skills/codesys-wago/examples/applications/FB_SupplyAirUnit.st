// Supply air unit built with the WAGO blocks: damper, filter, one-speed fan, heating coil with its pump.
// Library WagoAppBuildingHVAC, and FB_RealGuard.st of the folder above.
// Around the blocks, what their cards say: the fault is latched before FbStartStop, the fan waits for
// the damper, so an acknowledgement never starts it at once, and a NaN never reaches the controller.
// Tested in the CODESYS simulation of a 750-8212 with PRG_SupplyTest: 18 checks. No real controller.
// Frost thermostat, fire contact and motor protection must also act in hardware.

FUNCTION_BLOCK FB_SupplyAirUnit
VAR_INPUT
    xEnable : BOOL;                     // Ventilation wanted
    xQuit : BOOL;                       // Rising edge: acknowledge
    xNoFire : BOOL;                     // Fire contact closed (healthy = TRUE)
    xNoFrost : BOOL;                    // Frost thermostat closed (healthy = TRUE)
    xDamperOpen : BOOL;                 // Limit switch
    xAirFlow : BOOL;                    // Belt or pressure switch of the fan
    xFanOk : BOOL;                      // Motor protections (healthy = TRUE)
    xPumpOk : BOOL;
    xFilterDirty : BOOL;                // Pressure switch of the filter
    rSupply : REAL;                     // degC
    rOutside : REAL;
    rSetpoint : REAL := 20.0;           // Supply air, degC
    typDamper : WagoAppBuildingHVAC.typConfig2PointDamper;
    typFan : WagoAppBuildingHVAC.typConfigFan;
    typPump : WagoAppBuildingHVAC.typConfigPump := (tOffDelay := T#5M, xPumpWinter := TRUE);
    typPid : WagoAppBuildingHVAC.typConfigPIDController;
    tFilter : TIME := T#30S;
END_VAR
VAR_OUTPUT
    xDamper : BOOL;
    xFan : BOOL;
    xPump : BOOL;
    rValve : REAL;                      // Heating valve, %
    xHorn : BOOL;
    xLamp : BOOL;
    xFault : BOOL;                      // The unit is stopped by a fault, until xQuit
    xFireLock : BOOL;                   // The cause, until xQuit
    xFrostAlarm : BOOL;
    xDamperFault : BOOL;
    xFanFault : BOOL;
    xPumpFault : BOOL;
    xFilterAlarm : BOOL;                // The unit goes on
    xSensorFault : BOOL;                // Supply temperature not usable, last good value held
    xRelease : BOOL;                    // From FbStartStop
    rController : REAL;                 // From FbPIDController, %
END_VAR
VAR
    fbPlant : WagoAppBuildingHVAC.FbStartStop;
    fbDamper : WagoAppBuildingHVAC.Fb2PointDamper;
    fbFilter : WagoAppBuildingHVAC.FbFilterMonitoring;
    fbFan : WagoAppBuildingHVAC.FbFan_1Level;
    fbPid : WagoAppBuildingHVAC.FbPIDController;
    fbFrost : WagoAppBuildingHVAC.FbAntifreezeAir;
    fbPump : WagoAppBuildingHVAC.FbPump;
    fbFaults : WagoAppBuildingHVAC.FbCollectiveMalfunction;
    fbGuard : FB_RealGuard := (rMin := -30.0, rMax := 80.0);
    fbQuit : R_TRIG;
    dwFanMin : DWORD;                   // Minutes of running: declare the instance RETAIN to keep them
    dwPumpMin : DWORD;
END_VAR

// ----- implementation -----
fbQuit(CLK := xQuit);

// Release: FbStartStop starts again as soon as the fault goes, so it gets the latched one
fbPlant(xSwitchOn := xEnable, xAuto := TRUE, xSystemError := xFault OR NOT xNoFire, xEnableSystem => xRelease);

fbDamper(xEnableSystem := xRelease, xOpenDamper := TRUE, xLimitSwitchOpen := xDamperOpen,
    typConfigParameters := typDamper, xQuit := fbQuit.Q, xDamper => xDamper, xError => xDamperFault);
fbFilter(xFilter := xFilterDirty, tOnDelay := tFilter, xQuit := fbQuit.Q, xMaintenance => xFilterAlarm);

// The fan waits for the damper
fbFan(xEnableSystem := xRelease, xEnableFan := xRelease AND xDamper AND xDamperOpen, xMotorProtection := xFanOk, xV_Belt := xAirFlow,
    typConfigParameters := typFan, xQuit := fbQuit.Q, dwOperatingMinutes := dwFanMin, xLevel1 => xFan, xErrorFan => xFanFault);

// Supply temperature, then frost protection: valve at 100 % whatever the controller says
fbGuard(rIn := rSupply, rDefault := rSetpoint);
xSensorFault := NOT fbGuard.xOk;
fbPid(xEnable := xFan, rReferenceValue := rSetpoint, rActualValue := fbGuard.rOut, typConfigParameters := typPid);
rController := SEL(xFan, 0.0, fbPid.rY);
fbFrost(xFrostMonitor := xNoFrost, rY_Heating := rController, xQuit := fbQuit.Q,
    rY => rValve, xFrostAlarmAir => xFrostAlarm);
fbPump(xEnablePump := xFan AND rValve > 1.0, rOutsideTemperature := rOutside, xFrostAlarmAir := xFrostAlarm,
    xMotorProtection := xPumpOk, typConfigParameters := typPump, xQuit := fbQuit.Q, dwOperatingMinutes := dwPumpMin,
    xPump => xPump, xErrorPump => xPumpFault);

// All the faults in one place, after the blocks: an acknowledgement clears them in the same cycle
fbFaults(xEnableSystem := TRUE, xErrorDamperSupplyAir := xDamperFault, xErrorFanSupplyAir := xFanFault,
    xFrostAlarmAir := xFrostAlarm, xErrorPump := xPumpFault, xFireAlarm := NOT xNoFire, xQuit := fbQuit.Q,
    xHorn => xHorn, xSignalLamp => xLamp, xSystemError => xFault);
IF NOT xNoFire THEN
    xFireLock := TRUE;
ELSIF NOT xFault THEN
    xFireLock := FALSE;
END_IF
