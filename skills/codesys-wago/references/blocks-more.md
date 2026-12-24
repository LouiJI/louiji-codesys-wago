# More block cards

98 cards that complete `blocks.md`: what the block does, a call that builds, and what to watch for. In our own words, from the calls and the documentation read locally.

**Conditions.** Every call was built on a PFC200 750-8212 with CODESYS 3.5.22.10, December 2026, with the newest library versions installed then. Cards with a "Seen in simulation" line were also run in the CODESYS simulation, with delays shortened through the configuration. Those with "Seen without its device" need a module, a bus or a server: only the reaction to its absence was seen. The last 7 were **only built**. No module was connected, no controller used. For other controllers see `compatibility.md`. Only the useful pins are shown.

Find a card: `grep -n "^### " references/blocks*.md`, then read that card only. Sections: lighting, blinds, weather; air handling; heating, cooling, hot water; buses, meters, sensors; network, files, system; WAGO France (`_FR` libraries).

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
**Seen in simulation:** a short press switches at the release, straight to 90 %. A long press dims from 0.5 s on, about 19 % per second, and stops at the release. Central on goes to 100 %.

**Watch:** `rRecoveryValue` is an in-out: declare a variable, RETAIN if the level must survive a power cut.

### FbWindAlarm
WagoAppBuilding. Wind alarm with two thresholds, wind and squall, and separate on and off delays.
```
VAR fbWind : WagoAppBuilding.FbWindAlarm; typWind : WagoAppBuilding.typConfigWindAlarm; END_VAR
fbWind(rWindVelocity := rWind, typConfigParameters := typWind, xWindAlarm => xWindAlarm, xError => xWindSensorFault);
```
**Seen in simulation:** wind over the threshold gave the alarm after the on delay, a squall at once, and it went after the off delay. A wind value that never changes gives `xError` after `tTimeOutWind`, but **not the alarm**.

**Watch:** Pull the shades up on `xWindAlarm OR xWindSensorFault`: a frozen or cut sensor does not raise the alarm. The off delay is 15 min by default and the frozen-value time 2 days.

### FbBasicWeatherProtection
WagoAppBuilding. One safety output from wind, rain and frost, for shades. Use `FbAdvanceWeatherProtection` to weight the wind by direction.
```
VAR fbWeather : WagoAppBuilding.FbBasicWeatherProtection; typWeather : WagoAppBuilding.typConfigWeatherProtection; END_VAR
fbWeather(rWindVelocity := rWind, rTemperature := rOutside, xRain := xRain,
    typConfigParameters := typWeather, xSafety => xSafe, xError => xWindSensorFault);
```
**Seen in simulation:** rain alone or cold alone did nothing. Rain and frost together set `xSafety` at once. It went `tDeicingTime` after the temperature came back above `rDeiceTemperature`.

**Watch:** Rain alone does not protect the shades: add `OR xRain` if they fear water. Add `xError` for a dead wind sensor. Connect the result to `xSafety` of `FbSunshadeActuator`.

### FbCalculateSunPosition
WagoAppBuilding. Sun azimuth and elevation from UTC time and place.
```
VAR fbSunPos : WagoAppBuilding.FbCalculateSunPosition; END_VAR
fbSunPos(dtUTC_Time := dtUtc, rLatitude := 46.6, rLongitude := -0.4, rAzimuth => rAzimuth, rElevation => rElevation);
```
**Seen in simulation:** **wrong, do not use the simulated value.** Eight cases with a date from June to December gave the same night position (elevation about -65°, only the place counted), with a fixed or a running clock. Not known if a controller does the same.

**Watch:** Before use, compare one value on the controller with a solar almanac. At noon UTC on 21 June, latitude 46.6 and longitude -0.4, expect azimuth 178° and elevation 67°. The time is UTC. The default place is in Germany: always set latitude and longitude.

### FbCalculateSunriseSunset
WagoAppBuilding. Sunrise and sunset, in local time from UTC, time zone and summer time.
```
VAR fbSunRise : WagoAppBuilding.FbCalculateSunriseSunset; END_VAR
fbSunRise(dtUTC_Time := dtUtc, rTimeZone := rTimeZone, xDST := xDst, rLatitude := 46.6, rLongitude := -0.4,
    dtSunrise => dtSunrise, dtSunset => dtSunset);
```
**Seen in simulation:** **wrong, do not use the simulated value.** The length of the day was the same in June and December, and sunrise came in the evening. Not known if a controller does the same.

**Watch:** Compare one day on the controller with an almanac. At latitude 46.6 and longitude -0.4, expect 04:09 and 19:59 UTC on 21 June. Same place defaults as above.

### FbControlLightScene
WagoAppBuilding. Up to ten light scenes, with learning of the present levels.
```
VAR fbScene : WagoAppBuilding.FbControlLightScene; typLevels : WagoAppBuilding.typLightGroup; typScenes : WagoAppBuilding.typLightScenes; END_VAR
fbScene(xScene1 := xScene1, xScene2 := xScene2, xLearnScene := xLearn, aLearnSceneValues := typLevels,
    typLightScenes := typScenes);
```
**Seen in simulation:** `xLearnScene` stores the present levels in the active scene. A recall gives the values and one cycle of `xUpdate`. `bScene` is 1 after a start, before any button.

**Watch:** `typLightScenes` is an in-out: keep it RETAIN or PERSISTENT, or the scenes are lost. The first scenes are all at 0 %: a recall before learning switches the light off.

### FbEvaluateMultipleClicks
WagoAppBuilding. Recognizes a double (or n-fold) click and the single click.
```
VAR fbClicks : WagoAppBuilding.FbEvaluateMultipleClicks; END_VAR
fbClicks(xButton := xButton, bNumberOfClicks := 2, tPeriodToClick := T#500MS, xMultipleClick => xDouble, xFewerClick => xSingle);
```
**Seen in simulation:** each output is TRUE for one cycle. The single click comes 0.5 s after the press. Three clicks give the double, then the single.

**Watch:** The single click only comes after `tPeriodToClick`: the light reacts late. A third click by mistake also triggers the single action.

### FbAdvancedLatchingRelay
WagoAppBuilding. Latching relay that keeps its state in a variable of yours, with feedback input.
```
VAR fbRelay2 : WagoAppBuilding.FbAdvancedLatchingRelay; END_VAR
fbRelay2(xButton := xButton, xCentralOn := xAllOn, xCentralOff := xAllOff, xRecoveryValue := xLampKeep, xSwitchActuator => xLamp2);
```
**Seen in simulation:** toggles on the press, central commands as expected.

**Watch:** With a RETAIN variable the light comes back on after a power cut: decide if this is wanted.

### FbMacroTwilightControl
WagoAppBuilding. Switches a light by outside brightness.
```
VAR fbTwilight : WagoAppBuilding.FbMacroTwilightControl; typTwilight : WagoAppBuilding.typConfigTwilightControl; END_VAR
fbTwilight(xEnable := TRUE, rIlluminance := rLux, typConfigParameters := typTwilight, xSwitchActuator => xLamp3);
```
**Seen in simulation:** on after the delay below `rTwilightLimit`, unchanged between the two limits, off after the delay above `rSunriseLimit`.

**Watch:** Set thresholds and delays in the configuration structure.

### FbMacroAutomaticLights
WagoAppBuilding. Light on presence only, with off delay.
```
VAR fbAutoLight : WagoAppBuilding.FbMacroAutomaticLights; typAuto : WagoAppBuilding.typConfigAutomaticLights; END_VAR
fbAutoLight(xPresence := xPresence, typConfigParameters := typAuto, xSwitchActuator => xLamp4);
```
**Seen in simulation:** on at once, off after the delay counted from the end of the last presence.

### FbSunshadeAutomaticSolarControl
WagoAppBuilding. Shade position from brightness: anti-glare, waiting, parking.
```
VAR fbSolar : WagoAppBuilding.FbSunshadeAutomaticSolarControl; typSolar : WagoAppBuilding.typConfigAutomaticSolarControl; typSunCmd : WagoAppBuilding.typSunshade; END_VAR
fbSolar(xEnable := TRUE, rIlluminance := rLux, typConfigParameters := typSolar, typAutomaticSunshade => typSunCmd);
```
**Seen in simulation:** parking, anti-glare and waiting followed the two limits and the delays. `xMove` stays TRUE in anti-glare and waiting: it is a level, not a pulse. After a start it commands parking for one cycle.

**Watch:** Gives a command structure for `FbSunshadeActuator`, not relays.

## Air handling

### FbStartStop
WagoAppBuildingHVAC. Enables a plant from schedule, automatic, manual and fault.
```
VAR fbPlant : WagoAppBuildingHVAC.FbStartStop; END_VAR
fbPlant(xSwitchOn := xSchedule, xAuto := xAuto, xManual := xManual, xSystemError := xFault, xEnableSystem => xRun, xSystemOk => xOk);
```
**Seen in simulation:** `xSwitchOn` acts with `xAuto`; `xManual` alone also starts the plant. A fault stops both. **The plant starts again by itself as soon as `xSystemError` goes**: this block has no acknowledgement.

**Watch:** Latch the fault before this block, for example with `FbCollectiveMalfunction`.

### FbFan_2Level
WagoAppBuildingHVAC. Two-speed fan with contactor feedback, protection, belt monitoring and hours.
```
VAR fbFan2 : WagoAppBuildingHVAC.FbFan_2Level; typFan : WagoAppBuildingHVAC.typConfigFan; END_VAR
fbFan2(xEnableSystem := xRun, xEnableFan := xReq, xSpeedLevel1 := NOT xHigh, xSpeedLevel2 := xHigh, xRepairSwitch := xRepairOk,
    xMotorProtection := xMotorOk, typConfigParameters := typFan, xQuit := xQuit, dwOperatingMinutes := dwFanMin,
    xLevel1 => xK1, xLevel2 => xK2, xErrorFan => xFanFault);
```
**Seen in simulation:** 1 to 2 once `tStartUpPeriod` is over, 2 to 1 after `tSwitchOverTime` with both off. Motor protection and belt faults stop the fan and stay until `xQuit`. The belt fault comes after `tPressureVariation`.

**Watch:** `xRepairSwitch` and `xMotorProtection` are healthy at TRUE.

### FbFan_FC
WagoAppBuildingHVAC. Fan on a frequency converter, speed in percent, with bypass.
```
VAR fbFanFc : WagoAppBuildingHVAC.FbFan_FC; typFanFc : WagoAppBuildingHVAC.typConfigFanFC; END_VAR
fbFanFc(xEnableSystem := xRun, xEnableFan := xReq, rSpeedFan := rSpeed, xRepairSwitch := xRepairOk, xMotorProtection := xMotorOk,
    xErrorFC := xFcFault, typConfigParameters := typFanFc, xQuit := xQuit, dwOperatingMinutes := dwFcMin, xFC => xFcOn, xBypass => xFanBypass, rY_Fan => rYFan, xErrorFan => xFanFault);
```
**Seen in simulation:** on `xErrorFC`, `xFC` goes off, `xBypass` comes after `tBypassDelay`, and it all returns without acknowledgement. **`xErrorFan` stays FALSE.** Night ventilation runs the fan at 25 % even with `xEnableSystem` FALSE.

**Watch:** `xErrorFC` is TRUE on fault, unlike the protection inputs. Make your own alarm from it. Without a bypass contactor the fan just stops, with no fault shown.

### Fb2PointDamper
WagoAppBuildingHVAC. Open/close damper with limit switches and run-time monitoring.
```
VAR fbDamper : WagoAppBuildingHVAC.Fb2PointDamper; typDamper : WagoAppBuildingHVAC.typConfig2PointDamper; END_VAR
fbDamper(xEnableSystem := xRun, xOpenDamper := TRUE, xLimitSwitchOpen := xOpenSw, xLimitSwitchClose := xCloseSw,
    typConfigParameters := typDamper, xQuit := xQuit, xDamper => xDamperOpen, xError => xDamperFault);
```
**Seen in simulation:** fault after `tMaxRuntime` when the open switch does not come: the damper is released. It opens again by itself after `xQuit`.

**Watch:** The configuration expects an open switch and no close switch by default. Set `xLimitSwitchOpen` and `xLimitSwitchClose` in `typDamper` to what is really wired, or a good damper goes to fault.

### FbContinuousDamper
WagoAppBuildingHVAC. Modulating damper with position feedback and monitoring.
```
VAR fbDamperMod : WagoAppBuildingHVAC.FbContinuousDamper; typDamperMod : WagoAppBuildingHVAC.typConfigContinuousDamper; END_VAR
fbDamperMod(xEnableSystem := xRun, rReferencePosition := rPos, rActualPosition := rPosFb,
    typConfigParameters := typDamperMod, xQuit := xQuit, dwOperatingMinutes := dwDamperMin, rY => rYDamper, xError => xDamperFault);
```
**Seen in simulation:** the output follows the setpoint, and is 0 below `rY_Min`. With feedback, a lasting deviation gives `xError` after `tOnDelayAlarm`, until `xQuit`. Without feedback a 3 % step passed: `rMinDeviationMovement` compares with `rActualPosition`.

**Watch:** The position is monitored only with `xFeedbackDamper` TRUE in the configuration. It is FALSE by default.

### FbAntifreezeWater
WagoAppBuildingHVAC. Water-side frost protection of a heating coil, with flushing before start.
```
VAR fbFrostWater : WagoAppBuildingHVAC.FbAntifreezeWater; typFrostWater : WagoAppBuildingHVAC.typConfigAntifreezeWater; END_VAR
fbFrostWater(xEnableSystem := xRun, rOutsideTemperature := rOutside, rReturnTemperature := rReturn,
    typConfigParameters := typFrostWater, xQuit := xQuit, xFlushOk => xFlushOk, rY_Flush => rYFlush, xFrostAlarmWater => xFrost,
    xStartupError => xFlushFault);
```
**Seen in simulation:** below the outside limit it flushes at 100 % until the return is warm, then gives `xFlushOk` and ramps from 50 % to 0. Return too cold: `xFrostAlarmWater` after about 1 s, valve 100 %, `xFlushOk` lost until `xQuit`. A return that never warms up gives `xStartupError`.

**Watch:** Set `xReturnSensor` in the configuration: it is FALSE by default. The flush is then timed only, and a return at 3 °C gave no alarm. Start the fan on `xFlushOk`. A hardware frost thermostat acting on the fan stays necessary.

### FbFilterMonitoring
WagoAppBuildingHVAC. Filter message from a differential pressure switch, with delay.
```
VAR fbFilter : WagoAppBuildingHVAC.FbFilterMonitoring; END_VAR
fbFilter(xFilter := xFilterDp, tOnDelay := T#30S, xQuit := xQuit, xMaintenance => xFilterOld);
```
**Seen in simulation:** `xFilter` TRUE means dirty. The message comes after `tOnDelay` and stays.

**Watch:** `xMaintenance` stays until `xQuit`. The heat exchangers use the opposite sense: their `xDifferentialPressureMonitor` is TRUE when clean.

### FbPlateHeatExchanger
WagoAppBuildingHVAC. Plate heat exchanger with bypass damper and icing protection.
```
VAR fbPlate : WagoAppBuildingHVAC.FbPlateHeatExchanger; END_VAR
fbPlate(xEnable := xRun, rY_EnergyRecovery := rYRecovery, rExitAirTemperature := rExhaust,
    xDifferentialPressureMonitor := xDpOk, xQuit := xQuit, rY_DamperSupplyAir => rYSupply, rY_DamperExhaustAir => rYExhaust,
    xError => xPlateFault);
```
**Seen in simulation:** exhaust damper = demand. Supply damper at 100 %, closing slowly when the exit air falls below `rMinExitAir`. `xError` 10 s after the pressure monitor opens.

**Watch:** `rExitAirTemperature` drives the icing protection: connect the real sensor.

### FbRotaryHeatExchanger
WagoAppBuildingHVAC. Rotary heat exchanger with monitoring.
```
VAR fbWheel : WagoAppBuildingHVAC.FbRotaryHeatExchanger; typWheel : WagoAppBuildingHVAC.typConfigRotaryHeatExchanger; END_VAR
fbWheel(xEnable := xRun, rY_EnergyRecovery := rYRecovery, xDifferentialPressureMonitor := xDpOk,
    typConfigParameters := typWheel, xQuit := xQuit, dwOperatingMinutes := dwWheelMin,
    rY_RotaryHeatExchanger => rYWheel, xWarning => xWheelDirty, xError => xWheelFault);
```
**Seen in simulation:** off below 3 % demand. An external fault stops the wheel until `xQuit`. The pressure monitor gives `xWarning` after 10 s and the wheel keeps turning.

**Watch:** Show `xWarning` and `xError` separately. `xDifferentialPressureMonitor` is TRUE when clean.

### FbCollectiveMalfunction
WagoAppBuildingHVAC. Collects the faults of the plant: horn, lamp and stop.
```
VAR fbFaults : WagoAppBuildingHVAC.FbCollectiveMalfunction; END_VAR
fbFaults(xEnableSystem := xRun, xErrorFanSupplyAir := xFanFault, xFrostAlarmAir := xFrostAir, xFrostAlarmWater := xFrost,
    xFireAlarm := xFire, xQuit := xQuit, xHorn => xHorn, xSignalLamp => xLamp, xSystemError => xFault);
```
**Seen in simulation:** a fault, even short, stays until `xQuit`. `xQuit` during the fault stops the horn only; the system fault goes with an `xQuit` after the fault is gone. The lamp blinks, about 1 s on, 1 s off. Looped with `FbStartStop` as in these cards: one stop, no pumping.

**Watch:** All fault inputs are TRUE on fault, `xMains` and `xEmergencyOff` too: invert healthy contacts. `xStartupError` and the damper faults have their own inputs.

### FbCascadeController
WagoAppBuildingHVAC. Room (or exhaust) controller that gives the supply setpoint.
```
VAR fbCascade : WagoAppBuildingHVAC.FbCascadeController; typCascade : WagoAppBuildingHVAC.typConfigCascadeController; END_VAR
fbCascade(xEnable := xRun, rReferenceValue := rRoomSet, rActualValue := rRoom, typConfigParameters := typCascade,
    rReferenceValueSlaveController => rSupplySet);
```
**Seen in simulation:** setpoint 22 °C, room 21 °C gave 24.5 °C, then a slow integral. Limits 18 and 28 °C: setpoint -4 and +6. After a stay at one limit, a sudden return of the room to the setpoint sent the output to the other limit. A NaN on `rActualValue`, even for 2 s, **blocked it for good**: output at its minimum, not freed by `xEnable`.

**Watch:** Limits of the supply temperature are in the configuration. Put `examples/FB_RealGuard.st` before it when the value comes from a bus or a calculation.

### FbMinFreshAir
WagoAppBuildingHVAC. Minimum fresh air share by outside temperature.
```
VAR fbFresh : WagoAppBuildingHVAC.FbMinFreshAir; typFresh : WagoAppBuildingHVAC.typConfigMinFreshAir; END_VAR
fbFresh(rOutsideTemperature := rOutside, typConfigParameters := typFresh, rY_MinFreshAir => rFreshMin);
```
**Seen in simulation:** 30 % between the two limits, 15 % outside.

**Watch:** A comfort and hygiene minimum set by the designer comes first.

### FbSummerNightVentilation
WagoAppBuildingHVAC. Free cooling at night in summer.
```
VAR fbNight : WagoAppBuildingHVAC.FbSummerNightVentilation; typNight : WagoAppBuildingHVAC.typConfigSummerNightVentilation; END_VAR
fbNight(xEnable := TRUE, xEnableSystem := xRun, xSystemOk := xOk, rReferenceValueRoom := rRoomSet, rRoomTemperature := rRoom,
    rOutsideTemperature := rOutside, typConfigParameters := typNight, xNightVentilation => xNight);
```
**Seen in simulation:** runs only while `xEnableSystem` is FALSE and `xSystemOk` TRUE, room warm and outside cooler.

**Watch:** It is meant for a stopped plant: it goes off when the plant starts. Test the dampers and the fan with it too.

### FbEnthalpy
WagoAppBuildingHVAC. Water content, dew point and enthalpy from temperature and humidity.
```
VAR fbEnthalpy : WagoAppBuildingHVAC.FbEnthalpy; END_VAR
fbEnthalpy(rTemperature := rTemp, rRelativeHumidity := rRh, rDewpointTemperature => rDew);
```
**Seen in simulation:** 20 °C, 50 %: 7.2 g/kg, dew point 9.2 °C, 38.4 kJ/kg, as in the usual tables.

**Watch:** Pressure is 1013 by default: adapt it to the altitude.

### FbHumidifier
WagoAppBuildingHVAC. Humidifier with humidistat, fault and hours.
```
VAR fbHumid : WagoAppBuildingHVAC.FbHumidifier; END_VAR
fbHumid(xEnable := xRun, rY := rYHum, xHumidistat := TRUE, xQuit := xQuit, dwOperatingMinutes := dwHumMin,
    xHumidifying => xHum, rY_Humidifying => rYHumOut);
```
**Seen in simulation:** humidistat or external fault stops it at once, until `xQuit`.

**Watch:** The humidistat is a safety limit: TRUE means healthy.

## Heating, cooling, hot water

### FbStartStopHeatingCircuit
WagoAppBuildingHVAC. Start, stop and comfort mode of a heating circuit, with heating season and start optimization.
```
VAR fbCircuit : WagoAppBuildingHVAC.FbStartStopHeatingCircuit; typCircuit : WagoAppBuildingHVAC.typConfigStartStopHeatingCircuit; typOptim : WagoAppBuildingHVAC.typConfigStartStopOptimization; END_VAR
fbCircuit(xAuto := xAuto, xManual := xManual, xSwitchOnComfortMode := xComfort,
    iTimeBeforeOperation := fbSched.iTimeBeforeOperation, rRoomTemperature := rRoom,
    rDampedOutsideTemperature := rDamped, rAveragedOutsideTemperature := rMean, typConfigParameters := typCircuit,
    typConfigStartStopOptimization := typOptim, xEnableSystem => xRun, xComfortMode => xComfortOn, xHeatingPeriod => xSeason);
```
**Seen in simulation:** a warm outside switches the circuit off (`xHeatingPeriod`). Below 13 °C in the room, support mode heats up to 15 °C. In economy mode the circuit stays enabled outside comfort hours. Start optimization worked with 10 min left before use.

**Watch:** Without `iTimeBeforeOperation` there is no start optimization: take it from `FbScheduler`. Two outside temperatures are expected, damped and averaged. See the two cards below.

### FbCalculatedSupplyTemperature
WagoAppBuildingHVAC. Supply setpoint from the heating curve, with comfort and reduced modes and a ramp.
```
VAR fbSupply : WagoAppBuildingHVAC.FbCalculatedSupplyTemperature; typSupply : WagoAppBuildingHVAC.typConfigCalculatedSupplyTemperature; END_VAR
fbSupply(xEnable := xRun, xComfortMode := xComfortOn, rOutsideTemperature := rDamped, rSupplyTemperature := rSupply,
    typConfigParameters := typSupply, rReferenceSupplyTemperature => rSupplySet);
```
**Seen in simulation:** default curve, comfort: 71.6, 58.0 and 42.6 °C for -10, 0 and +10 °C outside, 30 °C at +20. Economy at 0 °C: 46 °C. `rStepRangeRamp` is in K per **minute**: with the default of 1, the way from 30 to 71 °C takes 41 min. Disabled, the setpoint is 0.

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
**Seen in simulation:** values at 7, 14 and 19 h, the last one counted twice. The mean stays at 0 until 19 h of the first day.

**Watch:** The in-out value should be RETAIN. Until `xValid` the 0 °C means winter to the heating blocks: use the outside temperature instead.

### FbCoolingCharacteristics
WagoAppBuildingHVAC. Cooling curve: supply setpoint from outside temperature.
```
VAR fbCool : WagoAppBuildingHVAC.FbCoolingCharacteristics; typCool : WagoAppBuildingHVAC.typConfigCoolingCharacteristics; END_VAR
fbCool(rOutsideTemperature := rDamped, typConfigParameters := typCool, rReferenceSupplyTemperature => rColdSet);
```
**Seen in simulation:** 19 °C up to 20 °C outside, then a straight line down to 9 °C at 40 °C.

**Watch:** Add a dew point limit for cooling ceilings.

### FbDHWController
WagoAppBuildingHVAC. Hot water tank charging with two sensors, valve and priority.
```
VAR fbDhw : WagoAppBuildingHVAC.FbDHWController; typDhw : WagoAppBuildingHVAC.typConfigDHWController; END_VAR
fbDhw(rReferenceDHWTemperature := rDhwSet, rUpperStorageTankTemperature := rTop, rLowerStorageTankTemperature := rBottom,
    rSupplyTemperature := rSupply, typConfigParameters := typDhw, xQuit := xQuit, xChargingPump => xCharge, rValvePosition => rValve);
```
**Seen in simulation:** charging starts when the **upper** sensor is below setpoint - 5 K, and stops when the **lower** one reaches the setpoint. A cold bottom alone does not start it. Priority from setpoint - 20 K. Forced charge below 5 °C. The supply alarm did not come: 40 s at 30 °C against 65 °C, limit 3 s. The same with a two-way valve.

**Watch:** Do not count on `xSupplyTemperatureAlarm` without testing it. For legionella add `FbAntiLegionella`. The scald protection is not in this block.

### FbValveAndPump
WagoAppBuildingHVAC. Mixing valve and circuit pump together, with anti-seize run.
```
VAR fbValvePump : WagoAppBuildingHVAC.FbValveAndPump; typValvePump : WagoAppBuildingHVAC.typConfigValveAndPump; END_VAR
fbValvePump(xEnablePump := xRun, rValvePosition := rValve, rOutsideTemperature := rOutside, xRepairSwitch := xRepairOk, xMotorProtection := xMotorOk,
    typConfigParameters := typValvePump, xQuit := xQuit, dwOperatingMinutes := dwPumpMin, xPump => xPump, rY_Valve => rYValve,
    xErrorPump => xPumpFault);
```
**Seen in simulation:** **the pump ran as long as the valve was above 3 %, even with `xEnablePump` FALSE.** Motor fault stops it until `xQuit`; the valve keeps its position.

**Watch:** For enable AND valve, set `xEnablePumpViaEnableAndValve := TRUE`. It then ran only with both. Set `rValvePosition` to 0 when the circuit is off. `xPumpWinter` (pump on in frost) is FALSE by default.

### FbPumpFC
WagoAppBuildingHVAC. Pump on a frequency converter.
```
VAR fbPumpFc : WagoAppBuildingHVAC.FbPumpFC; typPumpFc : WagoAppBuildingHVAC.typConfigPumpFC; END_VAR
fbPumpFc(xEnablePump := xRun, rSpeedPump := rSpeed, xRepairSwitch := xRepairOk, xMotorProtection := xMotorOk,
    xErrorFC := xFcFault, typConfigParameters := typPumpFc, xQuit := xQuit, dwOperatingMinutes := dwFcMin, xFC => xFcOn,
    xBypass => xPumpBypass, rY_Pump => rYPump, xErrorPump => xPumpFault);
```
**Seen in simulation:** off after `tOffDelay`. On `xErrorFC`, bypass after `tBypassDelay`, and return without acknowledgement. **`xErrorPump` stays FALSE.** Motor protection stays until `xQuit`.

**Watch:** Make your own alarm from `xErrorFC`. Without a bypass contactor the pump just stops, with no fault shown.

### FbModulatingBoiler
WagoAppBuildingHVAC. Modulating boiler: burner enable, load, boiler pump and return temperature hold.
```
VAR fbBoiler : WagoAppBuildingHVAC.FbModulatingBoiler; typBoiler : WagoAppBuildingHVAC.typConfigModulatingBoiler; typState1 : WagoAppBuildingHVAC.typStatusBoiler; END_VAR
fbBoiler(xAuto := xAuto, xManual := xManual, xSwitchOnBoiler := xB1, xSafetyChain := xChainOk, rReferenceBoilerTemperature := rBoilerSet,
    rActualBoilerTemperature := rBoiler, rActualReturnTemperature := rReturn, typConfigParameters := typBoiler, xQuit := xQuit,
    dwOperatingMinutes := dwBoilerMin, xEnableBurner => xBurner, rY_Burner => rYBurner, xBoilerPump => xBoilerPump, typStatusBoiler => typState1);
```
**Seen in simulation:** in closed loop with a simulated boiler it started on base load, then modulated and held the setpoint + 3 K. Off above 90 °C and back by itself, off and locked on an open safety chain. **With `bLeadBoiler` equal to `bBoilerNumber` it never modulated**: `rY_Burner` stayed at 0.

**Watch:** Leave `bLeadBoiler` at 0 on the boiler block, in a cascade too: `Fb2BoilerStrategy` already chooses. Set `bBoilerNumber` 1 and 2. Burner safety chain and limit thermostats stay in hardware.

### Fb2BoilerStrategy
WagoAppBuildingHVAC. Sequence of two boilers with lead change and overheating protection.
```
VAR fbTwoBoilers : WagoAppBuildingHVAC.Fb2BoilerStrategy; typTwoBoilers : WagoAppBuildingHVAC.typConfig2BoilerStrategy; typState1 : WagoAppBuildingHVAC.typStatusBoiler; typState2 : WagoAppBuildingHVAC.typStatusBoiler; END_VAR
fbTwoBoilers(bLeadBoiler := 1, rReferenceSystemSupplyTemperature := rSupplySet, rActualSystemSupplyTemperature := rSupply,
    typConfigParameters := typTwoBoilers, typStatusBoiler1 := typState1, typStatusBoiler2 := typState2,
    xSwitchOnBoiler1 => xB1, xSwitchOnBoiler2 => xB2, rReferenceTemperatureBoiler => rBoilerSet);
```
**Seen in simulation:** boiler setpoint = system setpoint + 3 K. The second boiler came after the delay with the first at its maximum. Above 85 °C both went off. With a fault on the lead boiler the other one took over at once. Closed loop with two `FbModulatingBoiler`: the lead went to 100 %, the second joined after the delay, and the pair held the setpoint. The same plant with `bLeadBoiler := bLeadingBoiler` on the boilers fell to 31 °C.

**Watch:** Connect the status structures from the boiler blocks, and leave their `bLeadBoiler` at 0. `bLeadingBoiler` is for the display.

### FbLimitController
WagoAppBuildingHVAC. Limiting controller, for example a minimum supply temperature.
```
VAR fbLimit : WagoAppBuildingHVAC.FbLimitController; typLimit : WagoAppBuildingHVAC.typConfigLimitController; END_VAR
fbLimit(rReferenceValue := rTarget, rActualValue := rSupply, typConfigParameters := typLimit, rY => rYLimit);
```
**Seen in simulation:** minimum limit: 0 % when fine, rises when the value is too low. Two kelvins too low gave 5 %, then only 0.06 % per second. Maximum limit: 100 % when fine, falls when the value is too high. A NaN on `rActualValue`, even for 2 s, **blocked it for good**: output at 0, not freed by `xEnable`.

**Watch:** Combine it with the main controller by `MAX` for a minimum, by `MIN` with `xLimitMaxValue := TRUE` for a maximum. For frost, raise `rKp`: the default is slow. Put `examples/FB_RealGuard.st` before it when the value comes from a bus or a calculation.

### FbRamp
WagoAppBuildingHVAC. Ramp on a setpoint.
```
VAR fbRamp : WagoAppBuildingHVAC.FbRamp; typRamp : WagoAppBuildingHVAC.typConfigRamp; END_VAR
fbRamp(rInput := rTarget, typConfigParameters := typRamp, rOutput => rRamped);
```
**Seen in simulation:** 2 per second as set, smooth. The first cycle after a start, and `xEnable` FALSE, give the input **without ramp**.

**Watch:** For a ramp at start-up, begin with the present value on the input. `tTimeBase` is 1 min by default.

### FbMinMidMax
WagoAppBuildingHVAC. Minimum, mean and maximum of up to six values.
```
VAR fbMinMax : WagoAppBuildingHVAC.FbMinMidMax; END_VAR
fbMinMax(bNumber := 3, rValue_1 := rT1, rValue_2 := rT2, rValue_3 := rT3, rMinValue => rLow, rAverageValue => rMid, rMaxValue => rHigh);
```
**Seen in simulation:** inputs above `bNumber` are ignored, wrong values included.

**Watch:** Set `bNumber`, or the unused zeros count.

### FbPIDSingleRoomController
WagoAppBuildingHVAC. Single-room PID with comfort, standby, night, window contact and dew point.
```
VAR fbRoom : WagoAppBuildingHVAC.FbPIDSingleRoomController; typRoom : WagoAppBuildingHVAC.typConfigPIDSingleRoomController; END_VAR
fbRoom(rRoomTemperature := rRoom, xComfortStandby := xComfortOn, xNightMode := xNight, xWindowContact := xWindow,
    rReferenceComfort := 21.0, typConfigParameters := typRoom, rY_Heating => rYHeat, rY_Cooling => rYCool);
```
**Seen in simulation:** `rReferenceComfort` is the heating setpoint; cooling is `rDeadZone` above, 21 and 23 °C. Standby 19 and 25, night 17 and 27, window open 7 and 35. No output in the first 5 s. A room already cold at start gets the integral only: 1.3 % more every 5 s. A NaN on the room temperature, even for 2 s, blocked it for good, both outputs at 0.

**Watch:** Outputs in percent and in 0..32767. The window contact still heats below 7 °C: that is the frost protection. Put `examples/FB_RealGuard.st` before it when the value comes from a bus or a calculation.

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
**Seen without its device, in simulation:** no module: `sStatus` "No interface connected".

**Watch:** All SMI blocks in one task.

### FbSMI_Move_Pos
WagoAppSMI. Moves an SMI motor to a position in percent.
```
VAR fbSmiPos : WagoAppSMI.FbSMI_Move_Pos; END_VAR
fbSmiPos(bPortSMI := 1, xStart := xStart, bAddress := 1, rPosition := 50.0, xReady => xReady);
```
**Seen without its device, in simulation:** no module: **`xReady` stays TRUE**, only `sStatus` says "No interface connected".

**Watch:** `xStart` works on a rising edge, and a failed command is repeated up to twice. `wGroup` addresses several motors at once.

### FbMpbusMaster
WagoAppMP_Bus. MP-Bus master, one instance for each module.
```
VAR fbMp : WagoAppMP_Bus.FbMpbusMaster; portMp : WagoAppMP_Bus.WagoTypesModule_750_643.I_Module_750_643; END_VAR
fbMp(I_Port := portMp, bPortMpBus := 1);
```
**Seen without its device, in simulation:** no module: `sStatus` "Invalid port".

### FbMpBusDamperAndLinearActuator
WagoAppMP_Bus. Belimo damper or linear actuator: setpoint, position, sensor value.
```
VAR fbMpDamper : WagoAppMP_Bus.FbMpBusDamperAndLinearActuator; END_VAR
fbMpDamper(xEnable := TRUE, bPortMpBus := 1, bAddress := 1, tCycleTime := T#5S, rPosition := rPos, rOutPosition => rPosFb);
```
**Seen without its device, in simulation:** no module: `xReady` FALSE, position 0, empty `sStatus`.

**Watch:** The actuator address must be set first with `FbMpBusAddressing` or the vendor tool.

### FbMpBusRoomSensor
WagoAppMP_Bus. MP-Bus room sensor: temperature, humidity, CO2, VOC.
```
VAR fbMpRoom : WagoAppMP_Bus.FbMpBusRoomSensor; END_VAR
fbMpRoom(xEnable := TRUE, bPortMpBus := 1, bAddress := 2, rTemperature => rRoom, rCO2 => rCo2);
```
**Seen without its device, in simulation:** no module: **0 °C, no sensor fault, `sStatus` "OK"**. Only `xReady` at FALSE tells: do not use the values without it.

**Watch:** Read the fault output of each sensor before using the value.

### FbMBusMaster
WagoAppM_Bus. M-Bus master, one instance for each module.
```
VAR fbMbus : WagoAppM_Bus.FbMBusMaster; portMbus : WagoAppM_Bus.WagoTypesModule_753_649.I_Module_753_649; END_VAR
fbMbus(I_Port := portMbus, bPortMBus := 1);
```
**Seen without its device, in simulation:** no module: `sStatus` "Invalid port".

### FbMBusHeat
WagoAppM_Bus. Heat meter over M-Bus. `xStart` is set by you and reset by the block.
```
VAR fbHeatMeter : WagoAppM_Bus.FbMBusHeat; END_VAR
fbHeatMeter(bPortMBus := 1, dwAddress := 5, xStart := xReadHeat, xUpdate => xNewHeat);
IF xNewHeat THEN
    sHeat := fbHeatMeter.typEnergy.sValue;
END_IF
```
**Seen without its device, in simulation:** no answer: `xStart` stays TRUE for good, `sStatus` "App: busy". Add your own time limit.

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
**Seen without its device, in simulation:** no answer: `xStart` stays TRUE for good, `sStatus` "OK". Add your own time limit.

**Watch:** Values are texts with a unit and a power of ten (`sPof10`): convert before calculating. Battery meters allow few readings a day. `sStatus` "OK" is no proof of an answer: wait for `xUpdate`.

### FbGateway
WagoAppEnocean. EnOcean gateway on a serial port. The device blocks refer to it by port number.
```
VAR fbRadio : WagoAppEnocean.FbGateway; portRs : WagoAppPlcModbus.WagoTypesCom.I_WagoSysComBase; END_VAR
fbRadio(I_Port := portRs, bPortEnOcean := 1);
```
**Seen without its device, in simulation:** no port: empty `sStatus`, no error.

### FbEnoceanF60201_RockerSwitch_2_Rocker
WagoAppEnocean. EnOcean rocker switch, profile F6-02-01, two rockers.
```
VAR fbRocker : WagoAppEnocean.FbEnoceanF60201_RockerSwitch_2_Rocker; END_VAR
fbRocker(bPortEnOcean := 1, dwID := dwRocker, xButton_AI => xKeyOn, xButton_AO => xKeyOff);
```
**Seen without its device, in simulation:** no telegram: `xValid` FALSE, `sStatus` "OK".

**Watch:** The pins end with the letter O, not the digit zero: `xButton_AO`. Outputs are TRUE while pressed.

### FbEnoceanA50205_TempSensor
WagoAppEnocean. EnOcean temperature sensor, profile A5-02-05.
```
VAR fbRadioTemp : WagoAppEnocean.FbEnoceanA50205_TempSensor; END_VAR
fbRadioTemp(bPortEnOcean := 1, dwID := dwTempId, tTimeOut := T#60M, xValid => xTempOk, rTemperature => rRadioTemp);
```
**Seen without its device, in simulation:** no telegram: **20.0 °C from the first cycle**, `xValid` FALSE, then `sStatus` "Timeout" after `tTimeOut`. A plausible value that was never measured: test `xValid`.

**Watch:** `xValid` falls after `tTimeOut` without telegram: use it.

### FbEnoceanA51401_Window_DoorSensor
WagoAppEnocean. EnOcean window or door contact, profile A5-14-01. State in `typWindow_OpenClose`.
```
VAR fbWindow : WagoAppEnocean.FbEnoceanA51401_Window_DoorSensor; END_VAR
fbWindow(bPortEnOcean := 1, dwID := dwWindowId);
```
**Seen without its device, in simulation:** no telegram: `xValid` FALSE, `sStatus` "OK".

### FbGenibusMaster
WagoAppSerial_GENIbus. GENIbus master for Grundfos pumps, RS-485.
```
VAR fbGeni : WagoAppSerial_GENIbus.FbGenibusMaster; portRs : WagoAppPlcModbus.WagoTypesCom.I_WagoSysComBase; END_VAR
fbGeni(I_Port := portRs, bPortGENIbus := 1);
```
**Seen without its device, in simulation:** no port: `sStatus` "No interface connected", `xCOM_PORT_IS_OPEN` FALSE.

### FbGENIbusMagna3_Pump
WagoAppSerial_GENIbus. Grundfos MAGNA3: values, and control when `xReadOnly` is FALSE. Values are structures with `rValue` and a unit text.
```
VAR fbMagna : WagoAppSerial_GENIbus.FbGENIbusMagna3_Pump; END_VAR
fbMagna(xEnable := TRUE, bPortGENIbus := 1, bAddress := 231, xReadOnly := TRUE, xAlarm => xPumpAlarm);
rHead := fbMagna.typPump_Head.rValue;
```
**Seen without its device, in simulation:** no port: **`sStatus` "OK", `xAlarm` FALSE**. Watch `xCOM_PORT_IS_OPEN` of the master and the age of the values.

**Watch:** 231 is the default address. The documentation counts addresses in two ways, 1 to 32 and 231 upwards: check on site. `xReadOnly` puts the pump in local mode.

### FbThiesMaster
WagoSolThies. Modbus master for Thies sensors.
```
VAR fbThies : WagoSolThies.FbThiesMaster; portRs : WagoAppPlcModbus.WagoTypesCom.I_WagoSysComBase; END_VAR
fbThies(I_Port := portRs, bPortThies := 1, udiBaudrate := 9600);
```
**Seen without its device, in simulation:** no port: `xIsConnected` FALSE and an error text in `sStatus`.

**Watch:** Other Modbus devices can not share this master.

### FbThiesClimaSensorUS
WagoSolThies. Thies Clima Sensor US: wind, temperature, humidity, pressure.
```
VAR fbStation : WagoSolThies.FbThiesClimaSensorUS; typStation : WagoSolThies.typThiesClimaSensorUS; END_VAR
fbStation(bPortThies := 1, bSlaveAddress := 1, tCycleTime := T#5S, typThiesClimaSensorUS => typStation);
```
**Seen without its device, in simulation:** no port: `xBusy` stays TRUE, `sStatus` "Invalid parameter(s)".

**Watch:** Each value has its own error flag.

### FbDaliMaster
WagoAppDALI. DALI master, one instance for each module or port.
```
VAR fbDali : WagoAppDALI.FbDaliMaster; portDali : WagoAppDALI.WagoTypesModule_753_647.I_Port_753_647; END_VAR
fbDali(bPortDALI := 1, I_Port := portDali);
```
**Seen without its device, in simulation:** no module: empty `sStatus`. The other DALI blocks give the message.

**Watch:** All other DALI blocks find it by `bPortDALI`.

### FbDaliSwitchOnOff
WagoAppDALI. Switches a DALI address or group.
```
VAR fbDaliOnOff : WagoAppDALI.FbDaliSwitchOnOff; typGroup1 : WagoAppDALI.typBallast := (bAddress := 1, xIsGroup := TRUE, bPortDALI := 1); END_VAR
fbDaliOnOff(typBallast := typGroup1, xOn := xOn, xOff := xOff, rActualLevel => rLevel);
```
**Seen without its device, in simulation:** no module: `xReady` FALSE, `sStatus` "Interface to the DALI module is missing".

**Watch:** `typBallast` holds address, group flag and port.

### FbDaliDimDoubleButton
WagoAppDALI. DALI dimming with two buttons.
```
VAR fbDaliDim2 : WagoAppDALI.FbDaliDimDoubleButton; typGroup1 : WagoAppDALI.typBallast := (bAddress := 1, xIsGroup := TRUE, bPortDALI := 1); typDaliDim : WagoAppDALI.typDimDoubleButton; END_VAR
fbDaliDim2(typBallast := typGroup1, xOnAndStepUp := xUp, xOffAndStepDown := xDown, typConfigParameters := typDaliDim);
```
**Seen without its device, in simulation:** no module: `sStatus` "Interface to the DALI module is missing", level 0, no error output.

### FbDaliActualLevelControlGears
WagoAppDALI. Present level of all control gear on the line, in `aActualLevel`.
```
VAR fbDaliLevels : WagoAppDALI.FbDaliActualLevelControlGears; END_VAR
fbDaliLevels(bPortDALI := 1);
```
**Seen without its device, in simulation:** no module: `xReady` FALSE, `sStatus` "Interface to the DALI module is missing".

**Watch:** Polling a full line takes time and slows the other commands.

### FbDaliSensorPresence
WagoAppDALI. Presence from a DALI-2 sensor instance.
```
VAR fbDaliPresence : WagoAppDALI.FbDaliSensorPresence; typPresence : WagoAppDALI.typSensor := (bAddress := 0, bInstanceType := 3, bInstanceNumber := 0, bPortDali := 1); END_VAR
fbDaliPresence(typSensor := typPresence, xPresence => xPresence);
```
**Seen without its device, in simulation:** no module: `xPresence` FALSE, as in an empty room. Only `sStatus` and `xReady` tell the difference.

**Watch:** The instance type and number come from the sensor data sheet.

### FbAC_Compact_494
WagoAppPowerMeasurement. Three-phase measurement module 750-494.
```
VAR fb494 : WagoAppPowerMeasurement.FbAC_Compact_494; port494 : WagoAppPowerMeasurement.WagoTypesModule_75x_49x.I_Module_75x_494; END_VAR
fb494(xEnable := TRUE, I_Port := port494, tCycleTime := T#1S, xValid => xPowerOk, rTotalActivePower => rPower, rTotalActiveEnergy => rEnergy);
```
**Seen without its device, in simulation:** no module: `xError`, `xValid` FALSE.

**Watch:** Set the current transformer ratio in the module settings before trusting power values.

### Fb787_87xGetData
WagoAppPowerSupply. Reads a WAGO 787-87x UPS over its serial interface: battery, buffer mode.
```
VAR fbUps : WagoAppPowerSupply.Fb787_87xGetData; portRs : WagoAppPlcModbus.WagoTypesCom.I_WagoSysComBase; END_VAR
fbUps(xEnable := TRUE, I_Port := portRs, xReset := xUpsReset, xDataValid => xUpsOk, rVoltageBattery => rBattery, xBufferMode => xOnBattery);
```
**Seen without its device, in simulation:** no port: `xComPortOpen` and `xDataValid` FALSE, values 0, no error output.

**Watch:** `xReset` is an in-out.

### FbPAC4200
WagoAppEnergyDevices. Siemens SENTRON PAC4200 over Modbus TCP.
```
VAR fbPac : WagoAppEnergyDevices.FbPAC4200; END_VAR
fbPac(xEnable := TRUE, bUnitID := 1, sHost := '192.168.1.60', wPort := 502, xValid => xPacOk);
rPacPower := fbPac.typOutputValues.rActivePower_L1;
```
**Seen without its device, in simulation:** nobody listens on the port: `xError`, `xValid` FALSE, values NaN. A NaN blocks the WAGO controllers and filters: guard it.

**Watch:** Values are NaN until the first valid reading: test `xValid`.


## Network, files, system

### FbMbSimpleServerTcp
WagoAppPlcModbus. Modbus TCP server with four tables of yours.
```
VAR fbServer : WagoAppPlcModbus.FbMbSimpleServerTcp; END_VAR
fbServer(xOpen := TRUE, wPort := 502, bUnitId := 1, axDiscreteInputs := axDi, axCoils := axCoil,
    awInputRegisters := awIn, awHoldingRegisters := awHold);
```
**Seen without its device, in simulation:** opens at once and counts its clients, 0 here. Without a client nothing tells a wrong port or a firewall.

**Watch:** The tables are passed directly, without `ADR`. The default port is 2000. There is no access control: restrict it with the firewall.

### FbHTTPs_Get_2
WagoAppHTTP. HTTPS GET. Address and answer are pointers with lengths.
```
VAR fbGet : WagoAppHTTP.FbHTTPs_Get_2; typTls : WagoAppHTTP.WagoTypesCurl.typSSL_Options; END_VAR
fbGet(pURI := ADR(sUrl), udiURI_Length := INT_TO_UDINT(LEN(sUrl)), pRxBuffer := ADR(sAnswer), udiRxBufferSize := SIZEOF(sAnswer) - 1,
    tTimeout := T#10S, typSSL_Options := typTls, xTrigger := xGet);
```
**Seen without its device, in simulation:** **the first `xTrigger` stops the simulated application.** This block can only be tested on a controller: leave it out of a simulation.

**Watch:** Keep one byte free in the answer for the end of text. Leave `xVerifyPeer` and `xVerifyHost` at TRUE. BC100: no.

### FbHTTPs_Post_2
WagoAppHTTP. HTTPS POST with body and header.
```
VAR fbPost : WagoAppHTTP.FbHTTPs_Post_2; typTls : WagoAppHTTP.WagoTypesCurl.typSSL_Options; END_VAR
fbPost(pURI := ADR(sUrl), udiURI_Length := INT_TO_UDINT(LEN(sUrl)), pPostfields := ADR(sBody), udiPostfieldLength := INT_TO_UDINT(LEN(sBody)),
    pHeader := ADR(sHeader), udiHeaderLength := INT_TO_UDINT(LEN(sHeader)), pRxBuffer := ADR(sAnswer2),
    udiRxBufferSize := SIZEOF(sAnswer2) - 1, tTimeout := T#10S, typSSL_Options := typTls, xTrigger := xPost);
```
**Watch:** Keep one byte free in the answer for the end of text. Leave `xVerifyPeer` and `xVerifyHost` at TRUE. Not run: `FbHTTPs_Get_2`, of the same library, stops the simulated application at the first `xTrigger`, so leave this one out of a simulation too. BC100: no.

### FbSmtpSendMail
WagoAppMail. E-mail by SMTP.
```
VAR fbMail : WagoAppMail.FbSmtpSendMail; END_VAR
fbMail(sServer := 'smtp.example.com', wPort := 465, sUser := 'plc@example.com', sPassword := '',
    eAuthentication := WagoAppMail.eAuthentication.eLOGIN, eEncryption := WagoAppMail.eEncryption.eSMTPS, tTimeout := T#30S,
    sFrom := 'plc@example.com', sTo := 'service@example.com', sSubject := 'Boiler fault', sMessage := 'See the screen', xTrigger := xMail);
```
**Seen without its device, in simulation:** no server: still `xBusy` 7 s after a trigger with `tTimeout` at 5 s, no error yet.

**Watch:** Do not write the password in the code: load it from a protected file. BC100: no.

### FbSnmpManager_Get
WagoAppSNMP. SNMP v1/v2c read of one OID.
```
VAR fbSnmp : WagoAppSNMP.FbSnmpManager_Get; END_VAR
fbSnmp(xExecute := xSnmp, sHost := '192.168.1.70', sOID := '1.3.6.1.2.1.1.3.0', sCommunity := 'public');
```
**Seen without its device, in simulation:** nobody answers: **`xDone` TRUE, `xError` FALSE** within 8 s. Check the data, not only `xDone`.

**Watch:** The community travels in clear text: prefer `FbSnmpManager_Get_V3`. BC100: no.

### Fb_JSON_Writer_01
WagoAppJSON. Fills a JSON text: each `#Parameter` of the frame takes the next value of the array.
```
VAR fbJson : WagoAppJSON.Fb_JSON_Writer_01; sFrame : STRING(WagoAppJSON.JSON_MAX_STRING) := '{"temp": #Parameter, "unit": "#Parameter"}'; sJson : STRING(WagoAppJSON.JSON_MAX_STRING); END_VAR
fbJson(sJSON_BaseFrame := sFrame, aParameterValues := asValue, xTrigger := xJson, sOutput := sJson);
```
**Seen in simulation:** exact text, ready one cycle after `xTrigger`.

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
**Seen without its device, in simulation:** missing file: 3 s later all outputs were FALSE and `eResult` OK. Nothing is left to read: catch `xTerminated` in every cycle.

**Watch:** There is no `xTrigger`: all blocks of WagoAppFileDir start with a method.

### FbCopyFile
WagoAppFileDir. Copies a file. The action starts with the method `Start`, the block is then called each cycle.
```
VAR fbCopy : WagoAppFileDir.FbCopyFile; END_VAR
rtCopy(CLK := xCopy);
IF rtCopy.Q THEN
    fbCopy.Start(sSourceName := '/home/codesys/config.csv', sDestinationName := '/home/codesys/config.bak', xOverwrite := TRUE);
END_IF
fbCopy();
```
**Seen without its device, in simulation:** missing source file: 3 s later no `xError`, `eResult` OK. Catch `xTerminated` in every cycle, then check the copy.

**Watch:** Without `xOverwrite` an existing target gives an error.

### FbDatalogger
WagoAppDatalogger. CSV log on events or at intervals. Channels and path are in the configuration.
```
VAR fbLog : WagoAppDatalogger.FbDatalogger; typLog : WagoAppDatalogger.typConfigDatalogger; END_VAR
fbLog(xActivate := TRUE, xEvent := xLogNow, typConfigParameters := typLog);
```
**Seen without its device, in simulation:** no SD card: `xReady` TRUE, `sStatus` "Cyclic Logging OFF", no error on an event.

**Watch:** The default path is the SD card. Frequent writes wear the flash memory.

### FbFTPS_FileWrite
WagoAppFTP. Sends a file by FTPS.
```
VAR fbFtps : WagoAppFTP.FbFTPS_FileWrite; END_VAR
fbFtps(sServer := 'ftp.example.com', sUser := 'plc', sPassword := '', sLocalPath := '/home/codesys/log.csv', sRemotePath := '/log.csv',
    xTrigger := xFtps);
```
**Seen without its device, in simulation:** no server, no file: `xError`, `xTrigger` falls.

**Watch:** Do not write the password in the code. BC100: no.

### FbGetNtpConfig
WagoAppConfigTool. Reads the time server settings.
```
VAR fbNtp : WagoAppConfigTool.FbGetNtpConfig; END_VAR
fbNtp(xExecute := xNtp, xEnabled => xNtpOn);
```
**Seen without its device, in simulation:** the simulation answers `xDone` with empty settings.

**Watch:** `FbSetNtpConfig` writes them: it changes the controller settings. BC100: no.

### FbAppLED_SetStatic
WagoAppAppLED. Colour of a user LED.
```
VAR fbLed : WagoAppAppLED.FbAppLED_SetStatic; END_VAR
fbLed(xEnable := TRUE, eLedID := WagoAppAppLED.WagoTypesAppLED.eLedID.AppLED_1, eLedColor := WagoAppAppLED.WagoTypesAppLED.eLedColor.Green);
```
**Seen without its device, in simulation:** no LED: `xError` and `xBusy` both TRUE.

**Watch:** Which LEDs exist depends on the controller.

### FbPublicHoliday
WagoAppScheduler. Public holidays, movable ones included.
```
VAR fbHoliday : WagoAppScheduler.FbPublicHoliday; typHoliday : WagoAppScheduler.typPublicHoliday; END_VAR
fbHoliday(dtActualDateTime := dtNow, typConfigParameters := typHoliday, xHoliday => xHoliday);
```
**Seen in simulation:** movable dates right for 2026 and 2027. A date in `aCustomPublicHoliday` comes back every year. All switches are FALSE at first. With the French list below, a run through 2026 gave exactly the 11 days.

**Watch:** For France set `xNewYear`, `xEasterMonday`, `xLabourDay`, `xAscensionDay`, `xWhitMonday`, `xAssumptionOfMary`, `xAllSaintsDay` and `xChristmasDay`, and add 8 May, 14 July and 11 November to `aCustomPublicHoliday`, with `xActivate`.

### FbScheduler
WagoAppScheduler. Complete schedule: weekly, special periods, holidays, party mode, manual.
```
VAR fbSched : WagoAppScheduler.FbScheduler; fbHoliday : WagoAppScheduler.FbPublicHoliday; typSched : WagoAppScheduler.typScheduler; END_VAR
fbSched(dtActualDateTime := dtNow, oPublicHoliday := fbHoliday, typConfigParameters := typSched, xSwitch => xOccupied, rSwitchValue => rValue);
```
**Watch:** `oPublicHoliday` takes the instance of `FbPublicHoliday`. **Seen in simulation:** a special period with `xYearly`, 1 July to 31 August, weekends only, never switched on. For a season, use `FbScheduleWeekly` and test the month with `WagoAppTime.FuMonth(datDate := DT_TO_DATE(dtNow))`. The weekly part worked: a night period, 22:00 to 06:00, needs only the day it starts. Still on at exactly the off time, 18:00:00. Holiday before weekly, party mode before both. `iTimeBeforeOperation` counts the minutes to the next start, and is negative during use.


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
**Seen without its device, in simulation:** nobody answers: `xConnected` FALSE, **no error, and `xTrigger` stays TRUE**. Add your own time limit.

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
**Seen without its device, in simulation:** no server: the login says "Try to connect to ..." without an error. A request without login: "Not connected with database, LOGIN before use", `xTrigger` falls.

**Watch:** the statement is an array of texts, put end to end. Call the login block in every cycle, and execute only when `xConnected`. Never build a statement from a text typed on a screen. Give the account the rights it needs and no more. BC100: not tested.

### FbDmxMaster
WagoAppDMX. DMX512 line. The channels are set by a function, the master sends them.
```
VAR fbDmx : WagoAppDMX.FbDmxMaster; END_VAR
VAR_INPUT portDmx : WagoAppDMX.WagoTypesCom.I_WagoSysDmx; END_VAR
xOk := WagoAppDMX.FuDmxSetChannel(bPortDmx := 1, iChannel := 1, bValue := bRed);
fbDmx(I_Port := portDmx, bPortDmx := 1, iNumberOfChannel := 3, xBlackout := FALSE);
```
**Seen without its device, in simulation:** no module: `sStatus` "Invalid Port". `FuDmxSetChannel` returns TRUE all the same.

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
**Seen without its device, in simulation:** a record filled by hand ("12345", "3", "Wh", to kWh) gave `xError`: the text format it expects was not found. Test it with a real meter.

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
**Seen in simulation:** starts pump 1. Changes over in one cycle, never both on. Real period about 0.5 s over `tPermutTime`. A faulty pump is replaced at once.

**Watch:** Nearly all pins are in-out: constants are refused, `TRUE` included. To read every line, see `examples/FB_TwoPumps.st`.

### FbCommandOpenVPN
WagoAppVPN_FR. Starts, stops and restarts the OpenVPN connection of the controller.
```
VAR fbVpn : WagoAppVPN_FR.FbCommandOpenVPN; END_VAR
fbVpn(xEnable := TRUE, xStart := xStartVpn, xStop := xStopVpn, xRestart := xAgain, xGetIP := xAskIp, xState => xVpnOn, sIPAdress => sIp);
```
**Seen without its device, in simulation:** no VPN: `xStart` falls, `xState` FALSE, no error, the reason is in `sStatus`, in French.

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
**Seen without its device, in simulation:** off a controller: `xError`, `xTrigger` falls, the failed command is in `sStatus`.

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
**Seen without its device, in simulation:** off a controller: `xError`, `xTrigger` falls, the failed command is in `sStatus`.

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
**Seen in simulation:** starts with the on time.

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
