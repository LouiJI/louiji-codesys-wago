# Building block cards

110 cards that complete `blocks.md` and `blocks-more.md`: lighting, blinds, air handling, heating, then the functions used around them. In our own words.

**Conditions.** Every call was built on a PFC200 750-8212 with CODESYS 3.5.22.10, December 2026, and **every block here was run in the CODESYS simulation**, with delays shortened through the configuration. No module connected, no controller used.

Find a card: `grep -n "^### " references/blocks*.md`, then read that card only. Sections: lighting, blinds, weather; air handling and control loops; heating, cooling, boilers; analog values and filters; control elements; test signals; time, dates, schedules; colour, text, JSON.

## Lighting, blinds, weather

### FbMacroLightControl
WagoAppBuilding. One switch input, on delay and off delay, dimmed or switched output.
```
VAR fbLightCtl : WagoAppBuilding.FbMacroLightControl; typLightCtl : WagoAppBuilding.typConfigLightControl; END_VAR
fbLightCtl(xSwitch := xSwitch, typConfigParameters := typLightCtl, xSwitchActuator => xLamp, wActuatorAnalog => wDim);
```
**Seen in simulation:** on 1 s after the input, off 1 s after it: the defaults.

**Watch:** It follows a maintained contact. For a push button use `FbLatchingRelay`.

### FbMacroDaylightDependentLighting
WagoAppBuilding. On/off light by presence and measured light. Goes off when the daylight is enough.
```
VAR fbDaylight : WagoAppBuilding.FbMacroDaylightDependentLighting; typDaylight : WagoAppBuilding.typConfigDaylightDependentLighting; END_VAR
fbDaylight(xPresence := xPresence, rSensorLightLevel := rLuxRoom, xOn := xButtonOn, xOff := xButtonOff,
    typConfigParameters := typDaylight, xSwitchActuator => xLamp, xManualOverride => xManual);
```
**Seen in simulation:** on after `tDelayOn` with presence and low light, off after `tDelayOff` in bright light. A manual off gives `xManualOverride`, and the automatic mode came back after `tTimeToDisableManual`.

**Watch:** The sensor value is multiplied by `rGain`, 3 by default: calibrate on site, or the 500 lx setpoint means nothing. For dimming use `FbMacroConstantLightControl`.

### FbLightControl_02_Segments
WagoAppBuilding. Two rooms with a movable wall: one light command for both when the wall is open.
```
VAR fbWall2 : WagoAppBuilding.FbLightControl_02_Segments; atypSeg : ARRAY[1..2] OF WagoAppBuilding.typLight; END_VAR
fbWall2(aL_Segment := atypSeg, xPartition := xWallClosed);
xLamp1 := fbWall2.aSwitchActuator[1]; xLamp2 := fbWall2.aSwitchActuator[2];
```
**Seen in simulation:** wall open, a command from one side goes to both. Opening the wall changes nothing before the next command. Wall closed, each side is alone.

**Watch:** `xPartition` is TRUE for a **closed** wall. Fill `aL_Segment` from the `typL_Segment` output of the light blocks.

### FbLightControl_03_Segments
WagoAppBuilding. Three rooms with two movable walls: one light command for the rooms that are open to each other.
```
VAR fbWall3 : WagoAppBuilding.FbLightControl_03_Segments; atypSeg3 : ARRAY[1..3] OF WagoAppBuilding.typLight; axWall : ARRAY[1..2] OF BOOL; END_VAR
fbWall3(aL_Segment := atypSeg3, aPartition := axWall);
xLamp1 := fbWall3.aSwitchActuator[1];
```
**Seen in simulation:** with a wall closed, a command does not cross it.

**Watch:** `FbLightControlSegments` goes up to 24 segments. `aPartition` is TRUE for closed walls.

### FuGetLightSceneValue
WagoAppBuilding. Takes the command of one light group out of the scene block.
```
VAR fbScene : WagoAppBuilding.FbControlLightScene; typScenes : WagoAppBuilding.typLightScenes; typGroup : WagoAppBuilding.typLight; END_VAR
fbScene(xScene1 := xScene1, typLightScenes := typScenes);
typGroup := WagoAppBuilding.FuGetLightSceneValue(typL_SCENEs := fbScene.typL_SCENEs, bGroup := 3);
```
**Seen in simulation:** gives level and update flag of the group.

**Watch:** Connect the result to `typL_SCENE` of the dimmer of that group.

### FuLinearToExponent
WagoAppBuilding. Dimming curve for the eye. `FuExponentToLinear` is the way back.
```
rCurve := WagoAppBuilding.FuLinearToExponent(rX := rLevel, rMaxValue := 100.0, rExponent := 10.0);
rLinear := WagoAppBuilding.FuExponentToLinear(rX := rCurve, rMaxValue := 100.0, rExponent := 10.0);
```
**Seen in simulation:** 50 % gives 29.2 % with exponent 10, and back to 50. Exponent 0 is linear.

**Watch:** Do not add it if the driver or the DALI gear already has a logarithmic curve.

### FbFrostAlarm
WagoAppBuilding. Icing alarm for shades from rain and temperature.
```
VAR fbFrost : WagoAppBuilding.FbFrostAlarm; typFrost : WagoAppBuilding.typConfigFrostAlarm := (rFrostTemperature := 0.0, rDeiceTemperature := 4.0, tDeicingTime := T#15M); END_VAR
fbFrost(xRain := xRain, rTemperature := rOutside, typConfigParameters := typFrost, xFrostAlarm => xFrost);
```
**Seen in simulation:** needs rain **and** frost together. Goes `tDeicingTime` after the temperature is above `rDeiceTemperature`.

**Watch:** Rain that comes before the frost does not count once it has stopped. Already inside `FbBasicWeatherProtection`.

### FbAdvanceWeatherProtection
WagoAppBuilding. Weather protection with a wind factor for each direction.
```
VAR fbWeatherDir : WagoAppBuilding.FbAdvanceWeatherProtection; typSector : WagoAppBuilding.typWindAssessment; typWeather : WagoAppBuilding.typConfigWeatherProtection; END_VAR
fbWeatherDir(rWindVelocity := rWind, rWindDirection := rWindDir, rTemperature := rOutside, xRain := xRain,
    typWindAssessment := typSector, typConfigParameters := typWeather, xSafety => xSafe, xError => xWindSensorFault);
```
**Seen in simulation:** 190 degrees is sector 7. With factor 2 there, 3.5 m/s gave the 5 m/s alarm; nothing from the north.

**Watch:** One instance for each facade, with its own factors. All factors are 1 by default. Use `xError` too, as for `FbWindAlarm`.

### FbControlSunshadeScene
WagoAppBuilding. Up to ten stored positions for a shade.
```
VAR fbShadeScene : WagoAppBuilding.FbControlSunshadeScene; typShadeNow : WagoAppBuilding.typSunshadePosition; typShadeScenes : WagoAppBuilding.typSunshadeScenes; typSetCmd : WagoAppBuilding.typSunshade; END_VAR
fbShadeScene(xScene1 := xScene1, xScene2 := xScene2, xLearnScene := xLearn, typLearnSunshadePosition := typShadeNow,
    aSunshadeScenes := typShadeScenes, typSetSunshade => typSetCmd);
```
**Seen in simulation:** learning stores the present position in the active scene; a recall gives one cycle of `xMove`.

**Watch:** Before any learning a recall sends the shade to 0 %, up. Keep `aSunshadeScenes` RETAIN.

### FbSunshadeAutomaticTwilightControl
WagoAppBuilding. Closes the shade at dusk, opens it at dawn.
```
VAR fbDusk : WagoAppBuilding.FbSunshadeAutomaticTwilightControl; typDusk : WagoAppBuilding.typConfigAutomaticTwilightControl; typDuskCmd : WagoAppBuilding.typSunshade; END_VAR
fbDusk(xEnable := TRUE, rIlluminance := rLux, typConfigParameters := typDusk, typAutomaticSunshade => typDuskCmd);
```
**Seen in simulation:** closed after the delay below `rTwilightLimit`, open after the delay above `rSunriseLimit`. **At start-up by day it sends one open command.**

**Watch:** After a power cut the shades move up. Block it with `xEnable` until the plant is ready if this disturbs.

### FbSunshadeControl_02_Segments
WagoAppBuilding. Shade commands shared across a movable wall.
```
VAR fbShadeWall : WagoAppBuilding.FbSunshadeControl_02_Segments; atypShadeIn : ARRAY[1..2] OF WagoAppBuilding.typSunshadeSegmentControl; END_VAR
fbShadeWall(aIN_Segment := atypShadeIn, xPartition := xWallClosed);
xUpRoom1 := fbShadeWall.aOUT_Segment[1].xUp; xDownRoom1 := fbShadeWall.aOUT_Segment[1].xDown;
```
**Seen in simulation:** wall open: up and down of one side go to both, as long as the button is held.

**Watch:** `xPartition` is TRUE for a closed wall.

### FbSunshadeControl_03_Segments
WagoAppBuilding. Three rooms with two movable walls: one shade command for the rooms that are open to each other. A closed wall is TRUE.
```
VAR fbShadeWall3 : WagoAppBuilding.FbSunshadeControl_03_Segments; atypShadeIn3 : ARRAY[1..3] OF WagoAppBuilding.typSunshadeSegmentControl; axWall : ARRAY[1..2] OF BOOL; END_VAR
fbShadeWall3(aIN_Segment := atypShadeIn3, aPartition := axWall);
xDownRoom1 := fbShadeWall3.aOUT_Segment[1].xDown;
```
**Seen in simulation:** room 2 moved room 1 with the first wall open; room 3, behind a closed wall, did not move.

### FbSunshadeCoolingSupport
WagoAppBuilding. Closes the shade of an empty room in strong sun to save cooling.
```
VAR fbCoolShade : WagoAppBuilding.FbSunshadeCoolingSupport; typCoolShade : WagoAppBuilding.typConfigCoolingSupport; typCoolCmd : WagoAppBuilding.typSunshade; END_VAR
fbCoolShade(xPresence := xPresence, rIlluminance := rLux, rTemperature := rRoom, rCoolingValve := rYCool,
    rSetpointCooling := 24.0, typConfigParameters := typCoolShade, typAutomaticSunshade => typCoolCmd);
```
**Seen in simulation:** active with strong light, warm room, valve open and nobody. Presence stops it at once. It comes back `tDelayRestartCooling` after it stopped.

**Watch:** Restart delay is 1 h by default: shorten it for the test only.

### FbSunshadeHeatingSupport
WagoAppBuilding. Opens the shade of an empty room in the sun to save heating.
```
VAR fbHeatShade : WagoAppBuilding.FbSunshadeHeatingSupport; typHeatShade : WagoAppBuilding.typConfigHeatingSupport; typHeatCmd : WagoAppBuilding.typSunshade; END_VAR
fbHeatShade(xPresence := xPresence, rIlluminance := rLux, rTemperature := rRoom, rHeatingValve := rYHeat,
    rSetpointHeating := 19.0, typConfigParameters := typHeatShade, typAutomaticSunshade => typHeatCmd);
```
**Seen in simulation:** the mirror of the cooling support, position 0 %.

**Watch:** Give its command and that of `FbSunshadeCoolingSupport` to one shade through `FuMUX_2_Sunshade`.

### FbSunshadeSlatTracking
WagoAppBuilding. Slat angle that follows the sun height.
```
VAR fbSlats : WagoAppBuilding.FbSunshadeSlatTracking; typSlats : WagoAppBuilding.typSlatPosition; typTrack : WagoAppBuilding.typConfigSlatTracking; typSlatCmd : WagoAppBuilding.typSunshade; END_VAR
fbSlats(xEnable := TRUE, rIlluminance := rLux, dtUTC_Time := dtUtc, rLatitude := 46.6, rLongitude := -0.4,
    typSlatPosition := typSlats, typConfigParameters := typTrack, typAutomaticSunshade => typSlatCmd);
```
**Seen in simulation:** **it stayed in the parking position at noon in June.** Same cause as `FbCalculateSunPosition`: the sun position is wrong in simulation. Test it on the controller.

**Watch:** UTC time. Set the place and the azimuth range of the facade: 90 to 270 degrees by default, a south facade.

### FuMUX_3_Sunshade
WagoAppBuilding. Merges three automatic commands for one shade actuator. `FuTypSunshade` builds a command.
```
VAR typCmd1 : WagoAppBuilding.typSunshade; typCmdOut : WagoAppBuilding.typSunshade; END_VAR
typCmd1 := WagoAppBuilding.FuTypSunshade(xMove := xGoPos, wPositionBlind := 60, wPositionLamella := 40);
typCmdOut := WagoAppBuilding.FuMUX_3_Sunshade(typS1_xx := typCmd1, typS2_xx := typCoolCmd2, typS3_xx := typHeatCmd2);
```
**Seen in simulation:** with two active commands the lower number wins.

**Watch:** Put the most important command on the first input. Weather protection does not go here: it has its own input, `xSafety`.

### FuCalculateMoveTime
WagoAppBuilding. Travel time for a part of the stroke.
```
tMove := WagoAppBuilding.FuCalculateMoveTime(rPosition := 25.0, rTotalRunningTime := T#60S);
```
**Seen in simulation:** 25 % of 60 s gives 15 s.

## Air handling and control loops

### FbSequenceController
WagoAppBuildingHVAC. Controller of an air handling unit: one output for cooling, recovery and heating in turn.
```
VAR fbSeq : WagoAppBuildingHVAC.FbSequenceController; typSeqCfg : WagoAppBuildingHVAC.typConfigSequenceController := (bMaxSequenceNumber := 3); typSeq : WagoAppBuildingHVAC.typSequenceController; END_VAR
fbSeq(xEnable := xRun, rReferenceValue := rSupplySet, rActualValue := rSupply, typConfigParameters := typSeqCfg,
    typSequenceController := typSeq);
```
**Seen in simulation:** starts on the neutral point between cooling and the next sequence. A simulated supply air loop worked with cooling 0 to 33, recovery 33 to 66, heating 66 to 100. A gap between two ranges is lost time: with 10 % of gap the cooling was still off after 60 s.

**Watch:** Call it **before** the `FbSequence...` blocks, and give them all the same `typSeq`. Number the sequences from cooling to heating, with ranges that rise. A negative range (0 to -100) is refused: bit 7 of `typSeq.Sequence[n].bStatus`.

**Settings:** two sets of gains, `rKp1` (2.5) with `rTn1` (300 s) and `rKp2` (2.5) with `rTn2` (80 s), `rDeadZone` in K. Which set acts in which sequence was not tested: give both the same values to start.

### FbSequenceCooling
WagoAppBuildingHVAC. Cooling part of the sequence.
```
VAR typSeq : WagoAppBuildingHVAC.typSequenceController; fbSeqCool : WagoAppBuildingHVAC.FbSequenceCooling; typSeqCool : WagoAppBuildingHVAC.typConfigSequence := (rX1 := 0, rX2 := 33, bSequenceNumber := 1); END_VAR
fbSeqCool(xEnable := xRun, rY := rYSeq, typConfigParameters := typSeqCool, typSequenceController := typSeq,
    rY_Cooling => rYCool);
```
**Seen in simulation:** works upside down: 100 % at `rX1`, 0 % at `rX2`.

**Watch:** With `rY` at 0, for example before the controller has run, cooling is at **100 %**. Release the valve with the plant run signal.

### FbSequenceEnergyRecovery
WagoAppBuildingHVAC. Heat recovery part of the sequence.
```
VAR typSeq : WagoAppBuildingHVAC.typSequenceController; fbSeqRec : WagoAppBuildingHVAC.FbSequenceEnergyRecovery; typSeqRec : WagoAppBuildingHVAC.typConfigSequence := (rX1 := 33, rX2 := 66, bSequenceNumber := 2); END_VAR
fbSeqRec(xEnable := xRun, rY := rYSeq, rExhaustAirTemperature := rExhaust, rOutsideTemperature := rOutside,
    typConfigParameters := typSeqRec, typSequenceController := typSeq, rY_EnergyRecovery => rYRecovery);
```
**Seen in simulation:** 0 to 100 % between `rX1` and `rX2`. With outside air warmer than the exhaust it works the other way round: 100 % at `rX1`, 0 % at `rX2`, to keep the cold in.

**Watch:** Connect both temperatures: this reversal depends on them.

### FbSequenceHeating
WagoAppBuildingHVAC. Heating part of the sequence.
```
VAR typSeq : WagoAppBuildingHVAC.typSequenceController; fbSeqHeat : WagoAppBuildingHVAC.FbSequenceHeating; typSeqHeat : WagoAppBuildingHVAC.typConfigSequence := (rX1 := 66, rX2 := 100, bSequenceNumber := 3); END_VAR
fbSeqHeat(xEnable := xRun, xErrorSequence := xCoilFault, rY := rYSeq, typConfigParameters := typSeqHeat,
    typSequenceController := typSeq, rY_Heating => rYHeat);
```
**Seen in simulation:** 0 to 100 % between `rX1` and `rX2`. **`xErrorSequence` does not close the valve**: the output stayed at 100 % during the fault.

**Watch:** Force the valve yourself on a coil fault. Frost protection goes after this block, by `MAX`.

### FbSequenceMixedAir
WagoAppBuildingHVAC. Mixed air damper of the sequence.
```
VAR typSeq : WagoAppBuildingHVAC.typSequenceController; fbSeqMix : WagoAppBuildingHVAC.FbSequenceMixedAir; typSeqMix : WagoAppBuildingHVAC.typConfigSequence := (rX1 := 0, rX2 := 50, bSequenceNumber := 1); END_VAR
fbSeqMix(xEnable := xRun, rY := rYSeq, rExhaustAirTemperature := rExhaust, rOutsideTemperature := rOutside,
    rY_MinFreshAir := 30.0, typConfigParameters := typSeqMix, typSequenceController := typSeq, rY_FreshAir => rYFresh);
```
**Seen in simulation:** 100 % fresh air at `rX1`, down to the minimum at `rX2`.

**Watch:** `rY_MinFreshAir` is 0 by default: no fresh air when heating.

### FbSequenceHumidifying
WagoAppBuildingHVAC. Humidifying part of a humidity sequence.
```
VAR typSeqRh : WagoAppBuildingHVAC.typSequenceController; fbSeqHum : WagoAppBuildingHVAC.FbSequenceHumidifying; typSeqHum : WagoAppBuildingHVAC.typConfigSequence := (rX1 := 50, rX2 := 100, bSequenceNumber := 2); END_VAR
fbSeqHum(xEnable := xRun, rY := rYSeqRh, typConfigParameters := typSeqHum, typSequenceController := typSeqRh,
    rY_Humidifying => rYHum);
```
**Seen in simulation:** 0 to 100 % between `rX1` and `rX2`.

**Watch:** Use a second `FbSequenceController` for humidity, apart from the temperature.

### FbSequenceDehumidifying
WagoAppBuildingHVAC. Dehumidifying part, on the cooling coil.
```
VAR typSeqRh : WagoAppBuildingHVAC.typSequenceController; fbSeqDry : WagoAppBuildingHVAC.FbSequenceDehumidifying; typSeqDry : WagoAppBuildingHVAC.typConfigSequence := (rX1 := 0, rX2 := 50, bSequenceNumber := 1); END_VAR
fbSeqDry(xEnable := xRun, rY := rYSeqRh, typConfigParameters := typSeqDry, typSequenceController := typSeqRh,
    rY_Dehumidifying => rYDry);
```
**Seen in simulation:** upside down like cooling: 100 % at `rX1`, 0 % at `rX2`.

**Watch:** The coil takes the larger value: `MAX(rYCool, rYDry)`. Reheating follows with `rY_Dehumidifying` of `FbSequenceHeating`.

### FbFan_3Level
WagoAppBuildingHVAC. Three-speed fan.
```
VAR fbFan3 : WagoAppBuildingHVAC.FbFan_3Level; typFan : WagoAppBuildingHVAC.typConfigFan := (tStartUpPeriod := T#5S, tSwitchOverTime := T#2S); END_VAR
fbFan3(xEnableSystem := xRun, xEnableFan := xReq, xSpeedLevel1 := xLow, xSpeedLevel2 := xMid, xSpeedLevel3 := xHigh,
    xRepairSwitch := xRepairOk, xMotorProtection := xMotorOk, typConfigParameters := typFan, xQuit := xQuit,
    dwOperatingMinutes := dwFanMin, xLevel1 => xK1, xLevel2 => xK2, xLevel3 => xK3, xErrorFan => xFanFault);
```
**Seen in simulation:** goes up one speed at a time, each held for `tStartUpPeriod`, 5 s by default. Down from 3 to 1: all off for `tSwitchOverTime`, then speed 1.

**Watch:** A request for speed 3 takes 10 s with the defaults. Protections are TRUE when healthy.

### FbVolumeFlowRegulator
WagoAppBuildingHVAC. Variable air volume box, setpoint in percent or in m3/h.
```
VAR fbVav : WagoAppBuildingHVAC.FbVolumeFlowRegulator; typVav : WagoAppBuildingHVAC.typConfigVFR := (xConfig0 := TRUE, xConfig1 := TRUE, xConfig3 := TRUE); END_VAR
fbVav(xEnable := xRun, rAutomaticVolumeFlow := rFlowSet, wFeedbackValue := wFlowRaw, xQuit := xQuit, typConfigVFR := typVav,
    wY_VFR => wYVav, rActualVolumeFlow => rFlow, xErrorFeedback => xVavFault);
```
**Seen in simulation:** 550 m3/h gave 55 %, and a feedback of 50 % read 550 m3/h. Fault after `tFeedbackMonitoring`, gone by itself when the flow came back.

**Watch:** The options are the `xConfig0`..`xConfig7` bits: 0 setpoint in m3/h, 1 monitoring, 3 analog feedback, 4 and 7 for 2-10 V. The output uses `rVolumeFlow_Max` (1000), the feedback `rVolumeFlow_Nominal` (1100): set both from the plate of the box.

### FbRunAroundCoil
WagoAppBuildingHVAC. Heat recovery by a glycol loop: pump, valve and icing protection.
```
VAR fbGlycol : WagoAppBuildingHVAC.FbRunAroundCoil; typGlycol : WagoAppBuildingHVAC.typConfigRunAroundCoil; END_VAR
fbGlycol(xEnable := xRun, rY_EnergyRecovery := rYRecovery, rReturnTemperature := rGlycolReturn, rOutsideTemperature := rOutside,
    xDifferentialPressureMonitor := xDpOk, typConfigParameters := typGlycol, xQuit := xQuit, xPump => xPump,
    rY_Valve => rYValve, xError => xIceFault);
```
**Seen in simulation:** the valve closes when the return is cold: fully at 5 °C, half at 12 °C. Pressure fault after 10 s.

**Watch:** `rReturnTemperature` is 99 by default: without the sensor there is no icing protection.

### FbPIDController2PIDSets
WagoAppBuildingHVAC. PID with two parameter sets, chosen by the size of the deviation.
```
VAR fbPid2 : WagoAppBuildingHVAC.FbPIDController2PIDSets; typPid2 : WagoAppBuildingHVAC.typConfigPIDController2PIDSets; END_VAR
fbPid2(xEnable := xRun, rReferenceValue := rSet, rActualValue := rActual, typConfigParameters := typPid2, rY => rYOut);
```
**Seen in simulation:** set 1 far from the setpoint, set 2 close to it. `rDeviation` acted as a **percentage of the setpoint**: 15 at 20 °C switched between 2 and 10 K, 5 kept set 1 at 2 K.

**Watch:** With a setpoint near 0, set 2 is hardly ever used. Put the calmer values in set 2.

### FbBlockingProtectionAnalog
WagoAppBuildingHVAC. Exercises a modulating valve that has not moved for a long time.
```
VAR fbExercise : WagoAppBuildingHVAC.FbBlockingProtectionAnalog; typExercise : WagoAppBuildingHVAC.typConfigBlockingProtectionAnalog; END_VAR
fbExercise(xEnable := TRUE, rY_Driver := rYValve, typConfigParameters := typExercise, rY => rYOut);
```
**Seen in simulation:** after `tMaxOff` below `rY_Min` it opened to 100 % for `tSwitchOn`, and again each period.

**Watch:** Defaults: once a day for 1 min. A heating valve that opens in summer needs the pump off.

### FbContinuousDriver
WagoAppBuildingHVAC. Modulating actuator with position check and exercise run.
```
VAR fbDrive : WagoAppBuildingHVAC.FbContinuousDriver; typDrive : WagoAppBuildingHVAC.typConfigContinuousDriver := (xFeedbackDevice := TRUE); END_VAR
fbDrive(xEnable := xRun, rReferencePosition := rYValve, rActualPosition := rPosFb, typConfigParameters := typDrive,
    xQuit := xQuit, dwOperatingMinutes := dwDriveMin, rY => rYOut, xError => xDriveFault);
```
**Seen in simulation:** a lasting deviation gives `xError` after `tOnDelayAlarm` and the **output goes to 0** until `xQuit`.

**Watch:** `rTolerance` is 1 %: too tight for many actuators, 1.5 % off gave the fault. The position is checked only with `xFeedbackDevice` TRUE.

### Fb2PointDriver
WagoAppBuildingHVAC. Open/close actuator with optional limit switches and exercise run.
```
VAR fbDrive2 : WagoAppBuildingHVAC.Fb2PointDriver; typDrive2 : WagoAppBuildingHVAC.typConfig2PointDriver; END_VAR
fbDrive2(xEnable := xRun, xOpenDriver := xOpenReq, xLimitSwitchOpen := xOpenSw, xLimitSwitchClose := xCloseSw,
    typConfigParameters := typDrive2, xQuit := xQuit, xDriver => xDriveOpen, xError => xDriveFault);
```
**Seen in simulation:** without limit switches it reports open and closed after `tMaxRuntime`. With an open switch that never comes: fault, output off until `xQuit`.

**Watch:** Unlike `Fb2PointDamper`, no limit switch is expected by default: set `xLimitSwitchOpen` and `xLimitSwitchClose` in the configuration.

### FbGlobalMalfunction
WagoAppBuildingHVAC. One lamp for the fault lamps of up to eight plants.
```
VAR fbAllFaults : WagoAppBuildingHVAC.FbGlobalMalfunction; END_VAR
fbAllFaults(xSignalLamp1 := xLampAhu1, xSignalLamp2 := xLampAhu2, xSignalLamp => xLampAll);
```
**Seen in simulation:** a plain OR of the inputs.

## Heating, cooling, boilers

### Fb2LevelBoiler
WagoAppBuildingHVAC. Two-stage boiler: burner stages, pump and return temperature hold.
```
VAR fbBoiler2 : WagoAppBuildingHVAC.Fb2LevelBoiler; typBoiler2 : WagoAppBuildingHVAC.typConfig2LevelBoiler; typState : WagoAppBuildingHVAC.typStatusBoiler; END_VAR
fbBoiler2(xAuto := xAuto, xSwitchOnBoiler := xReq, xSafetyChain := xChainOk, rReferenceBoilerTemperature := rBoilerSet,
    rActualBoilerTemperature := rBoiler, rActualReturnTemperature := rReturn, typConfigParameters := typBoiler2, xQuit := xQuit,
    dwOperatingMinutes := dwBoilerMin, xLevel1 => xBurner1, xLevel2 => xBurner2, xBoilerPump => xBoilerPump, typStatusBoiler => typState);
```
**Seen in simulation:** in closed loop: stage 1, then stage 2 after `tSwitchOnDelayLevel2`, setpoint held. **`xLevel1` goes off when `xLevel2` comes on.** With `bLeadBoiler` equal to `bBoilerNumber`, stage 2 never came. Off above 90 °C, off and locked on an open safety chain.

**Watch:** For a burner whose stage 2 needs stage 1, wire stage 1 on `xLevel1 OR xLevel2`. Leave `bLeadBoiler` at 0. Burner chain and limit thermostats stay in hardware.

### FbStartStopOptimization
WagoAppBuildingHVAC. Starts the heating just early enough before use.
```
VAR fbOptim : WagoAppBuildingHVAC.FbStartStopOptimization; typOptim : WagoAppBuildingHVAC.typConfigStartStopOptimization; END_VAR
fbOptim(xEnable := TRUE, xSwitchOn := xOccupied, rReferenceValue := 20.0, rActualValue := rRoom, rOutsideTemperature := rOutside,
    iTimeBeforeOperation := iMinutesLeft, typConfigStartStopOptimization := typOptim, xHeating => xHeat);
```
**Seen in simulation:** at 0 °C outside, a room 3 K too cold started 105 min before use: 35 min **per kelvin**.

**Watch:** Take `iTimeBeforeOperation` from `FbScheduler`. The block changes the start times in the in-out by itself: make it RETAIN.

### FbStartStopCoolingCircuit
WagoAppBuildingHVAC. Cooling season and release of a cooling circuit.
```
VAR fbCoolCircuit : WagoAppBuildingHVAC.FbStartStopCoolingCircuit; typCoolCircuit : WagoAppBuildingHVAC.typConfigStartStopCoolingCircuit; END_VAR
fbCoolCircuit(xAuto := xAuto, xSwitchOn := xOccupied, rDampedOutsideTemperature := rDamped, rAveragedOutsideTemperature := rMean,
    typConfigParameters := typCoolCircuit, xEnableSystem => xRun, xCoolingMode => xCool);
```
**Seen in simulation:** both outside temperatures must be above their limits, 21 and 18 °C. `xEnableSystem` stays TRUE outside the schedule; `xCoolingMode` follows it.

**Watch:** Use `xCoolingMode` for the pump, not `xEnableSystem`.

### FbCalculatedTemperatureCooling
WagoAppBuildingHVAC. Chilled water setpoint from the outside temperature, with ramp.
```
VAR fbColdSet : WagoAppBuildingHVAC.FbCalculatedTemperatureCooling; typColdSet : WagoAppBuildingHVAC.typConfigCalculatedTemperatureCooling; END_VAR
fbColdSet(xEnable := xRun, xCoolingMode := xCool, rOutsideTemperature := rOutside, rSupplyTemperature := rSupply,
    typConfigParameters := typColdSet, rReferenceSupplyTemperature => rColdWaterSet);
```
**Seen in simulation:** 19 °C at 20 °C outside, 14 at 30, 9 at 40. With the ramp, 1 K per **minute** from the present supply temperature. Disabled: 40 °C.

**Watch:** Limit it by the dew point for ceilings and floors: `FbEnthalpy`.

### FbOptimizedSupplyTemperature
WagoAppBuildingHVAC. Lowers the supply setpoint while the most open valve is not fully open.
```
VAR fbLower : WagoAppBuildingHVAC.FbOptimizedSupplyTemperature; typLower : WagoAppBuildingHVAC.typConfigOptimizedSupplyTemperature; END_VAR
fbLower(xEnable := TRUE, rReferenceSupplyTemperature := rSupplySet, rActualValueValve := rYMaxValve,
    typConfigParameters := typLower, rOptReferenceSupplyTemperature => rSupplyOpt);
```
**Seen in simulation:** valve at 90 % or more: full setpoint. At 50 %: 1 K less for each percent, down to the 60 °C minimum.

**Watch:** `rMinSupplyTemperature` is 60 °C: too high for low-temperature heating. Connect the **most open** valve of the circuit.

### FbTemperatureOverride
WagoAppBuildingHVAC. Overrides the supply setpoint: heat dump on overheating, hot water priority.
```
VAR fbOverride : WagoAppBuildingHVAC.FbTemperatureOverride; typOverride : WagoAppBuildingHVAC.typConfigTemperatureOverride := (xEnableOverride := TRUE); END_VAR
fbOverride(rReferenceTemperature := rSupplySet, xOverheatingProtection := xTooHot, xPriorityDHWPreparation := xDhwPrio,
    typConfigParameters := typOverride, rOverrideTemperature => rSupplyUse, xOverride => xOverrideOn);
```
**Seen in simulation:** overheating: 70 °C at once. Hot water priority: 30 °C at once. The way back is a ramp of 3 K per minute.

**Watch:** 70 °C damages a floor heating: set `rTemperatureOverheating` for each circuit. `xEnableOverride` is FALSE by default.

### FbRedundancyUnits
WagoAppBuildingHVAC. Shares running time among several pumps, chillers or boilers, with standby on fault.
```
VAR fbUnits : WagoAppBuildingHVAC.FbRedundancyUnits; END_VAR
fbUnits.aUnits[1].xUnitAvailable := xPump1Ok; fbUnits.aUnits[1].dwUnitOperatingMinutes := dwMin1;
fbUnits.aUnits[2].xUnitAvailable := xPump2Ok; fbUnits.aUnits[2].dwUnitOperatingMinutes := dwMin2;
fbUnits(xEnable := TRUE, xEnableShiftingDuringOperation := TRUE, wRequestedUnits := 1, rDiffOperatingHours := 24.0);
xPump1 := fbUnits.aUnitsOut[1]; xPump2 := fbUnits.aUnitsOut[2];
```
**Seen in simulation:** the unit with the least time runs. Faulty unit: the next one in the same cycle, and back when it is healthy again. Changeover above `rDiffOperatingHours`, or on `xShiftNow`.

**Watch:** Both outputs change in the same cycle: add a pause if two units must not overlap. Times are in minutes, the difference in hours.

### FuSummerCompensation
WagoAppBuildingHVAC. Raises the room setpoint with the outside temperature.
```
VAR typSummer : WagoAppBuildingHVAC.typConfigSummerCompensation; END_VAR
rRoomSet := WagoAppBuildingHVAC.FuSummerCompensation(rOutsideTemperature := rOutside, typConfigParameters := typSummer);
```
**Seen in simulation:** 22 °C up to 22 °C outside, then a straight line to 26 °C at 32 °C.

## Analog values and filters

### FuAI
WagoAppBuildingHVAC. Raw value of an analog input, 0..32767, to a scaled REAL.
```
rTemp := WagoAppBuildingHVAC.FuAI(wAI := wRaw, rMin := -20.0, rMax := 80.0);
```
**Seen in simulation:** 16384 gave 30.0. A raw value above 32767 stays at `rMax`.

**Watch:** No wire-break detection: test the raw value or the status first, see `examples/FB_AnalogInput.st`.

### FuAO
WagoAppBuildingHVAC. 0 to 100 % to the raw value of an analog output.
```
wOut := WagoAppBuildingHVAC.FuAO(rAO := rYValve);
```
**Seen in simulation:** 50 % gives 16384. 120 % stays at 32767.

### FuAI_Temp
WagoAppBuildingHVAC. Temperature input in tenths of a degree to degrees.
```
rTemp := WagoAppBuildingHVAC.FuAI_Temp(iTemp := iRawTemp);
```
**Seen in simulation:** -55 gives -5.5 °C.

**Watch:** For RTD modules in the tenths format. `iTemp` is an INT: convert the channel word with `WORD_TO_INT`.

### Fu4Point
WagoAppBuildingHVAC. Straight line between two points, limited at both ends.
```
rSetOut := WagoAppBuildingHVAC.Fu4Point(rInput := rOutside, rX1 := -10.0, rY1 := 60.0, rX2 := 15.0, rY2 := 30.0);
```
**Seen in simulation:** inside: interpolated. Outside: stays at the end value.

**Watch:** `rX1` must be smaller than `rX2`: reversed, the result was wrong without any message. `Fu2Point` is the same line without limits.

### Fu10Point
WagoAppBuilding. Curve through ten points.
```
VAR arX : ARRAY[1..10] OF REAL := [0, 10, 20, 30, 40, 50, 60, 70, 80, 90]; arY : ARRAY[1..10] OF REAL; END_VAR
rCurve := WagoAppBuilding.Fu10Point(rInput := rLevel, arX := arX, arY := arY);
```
**Seen in simulation:** right between the points. **Beyond the last point it goes on in a straight line**: -550 for a curve that ends at 0.

**Watch:** Limit the input: `LIMIT(arX[1], rLevel, arX[10])`.

### FuKTY
WagoAppBuildingHVAC. Temperature from the resistance of a KTY sensor.
```
rTemp := WagoAppBuildingHVAC.FuKTY(rKTY := rOhm, rKTY25 := 2000.0);
```
**Seen in simulation:** 2000 ohm: 25.0 °C, 1630: 0.0, 2590: 59.5.

**Watch:** KTY only. A Pt1000 or an Ni1000 goes to an RTD module.

### FbLowPassFilter
WagoAppBuildingHVAC. First-order filter with limits, alarm and substitute value.
```
VAR fbLp : WagoAppBuildingHVAC.FbLowPassFilter; typLp : WagoAppBuildingHVAC.typConfigLowPassFilter := (tT1 := T#2S, rLowLimitAlarm := 5.0, rHighLimitAlarm := 50.0, tAlarm := T#10S, rDefaultValue := 20.0); END_VAR
fbLp(rInput := rRaw, typConfigParameters := typLp, rOutput => rFiltered, xAlarm => xLimitAlarm);
```
**Seen in simulation:** time constant as set. After `tAlarm` beyond a limit the **output jumps to `rDefaultValue`**, 0 by default, and the alarm clears by itself. A NaN on the input, even for 2 s, left the output at 0 for good.

**Watch:** Set `rDefaultValue` to a safe value before you set limits: 0 °C on a room sensor opens the heating. Put `examples/FB_RealGuard.st` before it when the value comes from a bus or a calculation.

### FbLowPassFilterAI
WagoAppBuildingHVAC. First-order filter for the raw word of an analog input, with scaling.
```
VAR fbLpAi : WagoAppBuildingHVAC.FbLowPassFilterAI; typLpAi : WagoAppBuildingHVAC.typConfigLowPassFilterAI := (tT1 := T#2S, rMin := 0, rMax := 100); END_VAR
fbLpAi(wInput := wRaw, typConfigParameters := typLpAi, rOutput => rFiltered, xAlarm => xLimitAlarm);
```
**Seen in simulation:** 16384 settled at 50.0, from 0 at start-up.

**Watch:** It starts at 0, not at the present value: ignore it for five time constants after a start.

### FbLowPassFilterBus
WagoAppBuildingHVAC. First-order filter for a value that comes by bus, with timeout.
```
VAR fbLpBus : WagoAppBuildingHVAC.FbLowPassFilterBus; typLpBus : WagoAppBuildingHVAC.typConfigLowPassFilterBus; END_VAR
fbLpBus(rInput := rBusTemp, xUpdate := xNewValue, typConfigParameters := typLpBus, xReady => xReady, rOutput => rFiltered,
    xAlarm => xNoData);
```
**Seen in simulation:** `xReady` with the first value; the filter starts from `rDefaultValue`, 20. Without `xUpdate` for `tAlarm`: `xAlarm`, and the output goes back to `rDefaultValue`.

**Watch:** `tAlarm` is 10 s: set it above the sending period of the sensor.

### FbFilterAI
WagoSysCommon_FR. First-order filter on a raw INT.
```
VAR fbFilt : WagoSysCommon_FR.FbFilterAI; END_VAR
fbFilt(iInput := iRaw, tConstant := T#2S, rOutput => rRawFiltered);
```
**Seen in simulation:** the output is the filtered **raw** value, 16384 and not 50 %.

**Watch:** Scale it after, for example with `Fu2Point`.

### FbDeadband
WagoAppMath_FR. Lets a value through only when it has changed enough.
```
VAR fbDead : WagoAppMath_FR.FbDeadband; END_VAR
fbDead(rInput := rMeasure, rDeadband := 0.5, rOutput => rSent);
```
**Seen in simulation:** a slow ramp came out in steps of the band.

**Watch:** Good before a bus or MQTT, to send less.

### FuDeadZone
WagoAppControlSuite. Sets small values to zero.
```
rError := WagoAppControlSuite.FuDeadZone(rIn := rDeviation, rThreshold := 0.5);
```
**Seen in simulation:** below the threshold 0, above it the **full** value: a step, not a shift.

**Watch:** `xInDeadZone` stayed FALSE inside the zone: compare the result with 0 instead.

### FbSaturation
WagoAppControlSuite. Limits a value and says which limit is reached.
```
VAR fbLimit : WagoAppControlSuite.FbSaturation; END_VAR
fbLimit(rIn := rYRaw, rOutputMax := 100.0, rOutputMin := 0.0, rY => rYOut, xLimitMaxReached => xAtMax);
```
**Seen in simulation:** as expected. Without the flags `LIMIT` does the same.

### FbHysteresis_01
WagoAppControlSuite. Two-point switch.
```
VAR fbTwoPoint : WagoAppControlSuite.FbHysteresis_01; END_VAR
fbTwoPoint(rIn := rLevel, rActivate := 60.0, rDeactivate := 30.0, xOut => xPump);
```
**Seen in simulation:** on at `rActivate`, off at `rDeactivate`. `xBetween` between the two.

### FbHysteresis (WagoAppMath_FR)
WagoAppMath_FR. Two-point switch, French library.
```
VAR fbHystFr : WagoAppMath_FR.FbHysteresis; END_VAR
fbHystFr(rInput := rTemp, rLowThreshold := 10.0, rHighThreshold := 20.0, xOutput => xFan);
```
**Seen in simulation:** on above the high threshold, off below the low one.

**Watch:** Not the block of the same name in WagoAppBuilding and WagoAppBuildingHVAC: other pins.

## Control elements

### Fb_PID_01
WagoAppControlSuite. Plain PID, additive form, no autotuning.
```
VAR fbPid : WagoAppControlSuite.Fb_PID_01; typPid : WagoAppControlSuite.typPID_Configuration; END_VAR
fbPid(xEnable := xRun, rActualValue := rActual, rSetpointValue := rSet, tSampleRate := T#200MS, rKp := 5.0, rTn := 20.0,
    rTv := 0.0, rOutputMax := 100.0, rOutputMin := 0.0, typConfiguration := typPid, rY => rYOut);
```
**Seen in simulation:** P at once, I as computed (10 %, then 0.5 % per second for 2 K, Kp 5, Tn 20 s). Disabled: the minimum. A NaN on `rActualValue`, even for 2 s, **blocked it for good**: output NaN, not freed by `xEnable`.

**Watch:** `tSampleRate` must be a multiple of the task time. Defaults of 1 for the three parameters, and no output limit: set all. `rTn` in seconds. Put `examples/FB_RealGuard.st` before it when the value comes from a bus or a calculation.

### FbTemperatureControlPWM_01
WagoAppControlSuite. Temperature controller with an on/off output, autotuning available.
```
VAR fbTempPwm : WagoAppControlSuite.FbTemperatureControlPWM_01; typTempPwm : WagoAppControlSuite.typTempConfiguration_02; END_VAR
fbTempPwm(xEnable := xRun, rActualValue := rActual, rSetpointValue := rSet, tSampleRate := T#200MS,
    xUseExternalControlParameter := TRUE, rKp := 4.0, rTn := 30.0, rTv := 0.0, typTempConfiguration := typTempPwm,
    xEnableAutoTune := xTune, xReset := xClear, xPWM => xHeater, xError => xCtrlFault);
```
**Seen in simulation:** with own parameters it brought a simulated heater from 20 to 60 °C without overshoot. Autotuning worked on the same model, 25 s time constant: 137 s to identify it, then 80 °C with 5.5 K of overshoot, held within 1 K. With own parameters **`rY` stayed at 0**: only `xPWM` counts.

**Watch:** PWM period 0.5 s by default: for a relay set `rPWMCycleDuration` to minutes, or it wears out. Autotuning is refused if the setpoint is less than 50 K away (`rMinProcessDifference`): made for ovens, not for rooms.

### Fb_PT1
WagoAppControlSuite. First-order lag, also good as a plant model in a test.
```
VAR fbLag : WagoAppControlSuite.Fb_PT1; END_VAR
fbLag(rIn := rYOut, tSampleRate := T#200MS, rK := 2.0, rT := 3.0, rY => rModel);
```
**Seen in simulation:** 63 % after `rT`, final value `rK` times the input. A NaN on the input stays in the output for good.

**Watch:** `rT` is a REAL in seconds, not a TIME.

### Fb_I
WagoAppControlSuite. Integrator with limits.
```
VAR fbInt : WagoAppControlSuite.Fb_I; END_VAR
fbInt(rIn := rFlow, tSampleRate := T#200MS, rTi := 5.0, rOutputMax := 100.0, rOutputMin := 0.0, rY => rSum);
```
**Seen in simulation:** input / `rTi` per second, stops at the limit.

**Watch:** Not a meter: REAL loses small steps on large sums. Lost at power off.

### FbDelay
WagoAppControlSuite. Dead time.
```
VAR fbDead2 : WagoAppControlSuite.FbDelay; END_VAR
fbDead2(rIn := rMeasure, tSampleRate := T#200MS, tDelay := T#3S, xReset := xClear, rY => rLate);
```
**Seen in simulation:** a step came out about 3 s later.

**Watch:** `xReset` is an in-out: a variable is required.

### FbRamp_01
WagoAppControlSuite. Ramp from a start value to an end value in a given time.
```
VAR fbSlope : WagoAppControlSuite.FbRamp_01; END_VAR
fbSlope(xEnable := xGo, tSampleRate := T#200MS, rRampStartValue := 10.0, rRampEndValue := 50.0, tRampDuration := T#8S,
    rY => rSetOut, xRampActive => xRamping);
```
**Seen in simulation:** straight line, then holds the end value. 0 before `xEnable`, **not** the start value.

**Watch:** For a ramp that follows a changing setpoint use `FbRamp` of WagoAppBuildingHVAC.

### Fb_PWM_01
WagoAppControlSuite. Percentage to on/off output.
```
VAR fbPwm : WagoAppControlSuite.Fb_PWM_01; END_VAR
fbPwm(xEnable := xRun, rDutyCycle := rYHeat, rCycleDuration := 600.0, tMinimalSwitchOn := T#10S, xOut => xValve);
```
**Seen in simulation:** 30 % of 5 s gave 1.5 s on.

**Watch:** `rCycleDuration` is in seconds, 0.5 by default: use minutes for relays and thermal actuators.

### FbPWM (WagoAppMath_FR)
WagoAppMath_FR. Ratio to on/off output, French library. Not the `FbPWM` of WagoAppBuildingHVAC: other pins.
```
VAR fbPwmFr : WagoAppMath_FR.FbPWM; END_VAR
fbPwmFr(tPeriod := T#10M, rDutyCycle := rYHeat / 100.0, xOutput => xValve);
```
**Seen in simulation:** 0.25 gave a quarter of the period.

**Watch:** The duty cycle goes from 0 to 1, not to 100.

## Test signals

### FbPulseGenerator
WagoAppMath_FR. One-cycle pulse at a fixed period.
```
VAR fbTick : WagoAppMath_FR.FbPulseGenerator; END_VAR
fbTick(tPeriod := T#1S, xOutput => xTick);
```
**Seen in simulation:** first pulse in the first cycle. Real period one cycle longer than set.

**Watch:** Do not count time with it: it drifts.

### FbTriangle
WagoAppMath_FR. Triangle wave.
```
VAR fbTri : WagoAppMath_FR.FbTriangle; END_VAR
fbTri(rMaximumValue := 100.0, rMinimumValue := 0.0, tPeriod := T#10S, rOutput => rSim);
```
**Seen in simulation:** right shape, but it does not start at the minimum: the phase follows the system clock.

**Watch:** For a test that must repeat, use your own ramp.

### FbTriangleAdvanced
WagoAppMath_FR. Triangle with separate rise and fall times.
```
VAR fbTriAdv : WagoAppMath_FR.FbTriangleAdvanced; END_VAR
fbTriAdv(rMaximumValue := 100.0, rMinimumValue := 0.0, tRiseTime := T#8S, tFallTime := T#2S, rOutput => rSim);
```
**Seen in simulation:** as set, same free phase as `FbTriangle`.

### FbSawTooth
WagoAppMath_FR. Sawtooth, rising or falling.
```
VAR fbSaw : WagoAppMath_FR.FbSawTooth; END_VAR
fbSaw(rMaximumValue := 100.0, rMinimumValue := 0.0, tPeriod := T#5S, xRise := TRUE, rOutput => rSim);
```
**Seen in simulation:** as set, free phase.

**Watch:** Falling by default.

### FbRectangle
WagoAppMath_FR. Square wave between two values.
```
VAR fbSquare : WagoAppMath_FR.FbRectangle; END_VAR
fbSquare(rMaxAmplitude := 5.0, rMinAmplitude := 1.0, tPeriod := T#4S, rOutput => rSim);
```
**Seen in simulation:** half a period at each value.

**Watch:** `tPeriod` is the full cycle.

### FbSEQ_GEN
WagoAppColorConverter. Triangle, sawtooth or square in INT.
```
VAR fbWave : WagoAppColorConverter.FbSEQ_GEN; END_VAR
fbWave(iMODE := 1, xBASE := TRUE, tPERIOD := T#8S, iAMPLITUDE := 100, iOUT => iSim);
```
**Seen in simulation:** mode 1: triangle from 0 to the amplitude, starts at 0.

**Watch:** `xBASE` TRUE for a period in time; FALSE counts calls. Starts at 0: better than `FbTriangle` for tests that repeat.

### FbRandomRamp
WagoAppMath_FR. Random signal between two limits.
```
VAR fbNoise : WagoAppMath_FR.FbRandomRamp; END_VAR
fbNoise(tBeforeChange := T#2S, rMinimum := 10.0, rMaximum := 30.0, rOutput => rSim);
```
**Seen in simulation:** starts near 0, below the minimum, then stays mostly at one limit.

### FuSin
WagoAppMath_FR. Sine of the system time.
```
rSim := WagoAppMath_FR.FuSin(rAmplitude := 10.0, rFrequency := 0.01, rOffset := 20.0);
```
**Seen in simulation:** around the offset. Free phase.

**Watch:** The default is 50 Hz: useless in a PLC task. Good for a daily temperature with a low frequency.

### FuWhiteNoise
WagoAppMath_FR. Noise to add to a simulated sensor.
```
rNoisy := rSim + WagoAppMath_FR.FuWhiteNoise(uiSeed := 3, rAmplitude := 0.2);
```
**Seen in simulation:** stayed within plus and minus the amplitude.

### FuRandom_Int
WagoAppMath_FR. Random whole number.
```
iDice := WagoAppMath_FR.FuRandom_Int(uiSeed := 7, iMininum := 1, iMaximum := 6);
```
**Seen in simulation:** both ends come out.

**Watch:** The pin is spelled `iMininum`. Not for passwords or keys.

### FuCeiling
WagoAppMath_FR. Rounds up. `FuFloor` rounds down.
```
diUp := WagoAppMath_FR.FuCeiling(rInput := rLevel); diDown := WagoAppMath_FR.FuFloor(rInput := rLevel);
```
**Seen in simulation:** 2.1 up is 3, -2.1 down is -3, 3.0 stays 3.

## Time, dates, schedules

### FbSpecialPeriod
WagoAppScheduler. One date range with its days and hours, for example a summer schedule.
```
VAR fbSummer : WagoAppScheduler.FbSpecialPeriod; typPeriod : WagoAppScheduler.typSingleSpecialPeriod; END_VAR
fbSummer(dtActualDateTime := dtNow, typConfigParameters := typPeriod, xSwitch => xSummer, rSwitchValue => rSummerSet);
```
**Seen in simulation:** last day included. **`xYearly` worked** here, in 2026 and 2027, unlike the special periods of `FbScheduler`.

**Watch:** Set `xActivate`, the dates and at least one day of the week, or nothing comes.

### FbMultipleScheduleWeekly
WagoAppScheduler. Several weekly programs in one block.
```
VAR fbWeek : WagoAppScheduler.FbMultipleScheduleWeekly; typWeek : WagoAppScheduler.typMultipleScheduleWeekly; END_VAR
fbWeek(dtActualDateTime := dtNow, typConfigParameters := typWeek, xSwitch => xOccupied, rSwitchValue => rRoomSet);
```
**Seen in simulation:** when two programs overlap, the one with the higher index wins.

**Watch:** Put the general program first and the exceptions after.

### FbMultipleSpecialPeriod
WagoAppScheduler. Several date ranges in one block: school holidays, closures.
```
VAR fbClosures : WagoAppScheduler.FbMultipleSpecialPeriod; typClosures : WagoAppScheduler.typMultipleSpecialPeriod; END_VAR
fbClosures(dtActualDateTime := dtNow, typConfigParameters := typClosures, xSwitch => xClosed, rSwitchValue => rClosedSet);
```
**Seen in simulation:** a range of three days worked, first and last included.

**Watch:** 15 ranges by default, library parameter `MAX_MULTIPLE_SPECIAL_PERIOD`.

### FbWeekend
WagoAppScheduler. Weekend, longer with a public holiday.
```
VAR fbWeekend : WagoAppScheduler.FbWeekend; END_VAR
fbWeekend(dtActualDateTime := dtNow, xHoliday := xHoliday, xShiftHoliday := FALSE, xWeekend => xWeekend);
```
**Seen in simulation:** **it stayed FALSE on every Saturday and Sunday tried**, with a fixed or a changing date. The date functions of WagoAppTime were right in the same project. Not known if a controller does the same.

**Watch:** Use this instead, seen right: `xWeekend := WagoAppTime.FuWeekDay_ISO8601(datDate := DT_TO_DATE(dtNow)) >= 6;`

### FuIsDaylightSavingTimeEU
WagoAppScheduler. Summer time in Europe, from UTC.
```
xDst := WagoAppScheduler.FuIsDaylightSavingTimeEU(UTC := dtUtc);
```
**Seen in simulation:** changed at 01:00 UTC on 29 March and 25 October 2026, to the second.

**Watch:** Give UTC, not local time. Goes well with `xDST` of the sun blocks.

### FuEasterDate
WagoAppScheduler. Easter Sunday of a year.
```
datEaster := WagoAppScheduler.FuEasterDate(iYear := 2027);
```
**Seen in simulation:** 5 April 2026 and 28 March 2027: right.

### FuAnyEasterHoliday
WagoAppScheduler. A day at a distance from Easter.
```
datAscension := WagoAppScheduler.FuAnyEasterHoliday(datDate := datToday, iOffset := 39);
```
**Seen in simulation:** offset 39 in 2026 gave 14 May, Ascension. Whit Monday is 50, Easter Monday 1.

### FuCalculateTimeBeforeOperation
WagoAppScheduler. Minutes before a start, for your own schedules.
```
iMinutesLeft := WagoAppScheduler.FuCalculateTimeBeforeOperation(dtActualDateTime := dtNow, dtOnDateTime := dtOn, dtOffDateTime := dtOff);
```
**Seen in simulation:** 60 one hour before, -60 one hour before the end.

**Watch:** The sign and unit expected by `FbStartStopOptimization`.

### FuWeekDay_ISO8601
WagoAppTime. Day of the week.
```
iDay := WagoAppTime.FuWeekDay_ISO8601(datDate := datToday);
```
**Seen in simulation:** 1 is Monday, 7 is Sunday.

### FuCalendarWeek_ISO8601
WagoAppTime. Week number.
```
iWeek := WagoAppTime.FuCalendarWeek_ISO8601(datDate := datToday);
```
**Seen in simulation:** 2 January 2027 gave 53: right.

**Watch:** Useful for a weekly pump changeover: even or odd week. Two odd weeks follow each other from week 53 to week 1.

### FuIsActiveTime
WagoAppTime. Is a time of day inside a range?
```
xNight := WagoAppTime.FuIsActiveTime(tdActualTime := todNow, tdOnTime := TOD#22:00:00, tdOffTime := TOD#06:00:00);
```
**Seen in simulation:** a range over midnight works. The off time itself still counts as on.

### FuIsActiveDate
WagoAppTime. Is a date inside a range?
```
xSeason := WagoAppTime.FuIsActiveDate(datActualDate := datToday, datStartDate := datStart, datEndDate := datEnd);
```
**Seen in simulation:** both ends included. **A range with the end before the start is never active**: 15 January was not in 1 November to 31 March of the same year.

**Watch:** For a winter season test the month: `iMonth >= 11 OR iMonth <= 3`.

### FuDaysInMonth
WagoAppTime. Number of days in a month.
```
iDays := WagoAppTime.FuDaysInMonth(iMonth := 2, iYear := 2028);
```
**Seen in simulation:** 29 for February 2028.

### FuMonthEnd
WagoAppTime. Last day of the month. `FuMonthBegin` gives the first.
```
datLast := WagoAppTime.FuMonthEnd(datDate := datToday);
```
**Seen in simulation:** 28 February 2026.

**Watch:** To close a monthly energy counter, compare with the date of the last run, not with the day alone.

### FuDaysSinceJan01
WagoAppTime. Day number in the year.
```
iDayOfYear := WagoAppTime.FuDaysSinceJan01(datDate := datToday);
```
**Seen in simulation:** 1 March 2026 gave 60: 1 January is **1**, not 0.

### FuDifferenceDT
WagoAppTime. Seconds between two times. `FuDifferenceDATE` gives days, never negative either.
```
diSeconds := WagoAppTime.FuDifferenceDT(dtDateTime1 := dtNow, dtDateTime2 := dtStart);
```
**Seen in simulation:** 86400 for one day, **in both orders: the result is never negative**.

**Watch:** compare the two dates first when the sign counts, or subtract in plain ST: `diSeconds := UDINT_TO_DINT(DT_TO_UDINT(dtNow) - DT_TO_UDINT(dtStart));`

### FuAnyDayOfWeek
WagoAppTime. Date of a given day in the same week.
```
datFriday := WagoAppTime.FuAnyDayOfWeek(datDate := datToday, iDayOfWeek := 5);
```
**Seen in simulation:** Friday of the week of Wednesday 23 December 2026: 25 December.

### FuWeekdayOfMonth
WagoAppTime. For example the second Monday of a month.
```
datTest := WagoAppTime.FuWeekdayOfMonth(datDate := datToday, iDayOfWeek := 1, bNumberOfWeek := 2);
```
**Seen in simulation:** June 2026: the 8th, right.

**Watch:** Good for a monthly test of emergency lighting or a generator.

### FuNextWeekday
WagoAppTime. The next day.
```
datNext := WagoAppTime.FuNextWeekday(datDate := datToday);
```
**Seen in simulation:** from Friday it gave **Saturday**: it does not skip the weekend.

### FuFormatToDT
WagoAppTime. Date and time from numbers.
```
dtOn := WagoAppTime.FuFormatToDT(iDay := iDay, iMonth := iMonth, iYear := iYear, iHour := 8, iMinute := 30, rSecond := 0.0);
```
**Seen in simulation:** right.

**Watch:** Order of the pins: day, month, year.

### FuDtToString
Date and time to text. Library WagoAppUtil_S, namespace `WagoAppUtil`.
```
sStamp := WagoAppUtil.FuDtToString(bFormat := 1, dtInput := dtNow);
```
**Seen in simulation:** format 0: `2026-12-24 08:30`, format 1: `24/12/2026 08:30`. No seconds.

### FbTimeoutWatcher
WagoAppTime. Watchdog by methods.
```
VAR fbWatch : WagoAppTime.FbTimeoutWatcher; END_VAR
fbWatch.SetTimeout(tTimeOut := T#2S);
IF xAlive THEN fbWatch.Retrigger(); END_IF
xTimeout := fbWatch.HasTimeoutOccurred();
```
**Seen in simulation:** 2.0 s after `Retrigger`. **`SetTimeout` alone does not start the time**: the first timeout came early.

**Watch:** Call `Retrigger` once at the start. A `TON` does the same with less.

### FbElapsedTime
WagoAppTime. Stopwatch by methods.
```
VAR fbStopwatch : WagoAppTime.FbElapsedTime; END_VAR
IF xGo THEN fbStopwatch.StartNow(); END_IF
tElapsed := fbStopwatch.GetElapsedTime();
```
**Seen in simulation:** right to the task cycle.

## Colour, text, JSON

### FbColorFader
WagoAppColorConverter. Fades an RGB light to a new colour.
```
VAR fbFade : WagoAppColorConverter.FbColorFader; typTarget : WagoAppColorConverter.typRGB; typLed : WagoAppColorConverter.typRGB; END_VAR
fbFade(typTargetRGB := typTarget, tFadeTime := T#4S, xStart := xFade, typRGB := typLed);
```
**Seen in simulation:** a straight line on each colour, done in `tFadeTime`.

**Watch:** `xStart` and `typRGB` are in-out. Scale 0..255 to 0..32767 for analog outputs, to 0..254 for DALI.

### FbColorCrossFader
WagoAppColorConverter. Endless sequence of up to ten colours.
```
VAR fbCross : WagoAppColorConverter.FbColorCrossFader; typC1 : WagoAppColorConverter.typRGB; typC2 : WagoAppColorConverter.typRGB; typC3 : WagoAppColorConverter.typRGB; typLedStrip : WagoAppColorConverter.typRGB; END_VAR
fbCross(xEnable := xShow, tFadeTime := T#2S, tHoldTime := T#2S, iNumberOfColors := 3, typColor_1 := typC1,
    typColor_2 := typC2, typColor_3 := typC3, typRGB := typLedStrip);
```
**Seen in simulation:** fade, hold, next colour, and back to the first.

**Watch:** `iNumberOfColors` is 10 by default: the unused ones are black.

### FbFadeGenerator
WagoAppColorConverter. Repeated fade of one channel.
```
VAR fbPulse : WagoAppColorConverter.FbFadeGenerator; END_VAR
fbPulse(xEnable := xShow, tPeriod := T#4S, bMaximumValue := 200, bFadeValue := bLevel);
```
**Seen in simulation:** triangle from 0 to the maximum and back in one period.

### FbColorMixer
WagoAppColorConverter. Writes an RGB colour on an edge.
```
VAR fbMix : WagoAppColorConverter.FbColorMixer; typMix : WagoAppColorConverter.typRGB; END_VAR
fbMix(bRed := 10, bGreen := 20, bBlue := 30, xWrite := xApply, typRGB := typMix);
```
**Seen in simulation:** written on the rising edge only.

**Watch:** `xAutoWrite` writes at each change.

### FuTEMP_to_RGB
WagoAppColorConverter. White temperature to RGB.
```
VAR typWhite : WagoAppColorConverter.typRGB; END_VAR
typWhite := WagoAppColorConverter.FuTEMP_to_RGB(rTemperature := 2700.0);
```
**Seen in simulation:** 2700 K: 255, 167, 87. 6500 K: 255, 254, 250.

**Watch:** For RGB sources only. A tunable white lamp takes the kelvins themselves.

### FuHTML_COLOR_to_RGB
WagoAppColorConverter. Web colour to RGB. `FuRGB_to_HTML_COLOR` is the way back.
```
VAR typWeb : WagoAppColorConverter.typRGB; END_VAR
typWeb := WagoAppColorConverter.FuHTML_COLOR_to_RGB(dwColor := 16#FF8000);
dwWeb := WagoAppColorConverter.FuRGB_to_HTML_COLOR(bRed := typWeb.bRed, bGreen := typWeb.bGreen, bBlue := typWeb.bBlue);
```
**Seen in simulation:** 16#FF8000 gave 255, 128, 0, and back.

### FuRGB_to_COLOR
WagoAppColorConverter. RGB to the colour number of the CODESYS visualization.
```
dwFill := WagoAppColorConverter.FuRGB_to_COLOR(bRed := 255, bGreen := 128, bBlue := 0);
```
**Seen in simulation:** 16#FF0080FF: opaque, then **blue, green, red**.

**Watch:** CODESYS documents its colours as 16#AARRGGBB in many versions: try it on screen before use.

### Fb_JSON_ParseAndModify
WagoAppJSON. Reads and changes values in a JSON text by path.
```
VAR fbParse : WagoAppJSON.Fb_JSON_ParseAndModify; typVal : WagoAppJSON.typJSON_Pointer; END_VAR
fbParse(pData := ADR(sJson), udiSizeData := SIZEOF(sJson), xTrigger := xParse);
IF fbParse.xDone AND xRead THEN
    typVal := fbParse.GetValueByPath(sPointer := '/room/temp', xTrigger := xRead);
END_IF
```
**Seen in simulation:** `/room/temp` and `/list/1` (second item) read right, as text. An unknown path gives `JSON_ERROR_INVALIDPOINTER` in `eReturn`. `SetValueByPath` changes the text in place.

**Watch:** All `xTrigger` are in-out and reset by the block. Parse again after each new text. Test `eReturn` before you convert `sValue`.

### FbGetSingleKeyValue
WagoAppJSON. One value by its key, without parsing the rest.
```
VAR fbKey : WagoAppJSON.FbGetSingleKeyValue; END_VAR
fbKey(sKey := 'temp', paJsonData := ADR(sJson), udiSizeData := SIZEOF(sJson));
sValue := fbKey.sValue;
```
**Seen in simulation:** found a key inside a nested object, text without quotes.

**Watch:** No path and no error output: with the same key twice, use `Fb_JSON_ParseAndModify`.

### Fb_JSON_Writer_02
WagoAppJSON. Like `Fb_JSON_Writer_01`, with longer texts for the values.
```
VAR fbJson2 : WagoAppJSON.Fb_JSON_Writer_02; sFrame : STRING(WagoAppJSON.JSON_MAX_STRING) := '{"a": #Parameter, "b": "#Parameter"}'; sOut : STRING(WagoAppJSON.JSON_MAX_STRING); asPar : ARRAY[0..1] OF STRING(WagoAppJSON.JSON_MAX_PARAMETER_STRING); END_VAR
fbJson2(sJSON_BaseFrame := sFrame, aParameterValues := asPar, xTrigger := xBuild, sOutput := sOut);
```
**Seen in simulation:** right text. An empty value gave `"b": ""`: the key stays.

**Watch:** A number without a value gives invalid JSON: send `null`.

### FuStrCleanSpecialChars
WagoSysString_FR. Makes a safe name for a file or an MQTT topic.
```
WagoSysString_FR.FuStrCleanSpecialChars(sText := sName);
```
**Seen in simulation:** `Chaufferie n°2 / été` became `Chaufferie_n__2___ete`.

**Watch:** Changes the text itself: work on a copy. `xAllowSpace` keeps the spaces.

### FuBase64Encode
WagoSysString_FR. Text to Base64, for example for an HTTP login. `FuBase64Decode` is the way back.
```
VAR sB64 : STRING(120); sPlain : STRING(80); END_VAR
WagoSysString_FR.FuBase64Encode(uiDataSizeResult := SIZEOF(sB64), sInput := sPlain, sOutputResult := sB64);
WagoSysString_FR.FuBase64Decode(uiDataSizeResult := SIZEOF(sPlain), sInput := sB64, sOutputResult := sPlain);
```
**Seen in simulation:** there and back without a change.

**Watch:** Base64 is not encryption: use it over HTTPS only.

### FuStringToHexString
WagoSysString_FR. Text to hexadecimal, to look at a frame. `FuHexStringToString` is the way back.
```
VAR sHex : STRING(160); sPlainH : STRING(80); END_VAR
WagoSysString_FR.FuStringToHexString(uiDataSizeResult := SIZEOF(sHex), sInput := sPlainH, sOutputResult := sHex);
```
**Seen in simulation:** `WAGO` became `5741474F`.

**Watch:** The result is twice as long. `FuHexStringToArrayByte` gives bytes.
