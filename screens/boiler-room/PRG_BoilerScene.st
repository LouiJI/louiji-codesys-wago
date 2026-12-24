// Boiler room screen: a simulated building, the real FB_BoilerRoom, and the values the drawing needs.
// Simulation only. On a real site keep parts 2 and 3 and replace part 1 by your inputs and outputs.
// Needs FB_BoilerRoom and FB_EventLog. Times are short: about one minute for a day of heating.
// Task: 50 ms or faster.

PROGRAM PRG_BoilerScene
VAR_INPUT
    // Operator, written by the screen
    xEnable : BOOL := TRUE;             // Heating wanted
    xQuit : BOOL;                       // Acknowledge

    // Simulator, written by the screen
    xColder : BOOL;                     // Outside temperature 2 K down
    xWarmer : BOOL;
    xFail1 : BOOL;                      // Burner lockout
    xFail2 : BOOL;
    xChainOpen : BOOL;                  // Safety chain interrupted
    xProbeOut : BOOL;                   // Outside sensor broken
    xProbeSup : BOOL;                   // Supply sensor broken

    // History, written by the screen
    xHistory : BOOL;                    // History shown
    xOnlyAlarms : BOOL;
    xOlder : BOOL;
    xNewer : BOOL;
    xToFile : BOOL;                     // Also write each event to a CSV file
END_VAR
VAR
    usiLang : USINT := 0;               // Texts: 0 French, 1 English

    fbRoom : FB_BoilerRoom := (tStageUp := T#12S, tStageDown := T#4S, tPumpRunOn := T#8S, tLeadChange := T#3M);

    rOutside : REAL := 5.0;
    rSupply : REAL := 24.0;
    rReturn : REAL := 22.0;
    rLoad : REAL;                       // Heat loss of the building, 1/s

    tNow : TIME;
    tLast : TIME;
    rDt : REAL;                         // Seconds since the last cycle
    rFrame : REAL;
    iFrame : INT;                       // Clock of the animations, 10 per second
    xBlink : BOOL;
    i : INT;
    fbLog : FB_EventLog;
    xWrite : BOOL;
    wsNew : WSTRING(60);
    usiKind : USINT;
    axHide : ARRAY[1..12] OF BOOL;      // Red dots of the history
    xRun1Old, xRun2Old, xLock1Old, xLock2Old, xSafeOld, xProbe1Old, xProbe2Old, xFrostOld, xEnableOld : BOOL;

    // View
    sFlame1 : STRING(40);
    sFlame2 : STRING(40);
    sHot : STRING(40);
    sHot1 : STRING(40);
    sHot2 : STRING(40);
    sCold : STRING(40);
    xHeat1 : BOOL;                      // Hot water leaves this boiler
    xHeat2 : BOOL;
    xSnow : BOOL;
    xSummer : BOOL;
    xGasOff : BOOL;
    xStopLamp : BOOL;
    xFault1 : BOOL;
    xFault2 : BOOL;
    sSupply : STRING(20);               // Supply temperature, dashes when the sensor is broken
    iDotX : INT;                        // Working point on the heating curve
    iDotY : INT;
    xRunCurve : BOOL;
    iPxSupply : INT;
    iPxSet : INT;
    ws1 : WSTRING(30);
    ws2 : WSTRING(30);
    wsPump : WSTRING(30);
    wsLead : WSTRING(30);
    rHours1 : REAL;                     // Running time, s
    rHours2 : REAL;
    udiStarts1 : UDINT;
    udiStarts2 : UDINT;
    rShare : REAL;
    xRun : BOOL;
    xWarn : BOOL;
    xAlarm : BOOL;
    wsState : WSTRING(60);
    wsHint : WSTRING(100);
END_VAR

// ----- implementation -----
tNow := TIME();
rDt := MIN(TIME_TO_REAL(tNow - tLast) / 1000.0, 0.25);
IF tLast = T#0S THEN
    rDt := 0;
END_IF
tLast := tNow;
rFrame := rFrame + rDt;
IF rFrame >= 0.1 THEN
    rFrame := 0;
    iFrame := (iFrame + 1) MOD 60;
END_IF
xBlink := iFrame MOD 10 < 5;

// ---------------------------------------------------------------- 1. Building simulator
IF xColder THEN
    rOutside := MAX(rOutside - 2, -15);
END_IF
IF xWarmer THEN
    rOutside := MIN(rOutside + 2, 25);
END_IF
xColder := FALSE;
xWarmer := FALSE;
rLoad := SEL(fbRoom.xPump, 0.002, 0.008 + 0.0009 * MAX(0, 20 - rOutside));
rSupply := rSupply + ((BOOL_TO_REAL(fbRoom.xBoiler1) + BOOL_TO_REAL(fbRoom.xBoiler2)) * 0.60 - (rSupply - 20) * rLoad) * rDt;
rReturn := rReturn + (20 + (rSupply - 20) * 0.72 - rReturn) * rDt / 6;

// ---------------------------------------------------------------- 2. The boiler room
fbRoom(xEnable := xEnable, xQuit := xQuit, xSafetyOk := NOT xChainOpen, rOutside := rOutside, xOutsideFault := xProbeOut,
    rSupply := rSupply, xSupplyFault := xProbeSup, xBoiler1Fault := xFail1, xBoiler2Fault := xFail2);
xQuit := FALSE;

// ---------------------------------------------------------------- 3. View
sFlame1 := CONCAT('BoilerImages.flame1_', INT_TO_STRING((iFrame / 2) MOD 3));
sFlame2 := CONCAT('BoilerImages.flame2_', INT_TO_STRING((iFrame / 2 + 1) MOD 3));
sHot := CONCAT('BoilerImages.hot_', INT_TO_STRING(iFrame MOD 6));
sHot1 := CONCAT('BoilerImages.hot1_', INT_TO_STRING(iFrame MOD 6));
sHot2 := CONCAT('BoilerImages.hot2_', INT_TO_STRING(iFrame MOD 6));
sCold := CONCAT('BoilerImages.cold_', INT_TO_STRING(iFrame MOD 6));
xHeat1 := fbRoom.xPump AND fbRoom.xBoiler1;
xHeat2 := fbRoom.xPump AND fbRoom.xBoiler2;
xSnow := rOutside <= 1;
xSummer := rOutside >= 16;
xGasOff := fbRoom.xSafetyLock;
xStopLamp := xChainOpen AND xBlink;
xFault1 := fbRoom.xLock1 AND (xBlink OR NOT xFail1);
xFault2 := fbRoom.xLock2 AND (xBlink OR NOT xFail2);
// Curve picture: outside -15..25 over 320 pixels, supply 20..85 over 150 pixels
i := REAL_TO_INT(rSupply * 10);
sSupply := SEL(xProbeSup, CONCAT(INT_TO_STRING(i / 10), CONCAT('.', CONCAT(INT_TO_STRING(i MOD 10), ' $B0C'))), '- - -');
iDotX := REAL_TO_INT((SEL(xProbeOut, rOutside, 0) + 15) * 8);
iDotY := -REAL_TO_INT((LIMIT(20, fbRoom.rSetpoint, 85) - 20) * 150 / 65);
xRunCurve := fbRoom.rSetpoint > 0;
iPxSupply := SEL(xProbeSup, REAL_TO_INT(LIMIT(0, rSupply, 100) * 3.63), 0);
iPxSet := REAL_TO_INT(fbRoom.rSetpoint * 3.63);
IF fbRoom.xBoiler1 THEN
    rHours1 := rHours1 + rDt;
END_IF
IF fbRoom.xBoiler2 THEN
    rHours2 := rHours2 + rDt;
END_IF
rShare := SEL(rHours1 + rHours2 > 0, 50, 100 * rHours1 / MAX(rHours1 + rHours2, 0.1));
ws1 := SEL(fbRoom.xLock1, SEL(fbRoom.xBoiler1, SEL(usiLang = 1, "ARRÊT", "OFF"), SEL(usiLang = 1, "EN MARCHE", "RUNNING")), SEL(usiLang = 1, "DÉFAUT BRÛLEUR", "BURNER FAULT"));
ws2 := SEL(fbRoom.xLock2, SEL(fbRoom.xBoiler2, SEL(usiLang = 1, "ARRÊT", "OFF"), SEL(usiLang = 1, "EN MARCHE", "RUNNING")), SEL(usiLang = 1, "DÉFAUT BRÛLEUR", "BURNER FAULT"));
wsPump := SEL(fbRoom.xPump, SEL(usiLang = 1, "ARRÊT", "OFF"), SEL(usiLang = 1, "EN MARCHE", "RUNNING"));
wsLead := SEL(fbRoom.usiLead = 2, SEL(usiLang = 1, "Chaudière 1 en tête", "Boiler 1 leads"), SEL(usiLang = 1, "Chaudière 2 en tête", "Boiler 2 leads"));

xAlarm := fbRoom.xLock1 OR fbRoom.xLock2 OR fbRoom.xSafetyLock OR xProbeOut OR xProbeSup;
xWarn := NOT xAlarm AND fbRoom.xFrost;
xRun := NOT xAlarm AND NOT xWarn AND fbRoom.rSetpoint > 0;
IF fbRoom.xSafetyLock THEN
    wsState := SEL(usiLang = 1, "Chaîne de sécurité", "Safety chain");
    wsHint := SEL(xChainOpen, SEL(usiLang = 1, "Chaîne refermée : acquitter pour redémarrer", "Chain closed: acknowledge to restart"), SEL(usiLang = 1, "Chaîne ouverte, les deux chaudières sont coupées", "Chain open, both boilers are off"));
ELSIF fbRoom.xLock1 AND fbRoom.xLock2 THEN
    wsState := SEL(usiLang = 1, "Plus de chauffage", "No heating");
    wsHint := SEL(usiLang = 1, "Les deux brûleurs sont en défaut", "Both burners are faulty");
ELSIF fbRoom.xLock1 OR fbRoom.xLock2 THEN
    wsState := SEL(fbRoom.xLock1, SEL(usiLang = 1, "Chaudière 2 en défaut", "Boiler 2 faulty"), SEL(usiLang = 1, "Chaudière 1 en défaut", "Boiler 1 faulty"));
    wsHint := SEL(usiLang = 1, "L’autre chaudière a pris le relais", "The other boiler has taken over");
ELSIF xProbeSup THEN
    wsState := SEL(usiLang = 1, "Sonde de départ en défaut", "Supply sensor faulty");
    wsHint := SEL(usiLang = 1, "Une chaudière reste en marche, sur son propre thermostat", "One boiler stays on, on its own thermostat");
ELSIF xProbeOut THEN
    wsState := SEL(usiLang = 1, "Sonde extérieure en défaut", "Outside sensor faulty");
    wsHint := SEL(usiLang = 1, "Loi d’eau calculée pour 0 °C", "Heating curve worked out for 0 °C");
ELSIF fbRoom.xFrost THEN
    wsState := SEL(usiLang = 1, "Protection hors gel", "Frost protection");
    wsHint := SEL(usiLang = 1, "Chauffage arrêté, mais il gèle dehors", "Heating off, but it freezes outside");
ELSIF NOT xEnable THEN
    wsState := SEL(usiLang = 1, "Chauffage arrêté", "Heating off");
    wsHint := SEL(usiLang = 1, "Arrêté par l’opérateur", "Stopped by the operator");
ELSIF fbRoom.rSetpoint <= 0 THEN
    wsState := SEL(usiLang = 1, "Arrêt été", "Summer stop");
    wsHint := SEL(usiLang = 1, "Plus de 17 °C dehors, pas de demande", "Above 17 °C outside, no demand");
ELSIF fbRoom.usiStages = 2 THEN
    wsState := SEL(usiLang = 1, "Deux chaudières", "Two boilers");
    wsHint := SEL(rSupply > fbRoom.rSetpoint, SEL(usiLang = 1, "Une seule ne suffit pas", "One is not enough"), SEL(usiLang = 1, "Consigne atteinte, une va s’arrêter", "Setpoint reached, one stops soon"));
ELSIF fbRoom.usiStages = 1 THEN
    wsState := SEL(usiLang = 1, "Une chaudière", "One boiler");
    wsHint := SEL(usiLang = 1, "Une seule suffit pour l’instant", "One is enough for now");
ELSE
    wsState := SEL(usiLang = 1, "En température", "Warm enough");
    wsHint := SEL(usiLang = 1, "Brûleurs à l’arrêt, la pompe tourne", "Burners off, the pump runs");
END_IF

// Events, one for each cycle: the others wait for the next one
xWrite := TRUE;
usiKind := 0;
IF fbRoom.xLock1 <> xLock1Old THEN
    xLock1Old := fbRoom.xLock1;
    wsNew := SEL(xLock1Old, SEL(usiLang = 1, "Chaudière 1 acquittée", "Boiler 1 acknowledged"), SEL(usiLang = 1, "Alarme : défaut brûleur 1", "Alarm: burner 1 fault"));
    usiKind := SEL(xLock1Old, 0, 2);
ELSIF fbRoom.xLock2 <> xLock2Old THEN
    xLock2Old := fbRoom.xLock2;
    wsNew := SEL(xLock2Old, SEL(usiLang = 1, "Chaudière 2 acquittée", "Boiler 2 acknowledged"), SEL(usiLang = 1, "Alarme : défaut brûleur 2", "Alarm: burner 2 fault"));
    usiKind := SEL(xLock2Old, 0, 2);
ELSIF fbRoom.xSafetyLock <> xSafeOld THEN
    xSafeOld := fbRoom.xSafetyLock;
    wsNew := SEL(xSafeOld, SEL(usiLang = 1, "Chaîne de sécurité acquittée", "Safety chain acknowledged"), SEL(usiLang = 1, "Alarme : chaîne de sécurité", "Alarm: safety chain"));
    usiKind := SEL(xSafeOld, 0, 2);
ELSIF xProbeOut <> xProbe1Old THEN
    xProbe1Old := xProbeOut;
    wsNew := SEL(xProbe1Old, SEL(usiLang = 1, "Sonde extérieure rétablie", "Outside sensor back"), SEL(usiLang = 1, "Alarme : sonde extérieure", "Alarm: outside sensor"));
    usiKind := SEL(xProbe1Old, 0, 2);
ELSIF xProbeSup <> xProbe2Old THEN
    xProbe2Old := xProbeSup;
    wsNew := SEL(xProbe2Old, SEL(usiLang = 1, "Sonde de départ rétablie", "Supply sensor back"), SEL(usiLang = 1, "Alarme : sonde de départ", "Alarm: supply sensor"));
    usiKind := SEL(xProbe2Old, 0, 2);
ELSIF fbRoom.xFrost <> xFrostOld THEN
    xFrostOld := fbRoom.xFrost;
    wsNew := SEL(xFrostOld, SEL(usiLang = 1, "Fin du hors gel", "Frost protection ended"), SEL(usiLang = 1, "Protection hors gel active", "Frost protection active"));
    usiKind := SEL(xFrostOld, 0, 1);
ELSIF xEnable <> xEnableOld THEN
    xEnableOld := xEnable;
    wsNew := SEL(xEnableOld, SEL(usiLang = 1, "Chauffage arrêté", "Heating off"), SEL(usiLang = 1, "Chauffage autorisé", "Heating on"));
ELSIF fbRoom.xBoiler1 <> xRun1Old THEN
    xRun1Old := fbRoom.xBoiler1;
    udiStarts1 := udiStarts1 + BOOL_TO_UDINT(xRun1Old);
    wsNew := SEL(xRun1Old, SEL(usiLang = 1, "Arrêt chaudière 1", "Boiler 1 stops"), SEL(usiLang = 1, "Démarrage chaudière 1", "Boiler 1 starts"));
ELSIF fbRoom.xBoiler2 <> xRun2Old THEN
    xRun2Old := fbRoom.xBoiler2;
    udiStarts2 := udiStarts2 + BOOL_TO_UDINT(xRun2Old);
    wsNew := SEL(xRun2Old, SEL(usiLang = 1, "Arrêt chaudière 2", "Boiler 2 stops"), SEL(usiLang = 1, "Démarrage chaudière 2", "Boiler 2 starts"));
ELSE
    xWrite := FALSE;
END_IF
fbLog(xWrite := xWrite, wsText := wsNew, usiKind := usiKind, xOnlyAlarms := xOnlyAlarms, xOlder := xOlder, xNewer := xNewer, xToFile := xToFile);
xOlder := FALSE;
xNewer := FALSE;
FOR i := 1 TO 12 DO
    axHide[i] := NOT xHistory OR fbLog.axHideAlarm[i];
END_FOR
