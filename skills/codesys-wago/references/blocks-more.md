# More block cards

98 cards that complete `blocks.md`: what the block does, a call that builds, and what to watch for. In our own words, from the calls and the documentation read locally.

**Conditions.** Every call was built on a PFC200 750-8212 with CODESYS 3.5.22.10, December 2026, with the newest library versions installed then. **Nothing here was run**, except the cards with a "Seen" line: no simulation of these calls, no module connected. For other controllers see `compatibility.md`. Only the useful pins are shown.

Find a card: `grep -n "^### " references/blocks*.md`, then read that card only.

**Read this first**

- The `VAR` line gives the exact types. **A module or port type needs the library in front**: `WagoAppSMI.WagoTypesModule_753_163x.I_Module_753_163x`. Without it the build stops with C77.
- The port itself is the module object of the device tree, for example `COM1` or `_753_1630`. The calls use an input of the program for it.
- One master instance for each module, called once per cycle. Device blocks find it by its port number.
- In-out pins refuse constants, `TRUE` included: C39 when missing, C41 when a constant is given.
- In a project with many `_FR` libraries the build also asked for `WagoVisuIcons` 1.1.0.8, not installed. The calls had no error. The library that asks for it was not found. See `compatibility.md`.

## Lighting, blinds, weather

### FbDimDoubleButton
WagoAppBuilding. Dimmer with two buttons, up and down. A short press switches, a long press dims.
```
VAR fbDim2 : WagoAppBuilding.FbDimDoubleButton; typDim : WagoAppBuilding.typConfigDim; END_VAR
fbDim2(xOnAndStepUp := xBrighter, xOffAndStepDown := xDarker, xCentralOn := xAllOn, xCentralOff := xAllOff,
    typConfigParameters := typDim, rRecoveryValue := rRecovery, xSwitchActuator => xLamp, wActuatorAnalog => wDim);
```
**Watch:** `rRecoveryValue` is an in-out: declare a variable, RETAIN if the level must survive a power cut.

### FbWindAlarm
WagoAppBuilding. Wind alarm with two thresholds, wind and squall, and separate on and off delays.
```
VAR fbWind : WagoAppBuilding.FbWindAlarm; typWind : WagoAppBuilding.typConfigWindAlarm; END_VAR
fbWind(rWindVelocity := rWind, typConfigParameters := typWind, xWindAlarm => xWindAlarm);
```
**Watch:** The alarm stays for the off delay, 15 min by default. Test it on site with a lower threshold.

### FbBasicWeatherProtection
WagoAppBuilding. One safety output from wind, rain and frost, for shades. Use `FbAdvanceWeatherProtection` to weight the wind by direction.
```
VAR fbWeather : WagoAppBuilding.FbBasicWeatherProtection; typWeather : WagoAppBuilding.typConfigWeatherProtection; END_VAR
fbWeather(rWindVelocity := rWind, rTemperature := rOutside, xRain := xRain,
    typConfigParameters := typWeather, xSafety => xSafe);
```
**Watch:** Connect `xSafety` to `xSafety` of `FbSunshadeActuator`.

### FbCalculateSunPosition
WagoAppBuilding. Sun azimuth and elevation from UTC time and place.
```
VAR fbSunPos : WagoAppBuilding.FbCalculateSunPosition; END_VAR
fbSunPos(dtUTC_Time := dtUtc, rLatitude := 46.6, rLongitude := -0.4, rAzimuth => rAzimuth, rElevation => rElevation);
```
**Watch:** The time is UTC, not local. The default place is in Germany: always set latitude and longitude.

### FbCalculateSunriseSunset
WagoAppBuilding. Sunrise and sunset, in local time from UTC, time zone and summer time.
```
VAR fbSunRise : WagoAppBuilding.FbCalculateSunriseSunset; END_VAR
fbSunRise(dtUTC_Time := dtUtc, rTimeZone := rTimeZone, xDST := xDst, rLatitude := 46.6, rLongitude := -0.4,
    dtSunrise => dtSunrise, dtSunset => dtSunset);
```
**Watch:** Same place defaults as above.

### FbControlLightScene
WagoAppBuilding. Up to ten light scenes, with learning of the present levels.
```
VAR fbScene : WagoAppBuilding.FbControlLightScene; typLevels : WagoAppBuilding.typLightGroup; typScenes : WagoAppBuilding.typLightScenes; END_VAR
fbScene(xScene1 := xScene1, xScene2 := xScene2, xLearnScene := xLearn, aLearnSceneValues := typLevels,
    typLightScenes := typScenes);
```
**Watch:** `typLightScenes` is an in-out: keep it RETAIN or PERSISTENT, or the scenes are lost.

### FbEvaluateMultipleClicks
WagoAppBuilding. Recognizes a double (or n-fold) click and the single click.
```
VAR fbClicks : WagoAppBuilding.FbEvaluateMultipleClicks; END_VAR
fbClicks(xButton := xButton, bNumberOfClicks := 2, tPeriodToClick := T#500MS, xMultipleClick => xDouble, xFewerClick => xSingle);
```
**Watch:** The single click only comes after `tPeriodToClick`: the light reacts late.

### FbAdvancedLatchingRelay
WagoAppBuilding. Latching relay that keeps its state in a variable of yours, with feedback input.
```
VAR fbRelay2 : WagoAppBuilding.FbAdvancedLatchingRelay; END_VAR
fbRelay2(xButton := xButton, xCentralOn := xAllOn, xCentralOff := xAllOff, xRecoveryValue := xLampKeep, xSwitchActuator => xLamp2);
```
**Watch:** With a RETAIN variable the light comes back on after a power cut: decide if this is wanted.

### FbMacroTwilightControl
WagoAppBuilding. Switches a light by outside brightness.
```
VAR fbTwilight : WagoAppBuilding.FbMacroTwilightControl; typTwilight : WagoAppBuilding.typConfigTwilightControl; END_VAR
fbTwilight(xEnable := TRUE, rIlluminance := rLux, typConfigParameters := typTwilight, xSwitchActuator => xLamp3);
```
**Watch:** Set thresholds and delays in the configuration structure.

### FbMacroAutomaticLights
WagoAppBuilding. Light on presence only, with off delay.
```
VAR fbAutoLight : WagoAppBuilding.FbMacroAutomaticLights; typAuto : WagoAppBuilding.typConfigAutomaticLights; END_VAR
fbAutoLight(xPresence := xPresence, typConfigParameters := typAuto, xSwitchActuator => xLamp4);
```

### FbSunshadeAutomaticSolarControl
WagoAppBuilding. Shade position from brightness: anti-glare, waiting, parking.
```
VAR fbSolar : WagoAppBuilding.FbSunshadeAutomaticSolarControl; typSolar : WagoAppBuilding.typConfigAutomaticSolarControl; typSunCmd : WagoAppBuilding.typSunshade; END_VAR
fbSolar(xEnable := TRUE, rIlluminance := rLux, typConfigParameters := typSolar, typAutomaticSunshade => typSunCmd);
```
**Watch:** Gives a command structure for `FbSunshadeActuator`, not relays.


## Air handling

### FbStartStop
WagoAppBuildingHVAC. Enables a plant from schedule, automatic, manual and fault.
```
VAR fbPlant : WagoAppBuildingHVAC.FbStartStop; END_VAR
fbPlant(xSwitchOn := xSchedule, xAuto := xAuto, xManual := xManual, xSystemError := xFault, xEnableSystem => xRun, xSystemOk => xOk);
```

### FbFan_2Level
WagoAppBuildingHVAC. Two-speed fan with contactor feedback, protection, belt monitoring and hours.
```
VAR fbFan2 : WagoAppBuildingHVAC.FbFan_2Level; typFan : WagoAppBuildingHVAC.typConfigFan; END_VAR
fbFan2(xEnableSystem := xRun, xEnableFan := xReq, xSpeedLevel1 := NOT xHigh, xSpeedLevel2 := xHigh, xRepairSwitch := xRepairOk,
    xMotorProtection := xMotorOk, typConfigParameters := typFan, xQuit := xQuit, dwOperatingMinutes := dwFanMin,
    xLevel1 => xK1, xLevel2 => xK2, xErrorFan => xFanFault);
```
**Watch:** `xRepairSwitch` and `xMotorProtection` are healthy at TRUE.

### FbFan_FC
WagoAppBuildingHVAC. Fan on a frequency converter, speed in percent, with bypass.
```
VAR fbFanFc : WagoAppBuildingHVAC.FbFan_FC; typFanFc : WagoAppBuildingHVAC.typConfigFanFC; END_VAR
fbFanFc(xEnableSystem := xRun, xEnableFan := xReq, rSpeedFan := rSpeed, xRepairSwitch := xRepairOk, xMotorProtection := xMotorOk,
    xErrorFC := xFcFault, typConfigParameters := typFanFc, xQuit := xQuit, dwOperatingMinutes := dwFcMin, xFC => xFcOn, rY_Fan => rYFan);
```
**Watch:** `xErrorFC` is TRUE on fault, unlike the protection inputs.

### Fb2PointDamper
WagoAppBuildingHVAC. Open/close damper with limit switches and run-time monitoring.
```
VAR fbDamper : WagoAppBuildingHVAC.Fb2PointDamper; typDamper : WagoAppBuildingHVAC.typConfig2PointDamper; END_VAR
fbDamper(xEnableSystem := xRun, xOpenDamper := TRUE, xLimitSwitchOpen := xOpenSw, xLimitSwitchClose := xCloseSw,
    typConfigParameters := typDamper, xQuit := xQuit, xDamper => xDamperOpen, xError => xDamperFault);
```
**Watch:** Without limit switches, check in the configuration how the monitoring is switched off.

### FbContinuousDamper
WagoAppBuildingHVAC. Modulating damper with position feedback and monitoring.
```
VAR fbDamperMod : WagoAppBuildingHVAC.FbContinuousDamper; typDamperMod : WagoAppBuildingHVAC.typConfigContinuousDamper; END_VAR
fbDamperMod(xEnableSystem := xRun, rReferencePosition := rPos, rActualPosition := rPosFb,
    typConfigParameters := typDamperMod, xQuit := xQuit, dwOperatingMinutes := dwDamperMin, rY => rYDamper);
```

### FbAntifreezeWater
WagoAppBuildingHVAC. Water-side frost protection of a heating coil, with flushing before start.
```
VAR fbFrostWater : WagoAppBuildingHVAC.FbAntifreezeWater; typFrostWater : WagoAppBuildingHVAC.typConfigAntifreezeWater; END_VAR
fbFrostWater(xEnableSystem := xRun, rOutsideTemperature := rOutside, rReturnTemperature := rReturn,
    typConfigParameters := typFrostWater, xQuit := xQuit, xFlushOk => xFlushOk, rY_Flush => rYFlush, xFrostAlarmWater => xFrost);
```
**Watch:** A hardware frost thermostat acting on the fan stays necessary.

### FbFilterMonitoring
WagoAppBuildingHVAC. Filter message from a differential pressure switch, with delay.
```
VAR fbFilter : WagoAppBuildingHVAC.FbFilterMonitoring; END_VAR
fbFilter(xFilter := xFilterDp, tOnDelay := T#30S, xQuit := xQuit, xMaintenance => xFilterOld);
```
**Watch:** `xMaintenance` stays until `xQuit`.

### FbPlateHeatExchanger
WagoAppBuildingHVAC. Plate heat exchanger with bypass damper and icing protection.
```
VAR fbPlate : WagoAppBuildingHVAC.FbPlateHeatExchanger; END_VAR
fbPlate(xEnable := xRun, rY_EnergyRecovery := rYRecovery, rExitAirTemperature := rExhaust,
    xDifferentialPressureMonitor := xDpOk, xQuit := xQuit, rY_DamperSupplyAir => rYSupply);
```
**Watch:** `rExitAirTemperature` drives the icing protection: connect the real sensor.

### FbRotaryHeatExchanger
WagoAppBuildingHVAC. Rotary heat exchanger with monitoring.
```
VAR fbWheel : WagoAppBuildingHVAC.FbRotaryHeatExchanger; typWheel : WagoAppBuildingHVAC.typConfigRotaryHeatExchanger; END_VAR
fbWheel(xEnable := xRun, rY_EnergyRecovery := rYRecovery, xDifferentialPressureMonitor := xDpOk,
    typConfigParameters := typWheel, xQuit := xQuit, dwOperatingMinutes := dwWheelMin, rY_RotaryHeatExchanger => rYWheel);
```

### FbCollectiveMalfunction
WagoAppBuildingHVAC. Collects the faults of the plant: horn, lamp and stop.
```
VAR fbFaults : WagoAppBuildingHVAC.FbCollectiveMalfunction; END_VAR
fbFaults(xEnableSystem := xRun, xErrorFanSupplyAir := xFanFault, xFrostAlarmAir := xFrostAir, xFrostAlarmWater := xFrost,
    xFireAlarm := xFire, xQuit := xQuit, xHorn => xHorn, xSignalLamp => xLamp, xSystemError => xFault);
```
**Watch:** `xStartupError` and the damper faults have their own inputs: connect those you have.

### FbCascadeController
WagoAppBuildingHVAC. Room (or exhaust) controller that gives the supply setpoint.
```
VAR fbCascade : WagoAppBuildingHVAC.FbCascadeController; typCascade : WagoAppBuildingHVAC.typConfigCascadeController; END_VAR
fbCascade(xEnable := xRun, rReferenceValue := rRoomSet, rActualValue := rRoom, typConfigParameters := typCascade,
    rReferenceValueSlaveController => rSupplySet);
```
**Watch:** Limits of the supply temperature are in the configuration.

### FbMinFreshAir
WagoAppBuildingHVAC. Minimum fresh air share by outside temperature.
```
VAR fbFresh : WagoAppBuildingHVAC.FbMinFreshAir; typFresh : WagoAppBuildingHVAC.typConfigMinFreshAir; END_VAR
fbFresh(rOutsideTemperature := rOutside, typConfigParameters := typFresh, rY_MinFreshAir => rFreshMin);
```
**Watch:** A comfort and hygiene minimum set by the designer comes first.

### FbSummerNightVentilation
WagoAppBuildingHVAC. Free cooling at night in summer.
```
VAR fbNight : WagoAppBuildingHVAC.FbSummerNightVentilation; typNight : WagoAppBuildingHVAC.typConfigSummerNightVentilation; END_VAR
fbNight(xEnable := TRUE, xEnableSystem := xRun, xSystemOk := xOk, rReferenceValueRoom := rRoomSet, rRoomTemperature := rRoom,
    rOutsideTemperature := rOutside, typConfigParameters := typNight, xNightVentilation => xNight);
```
**Watch:** Needs `xEnableSystem` and `xSystemOk` from the plant.

### FbEnthalpy
WagoAppBuildingHVAC. Water content, dew point and enthalpy from temperature and humidity.
```
VAR fbEnthalpy : WagoAppBuildingHVAC.FbEnthalpy; END_VAR
fbEnthalpy(rTemperature := rTemp, rRelativeHumidity := rRh, rDewpointTemperature => rDew);
```
**Watch:** Pressure is 1013 by default: adapt it to the altitude.

### FbHumidifier
WagoAppBuildingHVAC. Humidifier with humidistat, fault and hours.
```
VAR fbHumid : WagoAppBuildingHVAC.FbHumidifier; END_VAR
fbHumid(xEnable := xRun, rY := rYHum, xHumidistat := TRUE, xQuit := xQuit, dwOperatingMinutes := dwHumMin,
    xHumidifying => xHum, rY_Humidifying => rYHumOut);
```
**Watch:** The humidistat is a safety limit: TRUE means healthy.


## Heating, cooling, hot water

### FbStartStopHeatingCircuit
WagoAppBuildingHVAC. Start, stop and comfort mode of a heating circuit, with heating season and start optimization.
```
VAR fbCircuit : WagoAppBuildingHVAC.FbStartStopHeatingCircuit; typCircuit : WagoAppBuildingHVAC.typConfigStartStopHeatingCircuit; typOptim : WagoAppBuildingHVAC.typConfigStartStopOptimization; END_VAR
fbCircuit(xAuto := xAuto, xManual := xManual, xSwitchOnComfortMode := xComfort, rRoomTemperature := rRoom,
    rDampedOutsideTemperature := rDamped, rAveragedOutsideTemperature := rMean, typConfigParameters := typCircuit,
    typConfigStartStopOptimization := typOptim, xEnableSystem => xRun, xComfortMode => xComfortOn, xHeatingPeriod => xSeason);
```
**Watch:** Two temperatures are expected: damped and averaged outside. See the two cards below.

### FbCalculatedSupplyTemperature
WagoAppBuildingHVAC. Supply setpoint from the heating curve, with comfort and reduced modes and a ramp.
```
VAR fbSupply : WagoAppBuildingHVAC.FbCalculatedSupplyTemperature; typSupply : WagoAppBuildingHVAC.typConfigCalculatedSupplyTemperature; END_VAR
fbSupply(xEnable := xRun, xComfortMode := xComfortOn, rOutsideTemperature := rDamped, rSupplyTemperature := rSupply,
    typConfigParameters := typSupply, rReferenceSupplyTemperature => rSupplySet);
```
**Watch:** `FbHeatingCharacteristics` is the simple curve alone.

### FbDampedTemperature
WagoAppBuildingHVAC. Outside temperature damped by the building inertia.
```
VAR fbDamped : WagoAppBuildingHVAC.FbDampedTemperature; typDamped : WagoAppBuildingHVAC.typConfigDampedTemperature; END_VAR
fbDamped(rTemperature := rOutside, typConfigParameters := typDamped, rDampedTemperature => rDamped);
```
**Seen in simulation:** starts at the actual temperature. One value every `tTimeSlot / bBuffersize`, plus two task cycles: nothing over an hour, but 10 s in 10 values gave one value every 1.11 s with a 50 ms task.

### FbAveragedOutsideTemperature
WagoAppBuildingHVAC. Mean outside temperature over several days, for the season change.
```
VAR fbAverage : WagoAppBuildingHVAC.FbAveragedOutsideTemperature; END_VAR
fbAverage(rOutsideTemperature := rOutside, dtActualTime := dtNow, bNumberOfDays := 3, rAveragedOutsideTemperature := rMeanKeep);
```
**Watch:** The in-out value should be RETAIN, otherwise the mean starts again after a restart.

### FbCoolingCharacteristics
WagoAppBuildingHVAC. Cooling curve: supply setpoint from outside temperature.
```
VAR fbCool : WagoAppBuildingHVAC.FbCoolingCharacteristics; typCool : WagoAppBuildingHVAC.typConfigCoolingCharacteristics; END_VAR
fbCool(rOutsideTemperature := rDamped, typConfigParameters := typCool, rReferenceSupplyTemperature => rColdSet);
```
**Watch:** Add a dew point limit for cooling ceilings.

### FbDHWController
WagoAppBuildingHVAC. Hot water tank charging with two sensors, valve and priority.
```
VAR fbDhw : WagoAppBuildingHVAC.FbDHWController; typDhw : WagoAppBuildingHVAC.typConfigDHWController; END_VAR
fbDhw(rReferenceDHWTemperature := rDhwSet, rUpperStorageTankTemperature := rTop, rLowerStorageTankTemperature := rBottom,
    rSupplyTemperature := rSupply, typConfigParameters := typDhw, xQuit := xQuit, xChargingPump => xCharge, rValvePosition => rValve);
```
**Watch:** For legionella add `FbAntiLegionella`. The scald protection is not in this block.

### FbValveAndPump
WagoAppBuildingHVAC. Mixing valve and circuit pump together, with anti-seize run.
```
VAR fbValvePump : WagoAppBuildingHVAC.FbValveAndPump; typValvePump : WagoAppBuildingHVAC.typConfigValveAndPump; END_VAR
fbValvePump(xEnablePump := xRun, rValvePosition := rValve, rOutsideTemperature := rOutside, xRepairSwitch := xRepairOk, xMotorProtection := xMotorOk,
    typConfigParameters := typValvePump, xQuit := xQuit, dwOperatingMinutes := dwPumpMin, xPump => xPump, rY_Valve => rYValve);
```

### FbPumpFC
WagoAppBuildingHVAC. Pump on a frequency converter.
```
VAR fbPumpFc : WagoAppBuildingHVAC.FbPumpFC; typPumpFc : WagoAppBuildingHVAC.typConfigPumpFC; END_VAR
fbPumpFc(xEnablePump := xRun, rSpeedPump := rSpeed, xRepairSwitch := xRepairOk, xMotorProtection := xMotorOk,
    typConfigParameters := typPumpFc, xQuit := xQuit, dwOperatingMinutes := dwFcMin, xFC => xFcOn, rY_Pump => rYPump);
```

### FbModulatingBoiler
WagoAppBuildingHVAC. Modulating boiler: burner enable, load, boiler pump and return temperature hold.
```
VAR fbBoiler : WagoAppBuildingHVAC.FbModulatingBoiler; typBoiler : WagoAppBuildingHVAC.typConfigModulatingBoiler; typState1 : WagoAppBuildingHVAC.typStatusBoiler; END_VAR
fbBoiler(xAuto := xAuto, xManual := xManual, xSwitchOnBoiler := xB1, xSafetyChain := xChainOk, rReferenceBoilerTemperature := rBoilerSet,
    rActualBoilerTemperature := rBoiler, rActualReturnTemperature := rReturn, typConfigParameters := typBoiler, xQuit := xQuit,
    dwOperatingMinutes := dwBoilerMin, xEnableBurner => xBurner, rY_Burner => rYBurner, xBoilerPump => xBoilerPump, typStatusBoiler => typState1);
```
**Watch:** Burner safety chain and limit thermostats stay in hardware.

### Fb2BoilerStrategy
WagoAppBuildingHVAC. Sequence of two boilers with lead change and overheating protection.
```
VAR fbTwoBoilers : WagoAppBuildingHVAC.Fb2BoilerStrategy; typTwoBoilers : WagoAppBuildingHVAC.typConfig2BoilerStrategy; typState1 : WagoAppBuildingHVAC.typStatusBoiler; typState2 : WagoAppBuildingHVAC.typStatusBoiler; END_VAR
fbTwoBoilers(bLeadBoiler := 1, rReferenceSystemSupplyTemperature := rSupplySet, rActualSystemSupplyTemperature := rSupply,
    typConfigParameters := typTwoBoilers, typStatusBoiler1 := typState1, typStatusBoiler2 := typState2,
    xSwitchOnBoiler1 => xB1, xSwitchOnBoiler2 => xB2, rReferenceTemperatureBoiler => rBoilerSet);
```
**Watch:** Connect the status structures from the boiler blocks.

### FbLimitController
WagoAppBuildingHVAC. Limiting controller, for example a minimum supply temperature.
```
VAR fbLimit : WagoAppBuildingHVAC.FbLimitController; typLimit : WagoAppBuildingHVAC.typConfigLimitController; END_VAR
fbLimit(rReferenceValue := rTarget, rActualValue := rSupply, typConfigParameters := typLimit, rY => rYLimit);
```

### FbRamp
WagoAppBuildingHVAC. Ramp on a setpoint.
```
VAR fbRamp : WagoAppBuildingHVAC.FbRamp; typRamp : WagoAppBuildingHVAC.typConfigRamp; END_VAR
fbRamp(rInput := rTarget, typConfigParameters := typRamp, rOutput => rRamped);
```
**Watch:** `xEnable` is TRUE by default.

### FbMinMidMax
WagoAppBuildingHVAC. Minimum, mean and maximum of up to six values.
```
VAR fbMinMax : WagoAppBuildingHVAC.FbMinMidMax; END_VAR
fbMinMax(bNumber := 3, rValue_1 := rT1, rValue_2 := rT2, rValue_3 := rT3, rMinValue => rLow, rAverageValue => rMid, rMaxValue => rHigh);
```
**Watch:** Set `bNumber`, or the unused zeros count.

### FbPIDSingleRoomController
WagoAppBuildingHVAC. Single-room PID with comfort, standby, night, window contact and dew point.
```
VAR fbRoom : WagoAppBuildingHVAC.FbPIDSingleRoomController; typRoom : WagoAppBuildingHVAC.typConfigPIDSingleRoomController; END_VAR
fbRoom(rRoomTemperature := rRoom, xComfortStandby := xComfortOn, xNightMode := xNight, xWindowContact := xWindow,
    rReferenceComfort := 21.0, typConfigParameters := typRoom, rY_Heating => rYHeat, rY_Cooling => rYCool);
```
**Watch:** Outputs in percent and in 0..32767.


### FbAverageMovingFilter
WagoAppControlSuite. Moving average, one sample for each call. **Not reliable in version 1.0.2.2.**
```
VAR fbAvg : WagoAppControlSuite.FbAverageMovingFilter; xReset : BOOL; END_VAR
IF xSample THEN fbAvg(rIn := rValue, wCount := 5, xReset := xReset, rY => rAverage); END_IF
```
**Seen in simulation**, with `wCount` 5 and a constant input of 10: 0, then 15 at the start, and about ten samples to follow a step. **Watch:** write the average in plain ST, with an array of samples and an index.

### FbTemperatureControlContinous_01
WagoAppControlSuite. Temperature controller with auto-tuning and a continuous output.
```
VAR fbCtl : WagoAppControlSuite.FbTemperatureControlContinous_01; typCtl : WagoAppControlSuite.typTempConfiguration_01; xTune, xReset : BOOL; END_VAR
fbCtl(xEnable := xEnable, rActualValue := rTemperature, rSetpointValue := rSet, tSampleRate := T#1S, rOutputMin := 0.0, rOutputMax := 100.0,
    typTempConfiguration := typCtl, xEnableAutoTune := xTune, xReset := xReset, rY => rOutput, xError => xError);
```
**Seen in simulation**, without auto-tuning, with `xUseExternalControlParameter` and gains chosen by hand, on a first-order model: with the other options at their default, it oscillated around 60 for a setpoint of 50, output 0 or 100. With `xDisablePT1D_Part` it was only at 45 after 9 minutes. Cause not found. **Watch:** this block is made for auto-tuning. For a plain PID with known gains use `FbPIDController` (`blocks.md`), which reached 50.0 on the same model.

## Buses, meters, sensors

### FbSMI_Master
WagoAppSMI. SMI master, one instance for each module.
```
VAR fbSmi : WagoAppSMI.FbSMI_Master; portSmi : WagoAppSMI.WagoTypesModule_753_163x.I_Module_753_163x; END_VAR
fbSmi(I_Port := portSmi, bPortSMI := 1);
```
**Watch:** All SMI blocks in one task.

### FbSMI_Move_Pos
WagoAppSMI. Moves an SMI motor to a position in percent.
```
VAR fbSmiPos : WagoAppSMI.FbSMI_Move_Pos; END_VAR
fbSmiPos(bPortSMI := 1, xStart := xStart, bAddress := 1, rPosition := 50.0, xReady => xReady);
```
**Watch:** `xStart` works on a rising edge, and a failed command is repeated up to twice. `wGroup` addresses several motors at once.

### FbMpbusMaster
WagoAppMP_Bus. MP-Bus master, one instance for each module.
```
VAR fbMp : WagoAppMP_Bus.FbMpbusMaster; portMp : WagoAppMP_Bus.WagoTypesModule_750_643.I_Module_750_643; END_VAR
fbMp(I_Port := portMp, bPortMpBus := 1);
```

### FbMpBusDamperAndLinearActuator
WagoAppMP_Bus. Belimo damper or linear actuator: setpoint, position, sensor value.
```
VAR fbMpDamper : WagoAppMP_Bus.FbMpBusDamperAndLinearActuator; END_VAR
fbMpDamper(xEnable := TRUE, bPortMpBus := 1, bAddress := 1, tCycleTime := T#5S, rPosition := rPos, rOutPosition => rPosFb);
```
**Watch:** The actuator address must be set first with `FbMpBusAddressing` or the vendor tool.

### FbMpBusRoomSensor
WagoAppMP_Bus. MP-Bus room sensor: temperature, humidity, CO2, VOC.
```
VAR fbMpRoom : WagoAppMP_Bus.FbMpBusRoomSensor; END_VAR
fbMpRoom(xEnable := TRUE, bPortMpBus := 1, bAddress := 2, rTemperature => rRoom, rCO2 => rCo2);
```
**Watch:** Read the fault output of each sensor before using the value.

### FbMBusMaster
WagoAppM_Bus. M-Bus master, one instance for each module.
```
VAR fbMbus : WagoAppM_Bus.FbMBusMaster; portMbus : WagoAppM_Bus.WagoTypesModule_753_649.I_Module_753_649; END_VAR
fbMbus(I_Port := portMbus, bPortMBus := 1);
```

### FbMBusHeat
WagoAppM_Bus. Heat meter over M-Bus. `xStart` is set by you and reset by the block.
```
VAR fbHeatMeter : WagoAppM_Bus.FbMBusHeat; END_VAR
fbHeatMeter(bPortMBus := 1, dwAddress := 5, xStart := xReadHeat, xUpdate => xNewHeat);
IF xNewHeat THEN
    sHeat := fbHeatMeter.typEnergy.sValue;
END_IF
```
**Watch:** Values are texts with a unit and a power of ten (`sPof10`): convert before calculating. Battery meters allow few readings a day.

### FbMBusWater
WagoAppM_Bus. Water meter over M-Bus.
```
VAR fbWaterMeter : WagoAppM_Bus.FbMBusWater; END_VAR
fbWaterMeter(bPortMBus := 1, dwAddress := 6, xStart := xReadWater, xUpdate => xNewWater);
IF xNewWater THEN
    sVolume := fbWaterMeter.typVolume.sValue;
END_IF
```
**Watch:** Same remarks.

### FbGateway
WagoAppEnocean. EnOcean gateway on a serial port. The device blocks refer to it by port number.
```
VAR fbRadio : WagoAppEnocean.FbGateway; portRs : WagoAppPlcModbus.WagoTypesCom.I_WagoSysComBase; END_VAR
fbRadio(I_Port := portRs, bPortEnOcean := 1);
```

### FbEnoceanF60201_RockerSwitch_2_Rocker
WagoAppEnocean. EnOcean rocker switch, profile F6-02-01, two rockers.
```
VAR fbRocker : WagoAppEnocean.FbEnoceanF60201_RockerSwitch_2_Rocker; END_VAR
fbRocker(bPortEnOcean := 1, dwID := dwRocker, xButton_AI => xKeyOn, xButton_AO => xKeyOff);
```
**Watch:** The pins end with the letter O, not the digit zero: `xButton_AO`. Outputs are TRUE while pressed.

### FbEnoceanA50205_TempSensor
WagoAppEnocean. EnOcean temperature sensor, profile A5-02-05.
```
VAR fbRadioTemp : WagoAppEnocean.FbEnoceanA50205_TempSensor; END_VAR
fbRadioTemp(bPortEnOcean := 1, dwID := dwTempId, tTimeOut := T#60M, xValid => xTempOk, rTemperature => rRadioTemp);
```
**Watch:** `xValid` falls after `tTimeOut` without telegram: use it.

### FbEnoceanA51401_Window_DoorSensor
WagoAppEnocean. EnOcean window or door contact, profile A5-14-01. State in `typWindow_OpenClose`.
```
VAR fbWindow : WagoAppEnocean.FbEnoceanA51401_Window_DoorSensor; END_VAR
fbWindow(bPortEnOcean := 1, dwID := dwWindowId);
```

### FbGenibusMaster
WagoAppSerial_GENIbus. GENIbus master for Grundfos pumps, RS-485.
```
VAR fbGeni : WagoAppSerial_GENIbus.FbGenibusMaster; portRs : WagoAppPlcModbus.WagoTypesCom.I_WagoSysComBase; END_VAR
fbGeni(I_Port := portRs, bPortGENIbus := 1);
```

### FbGENIbusMagna3_Pump
WagoAppSerial_GENIbus. Grundfos MAGNA3: values, and control when `xReadOnly` is FALSE. Values are structures with `rValue` and a unit text.
```
VAR fbMagna : WagoAppSerial_GENIbus.FbGENIbusMagna3_Pump; END_VAR
fbMagna(xEnable := TRUE, bPortGENIbus := 1, bAddress := 231, xReadOnly := TRUE, xAlarm => xPumpAlarm);
rHead := fbMagna.typPump_Head.rValue;
```
**Watch:** 231 is the default address. The documentation counts addresses in two ways, 1 to 32 and 231 upwards: check on site. `xReadOnly` puts the pump in local mode.

### FbThiesMaster
WagoSolThies. Modbus master for Thies sensors.
```
VAR fbThies : WagoSolThies.FbThiesMaster; portRs : WagoAppPlcModbus.WagoTypesCom.I_WagoSysComBase; END_VAR
fbThies(I_Port := portRs, bPortThies := 1, udiBaudrate := 9600);
```
**Watch:** Other Modbus devices can not share this master.

### FbThiesClimaSensorUS
WagoSolThies. Thies Clima Sensor US: wind, temperature, humidity, pressure.
```
VAR fbStation : WagoSolThies.FbThiesClimaSensorUS; typStation : WagoSolThies.typThiesClimaSensorUS; END_VAR
fbStation(bPortThies := 1, bSlaveAddress := 1, tCycleTime := T#5S, typThiesClimaSensorUS => typStation);
```
**Watch:** Each value has its own error flag.

### FbDaliMaster
WagoAppDALI. DALI master, one instance for each module or port.
```
VAR fbDali : WagoAppDALI.FbDaliMaster; portDali : WagoAppDALI.WagoTypesModule_753_647.I_Port_753_647; END_VAR
fbDali(bPortDALI := 1, I_Port := portDali);
```
**Watch:** All other DALI blocks find it by `bPortDALI`.

### FbDaliSwitchOnOff
WagoAppDALI. Switches a DALI address or group.
```
VAR fbDaliOnOff : WagoAppDALI.FbDaliSwitchOnOff; typGroup1 : WagoAppDALI.typBallast := (bAddress := 1, xIsGroup := TRUE, bPortDALI := 1); END_VAR
fbDaliOnOff(typBallast := typGroup1, xOn := xOn, xOff := xOff, rActualLevel => rLevel);
```
**Watch:** `typBallast` holds address, group flag and port.

### FbDaliDimDoubleButton
WagoAppDALI. DALI dimming with two buttons.
```
VAR fbDaliDim2 : WagoAppDALI.FbDaliDimDoubleButton; typGroup1 : WagoAppDALI.typBallast := (bAddress := 1, xIsGroup := TRUE, bPortDALI := 1); typDaliDim : WagoAppDALI.typDimDoubleButton; END_VAR
fbDaliDim2(typBallast := typGroup1, xOnAndStepUp := xUp, xOffAndStepDown := xDown, typConfigParameters := typDaliDim);
```

### FbDaliActualLevelControlGears
WagoAppDALI. Present level of all control gear on the line, in `aActualLevel`.
```
VAR fbDaliLevels : WagoAppDALI.FbDaliActualLevelControlGears; END_VAR
fbDaliLevels(bPortDALI := 1);
```
**Watch:** Polling a full line takes time and slows the other commands.

### FbDaliSensorPresence
WagoAppDALI. Presence from a DALI-2 sensor instance.
```
VAR fbDaliPresence : WagoAppDALI.FbDaliSensorPresence; typPresence : WagoAppDALI.typSensor := (bAddress := 0, bInstanceType := 3, bInstanceNumber := 0, bPortDali := 1); END_VAR
fbDaliPresence(typSensor := typPresence, xPresence => xPresence);
```
**Watch:** The instance type and number come from the sensor data sheet.

### FbAC_Compact_494
WagoAppPowerMeasurement. Three-phase measurement module 750-494.
```
VAR fb494 : WagoAppPowerMeasurement.FbAC_Compact_494; port494 : WagoAppPowerMeasurement.WagoTypesModule_75x_49x.I_Module_75x_494; END_VAR
fb494(xEnable := TRUE, I_Port := port494, tCycleTime := T#1S, xValid => xPowerOk, rTotalActivePower => rPower, rTotalActiveEnergy => rEnergy);
```
**Watch:** Set the current transformer ratio in the module settings before trusting power values.

### Fb787_87xGetData
WagoAppPowerSupply. Reads a WAGO 787-87x UPS over its serial interface: battery, buffer mode.
```
VAR fbUps : WagoAppPowerSupply.Fb787_87xGetData; portRs : WagoAppPlcModbus.WagoTypesCom.I_WagoSysComBase; END_VAR
fbUps(xEnable := TRUE, I_Port := portRs, xReset := xUpsReset, xDataValid => xUpsOk, rVoltageBattery => rBattery, xBufferMode => xOnBattery);
```
**Watch:** `xReset` is an in-out.

### FbPAC4200
WagoAppEnergyDevices. Siemens SENTRON PAC4200 over Modbus TCP.
```
VAR fbPac : WagoAppEnergyDevices.FbPAC4200; END_VAR
fbPac(xEnable := TRUE, bUnitID := 1, sHost := '192.168.1.60', wPort := 502, xValid => xPacOk);
rPacPower := fbPac.typOutputValues.rActivePower_L1;
```
**Watch:** Values are NaN until the first valid reading: test `xValid`.


## Network, files, system

### FbMbSimpleServerTcp
WagoAppPlcModbus. Modbus TCP server with four tables of yours.
```
VAR fbServer : WagoAppPlcModbus.FbMbSimpleServerTcp; END_VAR
fbServer(xOpen := TRUE, wPort := 502, bUnitId := 1, axDiscreteInputs := axDi, axCoils := axCoil,
    awInputRegisters := awIn, awHoldingRegisters := awHold);
```
**Watch:** The tables are passed directly, without `ADR`. The default port is 2000. There is no access control: restrict it with the firewall.

### FbHTTPs_Get_2
WagoAppHTTP. HTTPS GET. Address and answer are pointers with lengths.
```
VAR fbGet : WagoAppHTTP.FbHTTPs_Get_2; typTls : WagoAppHTTP.WagoTypesCurl.typSSL_Options; END_VAR
fbGet(pURI := ADR(sUrl), udiURI_Length := INT_TO_UDINT(LEN(sUrl)), pRxBuffer := ADR(sAnswer), udiRxBufferSize := SIZEOF(sAnswer) - 1,
    tTimeout := T#10S, typSSL_Options := typTls, xTrigger := xGet);
```
**Watch:** Keep one byte free in the answer for the end of text. Leave `xVerifyPeer` and `xVerifyHost` at TRUE. BC100: no.

### FbHTTPs_Post_2
WagoAppHTTP. HTTPS POST with body and header.
```
VAR fbPost : WagoAppHTTP.FbHTTPs_Post_2; typTls : WagoAppHTTP.WagoTypesCurl.typSSL_Options; END_VAR
fbPost(pURI := ADR(sUrl), udiURI_Length := INT_TO_UDINT(LEN(sUrl)), pPostfields := ADR(sBody), udiPostfieldLength := INT_TO_UDINT(LEN(sBody)),
    pHeader := ADR(sHeader), udiHeaderLength := INT_TO_UDINT(LEN(sHeader)), pRxBuffer := ADR(sAnswer2),
    udiRxBufferSize := SIZEOF(sAnswer2) - 1, tTimeout := T#10S, typSSL_Options := typTls, xTrigger := xPost);
```
**Watch:** Same remarks.

### FbSmtpSendMail
WagoAppMail. E-mail by SMTP.
```
VAR fbMail : WagoAppMail.FbSmtpSendMail; END_VAR
fbMail(sServer := 'smtp.example.com', wPort := 465, sUser := 'plc@example.com', sPassword := '',
    eAuthentication := WagoAppMail.eAuthentication.eLOGIN, eEncryption := WagoAppMail.eEncryption.eSMTPS, tTimeout := T#30S,
    sFrom := 'plc@example.com', sTo := 'service@example.com', sSubject := 'Boiler fault', sMessage := 'See the screen', xTrigger := xMail);
```
**Watch:** Do not write the password in the code: load it from a protected file. BC100: no.

### FbSnmpManager_Get
WagoAppSNMP. SNMP v1/v2c read of one OID.
```
VAR fbSnmp : WagoAppSNMP.FbSnmpManager_Get; END_VAR
fbSnmp(xExecute := xSnmp, sHost := '192.168.1.70', sOID := '1.3.6.1.2.1.1.3.0', sCommunity := 'public');
```
**Watch:** The community travels in clear text: prefer `FbSnmpManager_Get_V3`. BC100: no.

### Fb_JSON_Writer_01
WagoAppJSON. Fills a JSON text: each `#Parameter` of the frame takes the next value of the array.
```
VAR fbJson : WagoAppJSON.Fb_JSON_Writer_01; sFrame : STRING(WagoAppJSON.JSON_MAX_STRING) := '{"temp": #Parameter, "unit": "#Parameter"}'; sJson : STRING(WagoAppJSON.JSON_MAX_STRING); END_VAR
fbJson(sJSON_BaseFrame := sFrame, aParameterValues := asValue, xTrigger := xJson, sOutput := sJson);
```
**Watch:** The array is passed directly, without `ADR`, and holds texts.

### FbCheckFileExists
WagoAppFileDir. Checks a file. The action starts with the method `Start`, the block is then called each cycle.
```
VAR fbExists : WagoAppFileDir.FbCheckFileExists; END_VAR
rtCheck(CLK := xCheck);
IF rtCheck.Q THEN
    fbExists.Start(sFilename := '/home/codesys/config.csv');
END_IF
fbExists(xDoesExist => xFound);
```
**Watch:** There is no `xTrigger`: all blocks of WagoAppFileDir start with a method.

### FbCopyFile
WagoAppFileDir. Copies a file, same principle.
```
VAR fbCopy : WagoAppFileDir.FbCopyFile; END_VAR
rtCopy(CLK := xCopy);
IF rtCopy.Q THEN
    fbCopy.Start(sSourceName := '/home/codesys/config.csv', sDestinationName := '/home/codesys/config.bak', xOverwrite := TRUE);
END_IF
fbCopy();
```
**Watch:** Without `xOverwrite` an existing target gives an error.

### FbDatalogger
WagoAppDatalogger. CSV log on events or at intervals. Channels and path are in the configuration.
```
VAR fbLog : WagoAppDatalogger.FbDatalogger; typLog : WagoAppDatalogger.typConfigDatalogger; END_VAR
fbLog(xActivate := TRUE, xEvent := xLogNow, typConfigParameters := typLog);
```
**Watch:** The default path is the SD card. Frequent writes wear the flash memory.

### FbFTPS_FileWrite
WagoAppFTP. Sends a file by FTPS.
```
VAR fbFtps : WagoAppFTP.FbFTPS_FileWrite; END_VAR
fbFtps(sServer := 'ftp.example.com', sUser := 'plc', sPassword := '', sLocalPath := '/home/codesys/log.csv', sRemotePath := '/log.csv',
    xTrigger := xFtps);
```
**Watch:** Do not write the password in the code. BC100: no.

### FbGetNtpConfig
WagoAppConfigTool. Reads the time server settings.
```
VAR fbNtp : WagoAppConfigTool.FbGetNtpConfig; END_VAR
fbNtp(xExecute := xNtp, xEnabled => xNtpOn);
```
**Watch:** `FbSetNtpConfig` writes them: it changes the controller settings. BC100: no.

### FbAppLED_SetStatic
WagoAppAppLED. Colour of a user LED.
```
VAR fbLed : WagoAppAppLED.FbAppLED_SetStatic; END_VAR
fbLed(xEnable := TRUE, eLedID := WagoAppAppLED.WagoTypesAppLED.eLedID.AppLED_1, eLedColor := WagoAppAppLED.WagoTypesAppLED.eLedColor.Green);
```
**Watch:** Which LEDs exist depends on the controller.

### FbPublicHoliday
WagoAppScheduler. Public holidays, movable ones included.
```
VAR fbHoliday : WagoAppScheduler.FbPublicHoliday; typHoliday : WagoAppScheduler.typPublicHoliday; END_VAR
fbHoliday(dtActualDateTime := dtNow, typConfigParameters := typHoliday, xHoliday => xHoliday);
```
**Watch:** Choose the holidays in the structure. The list is not the French one by default.

### FbScheduler
WagoAppScheduler. Complete schedule: weekly, special periods, holidays, party mode, manual.
```
VAR fbSched : WagoAppScheduler.FbScheduler; fbHoliday : WagoAppScheduler.FbPublicHoliday; typSched : WagoAppScheduler.typScheduler; END_VAR
fbSched(dtActualDateTime := dtNow, oPublicHoliday := fbHoliday, typConfigParameters := typSched, xSwitch => xOccupied, rSwitchValue => rValue);
```
**Watch:** `oPublicHoliday` takes the instance of `FbPublicHoliday`. **Seen in simulation:** a special period with `xYearly`, 1 July to 31 August, weekends only, never switched on. For a season, use `FbScheduleWeekly` and test the month with `WagoAppTime.FuMonth(datDate := DT_TO_DATE(dtNow))`.


### Fb_DB_ReadWrite
WagoAppSiemensS7Protocol. Reads or writes a data block of a Siemens S7 controller.
```
VAR
    fbS7 : WagoAppSiemensS7Protocol.Fb_DB_ReadWrite;
    abData : ARRAY[0..WagoAppSiemensS7Protocol.ParameterList.DB_MAX_DBSIZE] OF BYTE;
END_VAR
fbS7(xOpen := TRUE, sIP := '192.168.1.20', wDB_Number := 1, bType := 4, wOffset := 0, wCount := 10,
    xWriteDB := FALSE, bTsap := 0, xTrigger := xTrigger, aReadData := abData);
```
`bType`: 2 byte, 4 word, 6 double word, 8 real. `wOffset` counts bytes, `wCount` counts units of `bType`. Set `xTrigger` once `xConnected`, the block resets it.
**Watch:** `aReadData` is an in-out of exactly this size. The high byte comes first in S7: swap the bytes. Newer S7 controllers may need access rights set for this protocol and data blocks without optimized access: check on the Siemens side.

### FbMySql_Execute
WagoAppSQL_MySQL. Sends INSERT, UPDATE or DELETE. `FbMySql_Login` keeps the connection, `FbMySql_Query` reads.
```
VAR
    fbLogin : WagoAppSQL_MySQL.FbMySql_Login;
    fbExecute : WagoAppSQL_MySQL.FbMySql_Execute;
    asSql : ARRAY[0..WagoAppSQL_MySQL.ParameterList.MYSQL_SQL_UPPER_BOUND] OF
        STRING(WagoAppSQL_MySQL.ParameterList.MYSQL_SQL_LENGTH);
END_VAR
fbLogin(sHost := '192.168.1.30', uiPort := 3306, sUsername := 'plc', sPassword := sPass, sDatabase := 'plant', xTrigger := xLogin);
fbExecute(aSqlCommand := asSql, xTrigger := xExecute);
```
**Watch:** the statement is an array of texts, put end to end. Call the login block in every cycle, and execute only when `xConnected`. Never build a statement from a text typed on a screen. Give the account the rights it needs and no more. BC100: not tested.

### FbDmxMaster
WagoAppDMX. DMX512 line. The channels are set by a function, the master sends them.
```
VAR fbDmx : WagoAppDMX.FbDmxMaster; END_VAR
VAR_INPUT portDmx : WagoAppDMX.WagoTypesCom.I_WagoSysDmx; END_VAR
xOk := WagoAppDMX.FuDmxSetChannel(bPortDmx := 1, iChannel := 1, bValue := bRed);
fbDmx(I_Port := portDmx, bPortDmx := 1, iNumberOfChannel := 3, xBlackout := FALSE);
```
**Watch:** the port type is `I_WagoSysDmx`, not the usual serial port. It belongs to the DMX module.

### FbUnitConverter
WagoAppM_Bus. Turns an M-Bus record, which is text, into a REAL in the unit you ask for.
```
VAR
    fbConvert : WagoAppM_Bus.FbUnitConverter;
    typRecord : WagoAppM_Bus.typMBus_Record;
    eUnit : WagoAppM_Bus.eMBusUnit := WagoAppM_Bus.eMBusUnit.MBus_kWh;
END_VAR
typRecord := fbHeatMeter.typEnergy;
fbConvert(typMBus_Record := typRecord, eUnit := eUnit);
IF NOT fbConvert.xError THEN rEnergy := fbConvert.rValue; END_IF
```
**Watch:** both inputs are in-out: use variables. Convert once, when `xUpdate` is TRUE.

## WAGO France (`_FR` libraries)

### FbPermut2Pumps
WagoAppPermut2Pumps_FR. Changeover of two pumps by running time, standby pump on fault.
```
VAR fbPermut : WagoAppPermut2Pumps_FR.FbPermut2Pumps; END_VAR
fbPermut(xEnable := xOn, xErrorP1 := xFault1, xErrorP2 := xFault2, xForcingP1 := xForce1, xForcingP2 := xForce2,
    xResetOpTimes := xClear, xResetGlobalTimes := xClearAll, tPermutTime := tSwap, tOperatingTime_P1 := tRun1, tOperatingTime_P2 := tRun2,
    tGlobalOperatingTime_P1 := tTotal1, tGlobalOperatingTime_P2 := tTotal2, xOutP1 => xOut1, xOutP2 => xOut2);
```
**Watch:** Nearly all pins are in-out: constants are refused, `TRUE` included. To read every line, see `examples/FB_TwoPumps.st`.

### FbCommandOpenVPN
WagoAppVPN_FR. Starts, stops and restarts the OpenVPN connection of the controller.
```
VAR fbVpn : WagoAppVPN_FR.FbCommandOpenVPN; END_VAR
fbVpn(xEnable := TRUE, xStart := xStartVpn, xStop := xStopVpn, xRestart := xAgain, xGetIP := xAskIp, xState => xVpnOn, sIPAdress => sIp);
```
**Watch:** The VPN must already be configured. The start pins are in-out.

### FbEcoWatt
WagoAppEcowatt_FR. French Ecowatt signal of RTE: four days, hour by hour.
```
VAR fbEco : WagoAppEcowatt_FR.FbEcoWatt; END_VAR
fbEco(tRefresh := T#30M, sRTE_ID := sEcoId, bHour_Anticipation := 2, xTrigger := xAskEco);
```
**Watch:** Needs an account on the RTE data portal. At most one request every 15 minutes.

### FbHttpsGet
WagoAppHTTPSExtended_FR. HTTPS GET with user, token and header as texts. Easier than `FbHTTPs_Get_2`.
```
VAR fbHttps : WagoAppHTTPSExtended_FR.FbHttpsGet; typTls : WagoAppHTTPSExtended_FR.WagoTypesCurl.typSSL_Options; END_VAR
fbHttps(sURL := sUrl, sUser := sUser, sPassword := sPass, sHeader := sHeader, sToken := sToken, tTimeout := T#10S,
    ref_typSSL_Options := typTls, pdwRxBuffer := ADR(sAnswer), udiRxBufferSize := SIZEOF(sAnswer), xTrigger := xGet);
```
**Watch:** Text pins are in-out: declare variables of the exact length, 1023 and 255.

### FbSystemInfo
WagoAppPLCInfos_FR. Order number, firmware, addresses of the controller.
```
VAR fbInfo : WagoAppPLCInfos_FR.FbSystemInfo; END_VAR
fbInfo(xTrigger := xReadInfo, tRefresh := T#1H);
```

### FbGetMyPublicIP
WagoAppPLCInfos_FR. Public IP address of the site.
```
VAR fbPublicIp : WagoAppPLCInfos_FR.FbGetMyPublicIP; END_VAR
fbPublicIp(xEnable := TRUE, xTrigger := xRefresh, tRefresh := T#1H, sPublicIP => sPublic);
```
**Watch:** Calls an outside service: Internet access needed.

### FbNTPconfig
WagoAppPLCInfos_FR. Reads and writes the time server settings.
```
VAR fbNtpFr : WagoAppPLCInfos_FR.FbNTPconfig; END_VAR
fbNtpFr(xTrigger := xReadNtp, tRefresh := T#1H);
```

### FbIntesisGateway
WagoAppIntesisGateway_FR. Air conditioners through an Intesis gateway, Modbus TCP.
```
VAR fbClim : WagoAppIntesisGateway_FR.FbIntesisGateway; typClim : WagoAppIntesisGateway_FR.typ_IntesisConfig := (sHost := '192.168.1.80', bSlaveNumber := 1, wPort := 502); END_VAR
fbClim(xEnable := TRUE, tTimeRefresh := T#1M, typIntesisConfig := typClim, xAllRefresh := xRefreshAll);
```
**Watch:** Choose the make in `eManufacturer`.

### FbIOScanning_Ethernet
WagoAppModbusMaster_FR. Modbus TCP master whose requests are configured on a screen.
```
VAR fbScan : WagoAppModbusMaster_FR.FbIOScanning_Ethernet; END_VAR
fbScan(xSaveConfig := xSave, xRestoreConfig := xRestore,
    ref_sDateAndTime := WagoAppModbusMaster_FR.WagoSysCommon_FR.GVL_SysCommon_FR.g_typDateTime.sActualTime, xIsInit => xReady);
```
**Watch:** Brings many screens and icons into the project, and warning C198.

### FbBlink
WagoAppMath_FR. Blinker with separate on and off times.
```
VAR fbFlash : WagoAppMath_FR.FbBlink; END_VAR
fbFlash(tTimeOn := T#500MS, tTimeOff := T#500MS, xOutput => xFlash);
```

### FbIntruderDetection
WagoAppIntruderDetection_FR. Contact with end-of-line resistors: open, closed, wire break, short circuit.
```
VAR fbContact : WagoAppIntruderDetection_FR.FbIntruderDetection; END_VAR
VAR RETAIN typContact : WagoAppIntruderDetection_FR.typ_ConfigIntruderDetection := (rR1 := 1000.0, rRp := 1000.0, rRs := 1000.0); END_VAR   // values of your wiring
fbContact(xEnable := TRUE, wRawCurrent := wCurrent, wRawVoltage := wVoltage, eMode := WagoAppIntruderDetection_FR.enum_Mode.eWithRsResistance,
    typConfigIntruderDetection := typContact, xLearn := xLearn, xOpen => xOpen, xWireBreak => xWire, xShortCircuit => xShort);
xNotWatching := fbContact.eIntruderState = WagoAppIntruderDetection_FR.enum_IntruderState.eUnknown;
```
**Seen in simulation:** with `rRp` or `rRs` left at 0, the state stays `eUnknown`: **no detection at all, and no error**. With both set and after a learning step with the contact closed, closed, open and wire break are detected. **Watch:** report `xNotWatching` as a fault. The learned value goes into `rResistanceClose`: keep it in RETAIN. The loop needs its supply voltage: at 9 V the block reported a wire break.

### FbRectangleAdvanced
WagoAppMath_FR. Square wave with separate on and off times.
```
VAR fbRect : WagoAppMath_FR.FbRectangleAdvanced; END_VAR
fbRect(rMaxAmplitude := 30.0, rMinAmplitude := 10.0, tTimeOn := T#2S, tTimeOff := T#2S, rOutput => rWave);
```
**Seen in simulation:** 2 s at each level, starts high. **Watch:** in `FbRectangle`, `tPeriod` is the full cycle: 2 s gives 1 s at each level, although its description says that each level lasts `tPeriod`.

### FbCustomWaveFromArray
WagoAppMath_FR. Plays an array of values in a loop.
```
VAR fbWave : WagoAppMath_FR.FbCustomWaveFromArray; arWave : ARRAY[0..23] OF REAL; END_VAR
fbWave(tPeriod := T#1M, arValue := arWave, rOutput => rWave);
```
**Seen in simulation:** 24 values over 24 s come in order and by steps, but the first one lasts half as long as the others, so the loop takes about 23.5 s. **Watch:** it starts with the program, not at a given time, and drifts. For a daily profile, index the array with the hour instead: `rOutput := arWave[TOD_TO_DINT(DT_TO_TOD(dtNow)) / 3600000];`

### FuFileCopy
WagoAppFile_FR. Copies a file in one function call, no instance and no state to follow.
```
IF xCopy THEN
    xCopied := WagoAppFile_FR.FuFileCopy(sPath_src := '', sFilename_src := 'config.csv', xOnSDCard_src := FALSE, xClassicPath_src := TRUE,
        sPath_dst := '', sFilename_dst := 'config.bak', xOnSDCard_dst := FALSE, xClassicPath_dst := TRUE, xError => xCopyError);
    xCopy := FALSE;
END_IF
```
**Watch:** the call blocks until the copy is finished: small files only, or a slow task.
