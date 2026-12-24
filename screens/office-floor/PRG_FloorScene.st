// Office floor screen: a simulated day, three FB_LightZone and three FB_Shutter, and the values the
// drawing needs. Simulation only. On a real site keep parts 2 and 3 and replace part 1 by your inputs
// and outputs. Needs FB_LightZone, FB_Shutter and FB_EventLog. One day lasts 96 s.
// Zones: 1 meeting room, 2 open space, 3 office. Task: 50 ms or faster.

PROGRAM PRG_FloorScene
VAR_INPUT
    // Operator, written by the screen: commands for the chosen zone
    usiZone : USINT := 2;
    xBrighter : BOOL;
    xDarker : BOOL;
    xShutUp : BOOL;
    xShutDown : BOOL;
    xAllOff : BOOL;                     // Lights of the whole floor
    xAutoShut : BOOL;                   // The shutters of the chosen zone follow the sun again

    // Simulator, written by the screen
    axPeople : ARRAY[1..3] OF BOOL := [FALSE, TRUE, FALSE];
    xClouds : BOOL;
    xFreeze : BOOL;                     // Time stands still
    xLater : BOOL;                      // One hour more

    // History, written by the screen
    xHistory : BOOL;                    // History shown
    xOnlyAlarms : BOOL;
    xOlder : BOOL;
    xNewer : BOOL;
    xToFile : BOOL;                     // Also write each event to a CSV file
END_VAR
VAR
    usiLang : USINT := 0;               // Texts: 0 French, 1 English

    afbLight : ARRAY[1..3] OF FB_LightZone := [3((tOffDelay := T#8S, tStandby := T#6S, tDaylight := T#5S, tDusk := T#2S, rGain := 0.05))];
    afbShut : ARRAY[1..3] OF FB_Shutter := [3((tTravelUp := T#6S, tTravelDown := T#6S, tEndMargin := T#1S))];

    rHour : REAL := 6.5;
    rSun : REAL;                        // 0..1, on the facade
    rCloud : REAL := 1.0;
    arLux : ARRAY[1..3] OF REAL;
    arOpen : ARRAY[1..3] OF REAL;       // Shutters, 100 open
    axGlare : ARRAY[1..3] OF BOOL;      // Sun protection active
    xNight : BOOL;
    axHand : ARRAY[1..3] OF BOOL;       // Moved by hand: automatic again on request, or at sunrise and nightfall
    xZoneAuto : BOOL;                   // Chosen zone in automatic
    arGoal : ARRAY[1..3] OF REAL;
    arGoalOld : ARRAY[1..3] OF REAL := [3(-1.0)];
    xNightOld : BOOL;
    axStart : ARRAY[1..3] OF BOOL;
    rWait : REAL;
    k : INT;
    n : INT;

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
    axPeopleOld : ARRAY[1..3] OF BOOL;
    axOnOld : ARRAY[1..3] OF BOOL;
    axGlareOld : ARRAY[1..3] OF BOOL;
    xDayOld : BOOL;

    // View
    asLight : ARRAY[1..3] OF STRING(40);
    asSun : ARRAY[1..3] OF STRING(40);
    asShut : ARRAY[1..3] OF STRING(40);
    axLightOff : ARRAY[1..3] OF BOOL;
    axNoSun : ARRAY[1..3] OF BOOL;
    axNoShut : ARRAY[1..3] OF BOOL;
    axChosen : ARRAY[1..3] OF BOOL;
    aiLevel : ARRAY[1..3] OF INT;
    aiLux : ARRAY[1..3] OF INT;
    aiShut : ARRAY[1..3] OF INT;        // Closed share, %
    aiPxLevel : ARRAY[1..3] OF INT;
    aiPxLux : ARRAY[1..3] OF INT;
    awsZone : ARRAY[1..3] OF WSTRING(30);
    iSunX : INT;                        // Sun on its arc
    iSunY : INT;
    xSunUp : BOOL;
    sHour : STRING(10);
    rPower : REAL;                      // Lighting, W
    rEnergy : REAL;                     // kWh of the simulated days
    rAlways : REAL;                     // The same with all lights on from 7 to 19 h
    rSaving : REAL;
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

// ---------------------------------------------------------------- 1. Day simulator: 4 s for each hour
IF NOT xFreeze THEN
    rHour := rHour + rDt / 4;
END_IF
IF xLater THEN
    rHour := rHour + 1;
END_IF
xLater := FALSE;
IF rHour >= 24 THEN
    rHour := rHour - 24;
END_IF
rCloud := rCloud + (SEL(xClouds, 1.0, 0.25) - rCloud) * rDt / 2;
IF rHour > 7 AND rHour < 20 THEN
    rSun := SIN((rHour - 7) / 13 * 3.14159) * rCloud;
ELSE
    rSun := 0;
END_IF
xNight := rHour < 7 OR rHour > 20;

// ---------------------------------------------------------------- 2. Lights and shutters
FOR k := 1 TO 3 DO
    arOpen[k] := SEL(afbShut[k].xPositionKnown, 100, afbShut[k].rPosition);
    arLux[k] := 20 + rSun * 1100 * (0.12 + 0.88 * arOpen[k] / 100) + afbLight[k].rLevel * 5.5;
    // Sun protection: on above 0.75 with somebody in the zone, off below 0.55
    axGlare[k] := axPeople[k] AND (rSun > 0.75 OR (axGlare[k] AND rSun > 0.55));
    IF xNight THEN
        arGoal[k] := 0;
    ELSIF axGlare[k] THEN
        arGoal[k] := 40;
    ELSE
        arGoal[k] := 100;
    END_IF
    IF xNight <> xNightOld THEN
        axHand[k] := FALSE;
    END_IF
    IF usiZone = INT_TO_USINT(k) AND (xShutUp OR xShutDown) THEN
        axHand[k] := TRUE;
    END_IF
    IF usiZone = INT_TO_USINT(k) AND xAutoShut THEN
        axHand[k] := FALSE;
        arGoalOld[k] := -1;
    END_IF
    axStart[k] := NOT axHand[k] AND arGoal[k] <> arGoalOld[k];
    IF axStart[k] THEN
        arGoalOld[k] := arGoal[k];
    END_IF
    afbShut[k](xUp := (axStart[k] AND arGoal[k] >= 100) OR (xShutUp AND usiZone = INT_TO_USINT(k)),
        xDown := (axStart[k] AND arGoal[k] <= 0) OR (xShutDown AND usiZone = INT_TO_USINT(k)),
        xGoToPosition := axStart[k] AND arGoal[k] > 0 AND arGoal[k] < 100, rSetpoint := arGoal[k]);
    afbLight[k](xPresence := axPeople[k], rLux := arLux[k], xUp := xBrighter AND usiZone = INT_TO_USINT(k),
        xDown := xDarker AND usiZone = INT_TO_USINT(k), xCentralOff := xAllOff);
END_FOR
xNightOld := xNight;
xZoneAuto := NOT axHand[LIMIT(1, USINT_TO_INT(usiZone), 3)];
xBrighter := FALSE;
xDarker := FALSE;
xShutUp := FALSE;
xShutDown := FALSE;
xAutoShut := FALSE;
xAllOff := FALSE;

// ---------------------------------------------------------------- 3. View
rPower := 0;
FOR k := 1 TO 3 DO
    aiLevel[k] := REAL_TO_INT(afbLight[k].rLevel);
    aiLux[k] := REAL_TO_INT(arLux[k]);
    aiShut[k] := REAL_TO_INT(100 - arOpen[k]);
    aiPxLevel[k] := aiLevel[k] * 260 / 100;
    aiPxLux[k] := MIN(aiLux[k], 1200) * 26 / 120;
    n := LIMIT(0, REAL_TO_INT(afbLight[k].rLevel / 25 + 0.4), 4);
    axLightOff[k] := n = 0;
    asLight[k] := CONCAT('FloorImages.light', CONCAT(INT_TO_STRING(k), CONCAT('_', INT_TO_STRING(MAX(n, 1)))));
    n := LIMIT(0, REAL_TO_INT(rSun * (0.10 + 0.90 * arOpen[k] / 100) * 3), 3);
    axNoSun[k] := n = 0;
    asSun[k] := CONCAT('FloorImages.sun', CONCAT(INT_TO_STRING(k), CONCAT('_', INT_TO_STRING(MAX(n, 1)))));
    n := REAL_TO_INT((100 - arOpen[k]) / 10);
    axNoShut[k] := n = 0;
    asShut[k] := CONCAT('FloorImages.shutter', CONCAT(INT_TO_STRING(k), CONCAT(SEL(n < 10, '_', '_0'), INT_TO_STRING(MAX(n, 1)))));
    axChosen[k] := usiZone = INT_TO_USINT(k);
    CASE afbLight[k].usiState OF
        0: awsZone[k] := SEL(usiLang = 1, "ÉTEINT", "OFF");
        1: awsZone[k] := SEL(usiLang = 1, "AUTOMATIQUE", "AUTOMATIC");
        2: awsZone[k] := SEL(usiLang = 1, "MANUEL", "MANUAL");
        3: awsZone[k] := SEL(usiLang = 1, "VEILLE", "STANDBY");
    END_CASE
    rPower := rPower + afbLight[k].rLevel * SEL(k = 2, 0.6, 2.4);
END_FOR
IF NOT xFreeze THEN
    rEnergy := rEnergy + rPower / 1000 * rDt / 4;
    IF rHour > 7 AND rHour < 19 THEN
        rAlways := rAlways + 0.36 * rDt / 4;
    END_IF
END_IF
rSaving := LIMIT(0, SEL(rAlways > 0.01, 0, 100 * (1 - rEnergy / MAX(rAlways, 0.01))), 100);
xSunUp := rHour > 7 AND rHour < 20;
iSunX := REAL_TO_INT(LIMIT(0, (rHour - 7) / 13, 1) * 320);
iSunY := -REAL_TO_INT(SIN(LIMIT(0, (rHour - 7) / 13, 1) * 3.14159) * 78);
n := REAL_TO_INT(rHour * 60 - 0.5);
sHour := CONCAT(SEL(n / 60 < 10, '', '0'), CONCAT(INT_TO_STRING(n / 60), CONCAT(SEL(n MOD 60 < 10, ':', ':0'), INT_TO_STRING(n MOD 60))));

xAlarm := FALSE;
xWarn := xClouds AND xSunUp;
xRun := NOT xWarn AND (axPeople[1] OR axPeople[2] OR axPeople[3]);
IF xNight THEN
    wsState := SEL(rPower > 1, SEL(usiLang = 1, "Nuit", "Night"), SEL(usiLang = 1, "Nuit, éclairage en marche", "Night, lights on"));
    wsHint := SEL(usiLang = 1, "Stores fermés, lumière seulement où il y a du monde", "Shutters closed, light only where somebody is");
ELSIF axGlare[1] OR axGlare[2] OR axGlare[3] THEN
    wsState := SEL(usiLang = 1, "Protection solaire", "Sun protection");
    wsHint := SEL(usiLang = 1, "Stores à mi-hauteur dans les zones occupées", "Shutters half way in the occupied zones");
ELSIF xWarn THEN
    wsState := SEL(usiLang = 1, "Ciel couvert", "Overcast");
    wsHint := SEL(usiLang = 1, "L’éclairage complète la lumière du jour", "The lights add to the daylight");
ELSE
    wsState := SEL(usiLang = 1, "Jour", "Day");
    wsHint := SEL(usiLang = 1, "L’éclairage complète jusqu’à 500 lux", "The lights add up to 500 lux");
END_IF
// Lights off by day: say why, the daylight is not always the reason
IF rPower <= 1 AND NOT xNight AND NOT (axGlare[1] OR axGlare[2] OR axGlare[3]) THEN
    IF NOT (axPeople[1] OR axPeople[2] OR axPeople[3]) THEN
        wsHint := SEL(usiLang = 1, "Personne, lumière éteinte", "Nobody in, lights off");
    ELSIF (axPeople[1] AND arLux[1] < 400) OR (axPeople[2] AND arLux[2] < 400) OR (axPeople[3] AND arLux[3] < 400) THEN
        wsHint := SEL(usiLang = 1, "Lumière éteinte", "Lights off");
    ELSE
        wsHint := SEL(usiLang = 1, "La lumière du jour suffit", "The daylight is enough");
    END_IF
END_IF

xWrite := FALSE;
usiKind := 0;
FOR k := 1 TO 3 DO
    IF NOT xWrite THEN
        IF axPeople[k] <> axPeopleOld[k] THEN
            axPeopleOld[k] := axPeople[k];
            xWrite := TRUE;
            CASE k OF
                1: wsNew := SEL(axPeople[k], SEL(usiLang = 1, "Salle de réunion vide", "Meeting room empty"), SEL(usiLang = 1, "Réunion en cours", "Meeting starts"));
                2: wsNew := SEL(axPeople[k], SEL(usiLang = 1, "Plateau vide", "Open space empty"), SEL(usiLang = 1, "Présence sur le plateau", "Open space occupied"));
                3: wsNew := SEL(axPeople[k], SEL(usiLang = 1, "Bureau vide", "Office empty"), SEL(usiLang = 1, "Présence au bureau", "Office occupied"));
            END_CASE
        ELSIF axGlare[k] <> axGlareOld[k] THEN
            axGlareOld[k] := axGlare[k];
            xWrite := TRUE;
            CASE k OF
                1: wsNew := SEL(axGlare[k], SEL(usiLang = 1, "Réunion : fin protection solaire", "Meeting room: sun protection ends"), SEL(usiLang = 1, "Réunion : protection solaire", "Meeting room: sun protection"));
                2: wsNew := SEL(axGlare[k], SEL(usiLang = 1, "Plateau : fin protection solaire", "Open space: sun protection ends"), SEL(usiLang = 1, "Plateau : protection solaire", "Open space: sun protection"));
                3: wsNew := SEL(axGlare[k], SEL(usiLang = 1, "Bureau : fin protection solaire", "Office: sun protection ends"), SEL(usiLang = 1, "Bureau : protection solaire", "Office: sun protection"));
            END_CASE
        ELSIF afbLight[k].xOn <> axOnOld[k] THEN
            axOnOld[k] := afbLight[k].xOn;
            xWrite := TRUE;
            CASE k OF
                1: wsNew := SEL(afbLight[k].xOn, SEL(usiLang = 1, "Réunion : lumière éteinte", "Meeting room: light off"), SEL(usiLang = 1, "Réunion : lumière allumée", "Meeting room: light on"));
                2: wsNew := SEL(afbLight[k].xOn, SEL(usiLang = 1, "Plateau : lumière éteinte", "Open space: light off"), SEL(usiLang = 1, "Plateau : lumière allumée", "Open space: light on"));
                3: wsNew := SEL(afbLight[k].xOn, SEL(usiLang = 1, "Bureau : lumière éteinte", "Office: light off"), SEL(usiLang = 1, "Bureau : lumière allumée", "Office: light on"));
            END_CASE
        END_IF
    END_IF
END_FOR
IF NOT xWrite AND xNight = xDayOld THEN
    xDayOld := NOT xNight;
    xWrite := TRUE;
    wsNew := SEL(xNight, SEL(usiLang = 1, "Lever du jour, stores ouverts", "Sunrise, shutters open"), SEL(usiLang = 1, "Tombée de la nuit, stores fermés", "Nightfall, shutters close"));
END_IF
fbLog(xWrite := xWrite, wsText := wsNew, usiKind := usiKind, xOnlyAlarms := xOnlyAlarms, xOlder := xOlder, xNewer := xNewer, xToFile := xToFile);
xOlder := FALSE;
xNewer := FALSE;
FOR i := 1 TO 12 DO
    axHide[i] := NOT xHistory OR fbLog.axHideAlarm[i];
END_FOR
