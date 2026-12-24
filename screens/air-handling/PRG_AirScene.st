// Air handling screen: a simulated duct, the real FB_AirHandling, and the values the drawing needs.
// Simulation only. On a real site keep parts 2 and 3 and replace part 1 by your inputs and outputs.
// Needs FB_AirHandling and FB_EventLog. Times are short: a start takes about 6 s.
// Task: 50 ms or faster.

PROGRAM PRG_AirScene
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
    xBelt : BOOL;                       // Supply fan without feedback
    xStuck : BOOL;                      // Damper does not open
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

    fbUnit : FB_AirHandling := (tDamper := T#8S, tFanProof := T#4S, tRunOn := T#5S, tTn := T#12S);

    rOutside : REAL := 3.0;
    rExtract : REAL := 22.0;
    rAfter : REAL := 15.0;              // Behind the recovery wheel
    rSupply : REAL := 15.0;
    rSet : REAL := 20.0;
    rDamper : REAL;                     // 0..100 %
    fbRuns : TON;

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
    usiStateOld : USINT;
    xFireOld, xFrostOld, xFanOld, xDampOld, xFiltOld : BOOL;
    rSpin : REAL;                       // Fan speed 0..1
    rTurn : REAL;                       // Fan picture
    rWheel : REAL;                      // Wheel picture

    // View
    sDamper : STRING(40);
    sSupply : STRING(40);
    sExtract : STRING(40);
    sWheel : STRING(40);
    sHeat : STRING(40);
    sCool : STRING(40);
    sFresh : STRING(40);
    sRoom : STRING(40);
    sBack : STRING(40);
    sOutAir : STRING(40);
    sWater : STRING(40);
    xAir : BOOL;
    xHeat : BOOL;
    xCool : BOOL;
    xWater : BOOL;
    xFrostLamp : BOOL;
    xFanLamp : BOOL;
    xDampLamp : BOOL;
    iPxCool : INT;
    iPxRec : INT;
    iPxHeat : INT;
    iPxDamper : INT;
    iPxSpin : INT;
    iDotSup : INT;                      // Marks on the temperature scale
    iDotSet : INT;
    iDotOut : INT;
    wsFan : WSTRING(30);
    wsDamper : WSTRING(30);
    wsWheel : WSTRING(30);
    wsFilter : WSTRING(30);
    rSaved : REAL;                      // Heat recovered, K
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
    rOutside := MIN(rOutside + 3, 36);
END_IF
xColder := FALSE;
xWarmer := FALSE;
IF fbUnit.xDamper AND NOT xStuck THEN
    rDamper := MIN(100, rDamper + 30 * rDt);
ELSIF NOT fbUnit.xDamper THEN
    rDamper := MAX(0, rDamper - 40 * rDt);
END_IF
fbRuns(IN := fbUnit.xSupplyFan, PT := T#1S500MS);
rAfter := rAfter + (rOutside + fbUnit.rRecovery / 100 * 0.75 * (rExtract - rOutside) - rAfter) * rDt / 1.5;
IF fbUnit.xSupplyFan THEN
    rSupply := rSupply + (rAfter + fbUnit.rHeating * 0.28 - fbUnit.rCooling * 0.16 - rSupply) * rDt / 2.5;
ELSE
    rSupply := rSupply + (18 + fbUnit.rHeating * 0.10 - rSupply) * rDt / 20;
END_IF

// ---------------------------------------------------------------- 2. The air handling unit
IF xSetUp THEN
    rSet := MIN(rSet + 1, 26);
END_IF
IF xSetDown THEN
    rSet := MAX(rSet - 1, 14);
END_IF
xSetUp := FALSE;
xSetDown := FALSE;
fbUnit(xEnable := xEnable, xQuit := xQuit, xNoFire := NOT xFire, xNoFrost := NOT xFrost, xDamperOpen := rDamper >= 99,
    xSupplyFanRuns := fbRuns.Q AND NOT xBelt, xExtractFanRuns := fbRuns.Q, xFilterDirty := xDirty,
    rSupply := rSupply, rExtract := rExtract, rOutside := rOutside, rSetpoint := rSet);
xQuit := FALSE;

// ---------------------------------------------------------------- 3. View
IF fbUnit.xSupplyFan THEN
    rSpin := MIN(1, rSpin + rDt / 1.5);
ELSE
    rSpin := MAX(0, rSpin - rDt / 3);
END_IF
rTurn := rTurn + rSpin * 11 * rDt;
IF rTurn >= 6 THEN
    rTurn := rTurn - 6;
END_IF
IF fbUnit.xSupplyFan THEN
    rWheel := rWheel + fbUnit.rRecovery / 100 * 7 * rDt;
    IF rWheel >= 6 THEN
        rWheel := rWheel - 6;
    END_IF
END_IF
sDamper := CONCAT('AirImages.damper_', INT_TO_STRING(REAL_TO_INT(rDamper * 0.06)));
sSupply := CONCAT('AirImages.supply_', INT_TO_STRING(LIMIT(0, TRUNC_INT(rTurn), 5)));
sExtract := CONCAT('AirImages.extract_', INT_TO_STRING(LIMIT(0, TRUNC_INT(rTurn), 5)));
sWheel := CONCAT('AirImages.wheel_', INT_TO_STRING(LIMIT(0, TRUNC_INT(rWheel), 5)));
sHeat := CONCAT('AirImages.heat_', INT_TO_STRING(LIMIT(1, REAL_TO_INT(fbUnit.rHeating / 25 + 0.4), 4)));
sCool := CONCAT('AirImages.cool_', INT_TO_STRING(LIMIT(1, REAL_TO_INT(fbUnit.rCooling / 25 + 0.4), 4)));
sFresh := CONCAT('AirImages.fresh_', INT_TO_STRING(iFrame MOD 6));
sRoom := CONCAT('AirImages.room_', INT_TO_STRING(iFrame MOD 6));
sBack := CONCAT('AirImages.back_', INT_TO_STRING(iFrame MOD 6));
sOutAir := CONCAT('AirImages.out_', INT_TO_STRING(iFrame MOD 6));
sWater := CONCAT('AirImages.water_', INT_TO_STRING(iFrame MOD 6));
xAir := rSpin > 0.5;
xHeat := fbUnit.rHeating > 3;
xCool := fbUnit.rCooling > 3;
xWater := fbUnit.xHeatingPump;
xFrostLamp := fbUnit.xFrostLock AND (xBlink OR NOT xFrost);
xFanLamp := fbUnit.xFanFault AND (xBlink OR NOT xBelt);
xDampLamp := fbUnit.xDamperFault AND (xBlink OR NOT xStuck);
iPxCool := REAL_TO_INT(fbUnit.rCooling * 3.63);
iPxRec := REAL_TO_INT(fbUnit.rRecovery * 3.63);
iPxHeat := REAL_TO_INT(fbUnit.rHeating * 3.63);
iPxDamper := REAL_TO_INT(rDamper * 3.03);
iPxSpin := REAL_TO_INT(rSpin * 303);
iDotSup := REAL_TO_INT((LIMIT(-15, rSupply, 40) + 15) * 6.6);
iDotSet := REAL_TO_INT((rSet + 15) * 6.6);
iDotOut := REAL_TO_INT((rOutside + 15) * 6.6);
rSaved := SEL(fbUnit.xSupplyFan, 0, rAfter - rOutside);
wsFan := SEL(fbUnit.xFanFault, SEL(fbUnit.xSupplyFan, SEL(rSpin > 0, SEL(usiLang = 1, "ARRÊT", "OFF"), SEL(usiLang = 1, "RALENTIT", "SLOWS DOWN")), SEL(usiLang = 1, "EN MARCHE", "RUNNING")), SEL(usiLang = 1, "DÉFAUT", "FAULT"));
wsDamper := SEL(fbUnit.xDamperFault, SEL(rDamper >= 99, SEL(rDamper <= 0, SEL(usiLang = 1, "EN COURSE", "MOVING"), SEL(usiLang = 1, "FERMÉ", "CLOSED")), SEL(usiLang = 1, "OUVERT", "OPEN")), SEL(usiLang = 1, "BLOQUÉ", "STUCK"));
wsWheel := SEL(fbUnit.rRecovery > 0 AND fbUnit.xSupplyFan, SEL(usiLang = 1, "À L’ARRÊT", "STOPPED"), SEL(usiLang = 1, "RÉCUPÈRE", "RECOVERS"));
wsFilter := SEL(fbUnit.xFilterAlarm, SEL(usiLang = 1, "PROPRES", "CLEAN"), SEL(usiLang = 1, "ENCRASSÉS", "DIRTY"));

xAlarm := fbUnit.usiState = 9 OR fbUnit.xSupplyFault;
xWarn := NOT xAlarm AND fbUnit.xFilterAlarm;
xRun := NOT xAlarm AND NOT xWarn AND fbUnit.usiState <> 0;
IF fbUnit.xFireLock THEN
    wsState := SEL(usiLang = 1, "Arrêt incendie", "Fire stop");
    wsHint := SEL(usiLang = 1, "Ventilateurs coupés, registres fermés", "Fans off, dampers closed");
ELSIF fbUnit.xFrostLock THEN
    wsState := SEL(usiLang = 1, "Antigel déclenché", "Frost thermostat tripped");
    wsHint := SEL(usiLang = 1, "Ventilateurs coupés, batterie chaude ouverte à 100 %", "Fans off, heating coil open at 100 %");
ELSIF fbUnit.xDamperFault THEN
    wsState := SEL(usiLang = 1, "Registre bloqué", "Damper stuck");
    wsHint := SEL(usiLang = 1, "Pas de fin de course, démarrage abandonné", "No limit switch, start given up");
ELSIF fbUnit.xFanFault THEN
    wsState := SEL(usiLang = 1, "Défaut ventilateur", "Fan fault");
    wsHint := SEL(usiLang = 1, "Pas de retour de marche : courroie ou pressostat", "No running feedback: belt or pressure switch");
ELSIF xWarn THEN
    wsState := SEL(usiLang = 1, "Filtres encrassés", "Filters dirty");
    wsHint := SEL(usiLang = 1, "La centrale continue, prévoir le remplacement", "The unit goes on, plan the replacement");
ELSE
    CASE fbUnit.usiState OF
        0:  wsState := SEL(usiLang = 1, "Centrale arrêtée", "Unit off");
            wsHint := SEL(usiLang = 1, "Registres fermés", "Dampers closed");
        1:  wsState := SEL(usiLang = 1, "Ouverture des registres", "Dampers opening");
            wsHint := SEL(usiLang = 1, "Les ventilateurs attendent le fin de course", "The fans wait for the limit switch");
        2:  wsState := SEL(usiLang = 1, "En marche", "Running");
            IF xCool THEN
                wsHint := SEL(usiLang = 1, "Refroidissement", "Cooling");
            ELSIF xHeat THEN
                wsHint := SEL(usiLang = 1, "Récupération à fond, la batterie chaude complète", "Full recovery, the heating coil adds the rest");
            ELSIF fbUnit.rRecovery > 1 THEN
                wsHint := SEL(usiLang = 1, "La récupération suffit", "The recovery is enough");
            ELSE
                wsHint := SEL(usiLang = 1, "Air neuf seul", "Fresh air only");
            END_IF
        3:  wsState := SEL(usiLang = 1, "Post-ventilation", "Run-on");
            wsHint := SEL(usiLang = 1, "Les batteries refroidissent avant l’arrêt", "The coils cool down before the stop");
    END_CASE
END_IF

xWrite := TRUE;
usiKind := 0;
IF fbUnit.xFireLock <> xFireOld THEN
    xFireOld := fbUnit.xFireLock;
    wsNew := SEL(xFireOld, SEL(usiLang = 1, "Incendie acquitté", "Fire stop acknowledged"), SEL(usiLang = 1, "Alarme : contact incendie", "Alarm: fire contact"));
    usiKind := SEL(xFireOld, 0, 2);
ELSIF fbUnit.xFrostLock <> xFrostOld THEN
    xFrostOld := fbUnit.xFrostLock;
    wsNew := SEL(xFrostOld, SEL(usiLang = 1, "Antigel acquitté", "Frost acknowledged"), SEL(usiLang = 1, "Alarme : antigel", "Alarm: frost thermostat"));
    usiKind := SEL(xFrostOld, 0, 2);
ELSIF fbUnit.xFanFault <> xFanOld THEN
    xFanOld := fbUnit.xFanFault;
    wsNew := SEL(xFanOld, SEL(usiLang = 1, "Défaut ventilateur acquitté", "Fan fault acknowledged"), SEL(usiLang = 1, "Alarme : ventilateur sans retour", "Alarm: fan without feedback"));
    usiKind := SEL(xFanOld, 0, 2);
ELSIF fbUnit.xDamperFault <> xDampOld THEN
    xDampOld := fbUnit.xDamperFault;
    wsNew := SEL(xDampOld, SEL(usiLang = 1, "Défaut registre acquitté", "Damper fault acknowledged"), SEL(usiLang = 1, "Alarme : registre bloqué", "Alarm: damper stuck"));
    usiKind := SEL(xDampOld, 0, 2);
ELSIF fbUnit.xFilterAlarm <> xFiltOld THEN
    xFiltOld := fbUnit.xFilterAlarm;
    wsNew := SEL(xFiltOld, SEL(usiLang = 1, "Filtres remplacés", "Filters replaced"), SEL(usiLang = 1, "Filtres encrassés", "Filters dirty"));
    usiKind := SEL(xFiltOld, 0, 1);
ELSIF fbUnit.usiState <> usiStateOld THEN
    usiStateOld := fbUnit.usiState;
    CASE usiStateOld OF
        0: wsNew := SEL(usiLang = 1, "Centrale arrêtée", "Unit off");
        1: wsNew := SEL(usiLang = 1, "Ouverture des registres", "Dampers opening");
        2: wsNew := SEL(usiLang = 1, "Ventilateurs en marche", "Fans running");
        3: wsNew := SEL(usiLang = 1, "Post-ventilation", "Run-on");
    ELSE
        xWrite := FALSE;
    END_CASE
ELSE
    xWrite := FALSE;
END_IF
fbLog(xWrite := xWrite, wsText := wsNew, usiKind := usiKind, xOnlyAlarms := xOnlyAlarms, xOlder := xOlder, xNewer := xNewer, xToFile := xToFile);
xOlder := FALSE;
xNewer := FALSE;
FOR i := 1 TO 12 DO
    axHide[i] := NOT xHistory OR fbLog.axHideAlarm[i];
END_FOR
