// Workshop supply air screen: a simulated duct, the real FB_SupplyAirUnit with its eight blocks of the
// library WagoAppBuildingHVAC, and the values the drawing needs.
// Simulation only. On a real site keep parts 2 and 3 and replace part 1 by your inputs and outputs.
// Needs FB_SupplyAirUnit, FB_RealGuard and FB_EventLog. Times are short: a start takes about 4 s.
// Task: 50 ms or faster.

PROGRAM PRG_SupplyScene
VAR_INPUT
    // Operator, written by the screen
    xEnable : BOOL := TRUE;             // Ventilation wanted
    xQuit : BOOL;                       // Acknowledge
    xSetUp : BOOL;                      // Supply setpoint 1 K up
    xSetDown : BOOL;

    // Simulator, written by the screen
    xColder : BOOL;                     // Outside temperature 3 K down
    xWarmer : BOOL;
    xFire : BOOL;                       // Fire contact open
    xFrost : BOOL;                      // Frost thermostat open
    xBelt : BOOL;                       // Fan without air flow
    xStuck : BOOL;                      // Damper does not open
    xPumpTrip : BOOL;                   // Motor protections
    xFanTrip : BOOL;
    xNan : BOOL;                        // The sensor gives an invalid number
    xDirty : BOOL;                      // Filter dirty

    // History, written by the screen
    xHistory : BOOL;                    // History shown
    xOnlyAlarms : BOOL;
    xOlder : BOOL;
    xNewer : BOOL;
    xToFile : BOOL;                     // Also write each event to a CSV file
END_VAR
VAR
    usiLang : USINT := 0;               // Texts: 0 French, 1 English

    fbUnit : FB_SupplyAirUnit := (typDamper := (tMaxRuntime := T#5S), typFan := (tStartUpPeriod := T#3S, tPressureVariation := T#2S),
        typPump := (tOffDelay := T#5S, xPumpWinter := FALSE), typPid := (rKp := 4.0, rTn := 6.0), tFilter := T#2S);

    rOutside : REAL := 3.0;
    rSupply : REAL := 15.0;
    rSet : REAL := 20.0;
    rDamper : REAL;                     // 0..100 %
    fbRuns : TON;
    xFlow : BOOL;
    dwNan : DWORD := 16#7FC00000;       // The bits of a NaN
    prNan : POINTER TO REAL;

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
    axOld : ARRAY[1..8] OF BOOL;        // Last cycle: fire, frost, fan, damper, pump, filter, sensor, running
    rSpin : REAL;                       // Fan speed 0..1
    rTurn : REAL;                       // Fan picture

    // View
    sDamper : STRING(40);
    sFan : STRING(40);
    sHeat : STRING(40);
    sWater : STRING(40);
    sCold : STRING(40);
    sWarm : STRING(40);
    sBlow : STRING(40);
    sSupply : STRING(20);
    xAir : BOOL;
    xHeat : BOOL;
    xWater : BOOL;
    xFrostLamp : BOOL;
    xFanLamp : BOOL;
    xDampLamp : BOOL;
    xPumpLamp : BOOL;
    rSpinPct : REAL;
    iPxDamper : INT;
    iPxSpin : INT;
    iPxCtl : INT;
    iPxValve : INT;
    axOn : ARRAY[1..8] OF BOOL;         // The WAGO blocks: active, healthy, state
    axFine : ARRAY[1..8] OF BOOL;
    awsBlock : ARRAY[1..8] OF WSTRING(30);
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

// ---------------------------------------------------------------- 1. Duct simulator
IF xColder THEN
    rOutside := MAX(rOutside - 3, -15);
END_IF
IF xWarmer THEN
    rOutside := MIN(rOutside + 3, 30);
END_IF
xColder := FALSE;
xWarmer := FALSE;
IF fbUnit.xDamper AND NOT xStuck THEN
    rDamper := MIN(100, rDamper + 35 * rDt);
ELSIF NOT fbUnit.xDamper THEN
    rDamper := MAX(0, rDamper - 45 * rDt);
END_IF
fbRuns(IN := fbUnit.xFan AND NOT xBelt, PT := T#1S);
xFlow := fbRuns.Q;
IF fbUnit.xFan THEN
    rSupply := rSupply + (rOutside + SEL(fbUnit.xPump, 0.10, 0.40) * fbUnit.rValve - rSupply) * rDt / 2.5;
ELSE
    rSupply := rSupply + (17 - rSupply) * rDt / 20;
END_IF

// ---------------------------------------------------------------- 2. The unit and its WAGO blocks
IF xSetUp THEN
    rSet := MIN(rSet + 1, 26);
END_IF
IF xSetDown THEN
    rSet := MAX(rSet - 1, 14);
END_IF
xSetUp := FALSE;
xSetDown := FALSE;
prNan := ADR(dwNan);
fbUnit(xEnable := xEnable, xQuit := xQuit, xNoFire := NOT xFire, xNoFrost := NOT xFrost, xDamperOpen := rDamper >= 99,
    xAirFlow := xFlow, xFanOk := NOT xFanTrip, xPumpOk := NOT xPumpTrip, xFilterDirty := xDirty,
    rSupply := SEL(xNan, rSupply, prNan^), rOutside := rOutside, rSetpoint := rSet);
xQuit := FALSE;

// ---------------------------------------------------------------- 3. View
IF fbUnit.xFan THEN
    rSpin := MIN(1, rSpin + rDt / 1.5);
ELSE
    rSpin := MAX(0, rSpin - rDt / 3);
END_IF
rTurn := rTurn + rSpin * 11 * rDt;
IF rTurn >= 6 THEN
    rTurn := rTurn - 6;
END_IF
sDamper := CONCAT('SupplyImages.damper_', INT_TO_STRING(REAL_TO_INT(rDamper * 0.06)));
sFan := CONCAT('SupplyImages.fan_', INT_TO_STRING(LIMIT(0, TRUNC_INT(rTurn), 5)));
sHeat := CONCAT('SupplyImages.heat_', INT_TO_STRING(LIMIT(1, REAL_TO_INT(fbUnit.rValve / 25 + 0.4), 4)));
sWater := CONCAT('SupplyImages.water_', INT_TO_STRING(iFrame MOD 6));
sCold := CONCAT('SupplyImages.cold_', INT_TO_STRING(iFrame MOD 6));
sWarm := CONCAT('SupplyImages.warm_', INT_TO_STRING(iFrame MOD 6));
sBlow := CONCAT('SupplyImages.blow_', INT_TO_STRING(iFrame MOD 6));
IF fbUnit.xSensorFault THEN
    sSupply := '- - -';
ELSE
    sSupply := CONCAT(INT_TO_STRING(TRUNC_INT(rSupply)), CONCAT('.', INT_TO_STRING(TRUNC_INT(ABS(rSupply) * 10) MOD 10)));
END_IF
xAir := rSpin > 0.5;
xHeat := fbUnit.rValve > 3;
xWater := fbUnit.xPump;
xFrostLamp := fbUnit.xFrostAlarm AND (xBlink OR NOT xFrost);
xFanLamp := fbUnit.xFanFault AND (xBlink OR NOT (xBelt OR xFanTrip));
xDampLamp := fbUnit.xDamperFault AND (xBlink OR NOT xStuck);
xPumpLamp := fbUnit.xPumpFault AND (xBlink OR NOT xPumpTrip);
rSpinPct := rSpin * 100;
iPxDamper := REAL_TO_INT(rDamper * 2.59);
iPxSpin := REAL_TO_INT(rSpin * 259);
iPxCtl := REAL_TO_INT(fbUnit.rController * 3.03);
iPxValve := REAL_TO_INT(fbUnit.rValve * 3.03);

axOn[1] := fbUnit.xRelease;
axOn[2] := fbUnit.xDamper;
axOn[3] := TRUE;
axOn[4] := fbUnit.xFan;
axOn[5] := fbUnit.xFan;
axOn[6] := TRUE;
axOn[7] := fbUnit.xPump;
axOn[8] := TRUE;
axFine[1] := TRUE;
axFine[2] := NOT fbUnit.xDamperFault;
axFine[3] := NOT fbUnit.xFilterAlarm;
axFine[4] := NOT fbUnit.xFanFault;
axFine[5] := TRUE;
axFine[6] := NOT fbUnit.xFrostAlarm;
axFine[7] := NOT fbUnit.xPumpFault;
axFine[8] := NOT fbUnit.xFault;
awsBlock[1] := SEL(fbUnit.xRelease, SEL(xEnable, SEL(usiLang = 1, "ARRÊT", "OFF"), SEL(usiLang = 1, "BLOQUÉ", "LOCKED")), SEL(usiLang = 1, "LIBÉRÉ", "RELEASED"));
awsBlock[2] := SEL(fbUnit.xDamperFault, SEL(rDamper >= 99, SEL(rDamper <= 0, SEL(usiLang = 1, "EN COURSE", "MOVING"), SEL(usiLang = 1, "FERMÉ", "CLOSED")), SEL(usiLang = 1, "OUVERT", "OPEN")), SEL(usiLang = 1, "DÉFAUT", "FAULT"));
awsBlock[3] := SEL(fbUnit.xFilterAlarm, SEL(usiLang = 1, "PROPRE", "CLEAN"), SEL(usiLang = 1, "À REMPLACER", "REPLACE"));
awsBlock[4] := SEL(fbUnit.xFanFault, SEL(fbUnit.xFan, SEL(usiLang = 1, "ARRÊT", "OFF"), SEL(usiLang = 1, "EN MARCHE", "RUNNING")), SEL(usiLang = 1, "DÉFAUT", "FAULT"));
awsBlock[5] := STRING_TO_WSTRING(CONCAT(INT_TO_STRING(REAL_TO_INT(fbUnit.rController)), ' %'));
awsBlock[6] := SEL(fbUnit.xFrostAlarm, SEL(usiLang = 1, "SURVEILLE", "WATCHING"), SEL(usiLang = 1, "ANTIGEL", "FROST"));
awsBlock[7] := SEL(fbUnit.xPumpFault, SEL(fbUnit.xPump, SEL(usiLang = 1, "ARRÊT", "OFF"), SEL(usiLang = 1, "EN MARCHE", "RUNNING")), SEL(usiLang = 1, "DÉFAUT", "FAULT"));
awsBlock[8] := SEL(fbUnit.xFault, SEL(usiLang = 1, "RAS", "NO FAULT"), SEL(usiLang = 1, "DÉFAUT", "FAULT"));

xAlarm := fbUnit.xFault;
xWarn := NOT xAlarm AND (fbUnit.xFilterAlarm OR fbUnit.xSensorFault);
xRun := NOT xAlarm AND NOT xWarn AND fbUnit.xRelease;
IF fbUnit.xFireLock THEN
    wsState := SEL(usiLang = 1, "Arrêt incendie", "Fire stop");
    wsHint := SEL(usiLang = 1, "Ventilateur coupé, registre fermé", "Fan off, damper closed");
ELSIF fbUnit.xFrostAlarm THEN
    wsState := SEL(usiLang = 1, "Antigel déclenché", "Frost thermostat tripped");
    wsHint := SEL(xFrost, SEL(usiLang = 1, "Le danger est passé : acquitter", "The danger is over: acknowledge"), SEL(usiLang = 1, "Ventilateur coupé, vanne à 100 %, pompe en marche", "Fan off, valve at 100 %, pump running"));
ELSIF fbUnit.xDamperFault THEN
    wsState := SEL(usiLang = 1, "Registre bloqué", "Damper stuck");
    wsHint := SEL(usiLang = 1, "Pas de fin de course : le ventilateur ne démarre pas", "No limit switch: the fan does not start");
ELSIF fbUnit.xFanFault THEN
    wsState := SEL(usiLang = 1, "Défaut ventilateur", "Fan fault");
    wsHint := SEL(usiLang = 1, "Pas de débit d’air ou moteur déclenché", "No air flow or motor tripped");
ELSIF fbUnit.xPumpFault THEN
    wsState := SEL(usiLang = 1, "Défaut pompe", "Pump fault");
    wsHint := SEL(usiLang = 1, "La batterie peut geler : centrale arrêtée", "The coil could freeze: unit stopped");
ELSIF fbUnit.xSensorFault THEN
    wsState := SEL(usiLang = 1, "Mesure invalide", "Invalid measurement");
    wsHint := SEL(usiLang = 1, "FB_RealGuard protège le régulateur du NaN", "FB_RealGuard keeps the NaN away from the controller");
ELSIF fbUnit.xFilterAlarm THEN
    wsState := SEL(usiLang = 1, "Filtre encrassé", "Filter dirty");
    wsHint := SEL(usiLang = 1, "La centrale continue, prévoir le remplacement", "The unit goes on, plan the replacement");
ELSIF fbUnit.xFault THEN
    wsState := SEL(usiLang = 1, "Défaut mémorisé", "Fault latched");
    wsHint := SEL(usiLang = 1, "Acquitter pour repartir", "Acknowledge to start again");
ELSIF NOT fbUnit.xRelease THEN
    wsState := SEL(usiLang = 1, "Centrale arrêtée", "Unit off");
    wsHint := SEL(fbUnit.xPump, SEL(usiLang = 1, "Registre fermé", "Damper closed"), SEL(usiLang = 1, "La pompe tourne encore quelques secondes", "The pump runs on for a few seconds"));
ELSIF NOT fbUnit.xFan THEN
    wsState := SEL(usiLang = 1, "Ouverture du registre", "Damper opening");
    wsHint := SEL(usiLang = 1, "Le ventilateur attend le fin de course", "The fan waits for the limit switch");
ELSE
    wsState := SEL(usiLang = 1, "En marche", "Running");
    wsHint := SEL(xHeat, SEL(usiLang = 1, "Air neuf sans chauffage", "Outside air, no heating"), SEL(usiLang = 1, "La batterie tient la température de soufflage", "The coil holds the supply temperature"));
END_IF

xWrite := TRUE;
usiKind := 0;
IF fbUnit.xFireLock <> axOld[1] THEN
    axOld[1] := fbUnit.xFireLock;
    wsNew := SEL(axOld[1], SEL(usiLang = 1, "Incendie acquitté", "Fire stop acknowledged"), SEL(usiLang = 1, "Alarme : contact incendie", "Alarm: fire contact"));
    usiKind := SEL(axOld[1], 0, 2);
ELSIF fbUnit.xFrostAlarm <> axOld[2] THEN
    axOld[2] := fbUnit.xFrostAlarm;
    wsNew := SEL(axOld[2], SEL(usiLang = 1, "Antigel acquitté", "Frost acknowledged"), SEL(usiLang = 1, "Alarme : antigel", "Alarm: frost thermostat"));
    usiKind := SEL(axOld[2], 0, 2);
ELSIF fbUnit.xFanFault <> axOld[3] THEN
    axOld[3] := fbUnit.xFanFault;
    wsNew := SEL(axOld[3], SEL(usiLang = 1, "Défaut ventilateur acquitté", "Fan fault acknowledged"), SEL(usiLang = 1, "Alarme : ventilateur", "Alarm: fan"));
    usiKind := SEL(axOld[3], 0, 2);
ELSIF fbUnit.xDamperFault <> axOld[4] THEN
    axOld[4] := fbUnit.xDamperFault;
    wsNew := SEL(axOld[4], SEL(usiLang = 1, "Défaut registre acquitté", "Damper fault acknowledged"), SEL(usiLang = 1, "Alarme : registre bloqué", "Alarm: damper stuck"));
    usiKind := SEL(axOld[4], 0, 2);
ELSIF fbUnit.xPumpFault <> axOld[5] THEN
    axOld[5] := fbUnit.xPumpFault;
    wsNew := SEL(axOld[5], SEL(usiLang = 1, "Défaut pompe acquitté", "Pump fault acknowledged"), SEL(usiLang = 1, "Alarme : pompe", "Alarm: pump"));
    usiKind := SEL(axOld[5], 0, 2);
ELSIF fbUnit.xFilterAlarm <> axOld[6] THEN
    axOld[6] := fbUnit.xFilterAlarm;
    wsNew := SEL(axOld[6], SEL(usiLang = 1, "Filtre remplacé", "Filter replaced"), SEL(usiLang = 1, "Filtre encrassé", "Filter dirty"));
    usiKind := SEL(axOld[6], 0, 1);
ELSIF fbUnit.xSensorFault <> axOld[7] THEN
    axOld[7] := fbUnit.xSensorFault;
    wsNew := SEL(axOld[7], SEL(usiLang = 1, "Mesure rétablie", "Measurement back"), SEL(usiLang = 1, "Mesure de soufflage invalide", "Supply measurement invalid"));
    usiKind := SEL(axOld[7], 0, 1);
ELSIF fbUnit.xFan <> axOld[8] THEN
    axOld[8] := fbUnit.xFan;
    wsNew := SEL(axOld[8], SEL(usiLang = 1, "Ventilateur arrêté", "Fan stopped"), SEL(usiLang = 1, "Ventilateur en marche", "Fan running"));
ELSE
    xWrite := FALSE;
END_IF
fbLog(xWrite := xWrite, wsText := wsNew, usiKind := usiKind, xOnlyAlarms := xOnlyAlarms, xOlder := xOlder, xNewer := xNewer, xToFile := xToFile);
xOlder := FALSE;
xNewer := FALSE;
FOR i := 1 TO 12 DO
    axHide[i] := NOT xHistory OR fbLog.axHideAlarm[i];
END_FOR
