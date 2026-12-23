// Test bench of the four applications: plays the field with short times. Simulation only.

PROGRAM PRG_Apps
VAR
    xPlay : BOOL := TRUE;               // FALSE: the tests set the field values themselves
    // 1. Boiler room
    fbBoilers : FB_BoilerRoom := (tStageUp := T#4S, tStageDown := T#3S, tPumpRunOn := T#2S, tLeadChange := T#60S);
    xBoEnable, xBoQuit, xBoFault1, xBoFault2, xBoOutFault, xBoSupFault : BOOL;
    xBoSafety : BOOL := TRUE;
    rBoOutside : REAL := 5.0;
    rBoSupply : REAL := 25.0;
    // 2. Air handling
    fbAir : FB_AirHandling := (tDamper := T#5S, tFanProof := T#3S, tRunOn := T#3S, tTn := T#10S);
    xAhEnable, xAhQuit, xAhDirty, xAhDamperStuck, xAhFanStop : BOOL;
    xAhNoFire : BOOL := TRUE;
    xAhNoFrost : BOOL := TRUE;
    xAhDamperOpen, xAhRun : BOOL;
    rAhOutside : REAL := 2.0;
    rAhExtract : REAL := 21.0;
    rAhSupply : REAL := 15.0;
    fbAhDamper, fbAhFan : TON;
    // 3. Light zone
    fbLight : FB_LightZone := (tOffDelay := T#5S, tStandby := T#4S, tDaylight := T#4S, tDusk := T#3S);
    xLzPresence, xLzUp, xLzDown, xLzOff, xLzSensorFault : BOOL;
    rLzDaylight : REAL := 100.0;
    rLzLux : REAL;
    // 4. Energy
    fbEnergy : FB_EnergyLog := (uiPeriod := 1, tMeterLost := T#3S);
    xEnValid : BOOL := TRUE;
    xEnOnline, xEnSent, xEnQuit : BOOL;
    rEnPower : REAL := 12.0;
    lrEnCounter : LREAL := 1000.0;
    dtEnNow : DT := DT#2026-12-31-23:57:30;
    fbEnClock, fbEnServer : TON;
    udiEnDelivered : UDINT;
END_VAR

// ----- implementation -----
IF xPlay THEN
    // Boilers warm the water, the building cools it
    rBoSupply := rBoSupply + (BOOL_TO_REAL(fbBoilers.xBoiler1) + BOOL_TO_REAL(fbBoilers.xBoiler2)) * 0.12
        - (rBoSupply - 20.0) * 0.0025;
    // Damper 2 s, fan feedback 1 s
    fbAhDamper(IN := fbAir.xDamper AND NOT xAhDamperStuck, PT := T#2S, Q => xAhDamperOpen);
    fbAhFan(IN := fbAir.xSupplyFan AND NOT xAhFanStop, PT := T#1S, Q => xAhRun);
    rAhSupply := rAhSupply + 0.02 * (rAhOutside + fbAir.rRecovery / 100.0 * 0.7 * (rAhExtract - rAhOutside)
        + fbAir.rHeating * 0.25 - fbAir.rCooling * 0.12 - rAhSupply);
    rLzLux := rLzDaylight + fbLight.rLevel * 6.0;
    // One minute each second
    fbEnClock(IN := NOT fbEnClock.Q, PT := T#1S);
    IF fbEnClock.Q THEN
        dtEnNow := dtEnNow + T#1M;
        lrEnCounter := lrEnCounter + REAL_TO_LREAL(rEnPower) / 60.0;
    END_IF
    fbEnServer(IN := fbEnergy.xSend AND xEnOnline AND NOT xEnSent, PT := T#300MS);
    xEnSent := fbEnServer.Q;
    IF xEnSent THEN
        udiEnDelivered := udiEnDelivered + 1;
    END_IF
END_IF

fbBoilers(xEnable := xBoEnable, xQuit := xBoQuit, xSafetyOk := xBoSafety, rOutside := rBoOutside, xOutsideFault := xBoOutFault,
    rSupply := rBoSupply, xSupplyFault := xBoSupFault, xBoiler1Fault := xBoFault1, xBoiler2Fault := xBoFault2);

fbAir(xEnable := xAhEnable, xQuit := xAhQuit, xNoFire := xAhNoFire, xNoFrost := xAhNoFrost, xDamperOpen := xAhDamperOpen,
    xSupplyFanRuns := xAhRun, xExtractFanRuns := xAhRun, xFilterDirty := xAhDirty, rSupply := rAhSupply,
    rExtract := rAhExtract, rOutside := rAhOutside);

fbLight(xPresence := xLzPresence, rLux := rLzLux, xLuxFault := xLzSensorFault, xUp := xLzUp, xDown := xLzDown, xCentralOff := xLzOff);

fbEnergy(xValid := xEnValid, lrCounter := lrEnCounter, dtNow := dtEnNow, xOnline := xEnOnline,
    xSent := xEnSent, xQuit := xEnQuit, rPowerLimit := 36.0);

// Push buttons of the screens: used once
xBoQuit := FALSE;
xAhQuit := FALSE;
xLzUp := FALSE;
xLzDown := FALSE;
xLzOff := FALSE;
xEnQuit := FALSE;
