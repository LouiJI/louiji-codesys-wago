# Block cards

32 common WAGO blocks: what they do, the pins that matter, a call that builds, and what to watch for. 208 more are in `blocks-building.md` and `blocks-more.md`. Written from tests and in our own words. This is not the vendor documentation, and pins left out are not listed as such.

**Conditions.** Every call was compiled on a PFC200 750-8212 with CODESYS 3.5.22.10, December 2026, with the versions given below. **Seen** means observed in simulation. **Seen without its device** means run in simulation with no module, bus or server: it shows the reaction to a missing device, nothing more. For other controllers see `compatibility.md`. Pins can change between versions, so compile on the target.

Find a card: `grep -n "^### " references/blocks*.md`, then read that card only. Sections: light and presence; shades; HVAC; signals and counters; buses; energy and France.

| Library | Version | Cards |
| --- | --- | --- |
| WagoAppBuilding | 1.0.3.13 | light, shade, signals |
| WagoAppBuildingHVAC | 1.0.5.20 | HVAC, `FbImpulseCounter` |
| WagoAppScheduler | 1.1.2.20 | `FbScheduleWeekly` |
| WagoAppPlcModbus | 1.1.5.15 | Modbus |
| WagoAppDALI, WagoAppM_Bus, WagoAppKNX_02 | 1.3.1.15, 1.2.3.2, 1.0.6.13 | DALI, M-Bus, KNX |
| WagoAppCloud, WagoAppPowerMeasurement | 1.3.5.9, 1.7.4.15 | MQTT, energy |
| WagoAppTeleinfo_FR, WagoAppFilPilote_FR | 1.0.7.0, 1.0.1.0 | France |

**Common to most of them**

- Settings travel in a structure, `typConfigParameters`. Declare one variable, change only what differs from the defaults, pass it.
- In-out pins must be connected to a variable, or the build stops.
- `xQuit` acknowledges on a rising edge. Many errors stay until then.
- Percent outputs often have a twin for analog modules, scaled 0..32767.

## Light and presence

### FbLatchingRelay
WagoAppBuilding. On/off light with push buttons. `xButton` toggles, `xCentralOn` and `xCentralOff` force, all on rising edges. Output `xSwitchActuator`.
```
VAR fbRelay : WagoAppBuilding.FbLatchingRelay; END_VAR
fbRelay(xButton := xButton, xCentralOn := xAllOn, xCentralOff := xAllOff, xSwitchActuator => xLamp);
```
**Seen:** on, stays on after release, off at the next press. **Watch:** the state is lost at power off.

### FbDimSingleButton
WagoAppBuilding. Dimmer with one button: short press switches, long press dims. Outputs `rActuator` (%), `wActuatorAnalog` (0..32767), `xSwitchActuator`.
```
VAR fbDim : WagoAppBuilding.FbDimSingleButton; typDim : WagoAppBuilding.typConfigDim; rRecovery : REAL; END_VAR
typDim.typDimmer.rSwitchOnDimLevel := 80.0;
fbDim(xButton := xButton, xCentralOn := xAllOn, xCentralOff := xAllOff,
    typConfigParameters := typDim, rRecoveryValue := rRecovery,
    xSwitchActuator => xLamp, rActuator => rLevel);
```
Settings in `typConfigDim`: `typDimmer.rMinimumDimLevel` 5, `rMaximumDimLevel` 100, `rSwitchOnDimLevel` 90 (101 = last level), `tShortPushButton` 500 ms, `typLightActuator.tDimPeriod` 5 s.
**Seen:** a short press gives 80 %, holding 2 s climbs to 100 %. **Watch:** `rRecoveryValue` is an in-out. Make it `RETAIN PERSISTENT` only to restore the last level after a power cut.

### FbMacroStairwellLightControl
WagoAppBuilding. Timed light with a warning before the end. See `examples/PRG_StairLight.st`. Settings: `typStairwellLightControl.tHoldingTime`, `tPrewarning`, `rPrewarningLevel`.
**Seen:** a press during the warning restarts the full time. **Watch:** `tPrewarning` is part of the holding time, not added to it.

### FbMacroConstantLightControl
WagoAppBuilding. Keeps an illuminance with presence and daylight. `xPresence`, `rSensorLightLevel` (lx), two optional buttons, output `rActuator` (%).
```
VAR fbConst : WagoAppBuilding.FbMacroConstantLightControl; typConst : WagoAppBuilding.typConfigConstantLightControl; END_VAR
typConst.typConstantLightControl.rSetpointIlluminance := 500.0;
fbConst(xPresence := xPresence, rSensorLightLevel := rLux,
    xOnAndStepUp := xUpKey, xOffAndStepDown := xDownKey,
    typConfigParameters := typConst, rActuator => rLevel);
```
**Seen:** 100 lx with presence reaches 100 %; when presence ends the light goes off at once. **Watch:** put `FbPresenceSensor` in front to hold the presence. It waits `tDelayAutoSwitchOn` (10 s) before switching on: this is not a fault. A manual command suspends the control for `tTimeToDisableManual` (15 min).

### FbPresenceSensor
WagoAppBuilding. Holds a presence signal. `xSensorSignal`, `xManualOccupancy`, `tHoldingTime` (2 min), output `xPresence`. `tElapsedTime` counts **up** from the moment the detector drops, although its comment says time left: the time left is `tHoldingTime - tElapsedTime`.
```
VAR fbPresence : WagoAppBuilding.FbPresenceSensor; END_VAR
fbPresence(xSensorSignal := xDetector, tHoldingTime := T#10M, xPresence => xPresence);
```
**Seen:** presence stays for the holding time after the detector drops. **Watch:** many detectors have their own delay, and the two add up.

### FbEvaluateShortLongPress
WagoAppBuilding. Separates short and long presses of one button.
```
VAR fbPress : WagoAppBuilding.FbEvaluateShortLongPress; END_VAR
fbPress(xButton := xKey, tShortPushButton := T#500MS, xShort => xShort, xLong => xLong);
```
**Seen:** `xShort` is TRUE for one cycle, on release. `xLong` stays TRUE while the button is held. **Watch:** use `R_TRIG` on `xLong` when it must act once.

## Shades

### FbSunshadeActuator
WagoAppBuilding. Blind or shutter with slats, priorities and manual override. `xUp`, `xDown`, `xSafety` (wind: goes up and stays), `typAutomaticSunshade` (target position, `xMove`), outputs `xMoveUp`, `xMoveDown`, `bPriority`.
```
VAR fbShade : WagoAppBuilding.FbSunshadeActuator; typShade : WagoAppBuilding.typConfigSunshade; typAuto : WagoAppBuilding.typSunshade; typPos : WagoAppBuilding.typSunshadePosition; END_VAR
typShade.tTotalRunningTimeUp := T#45S;
typShade.tTotalRunningTimeDown := T#42S;
fbShade(xUp := xUp, xDown := xDown, xSafety := xWind,
    typAutomaticSunshade := typAuto, typConfigParameters := typShade,
    typSunshadePosition := typPos, xMoveUp => xRelayUp, xMoveDown => xRelayDown);
```
Settings: measured travel times (60 s), `tReverseIdleTime` 800 ms, `tTotalRunningTimeLamella` 1.5 s, `tTimeManualOverride` 60 min.
**Seen:** a long press runs the full travel, a short press during the travel stops. Position 0 % = up, 100 % = down. The relay stays on for a while after 0 or 100 % is reached. Wind reverses a blind that is going down.
**Watch:** `typSunshadePosition` is an in-out. The position is an estimate from the travel time, so measure both directions. Keep an electrical interlock of the relays.

## HVAC

### FbHeatingCharacteristics
WagoAppBuildingHVAC. Supply temperature from the outside temperature. See `examples/FB_HeatingCircuit.st`. Settings: `rGradient`, `rCurve`, `rMinSupplyTemperature`, `rMaxSupplyTemperature`.
**Seen:** defaults give 72, 58 and 43 degC at -10, 0 and 10 degC. **Watch:** the defaults suit radiators, up to 90 degC. For underfloor heating use about 0.8 and 1.1, and lower the maximum.

### FbPIDController
WagoAppBuildingHVAC. PID for a valve or a fan, output `rY` in %.
```
VAR fbPid : WagoAppBuildingHVAC.FbPIDController; typPid : WagoAppBuildingHVAC.typConfigPIDController; END_VAR
typPid.rKp := 10.0;     // % per K
typPid.rTn := 60.0;     // s
fbPid(xEnable := xRun, rReferenceValue := rSet, rActualValue := rTemp,
    typConfigParameters := typPid, rY => rValve);
```
Other settings: `rTd` 0, `rOutputMin` 0, `rOutputMax` 100, `rDeadZone` 0, `tCycleTime` 100 ms, `xChangeInDirection`.
**Seen:** 2 K too cold gives about 20 % at once, then climbs slowly. **Watch:** heating is the default direction; set `xChangeInDirection` for cooling. Disable it when the plant is off, or the integral part keeps growing. **A NaN on `rActualValue`, even for 2 s, blocks it at 0 for good**; neither `xEnable` nor manual mode freed it. Put `examples/FB_RealGuard.st` before it.

### FbPump
WagoAppBuildingHVAC. Pump with run-on, winter mode, anti-seize run and fault. `xEnablePump`, `rOutsideTemperature`, `xRepairSwitch` and `xMotorProtection` (TRUE = healthy), in-out `dwOperatingMinutes`, outputs `xPump`, `xErrorPump`.
```
VAR fbPump : WagoAppBuildingHVAC.FbPump; typPump : WagoAppBuildingHVAC.typConfigPump; dwPumpMin : DWORD; END_VAR
typPump.tOffDelay := T#5M;
typPump.xPumpWinter := TRUE;
fbPump(xEnablePump := xRequest, rOutsideTemperature := rOutside,
    xRepairSwitch := xRepairOk, xMotorProtection := xMotorOk,
    typConfigParameters := typPump, xQuit := xQuit, dwOperatingMinutes := dwPumpMin,
    xPump => xPump, xErrorPump => xPumpFault);
```
**Seen:** runs on for `tOffDelay`; at -5 degC it runs without request when `xPumpWinter` is set; a motor fault stops it and stays until `xQuit`. **Watch:** `tOffDelay` is 15 min by default: a pump that "does not stop" is often just that. Winter mode is off by default. The anti-seize run is on by default and starts the pump by itself after 48 h of rest.

### FbFan_1Level
WagoAppBuildingHVAC. Fan with belt or flow monitoring. `xEnableFan`, `xRepairSwitch`, `xMotorProtection`, `xV_Belt` (all TRUE = healthy), outputs `xLevel1`, `xErrorFan`.
```
VAR fbFan : WagoAppBuildingHVAC.FbFan_1Level; typFan : WagoAppBuildingHVAC.typConfigFan; dwFanMin : DWORD; END_VAR
fbFan(xEnableFan := xRequest, xRepairSwitch := xRepairOk, xMotorProtection := xMotorOk,
    xV_Belt := xFlowOk, typConfigParameters := typFan, xQuit := xQuit,
    dwOperatingMinutes := dwFanMin, xLevel1 => xFan, xErrorFan => xFanFault);
```
Settings: `tStartUpPeriod` 5 s without monitoring, `tPressureVariation` 5 s. The check of `xContactor`, set by `xAuxiliaryContact`, has a fixed delay of about 1 s: for another delay, use a `TON` of your own and feed `xMotorProtection`.
**Seen:** loss of flow stops the fan and stays until `xQuit`. **Watch:** if the request is still there, **acknowledging restarts the fan immediately**. Warn the operator, or drop the request on a fault.

### FbAntifreezeAir
WagoAppBuildingHVAC. Frost protection of a heating coil. `xFrostMonitor` (**TRUE = no frost**), `rY_Heating` (%), outputs `rY` (%), `xFrostAlarmAir`.
```
VAR fbFrost : WagoAppBuildingHVAC.FbAntifreezeAir; END_VAR
fbFrost(xFrostMonitor := xFrostOk, rY_Heating := rHeatCmd, xQuit := xQuit,
    rY => rHeatValve, xFrostAlarmAir => xFrostAlarm);
```
**Seen:** on frost the valve goes to 100 %. When the thermostat recovers, the valve follows the controller again but the alarm stays until `xQuit`. **Watch:** the block does not stop the fan or close the damper: use `xFrostAlarmAir` for that, and for `FbPump.xFrostAlarmAir`. Keep the hard-wired action of the frost thermostat.

### FbAnalog3Point
WagoAppBuildingHVAC. Drives a three-point valve from a % value. Outputs `xOpen`, `xClose`, estimated position `rY`.
```
VAR fb3Pt : WagoAppBuildingHVAC.FbAnalog3Point; typ3Pt : WagoAppBuildingHVAC.typConfigAnalog3Point_01; END_VAR
typ3Pt.tMaxRuntime := T#120S;
fb3Pt(rInput := rValve, typConfigParameters := typ3Pt, xOpen => xOpen, xClose => xClose, rY => rPosition);
```
**Seen:** with a 4 s runtime, 50 % is reached and both outputs are off. **Watch:** at start it closes the valve for the whole runtime to find its zero, so nothing opens at first. `rY` is an estimate, not a feedback.

### FbPWM
WagoAppBuildingHVAC. Turns a % value into on/off pulses, for a thermal actuator.
```
VAR fbPwm : WagoAppBuildingHVAC.FbPWM; typPwm : WagoAppBuildingHVAC.typConfigPWM; END_VAR
typPwm.tCycleDuration := T#10M;
fbPwm(xEnable := TRUE, rY := rValve, typConfigParameters := typPwm, xPWM => xActuator);
```
**Seen:** 50 % alternates on and off. **Watch:** the defaults (10 min cycle, 1 min minimum) suit slow actuators. Do not wear a relay with short cycles.

### FbAntiLegionella
WagoAppBuildingHVAC. Hot water setpoint with a periodic thermal treatment.
```
VAR fbLegio : WagoAppBuildingHVAC.FbAntiLegionella; typLegio : WagoAppBuildingHVAC.typConfigAntiLegionella; END_VAR
typLegio.xEnableAntiLegionella := TRUE;
fbLegio(xAuto := TRUE, xSwitchOnDHWPreparation := xSchedule,
    rUpperStorageTankTemperature := rTankTop, rLowerStorageTankTemperature := rTankLow,
    xSwitchOnAntiLegionella := xWeekly, typConfigParameters := typLegio, xQuit := xQuit,
    rReferenceDHWTemperature => rDhwSet, xDHWPreparation => xDhw,
    xAntiLegionella => xTreatment, xLegionellaAlarm => xAlarm);
```
Settings: 50 degC normal, 70 degC treatment, 10 min.
**Seen:** the setpoint goes to 70, then back to 50 once both sensors have been hot long enough. **Watch:** the treatment is **off by default**. It never starts by itself: give `xSwitchOnAntiLegionella` a schedule. Scalding risk: a mixing valve is needed. Temperatures and durations come from the applicable rules, not from these defaults.

### Fb2PointSingleRoomController
WagoAppBuildingHVAC. Room heating and cooling, on/off, with comfort, standby, night and window modes.
```
VAR fbRoom : WagoAppBuildingHVAC.Fb2PointSingleRoomController; typRoom : WagoAppBuildingHVAC.typConfig2PointSingleRoomController; END_VAR
fbRoom(rRoomTemperature := rRoom, xComfortStandby := xOccupied, xNightMode := xNight,
    xWindowContact := xWindow, rReferenceComfort := 21.0, typConfigParameters := typRoom,
    xHeating => xHeat, xCooling => xCool);
```
Settings: standby offset 2 K, night 4 K, dead zone 2 K, hysteresis 0.3 K.
**Seen:** 18 degC heats, an open window stops heating, 25 degC cools. **Watch:** `xWindowContact` TRUE = open. With the window open, protection remains at 7 and 35 degC. `xCooling` also comes on in a room without cooling: leave it unconnected.

## Signals and counters

### Fu2Point
WagoAppBuilding. Linear scaling, as a function.
```
rPercent := WagoAppBuilding.Fu2Point(rInput := rRaw, rX1 := 0.0, rY1 := 0.0, rX2 := 32767.0, rY2 := 100.0);
```
**Seen:** 16384 gives 50.0. **Watch:** `rX1` must be below `rX2`. For a sensor fault and a replacement value use `examples/FB_AnalogInput.st`.

### FbHysteresis
WagoAppBuilding. On/off with two thresholds.
```
VAR fbHeat : WagoAppBuilding.FbHysteresis; fbCool : WagoAppBuilding.FbHysteresis; END_VAR
fbHeat(rInput := rTemp, rActivate := 19.0, rDeactivate := 21.0, xOutput => xHeat);
fbCool(rInput := rTemp, rActivate := 26.0, rDeactivate := 24.0, xOutput => xCool);
```
**Seen:** works both ways, and holds its state in between. **Watch:** the name exists in several libraries: write `WagoAppBuilding.FbHysteresis`.

### FbLowPassFilterTemp
WagoAppBuildingHVAC. Filters a temperature given in tenths of a degree, with limits.
```
VAR fbTemp : WagoAppBuildingHVAC.FbLowPassFilterTemp; typTemp : WagoAppBuildingHVAC.typConfigLowPassFilterTemp; END_VAR
typTemp.rLowLimitAlarm := -40.0;
typTemp.rHighLimitAlarm := 100.0;
fbTemp(iInput := iModule, typConfigParameters := typTemp, rOutput => rTemp, xAlarm => xSensorFault);
```
**Seen:** 215 gives 21.5. Out of range, the output becomes `rDefaultValue` (20 degC) after `tAlarm`. **Watch:** the alarm limits are practically off by default. During `tAlarm` (10 s) the wrong value still passes, filtered. 20 degC as a default can hide a dead outside sensor: choose it on purpose.

### FbImpulseCounter
WagoAppBuildingHVAC. Energy and power from a pulse meter.
```
VAR fbMeter : WagoAppBuildingHVAC.FbImpulseCounter; typMeter : WagoAppBuildingHVAC.typConfigImpulseCounter; dwKwh : DWORD; rKwhFraction : REAL; END_VAR
typMeter.rUnitPerPulse := 0.01;      // kWh per pulse
typMeter.wBaseTimePeriod := 3600;    // gives kW
fbMeter(xPulseInput := xPulse, typConfigParameters := typMeter,
    dwCounterValue := dwKwh, rCounterPostComma := rKwhFraction, rTimedRate => rKw);
```
**Seen:** two pulses 2.2 s apart give 16.5 kW, then the value falls when pulses stop. **Watch:** the total is split between `dwCounterValue` (whole units) and `rCounterPostComma`. Make both persistent. The pulse must last longer than one task cycle, or use a counter module.

### FbOperatingHours_01
WagoAppBuildingHVAC. Running time, in minutes (in-out, make it persistent) and hours.
```
VAR fbHours : WagoAppBuildingHVAC.FbOperatingHours_01; dwMinutes : DWORD; END_VAR
fbHours(xEnable := xRunning, dwOperatingMinutes := dwMinutes, dwOperatingHours => dwHours);
```
**Seen:** one minute more after 60 s of running; the part of a minute is kept over a stop. **Watch:** feed it the feedback, not the command. `FbPump` and `FbFan_1Level` already count.

### FbScheduleWeekly
WagoAppScheduler. One weekly time slot. Settings in an in-out structure: days, `todOnTime`, `todOffTime`, two values.
```
VAR fbWeek : WagoAppScheduler.FbScheduleWeekly; typWeek : WagoAppScheduler.typSingleScheduleWeekly; END_VAR
typWeek.xActivate := TRUE;
typWeek.xMonday := TRUE;             // one BOOL per day
typWeek.todOnTime := TOD#08:00:00;
typWeek.todOffTime := TOD#18:00:00;
typWeek.rSwitchValue := 21.0;
typWeek.rDefaultValue := 17.0;
fbWeek(dtActualDateTime := dtNow, typConfigParameters := typWeek, xSwitch => xOccupied, rSwitchValue => rSet);
```
**Seen:** on at 08:00 on Monday with 21, off on Tuesday with 17. **Watch:** you must supply the time: local time, with daylight saving, and NTP on the controller. Without `xActivate` nothing happens. `iTimeBeforeOperation` is in minutes: positive before the next slot, **negative while the slot is active** (-599 at 08:01 for an end at 18:00). For several slots and holidays use `FbScheduler`.

## Buses

Bus blocks work in pairs: one master per module, once, and one block per device. The master has an input `I_Port`: give it the name of the module in the device tree. It was left out of these test calls.

### FbMbMasterTcp
WagoAppPlcModbus. Modbus TCP master. Use `examples/FB_ModbusTcpRead.st`, which handles the trigger, the errors and the counters. **Watch:** `tTimeOut` is 50 ms by default, too short for many devices.

**Seen without its device, in simulation:** nobody listens on the port: `xError`, `xTrigger` falls. `xIsOpen` is TRUE all the same: do not use it as "device present".

### FbMbMasterSerial
WagoAppPlcModbus. Modbus RTU master. The port settings are given in the declaration.
```
VAR
    fbRtu : WagoAppPlcModbus.FbMbMasterSerial := (udiBaudrate := 9600, usiDataBits := 8,
        eParity := WagoTypesCom.eTTYParity.Even, eStopBits := WagoTypesCom.eTTYStopBits.One,
        ePhysical := WagoTypesCom.eTTYPhysicalLayer.RS485_HalfDuplex);
    utQuery : WagoAppPlcModbus.typMbQuery := (bUnitId := 1, bFunctionCode := 3, uiReadAddress := 0, uiReadQuantity := 2);
    utResponse : WagoAppPlcModbus.typMbResponse;
    xTrigger : BOOL;
END_VAR

fbRtu(xConnect := TRUE, I_Port := COM1, tTimeOut := T#200MS, utQuery := utQuery, xTrigger := xTrigger, utResponse := utResponse);
```
**Seen without its device, in simulation:** **`I_Port` not connected: `xError` is TRUE, and the first `xTrigger` stops the whole application** (exception, seen twice). The build gives no error or warning.

**Watch:** connect `I_Port` to your serial port. Add the library **WagoTypesCom**, or the build fails with C46 on the port settings. One master per port: query the slaves in turn, and change `utQuery` only when `xTrigger` has fallen. Check `xError` **and** `utResponse.wError`.

### FbDaliDimSingleButton
WagoAppDALI. DALI light with one button: short press switches, long press dims.
```
VAR
    fbDaliMaster : WagoAppDALI.FbDaliMaster;
    fbDaliDim : WagoAppDALI.FbDaliDimSingleButton;
    typGroup : WagoAppDALI.typBallast := (bAddress := 1, xIsGroup := TRUE, bPortDALI := 1);
END_VAR

fbDaliMaster(bPortDALI := 1);
fbDaliDim(typBallast := typGroup, xButton := xButton, rActualLevel => rLevel);
```
**Seen without its device, in simulation:** no module: `sStatus` "Interface to the DALI module is missing", level 0, no error output.

**Watch:** address 0..63 for one ballast, a group with `xIsGroup`, 255 for all. `bPortDALI` counts the DALI modules from left to right and must match the master. Ballasts must be addressed before.

### FbMBusElectricity
WagoAppM_Bus. Reads an electricity meter on M-Bus. Similar blocks exist for heat and water.
```
VAR fbMBusMaster : WagoAppM_Bus.FbMBusMaster; fbMeter : WagoAppM_Bus.FbMBusElectricity; xRead : BOOL; END_VAR
fbMBusMaster(bPortMBus := 1);
fbMeter(bPortMBus := 1, dwAddress := 5, xStart := xRead, xUpdate => xNewValues);
```
**Seen without its device, in simulation:** no answer: `xStart` stays TRUE for good, `sStatus` "App: busy". Add your own time limit.

Values in `typEnergy`, `typPower`, `typVoltage`, `typCurrent`.
**Watch:** `xStart` is an in-out: set it, the block resets it after a successful read. Values are **text** with a power of ten and a unit (`sValue`, `sPof10`, `sUnit`): convert them. Read every few minutes, one meter at a time; battery meters limit the number of reads.

### FbDPT_Bool_pro
WagoAppKNX_02. One KNX on/off object, through the 753-646 module.
```
VAR fbKnx : WagoAppKNX_02.FbDPT_Bool_pro; typKnx : WagoAppKNX_02.typDPT; END_VAR
fbKnx(bPortKNX := 1, dwIndex_DPT := 1, xSwitch_IN := xToKnx, typDPT := typKnx, xSwitch_OUT => xFromKnx);
```
**Watch:** `dwIndex_DPT` must be unique, and the instance name follows WAGO's naming rule so that ETS finds it: read the library notes before naming. Several KNX libraries exist (`WagoAppKNX`, `WagoAppKNX_02`): use only one.

### FbPublishMQTT_2
WagoAppCloud. Publishes a payload.
```
VAR
    fbPub : WagoAppCloud.FbPublishMQTT_2(WagoAppCloud.eConnectionId.Connection1);
    aTx : ARRAY[0..199] OF BYTE;
    psTx : POINTER TO STRING(199) := ADR(aTx);
    xPublish : BOOL;
END_VAR

psTx^ := '{"t":21.5}';
fbPub(sTopic := 'site/room1', eQualityOfService := WagoAppCloud.eQualityOfService.QoS1,
    dwSize := INT_TO_DWORD(LEN(psTx^)), aData := aTx, xTrigger := xPublish);
```
**Seen without its device, in simulation:** **no connection: `xTrigger` falls and `xError` stays FALSE.** The message is lost without a sign: watch the connection apart from it.

**Watch:** in version 1.3.5.9 `aData` wants an **array of bytes**. Older documentation shows a pointer, which no longer builds (C32). `xTrigger` is an in-out reset by the block. The connection and the protocol "Native MQTT" are set in the web configuration of the controller, not here. Do not change the buffer while `xBusy`.

### FbSubscribeMQTT_2
WagoAppCloud. Receives a topic.
```
fbSub(xSubscribe := TRUE, sTopic := 'site/room1/set', aPayloadData := aRx,
    xDataReceived => xNew, dwRxNBytes => dwLength);
```
**Seen without its device, in simulation:** no connection: `xBusy`, no error.

Declared as `fbSub : WagoAppCloud.FbSubscribeMQTT_2(WagoAppCloud.eConnectionId.Connection1);`, with `aRx : ARRAY[0..199] OF BYTE`.
**Watch:** `aPayloadData` takes the array itself, not its address. Use only the first `dwRxNBytes` bytes: the rest is old. Treat a received value as untrusted, `examples/FB_HmiSetpoint.st`. WAGO asks for a background task of 50 ms at most.

## Energy and France

### FbAC_Compact_495
WagoAppPowerMeasurement. Main values of the 3-phase module 750-495.
```
VAR fbPower : WagoAppPowerMeasurement.FbAC_Compact_495; END_VAR
fbPower(xEnable := TRUE, tCycleTime := T#1S, rTotalActivePower => rPowerW, xValid => xValid);
```
**Seen without its device, in simulation:** no module: `xError`, `xValid` FALSE.

Also `rTotalActiveEnergy` (Wh), `aCurrent`, `aVoltage_L_N`, `aPowerFactorPF`, indexed 1..3.
**Watch:** use the values only when `xValid`. `rSelectedScalingFactor` must match the module, or the energy is wrong by a factor of ten. Without the configuration block of the same library, a library parameter `USE_FBAC_COMPACT_495_STANDALONE` must be TRUE. Current transformer ratio and direction are set in the module.

### FbTeleInfoBasic
WagoAppTeleinfo_FR. Reads the TIC output of an Enedis meter through a WAGO TIC module and a serial port.
```
VAR
    fbTic : WagoAppTeleinfo_FR.FbTeleInfoBasic;
    atypTic : ARRAY[1..20] OF WagoAppTeleinfo_FR.typ_TICData;
END_VAR

atypTic[1].sID := 'EAST';            // label from the Enedis document
fbTic(xEnable := TRUE, xIsOpen => xOpen, dtActualTime := dtNow, xRS485Version := FALSE,
    atypTICData := atypTic, xError => xError);
```
**Watch:** labels differ between the historical and standard modes, so check the meter's mode first. Set the serial module to RS-232 **before** powering the RS-232 TIC module. Results in `typ_TICData`: `sVal` and `sUnit` are texts, `dtLastUpdate` the time of the last reading: test its age before using the value. `I_Port` is an in-out without a build error when it is missing: connect the serial port, for example `I_Port := COM1`.

### FbFilPilote
WagoAppFilPilote_FR. French pilot wire for electric heaters, two relays.
```
VAR fbPilot : WagoAppFilPilote_FR.FbFilPilote; END_VAR
fbPilot(xEnable := TRUE, eFilPiloteMode := WagoAppFilPilote_FR.enum_FilPiloteMode.eEco,
    xRelay1 => xRelay1, xRelay2 => xRelay2);
```

| Mode | Relay 1 | Relay 2 |
| --- | :-: | :-: |
| `eStop` | 0 | 1 |
| `eConfort` | 0 | 0 |
| `eEco` | 1 | 1 |
| `eHG` (frost protection) | 1 | 0 |

**Seen:** the table above. `eConfort_1` and `eConfort_2` are timed and were not measured over a full cycle. **Watch:** with both relays off, the heaters run in **comfort**: a stopped controller or a dead output heats at full comfort. The pilot wire is at mains potential.
