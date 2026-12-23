// Real side of two applications: DALI for the light zone, a 750-494 meter and MQTT for the log.
// Libraries: WagoAppDALI, WagoAppPowerMeasurement, WagoAppCloud. Built for a 750-8212, not run.
// Set the MQTT connection 1 to "Native MQTT", with TLS, in the web configuration.

PROGRAM PRG_AppsBus
// Connect the two ports to the module objects of your device tree.
VAR_INPUT
    portDali : WagoAppDALI.WagoTypesModule_753_647.I_Port_753_647;
    portMeter : WagoAppPowerMeasurement.WagoTypesModule_75x_49x.I_Module_75x_494;
    dtNow : DT;                         // Local time, clock synchronized by NTP
    xUp, xDown, xCentralOff : BOOL;     // Push buttons
END_VAR
VAR
    fbDali : WagoAppDALI.FbDaliMaster;
    fbSensor : WagoAppDALI.FbDaliSensorLightPresence;
    typSensor : WagoAppDALI.typSensor := (bAddress := 0, bInstanceType := 3, bInstanceNumber := 0, bPortDali := 1);
    fbZone : FB_LightZone;
    fbDim : WagoAppDALI.FbDaliSendDimValue;
    typGroup : WagoAppDALI.typBallast := (bAddress := 1, xIsGroup := TRUE, bPortDALI := 1);
    fbMeter : WagoAppPowerMeasurement.FbAC_Compact_494;
    fbPub : WagoAppCloud.FbPublishMQTT_2(WagoAppCloud.eConnectionId.Connection1);
    aTx : ARRAY[0..199] OF BYTE;
    psTx : POINTER TO STRING(199) := ADR(aTx);
    xPublish, xWaiting, xDelivered : BOOL;
    fbRetry : TON;
END_VAR
VAR RETAIN
    fbLog : FB_EnergyLog;               // Totals and waiting records survive a power cut
END_VAR

// ----- implementation -----
// Light
fbDali(bPortDALI := 1, I_Port := portDali);
fbSensor(typSensor := typSensor);
fbZone(xPresence := fbSensor.xPresence, rLux := fbSensor.rLightLevel, xUp := xUp, xDown := xDown, xCentralOff := xCentralOff);
fbDim(typBallast := typGroup, rDimValue := fbZone.rLevel, rHysteresis := 1.0);

// Meter: this block counts in Wh
fbMeter(xEnable := TRUE, I_Port := portMeter, tCycleTime := T#1S);
fbLog(xValid := fbMeter.xValid AND NOT fbMeter.xError, lrCounter := REAL_TO_LREAL(fbMeter.rTotalActiveEnergy) / 1000.0,
    dtNow := dtNow, xOnline := TRUE, xSent := xDelivered);

// One record at a time. A failed one is sent again after 30 s.
xDelivered := FALSE;
fbRetry(IN := NOT xWaiting AND fbLog.xSend AND fbPub.xError, PT := T#30S);
IF fbLog.xSend AND NOT xWaiting AND (NOT fbPub.xError OR fbRetry.Q) THEN
    psTx^ := fbLog.sPayload;
    xPublish := TRUE;
    xWaiting := TRUE;
END_IF
fbPub(sTopic := 'site/energy', eQualityOfService := WagoAppCloud.eQualityOfService.QoS1,
    dwSize := INT_TO_DWORD(LEN(psTx^)), aData := aTx, xTrigger := xPublish);
IF xWaiting AND NOT xPublish AND NOT fbPub.xBusy THEN
    xWaiting := FALSE;
    xDelivered := NOT fbPub.xError;
END_IF
