PROGRAM PRG_Demo
// Plays the field for the ten demo pages. Simulation only.
// A button sets a bit, the program uses it once and resets it.
VAR
    // 1. Light
    xLiPress, xLiAllOn, xLiAllOff : BOOL;
    // 2. Shutter
    fbShutter : FB_Shutter := (tTravelUp := T#10S, tTravelDown := T#10S, tEndMargin := T#500MS);
    xShUp, xShDown, xShStop, xShGo, xShLock : BOOL;
    rShSet : REAL := 50.0;
    // 3. Modbus: nothing listens on this port, the failure is expected
    fbRead : FB_ModbusTcpRead := (sHost := '127.0.0.1', wPort := 50299, tInterval := T#1S);
    xMbEnable : BOOL;
    // 4. Setpoint
    fbSet : FB_HmiSetpoint := (rMin := 15.0, rMax := 28.0, rMaxStep := 5.0);
    rSpRequest : REAL := 21.0;
    rSpActive : REAL := 20.0;
    xSpAllowed, xSpApply : BOOL;
    xSpOk, xSpNoRight, xSpRange, xSpStep : BOOL;
    // 5. Watchdog
    fbDog : FB_CommWatchdog := (tTimeout := T#3S);
    uiDogCounter : UINT;
    xDogCut : BOOL;
    fbDogTick : TON;
    // 6. Pumps
    fbPumps : FB_TwoPumps := (tChangeover := T#15S, tPause := T#2S);
    xPuRequest, xPuFault1, xPuFault2 : BOOL;
    udiPuChanges : UDINT;
    usiPuLast : USINT := 1;
    // 7. Analog input
    fbAnalog : FB_AnalogInput := (tFilter := T#2S, tFaultDelay := T#3S, rReplacement := 5.0);
    rAiSensor : REAL := 40.0;
    xAiWire : BOOL;
    // 8. Alarm
    fbAlarm : FB_Alarm := (tDelay := T#2S);
    xAlCondition, xAlAck : BOOL;
    xAlActive, xAlAcked, xAlGone : BOOL;
    // 9. Heating
    fbHeat : FB_HeatingCircuit;
    xHeEnable, xHeFault, xHeFloor : BOOL;
    rHeOutside : REAL := 5.0;
    rHeRoom : REAL := 20.0;
    // 10. Stairwell
    xStPress : BOOL;
    xStWarning : BOOL;
END_VAR

// ----- implementation -----
// 1. Light
PRG_Light(xButton := xLiPress, xAllOn := xLiAllOn, xAllOff := xLiAllOff);
xLiPress := FALSE;
xLiAllOn := FALSE;
xLiAllOff := FALSE;

// 2. Shutter
fbShutter(xUp := xShUp, xDown := xShDown, xStop := xShStop, xGoToPosition := xShGo,
    rSetpoint := rShSet, xLock := xShLock);
xShUp := FALSE;
xShDown := FALSE;
xShStop := FALSE;
xShGo := FALSE;

// 3. Modbus
fbRead(xEnable := xMbEnable);

// 4. Setpoint: the block resets xSpApply
fbSet(rRequest := rSpRequest, xAllowed := xSpAllowed, xApply := xSpApply, rActive := rSpActive);
xSpOk := fbSet.eReply = E_HmiReply.ACCEPTED;
xSpNoRight := fbSet.eReply = E_HmiReply.NOT_ALLOWED;
xSpRange := fbSet.eReply = E_HmiReply.OUT_OF_RANGE;
xSpStep := fbSet.eReply = E_HmiReply.STEP_TOO_BIG;

// 5. Watchdog: the other side counts every 500 ms, unless the link is cut
fbDogTick(IN := NOT fbDogTick.Q AND NOT xDogCut, PT := T#500MS);
IF fbDogTick.Q THEN
    uiDogCounter := uiDogCounter + 1;
END_IF
fbDog(uiCounter := uiDogCounter);

// 6. Pumps
fbPumps(xRequest := xPuRequest, xFault1 := xPuFault1, xFault2 := xPuFault2);
IF fbPumps.usiDuty <> usiPuLast THEN
    udiPuChanges := udiPuChanges + 1;
END_IF
usiPuLast := fbPumps.usiDuty;

// 7. Analog input
fbAnalog(iRaw := REAL_TO_INT(LIMIT(0.0, rAiSensor, 100.0) * 327.67), xModuleError := xAiWire);

// 8. Alarm
fbAlarm(xCondition := xAlCondition, xAck := xAlAck);
xAlAck := FALSE;
xAlActive := fbAlarm.eState = E_AlarmState.ACTIVE;
xAlAcked := fbAlarm.eState = E_AlarmState.ACKNOWLEDGED;
xAlGone := fbAlarm.eState = E_AlarmState.GONE;

// 9. Heating: radiators or underfloor curve
IF xHeFloor THEN
    fbHeat.typCurve.rGradient := 0.8;
    fbHeat.typCurve.rCurve := 1.1;
    fbHeat.typCurve.rMinSupplyTemperature := 20.0;
    fbHeat.typCurve.rMaxSupplyTemperature := 45.0;
ELSE
    fbHeat.typCurve.rGradient := 1.6;
    fbHeat.typCurve.rCurve := 1.33;
    fbHeat.typCurve.rMinSupplyTemperature := 30.0;
    fbHeat.typCurve.rMaxSupplyTemperature := 90.0;
END_IF
fbHeat(xEnable := xHeEnable, rOutside := rHeOutside, xOutsideFault := xHeFault, rRoomSetpoint := rHeRoom);

// 10. Stairwell
PRG_StairLight(xButton := xStPress, tHolding := T#12S, tPrewarning := T#4S);
xStPress := FALSE;
xStWarning := PRG_StairLight.xLamp AND PRG_StairLight.rLevel < 99.0;
