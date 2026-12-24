// Airlock screen: traffic simulator, the real FB_BarrierAirlock, and the values the drawing needs.
// Simulation only. On a real site keep parts 2 and 3 and replace part 1 by your inputs and outputs.
// Needs FB_Barrier, FB_BarrierAirlock and FB_EventLog.
// Task: 50 ms or faster.

PROGRAM PRG_AirlockScene
VAR CONSTANT
    X_PER_M : REAL := 35.355;           // Pixels per metre of road on the picture
    Y_PER_M : REAL := 17.678;
    BRAKE : REAL := 1.8;                // m/s2
    V_MAX : REAL := 3.6;                // m/s
END_VAR
VAR_INPUT
    // Operator, written by the screen
    xHold : BOOL;                       // Keep the vehicle inside (second check)
    xAsk : BOOL;                        // First press on emergency opening, confirm within 5 s
    xFire : BOOL;                       // Emergency opening active
    xReset : BOOL;

    // Simulator, written by the screen
    xCallA : BOOL;                      // A vehicle arrives on side A
    xCallB : BOOL;
    xAuto : BOOL := TRUE;               // Continuous traffic, both directions in turn
    xObstacle : BOOL;                   // Somebody in the beam of the moving barrier, 3 s
    xTripA : BOOL;                      // Motor protection of barrier A tripped
    xLiftB : BOOL;                      // Barrier B lifted by hand

    // History, written by the screen
    xHistory : BOOL;                    // History shown
    xOnlyAlarms : BOOL;
    xOlder : BOOL;
    xNewer : BOOL;
    xToFile : BOOL;                     // Also write each event to a CSV file
END_VAR
VAR
    usiLang : USINT := 0;               // Texts: 0 French, 1 English

    fbAirlock : FB_BarrierAirlock;

    // Vehicle: rS runs from -20 to 20 m along its own direction
    xVehicle : BOOL;
    xVan : BOOL;
    xFromB : BOOL;
    rS : REAL;
    rV : REAL;
    rY : REAL;                          // Position on the road, side A negative
    rHalf : REAL;                       // Half length
    rGoal : REAL;
    rWish : REAL;
    xGoIn : BOOL;
    xGoOut : BOOL;
    rBadge : REAL;
    xReqA : BOOL;
    xReqB : BOOL;
    rGap : REAL := 2.0;
    xNextB : BOOL;
    udiSeen : UDINT;

    // Barriers, 0 down, 100 up
    rPosA : REAL;
    rPosB : REAL;
    xBeamA : BOOL := TRUE;
    xBeamB : BOOL := TRUE;
    xLoopA : BOOL;
    xLoopB : BOOL;
    xLoopIn : BOOL;
    rCutA : REAL;
    rCutB : REAL;

    tNow : TIME;
    tLast : TIME;
    rDt : REAL;
    rAsk : REAL;
    rStepTime : REAL;
    iStepOld : INT := -1;
    xFaultOld : BOOL;
    xForcedOld : BOOL;
    xFireOld : BOOL;
    xObstOld : BOOL;
    xBlink : BOOL;
    rBlink : REAL;
    i : INT;

    // View: names of the pictures, positions in pixels, visibility
    sArmA : STRING(40);
    sArmB : STRING(40);
    sCar : STRING(40);
    iCarX : INT;
    iCarY : INT;
    xShow : BOOL;                       // Vehicle on the visible part of the road
    xHideBehindA : BOOL;                // Arm drawn before the vehicle
    xHideFrontA : BOOL;                 // Arm drawn after the vehicle
    xHideBehindB : BOOL;
    xHideFrontB : BOOL;
    xRedA : BOOL;                       // One light per barrier, face shown
    xRedB : BOOL;
    xBadgeA : BOOL;                     // Badge being read
    xBadgeB : BOOL;
    xMoveLampA : BOOL;
    xMoveLampB : BOOL;
    xFaultLampA : BOOL;
    xFaultLampB : BOOL;
    xCutA : BOOL;
    xCutB : BOOL;
    iPctA : INT;
    iPctB : INT;
    iPxA : INT;
    iPxB : INT;
    wsBarA : WSTRING(30);
    wsBarB : WSTRING(30);
    xAlarm : BOOL;
    xWarn : BOOL;
    xRun : BOOL;
    wsState : WSTRING(60);
    wsHint : WSTRING(100);
    axRow : ARRAY[0..5] OF BOOL;        // Sequence row: active
    axDone : ARRAY[0..5] OF BOOL;       // Sequence row: done in this passage
    rowNow : INT;
    xAskOff : BOOL;                     // Fire button texts
    xAskOn : BOOL;
    xLock : BOOL;                       // Interlock holds
    udiPassA : UDINT;
    udiPassB : UDINT;
    udiPass : UDINT;
    udiObst : UDINT;
    rPassTime : REAL;
    rPassLast : REAL;
    rPassSum : REAL;
    rPassMean : REAL;
    fbLog : FB_EventLog;
    xWrite : BOOL;
    wsNew : WSTRING(60);
    usiKind : USINT;
    axHide : ARRAY[1..12] OF BOOL;      // Red dots of the history
END_VAR

// ----- implementation -----
tNow := TIME();
rDt := MIN(TIME_TO_REAL(tNow - tLast) / 1000.0, 0.25);
IF tLast = T#0S THEN
    rDt := 0;
END_IF
tLast := tNow;

// ---------------------------------------------------------------- 1. Traffic simulator
IF NOT xVehicle THEN
    rGap := rGap - rDt;
    IF xCallA OR xCallB OR (xAuto AND rGap <= 0 AND NOT xFire) THEN
        xFromB := SEL(xCallA OR xCallB, xNextB, xCallB AND NOT xCallA);
        xNextB := NOT xFromB;
        udiSeen := udiSeen + 1;
        xVan := (udiSeen MOD 3) = 2;
        rHalf := SEL(xVan, 2.15, 2.62);
        rS := -20;
        rV := V_MAX;
        rBadge := 0;
        xVehicle := TRUE;
        xCallA := FALSE;
        xCallB := FALSE;
    END_IF
END_IF
IF xVehicle THEN
    xGoIn := SEL(xFromB, fbAirlock.xGreenA, fbAirlock.xGreenB);
    xGoOut := SEL(xFromB, fbAirlock.xGreenInB, fbAirlock.xGreenInA);
    IF rS <= -7.9 - rHalf AND NOT xGoIn THEN
        rGoal := -7.9 - rHalf;
    ELSIF rS <= 4.0 - rHalf AND NOT xGoOut THEN
        rGoal := 4.0 - rHalf;
    ELSE
        rGoal := 60;
    END_IF
    rWish := MIN(V_MAX, SQRT(MAX(0, 2 * BRAKE * (rGoal - rS))));
    rV := MIN(rWish, rV + 1.6 * rDt);
    rS := MIN(rS + rV * rDt, rGoal);
    // The driver presents a badge, again after 6 s if nothing happens
    xReqA := FALSE;
    xReqB := FALSE;
    IF rS < -7.8 - rHalf AND rGoal - rS < 0.1 THEN
        rBadge := rBadge + rDt;
        IF rBadge > 6.8 THEN
            rBadge := 0;
        END_IF
        xReqA := rBadge > 0.8 AND rBadge < 1.1 AND NOT xFromB;
        xReqB := rBadge > 0.8 AND rBadge < 1.1 AND xFromB;
    END_IF
    IF rS > 20 THEN
        xVehicle := FALSE;
        rGap := 2.5;
    END_IF
ELSE
    xReqA := FALSE;
    xReqB := FALSE;
END_IF
rY := SEL(xFromB, rS, -rS);

xLoopA := xVehicle AND ABS(rY + 6) < 0.95 + rHalf;
xLoopB := xVehicle AND ABS(rY - 6) < 0.95 + rHalf;
xLoopIn := xVehicle AND ABS(rY) < 3.2 + rHalf;
IF xObstacle THEN
    xObstacle := FALSE;
    IF rPosB > rPosA THEN
        rCutB := 3;
    ELSE
        rCutA := 3;
    END_IF
END_IF
rCutA := MAX(0, rCutA - rDt);
rCutB := MAX(0, rCutB - rDt);
xBeamA := NOT (xVehicle AND ABS(rY + 6.62) < rHalf) AND rCutA <= 0;
xBeamB := NOT (xVehicle AND ABS(rY - 6.62) < rHalf) AND rCutB <= 0;

// ---------------------------------------------------------------- 2. The airlock
fbAirlock(xReqA := xReqA, xReqB := xReqB, xExitOk := NOT xHold,
    xLoopIn := xLoopIn, xLoopA := xLoopA, xLoopB := xLoopB, xBeamA := xBeamA, xBeamB := xBeamB,
    xOpenSwA := rPosA >= 100, xCloseSwA := rPosA <= 0, xOpenSwB := rPosB >= 100, xCloseSwB := rPosB <= 0,
    xMotorA := NOT xTripA, xMotorB := TRUE, xEmergencyOpen := xFire, xReset := xReset);
xReset := FALSE;

// Barrier motors: 2.5 s for a full travel
IF fbAirlock.xUpA THEN
    rPosA := MIN(100, rPosA + 40 * rDt);
ELSIF fbAirlock.xDownA THEN
    rPosA := MAX(0, rPosA - 40 * rDt);
END_IF
IF xLiftB THEN
    rPosB := MIN(100, rPosB + 60 * rDt);
ELSIF fbAirlock.xUpB THEN
    rPosB := MIN(100, rPosB + 40 * rDt);
ELSIF fbAirlock.xDownB THEN
    rPosB := MAX(0, rPosB - 40 * rDt);
END_IF

// ---------------------------------------------------------------- 3. View
rBlink := rBlink + rDt;
IF rBlink > 0.4 THEN
    rBlink := 0;
    xBlink := NOT xBlink;
END_IF
IF xAsk THEN
    rAsk := rAsk + rDt;
    IF rAsk > 5 OR xFire THEN
        xAsk := FALSE;
    END_IF
ELSE
    rAsk := 0;
END_IF
xAskOff := NOT xAsk AND NOT xFire;
xAskOn := xAsk AND NOT xFire;

iPctA := REAL_TO_INT(rPosA);
iPctB := REAL_TO_INT(rPosB);
iPxA := iPctA * 303 / 100;
iPxB := iPctB * 303 / 100;
// 19 pictures per arm, one every 5 degrees, slower at both ends
i := REAL_TO_INT((1 - COS(rPosA * 0.0314159)) * 9);
sArmA := CONCAT(SEL(i < 10, 'AirlockImages.armA_', 'AirlockImages.armA_0'), INT_TO_STRING(i));
i := REAL_TO_INT((1 - COS(rPosB * 0.0314159)) * 9);
sArmB := CONCAT(SEL(i < 10, 'AirlockImages.armB_', 'AirlockImages.armB_0'), INT_TO_STRING(i));
sCar := SEL(xVan, SEL(xFromB, 'AirlockImages.car_ab', 'AirlockImages.car_ba'), SEL(xFromB, 'AirlockImages.van_ab', 'AirlockImages.van_ba'));
iCarX := REAL_TO_INT(rY * X_PER_M);
iCarY := REAL_TO_INT(rY * Y_PER_M);
xShow := xVehicle AND ABS(rY) < 18;
xHideFrontA := xVehicle AND rY > -4.5;
xHideBehindA := NOT xHideFrontA;
xHideFrontB := xVehicle AND rY > 7.5;
xHideBehindB := NOT xHideFrontB;
// Each light has two faces, the picture shows the one the vehicle looks at: outside face of its
// entry barrier, inside face of its exit barrier
xRedA := NOT SEL(xVehicle AND xFromB, fbAirlock.xGreenA, fbAirlock.xGreenInA);
xRedB := NOT SEL(xVehicle AND NOT xFromB, fbAirlock.xGreenB, fbAirlock.xGreenInB);
xBadgeA := xVehicle AND NOT xFromB AND rBadge > 0.5 AND rBadge < 1.6;
xBadgeB := xVehicle AND xFromB AND rBadge > 0.5 AND rBadge < 1.6;
xCutA := NOT xBeamA;
xCutB := NOT xBeamB;
xMoveLampA := (fbAirlock.xUpA OR fbAirlock.xDownA) AND xBlink;
xMoveLampB := (fbAirlock.xUpB OR fbAirlock.xDownB) AND xBlink;
xFaultLampA := fbAirlock.fbA.xFault;
xFaultLampB := fbAirlock.fbB.xFault OR (fbAirlock.xForced AND rPosB > 0 AND xBlink);
xLock := rPosA <= 0 OR rPosB <= 0;

IF fbAirlock.fbA.xFault THEN
    wsBarA := SEL(usiLang = 1, "DÉFAUT MOTEUR", "MOTOR FAULT");
ELSIF fbAirlock.xUpA THEN
    wsBarA := SEL(usiLang = 1, "MONTÉE", "GOING UP");
ELSIF fbAirlock.xDownA THEN
    wsBarA := SEL(usiLang = 1, "DESCENTE", "GOING DOWN");
ELSIF rPosA >= 100 THEN
    wsBarA := SEL(usiLang = 1, "OUVERTE", "OPEN");
ELSIF rPosA <= 0 THEN
    wsBarA := SEL(usiLang = 1, "FERMÉE", "CLOSED");
ELSE
    wsBarA := SEL(usiLang = 1, "ARRÊTÉE", "STOPPED");
END_IF
IF fbAirlock.fbB.xFault THEN
    wsBarB := SEL(usiLang = 1, "DÉFAUT MOTEUR", "MOTOR FAULT");
ELSIF xLiftB THEN
    wsBarB := SEL(usiLang = 1, "LEVÉE À LA MAIN", "LIFTED BY HAND");
ELSIF fbAirlock.xUpB THEN
    wsBarB := SEL(usiLang = 1, "MONTÉE", "GOING UP");
ELSIF fbAirlock.xDownB THEN
    wsBarB := SEL(usiLang = 1, "DESCENTE", "GOING DOWN");
ELSIF rPosB >= 100 THEN
    wsBarB := SEL(usiLang = 1, "OUVERTE", "OPEN");
ELSIF rPosB <= 0 THEN
    wsBarB := SEL(usiLang = 1, "FERMÉE", "CLOSED");
ELSE
    wsBarB := SEL(usiLang = 1, "ARRÊTÉE", "STOPPED");
END_IF

// State of the whole airlock, most important first
xAlarm := xFire OR fbAirlock.xFault OR fbAirlock.xForced;
xWarn := NOT xAlarm AND ((fbAirlock.iStep = 30 AND xHold) OR fbAirlock.iStep = 15);
xRun := NOT xAlarm AND NOT xWarn AND fbAirlock.iStep <> 0;
IF xFire THEN
    wsState := SEL(usiLang = 1, "Ouverture d’urgence", "Emergency opening");
    wsHint := SEL(usiLang = 1, "Sortie libre des deux côtés, entrée au rouge", "Way out on both sides, no entry");
ELSIF fbAirlock.xFault THEN
    wsState := SEL(usiLang = 1, "Défaut barrière", "Barrier fault");
    wsHint := SEL(usiLang = 1, "Supprimer la cause, puis acquitter", "Remove the cause, then acknowledge");
ELSIF fbAirlock.xForced THEN
    wsState := SEL(usiLang = 1, "Barrière forcée", "Barrier forced");
    wsHint := SEL(usiLang = 1, "Une barrière qui doit être fermée ne l’est pas", "A barrier that must be closed is not");
ELSE
    CASE fbAirlock.iStep OF
        0:  wsState := SEL(usiLang = 1, "Sas libre", "Airlock free");
            wsHint := SEL(usiLang = 1, "En attente d’une demande", "Waiting for a request");
        10: wsState := SEL(usiLang = 1, "Entrée", "Entry");
            wsHint := SEL(xFromB, SEL(usiLang = 1, "Un véhicule entre par A", "A vehicle enters from A"), SEL(usiLang = 1, "Un véhicule entre par B", "A vehicle enters from B"));
        15: wsState := SEL(usiLang = 1, "Personne n’est entré", "Nobody came in");
            wsHint := SEL(usiLang = 1, "La barrière d’entrée se referme", "The entry barrier closes again");
        20: wsState := SEL(usiLang = 1, "Fermeture entrée", "Entry closing");
            wsHint := SEL(usiLang = 1, "Véhicule dans le sas, la sortie reste fermée", "Vehicle inside, the exit stays closed");
        30: wsState := SEL(usiLang = 1, "Contrôle", "Check");
            wsHint := SEL(usiLang = 1, "Sortie retenue par l’opérateur", "Exit held by the operator");
        40: wsState := SEL(usiLang = 1, "Sortie", "Exit");
            wsHint := SEL(xFromB, SEL(usiLang = 1, "Le véhicule sort par B", "The vehicle leaves through B"), SEL(usiLang = 1, "Le véhicule sort par A", "The vehicle leaves through A"));
        50: wsState := SEL(usiLang = 1, "Fermeture sortie", "Exit closing");
            wsHint := SEL(usiLang = 1, "Le sas revient au repos", "The airlock returns to idle");
    END_CASE
END_IF

CASE fbAirlock.iStep OF
    10: rowNow := 1;
    15, 20: rowNow := 2;
    30: rowNow := 3;
    40: rowNow := 4;
    50: rowNow := 5;
ELSE
    rowNow := 0;
END_CASE
IF xFire THEN
    rowNow := -1;                       // The sequence is suspended
END_IF
FOR i := 0 TO 5 DO
    axRow[i] := i = rowNow;
    axDone[i] := i < rowNow;
END_FOR

// Counters and the last five events
rStepTime := rStepTime + rDt;
IF fbAirlock.iStep <> 0 THEN
    rPassTime := rPassTime + rDt;
END_IF
xWrite := FALSE;
usiKind := 0;
IF fbAirlock.iStep <> iStepOld THEN
    CASE fbAirlock.iStep OF
        10: wsNew := SEL(fbAirlock.xFromB, SEL(usiLang = 1, "Demande acceptée côté A", "Request accepted, side A"), SEL(usiLang = 1, "Demande acceptée côté B", "Request accepted, side B"));
            rPassTime := 0;
            xWrite := TRUE;
        15: wsNew := SEL(usiLang = 1, "Personne n’est entré", "Nobody came in");
            xWrite := TRUE;
        20: wsNew := SEL(usiLang = 1, "Véhicule dans le sas", "Vehicle inside");
            xWrite := TRUE;
        40: wsNew := SEL(usiLang = 1, "Sortie autorisée", "Exit released");
            xWrite := TRUE;
        0:  IF iStepOld = 50 THEN
                udiPass := udiPass + 1;
                IF fbAirlock.xFromB THEN
                    udiPassB := udiPassB + 1;
                ELSE
                    udiPassA := udiPassA + 1;
                END_IF
                rPassLast := rPassTime;
                rPassSum := rPassSum + rPassTime;
                rPassMean := rPassSum / UDINT_TO_REAL(udiPass);
                wsNew := SEL(usiLang = 1, "Passage terminé", "Passage finished");
                xWrite := TRUE;
            END_IF
    END_CASE
    rStepTime := 0;
    iStepOld := fbAirlock.iStep;
END_IF
IF (rCutA > 0 OR rCutB > 0) AND NOT xObstOld THEN
    udiObst := udiObst + 1;
    usiKind := 1;
    wsNew := SEL(usiLang = 1, "Obstacle dans le faisceau", "Obstacle in the beam");
    xWrite := TRUE;
END_IF
xObstOld := rCutA > 0 OR rCutB > 0;
IF fbAirlock.xForced AND NOT xForcedOld THEN
    usiKind := 2;
    wsNew := SEL(usiLang = 1, "Alarme : barrière forcée", "Alarm: barrier forced");
    xWrite := TRUE;
END_IF
xForcedOld := fbAirlock.xForced;
IF fbAirlock.xFault <> xFaultOld THEN
    usiKind := SEL(fbAirlock.xFault, 0, 2);
    wsNew := SEL(fbAirlock.xFault, SEL(usiLang = 1, "Défaut acquitté", "Fault acknowledged"), SEL(usiLang = 1, "Alarme : défaut moteur", "Alarm: motor fault"));
    xWrite := TRUE;
END_IF
xFaultOld := fbAirlock.xFault;
IF xFire <> xFireOld THEN
    usiKind := SEL(xFire, 0, 2);
    wsNew := SEL(xFire, SEL(usiLang = 1, "Fin de l’ouverture d’urgence", "Emergency opening ended"), SEL(usiLang = 1, "Alarme : ouverture d’urgence", "Alarm: emergency opening"));
    xWrite := TRUE;
END_IF
xFireOld := xFire;
fbLog(xWrite := xWrite, wsText := wsNew, usiKind := usiKind, xOnlyAlarms := xOnlyAlarms, xOlder := xOlder, xNewer := xNewer, xToFile := xToFile);
xOlder := FALSE;
xNewer := FALSE;
FOR i := 1 TO 12 DO
    axHide[i] := NOT xHistory OR fbLog.axHideAlarm[i];
END_FOR
