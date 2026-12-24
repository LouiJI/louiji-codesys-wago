"""The five pages. python3 pages.py [name ...]: reads screens/<name>/pictures.json, writes screen.json."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
from screen import AMBER, BLUE, CARD, DIM, EDGE, GREEN, MUT, ORANGE, RED, TRACK, TXT, A, Page, T

SCREENS = os.path.join(HERE, "..", "..", "..", "screens")
S30 = .35355339


def at(cx, cy, s, x, y, z=0.):
    return cx + (y - x) * .70710678 * s, cy - (z * .8660254 - (x + y) * S30) * s


RX, RW = 1492, 404                      # right column
BY, BH = 884, 172                       # row of cards at the bottom
BW = (RW - 52) / 2


def grid(p, y, items, h=56, step=66):
    """Two columns of buttons in the right column."""
    for i, (f, *a) in enumerate(items):
        k = a.pop() if isinstance(a[-1], dict) else {}
        f(RX + 20 + (i % 2) * (BW + 12), y + (i // 2) * step, BW, h, *a, **k)


def airlock():
    p = Page(os.path.join(SCREENS, "vehicle-airlock"), "PRG_AirlockScene", "Visu_Airlock", "AirlockImages",
             ["FB_Barrier", "FB_BarrierAirlock", "FB_EventLog", "PRG_AirlockScene"], ["SysFile", "SysTimeRtc"])
    P = lambda *a: at(742, 506, 50., *a)
    p.pic("scene")
    for n, v in (("loopA", "xLoopA"), ("loopIn", "xLoopIn"), ("loopB", "xLoopB")):
        p.pic(n, "NOT " + v)
    for t in "AB":
        p.pic("badge" + t, "NOT xBadge" + t)
        p.pic("light%s_r" % t, "NOT xRed" + t)
        p.pic("light%s_g" % t, "xRed" + t)
        p.pic("beam%s_ok" % t, "xCut" + t)
        p.pic("beam%s_cut" % t, "NOT xCut" + t)
        p.pic("beacon%s_move" % t, "NOT xMoveLamp" + t)
        p.pic("beacon%s_fault" % t, "NOT xFaultLamp" + t)
    for t in "AB":
        p.pic("arm%s_00" % t, "xHideBehind" + t, "sArm" + t)
    p.pic("car_ab", "NOT xShow", "sCar", ["iCarX", "iCarY"], "Vehicle")
    for t in "AB":
        p.pic("arm%s_00" % t, "xHideFront" + t, "sArm" + t)
    p.pic("fogA", "NOT xShow")
    p.pic("fogB", "NOT xShow")
    for t, y in (("A", -6), ("B", 6)):
        a, b = P(3.9, y)
        p.chip(a - 112, b + 34, 176, t, "wsBar" + t, "xFaultLamp" + t, P(2.32, y, .85))
    p.header(T("Sas véhicules", "Vehicle airlock"), T("Deux barrières, une seule ouverte à la fois", "Two barriers, one open at a time"))
    p.card(RX, 12, RW, 372, T("SÉQUENCE", "SEQUENCE"))
    for i, t in enumerate((T("Repos", "Idle"), T("Entrée ouverte", "Entry open"), T("Fermeture entrée", "Entry closing"),
                           T("Contrôle avant sortie", "Check before exit"), T("Sortie ouverte", "Exit open"), T("Fermeture sortie", "Exit closing"))):
        y, on, off = 54 + i * 53, "NOT axRow[%d]" % i, "axRow[%d]" % i
        if i < 5:
            p.rect(RX + 36, y + 36, 2, 22, TRACK, toggle=["axDone[%d]" % i, BLUE, BLUE])
        p.rect(RX + 10, y, RW - 20, 44, A(0x1B3044), BLUE, 10, hide=on)
        p.circle(RX + 37, y + 22, 12, TRACK, toggle=["axDone[%d]" % i, A(0x1F6F96), A(0x1F6F96)])
        p.circle(RX + 37, y + 22, 12, BLUE, hide=on)
        p.text(RX + 25, y + 10, 24, 23, str(i), 9.5, MUT, "HCENTER", True, hide=off)
        p.text(RX + 25, y + 10, 24, 23, str(i), 9.5, A(0x07202E), "HCENTER", True, hide=on)
        p.text(RX + 62, y, 220, 43, t, 12, MUT, hide=off)
        p.text(RX + 62, y, 220, 43, t, 12, bold=True, hide=on)
        p.text(RX + 290, y, 90, 43, "%.1f s", 11.5, align="RIGHT", bold=True, textvar="rStepTime", hide=on)
    y = 400
    p.card(RX, y, RW, 250, T("COMMANDES", "COMMANDS"))
    x, w = RX + 20, RW - 40
    p.switch(x, y + 46, w, 54, T("Retenir la sortie", "Hold the exit"), "xHold", color=AMBER, size=12, right="Operator")
    p.tap(x, y + 112, w, 54, T("Ouverture d’urgence", "Emergency opening"), "xAsk", size=12, right="Operator", hide="NOT xAskOff")
    p.rect(x, y + 112, w, 54, A(0xC4343B), RED, 10, hide="NOT xAskOn")
    p.text(x, y + 112, w, 53, T("Confirmer : ouvrir les deux barrières", "Confirm: open both barriers"), 12, A(0xFFFFFF), "HCENTER", True, hide="NOT xAskOn")
    p.rect(x, y + 112, w, 54, click="%sxFire := TRUE;" % p.p, right="Operator", hide="NOT xAskOn")
    p.rect(x, y + 112, w, 54, A(0x54222A), RED, 10, hide="NOT xFire")
    p.text(x, y + 112, w, 53, T("Terminer l’ouverture d’urgence", "End the emergency opening"), 12, A(0xFFFFFF), "HCENTER", True, hide="NOT xFire")
    p.rect(x, y + 112, w, 54, click="%sxFire := FALSE;" % p.p, right="Operator", hide="NOT xFire")
    p.tap(x, y + 178, w, 54, T("Acquitter les défauts", "Acknowledge faults"), "xReset", size=12, right="Maintenance")
    y = 666
    p.card(RX, y, RW, 390, T("SIMULATEUR DE TRAFIC", "TRAFFIC SIMULATOR"))
    grid(p, y + 46, ((p.button, T("Véhicule côté A", "Vehicle, side A"), "@xCallA := TRUE;", "xCallA"), (p.button, T("Véhicule côté B", "Vehicle, side B"), "@xCallB := TRUE;", "xCallB"),
                     (p.switch, T("Trafic continu", "Continuous traffic"), "xAuto"), (p.tap, T("Obstacle 3 s", "Obstacle 3 s"), "xObstacle"),
                     (p.switch, T("Panne moteur A", "Motor A tripped"), "xTripA", dict(color=RED)), (p.switch, T("Lever B à la main", "Lift B by hand"), "xLiftB", dict(color=RED))), 72, 84)
    p.rect(x, y + 304, w, 66, A(0x0F1722), None, 10)
    p.circle(x + 24, y + 337, 8, RED, toggle=["xLock", GREEN, GREEN])
    p.text(x + 46, y + 310, 300, 28, T("Interverrouillage", "Interlock"), 12, bold=True)
    p.text(x + 46, y + 336, 310, 24, T("Au moins une barrière fermée", "At least one barrier closed"), 10, MUT, hide="NOT xLock")
    p.text(x + 46, y + 336, 310, 24, T("Les deux barrières sont levées", "Both barriers are up"), 10, RED, hide="xLock")
    for t, x in (("A", 24), ("B", 384)):
        p.card(x, BY, 344, BH, T("BARRIÈRE " + t, "BARRIER " + t))
        p.text(x + 20, BY + 38, 220, 34, "%s", 16, bold=True, textvar="wsBar" + t)
        p.text(x + 224, BY + 38, 100, 34, "%d %%", 16, align="RIGHT", bold=True, textvar="iPct" + t)
        p.bar(x + 20, BY + 80, 304, "iPx" + t)
        for k, (l, v, c) in enumerate(((T("Ouverte", "Open"), "fbAirlock.fb%s.xIsOpen" % t, GREEN), (T("Fermée", "Closed"), "fbAirlock.fb%s.xIsClosed" % t, GREEN), (T("Boucle occupée", "Loop occupied"), "xLoop" + t, BLUE),
                                       (T("Montée", "Up"), "fbAirlock.xUp" + t, BLUE), (T("Descente", "Down"), "fbAirlock.xDown" + t, BLUE), (T("Faisceau coupé", "Beam cut"), "xCut" + t, AMBER))):
            p.lamp(x + 20 + (0, 86, 180)[k % 3], BY + 94 + (k // 3) * 24, l, v, c)
        p.lamp(x + 20, BY + 142, T("Feu extérieur", "Outside light"), "fbAirlock.xGreen" + t, GREEN, RED)
        p.lamp(x + 200, BY + 142, T("Feu intérieur", "Inside light"), "fbAirlock.xGreenIn" + t, GREEN, RED)
    x = 744
    p.card(x, BY, 240, BH, T("PASSAGES", "PASSAGES"))
    p.text(x + 20, BY + 38, 90, 54, "%d", 28, bold=True, textvar="udiPass")
    p.text(x + 100, BY + 40, 120, 24, "A > B   %d", 10.5, MUT, "RIGHT", textvar="udiPassA")
    p.text(x + 100, BY + 64, 120, 24, "B > A   %d", 10.5, MUT, "RIGHT", textvar="udiPassB")
    p.value(x + 20, BY + 104, 200, T("Durée moyenne", "Mean time"), "%.1f s", "rPassMean")
    p.value(x + 20, BY + 130, 200, T("Obstacles", "Obstacles"), "%d", "udiObst")
    p.events(1000, BY, 476, BH)
    p.history()
    p.save()


def boilers():
    p = Page(os.path.join(SCREENS, "boiler-room"), "PRG_BoilerScene", "Visu_BoilerRoom", "BoilerImages", ["FB_BoilerRoom", "FB_EventLog", "PRG_BoilerScene"], ["SysFile", "SysTimeRtc"])
    P = lambda *a: at(662, 645, 80., *a)
    p.pic("scene")
    p.pic("snow", "NOT xSnow")
    p.pic("summer", "NOT xSummer")
    p.pic("cabinet", "NOT xBlink")
    p.pic("gas_ok", "xGasOff")
    p.pic("gas_off", "NOT xGasOff")
    p.pic("stop", "NOT xStopLamp")
    p.pic("cold_0", "NOT fbRoom.xPump", "sCold")
    for n in "12":
        p.pic("flame%s_0" % n, "NOT fbRoom.xBoiler" + n, "sFlame" + n)
        p.pic("hot%s_0" % n, "NOT xHeat" + n, "sHot" + n)
        p.pic("run" + n, "NOT fbRoom.xBoiler" + n)
        p.pic("fault" + n, "NOT xFault" + n)
    p.pic("hot_0", "NOT fbRoom.xPump", "sHot")
    p.pic("pump", "NOT fbRoom.xPump")
    # values where they are measured
    for (x, y, z), dx, dy, w, t, f, v in (((-3.0, 1.7, 2.45), 40, -150, 190, T("Départ", "Supply"), "%.1f °C", "rSupply"), ((-2.2, 3.4, .5), -190, 90, 190, T("Retour", "Return"), "%.1f °C", "rReturn"),
                                          ((1.42, -6.9, 1.2), -40, 210, 190, T("Extérieur", "Outside"), "%.1f °C", "rOutside")):
        a, b = P(x, y, z)
        p.rect(a - 1, min(b, b + dy), 2, abs(dy), A(0x6B7C92))
        p.rect(a + dx - 60, b + dy, w, 34, CARD, EDGE, 17)
        p.text(a + dx - 44, b + dy, 90, 33, t, 10, MUT)
        bad = {"rSupply": "xProbeSup", "rOutside": "xProbeOut"}.get(v)
        p.text(a + dx + 20, b + dy, w - 96, 33, f, 11.5, align="RIGHT", bold=True, textvar=v, hide=bad)
        if bad:                                                 # no value from a broken sensor
            p.text(a + dx + 20, b + dy, w - 96, 33, "– – –", 11.5, RED, "RIGHT", True, hide="NOT " + bad)
    for n, y in (("1", -3.6), ("2", -.7)):
        a, b = P(-2.0, y, 0)
        p.chip(a - 130, b + 60, 210, n, "ws" + n, "fbRoom.xLock" + n)
    p.header(T("Chaufferie", "Boiler room"), T("Deux chaudières en cascade, loi d’eau", "Two boilers in sequence, heating curve"))
    p.card(RX, 12, RW, 430, T("LOI D’EAU", "HEATING CURVE"))
    x = lambda o: 10 + (o + 15) * 8                             # -15..25 degC over 320 pixels
    y = lambda t: 160 - (t - 20) * 150 / 65                     # 20..85 degC over 150 pixels
    pts = [(x(o), y(min(80, max(30, 20 + 1.4 * (20 - o))))) for o in (-15, -10, 0, 12.8, 17)]
    grid_ = [([(x(o), 10), (x(o), 160)], 0x223044, 1) for o in range(-15, 26, 10)] + [([(10, y(t)), (330, y(t))], 0x223044, 1) for t in (20, 40, 60, 80)]
    p.draw("curve", RX + 50, 102, 340, 170, grid_ + [(pts, 0xFB923C, 3), ([pts[-1], (x(17), 160)], 0x5F6F85, 1)], (pts + [(x(17), 160), (10, 160)], 0xFB923C, .12))
    p.pic("curve")
    for o in range(-15, 26, 10):
        p.text(RX + 50 + x(o) - 25, 264, 50, 20, "%d°" % o, 9, DIM, "HCENTER")
    for t in (40, 60, 80):
        p.text(RX + 12, 102 + y(t) - 11, 38, 22, "%d°" % t, 9, DIM, "RIGHT")
    p.text(RX + 180, 42, RW - 200, 22, T("extérieur → départ", "outside → supply"), 9.5, DIM, "RIGHT")
    p.circle(RX + 60, 262, 7, ORANGE, A(0xFFFFFF), lw=2, move=["iDotX", "iDotY"], hide="NOT xRunCurve")
    p.value(RX + 20, 296, RW - 40, T("Consigne de départ", "Supply setpoint"), "%.1f °C", "fbRoom.rSetpoint", ORANGE, 12)
    p.value(RX + 20, 328, RW - 40, T("Température de départ", "Supply temperature"), "%s °C", "sSupply", size=12)
    p.bar(RX + 20, 366, RW - 40, "iPxSupply", ORANGE, 12)
    p.rect(RX + 19, 361, 3, 22, A(0xFFFFFF), move=["iPxSet", None])
    p.text(RX + 20, 392, RW - 40, 24, T("Trait blanc : consigne. Bande de 6 K autour", "White line: setpoint. Band of 6 K around it"), 9.5, DIM)
    y = 458
    p.card(RX, y, RW, 178, T("COMMANDES", "COMMANDS"))
    p.switch(RX + 20, y + 44, RW - 40, 52, T("Chauffage autorisé", "Heating on"), "xEnable", size=12, right="Operator")
    p.tap(RX + 20, y + 108, RW - 40, 52, T("Acquitter les défauts", "Acknowledge faults"), "xQuit", size=12, right="Maintenance")
    y = 652
    p.card(RX, y, RW, 404, T("SIMULATEUR", "SIMULATOR"))
    grid(p, y + 44, ((p.tap, T("Dehors − 2 °C", "Outside − 2 °C"), "xColder"), (p.tap, T("Dehors + 2 °C", "Outside + 2 °C"), "xWarmer"),
                     (p.switch, T("Panne brûleur 1", "Burner 1 fails"), "xFail1", dict(color=RED)), (p.switch, T("Panne brûleur 2", "Burner 2 fails"), "xFail2", dict(color=RED)),
                     (p.switch, T("Sonde extérieure", "Outside sensor"), "xProbeOut", dict(color=RED)), (p.switch, T("Sonde de départ", "Supply sensor"), "xProbeSup", dict(color=RED))), 72, 84)
    p.switch(RX + 20, y + 300, RW - 40, 72, T("Ouvrir la chaîne de sécurité", "Open the safety chain"), "xChainOpen", color=RED)
    for n, x in (("1", 24), ("2", 324)):
        p.card(x, BY, 284, BH, T("CHAUDIÈRE " + n, "BOILER " + n))
        p.text(x + 20, BY + 38, 244, 34, "%s", 15, bold=True, textvar="ws" + n)
        p.lamp(x + 20, BY + 78, T("Brûleur", "Burner"), "fbRoom.xBoiler" + n, ORANGE)
        p.lamp(x + 140, BY + 78, T("Verrouillée", "Locked"), "fbRoom.xLock" + n, RED)
        p.value(x + 20, BY + 108, 244, T("Marche", "Running"), "%.0f s", "rHours" + n)
        p.value(x + 20, BY + 134, 244, T("Démarrages", "Starts"), "%d", "udiStarts" + n)
    x = 624
    p.card(x, BY, 300, BH, T("CASCADE ET POMPE", "SEQUENCE AND PUMP"))
    p.text(x + 20, BY + 38, 260, 34, "%s", 13.5, bold=True, textvar="wsLead")
    p.value(x + 20, BY + 78, 260, T("Chaudières demandées", "Boilers wanted"), "%d", "fbRoom.usiStages")
    p.value(x + 20, BY + 104, 260, T("Part de la chaudière 1", "Share of boiler 1"), "%.0f %%", "rShare")
    p.value(x + 20, BY + 130, 260, T("Pompe", "Pump"), "%s", "wsPump")
    p.events(940, BY, 536, BH)
    p.history()
    p.save()


def air():
    p = Page(os.path.join(SCREENS, "air-handling"), "PRG_AirScene", "Visu_AirHandling", "AirImages", ["FB_AirHandling", "FB_EventLog", "PRG_AirScene"], ["SysFile", "SysTimeRtc"])
    P = lambda *a: at(712, 600, 88., *a)
    p.pic("scene")
    p.pic("damper_0", var="sDamper")
    p.pic("extract_0", var="sExtract")
    p.pic("wheel_0", var="sWheel")
    p.pic("supply_0", var="sSupply")
    p.pic("heat_1", "NOT xHeat", "sHeat")
    p.pic("cool_1", "NOT xCool", "sCool")
    p.pic("water_0", "NOT xWater", "sWater")
    for n, v in (("fresh", "sFresh"), ("room", "sRoom"), ("back", "sBack"), ("out", "sOutAir")):
        p.pic(n + "_0", "NOT xAir", v)
    for n, v in (("filter", "fbUnit.xFilterAlarm"), ("frost", "xFrostLamp"), ("fan_fault_s", "xFanLamp"), ("damper_fault", "xDampLamp"), ("pump", "xWater"), ("cabinet", "xBlink")):
        p.pic(n, "NOT " + v)
    for (x, y, z), dx, dy, w, t, f, v in (((.75, -5.2, .45), -60, 120, 210, T("Air neuf", "Outside air"), "%.1f °C", "rOutside"), ((.75, -.1, .45), -190, 150, 230, T("Après roue", "After wheel"), "%.1f °C", "rAfter"),
                                          ((.1, 7.0, .9), -70, 92, 210, T("Soufflage", "Supply"), "%.1f °C", "rSupply"), ((.1, 7.0, 3.0), -40, -110, 200, T("Reprise", "Extract"), "%.1f °C", "rExtract")):
        a, b = P(x, y, z)
        p.rect(a - 1, min(b, b + dy), 2, abs(dy), A(0x6B7C92))
        p.rect(a + dx, b + dy, w, 34, CARD, EDGE, 17)
        p.text(a + dx + 16, b + dy, 100, 33, t, 10, MUT)
        p.text(a + dx + 90, b + dy, w - 106, 33, f, 11.5, align="RIGHT", bold=True, textvar=v)
    p.header(T("Centrale de traitement d’air", "Air handling unit"), T("Froid, récupération et chaud en séquence", "Cooling, recovery and heating in sequence"))
    p.card(RX, 12, RW, 394, T("SÉQUENCE DE TEMPÉRATURE", "TEMPERATURE SEQUENCE"))
    for i, (t, v, px, c) in enumerate(((T("Batterie froide", "Cooling coil"), "fbUnit.rCooling", "iPxCool", BLUE), (T("Roue de récupération", "Recovery wheel"), "fbUnit.rRecovery", "iPxRec", GREEN),
                                       (T("Batterie chaude", "Heating coil"), "fbUnit.rHeating", "iPxHeat", ORANGE))):
        y = 52 + i * 57
        p.value(RX + 20, y, RW - 40, t, "%.0f %%", v, size=12)
        p.bar(RX + 20, y + 32, RW - 40, px, c, 12)
    p.text(RX + 20, 228, 200, 24, T("Soufflage et consigne", "Supply and setpoint"), 10.5, MUT, bold=True)
    p.rect(RX + 20, 282, RW - 40, 6, TRACK, None, 3)
    for k in range(-10, 41, 10):
        a = RX + 20 + (k + 15) * 6.6
        p.rect(a, 278, 1, 14, A(0x3A4A60))
        p.text(a - 25, 292, 50, 20, str(k), 9, DIM, "HCENTER")
    p.circle(RX + 20, 285, 6, A(0x7FA8D0), move=["iDotOut", None])
    p.rect(RX + 18, 272, 4, 26, A(0xFFFFFF), move=["iDotSet", None])
    p.circle(RX + 20, 285, 9, ORANGE, A(0xFFFFFF), lw=2, move=["iDotSup", None])
    p.tap(RX + 20, 334, 64, 52, "−", "xSetDown", size=16, right="Operator")
    p.text(RX + 90, 334, RW - 180, 51, "%.0f °C", 18, align="HCENTER", bold=True, textvar="rSet")
    p.tap(RX + RW - 84, 334, 64, 52, "+", "xSetUp", size=16, right="Operator")
    y = 422
    p.card(RX, y, RW, 178, T("COMMANDES", "COMMANDS"))
    p.switch(RX + 20, y + 44, RW - 40, 52, T("Ventilation autorisée", "Ventilation on"), "xEnable", size=12, right="Operator")
    p.tap(RX + 20, y + 108, RW - 40, 52, T("Acquitter les défauts", "Acknowledge faults"), "xQuit", size=12, right="Maintenance")
    y = 616
    p.card(RX, y, RW, 440, T("SIMULATEUR", "SIMULATOR"))
    grid(p, y + 44, ((p.tap, T("Dehors − 3 °C", "Outside − 3 °C"), "xColder"), (p.tap, T("Dehors + 3 °C", "Outside + 3 °C"), "xWarmer"),
                     (p.switch, T("Contact incendie", "Fire contact"), "xFire", dict(color=RED)), (p.switch, T("Antigel", "Frost thermostat"), "xFrost", dict(color=RED)),
                     (p.switch, T("Courroie cassée", "Broken belt"), "xBelt", dict(color=RED)), (p.switch, T("Registre bloqué", "Damper stuck"), "xStuck", dict(color=RED))), 82, 94)
    p.switch(RX + 20, y + 332, RW - 40, 82, T("Encrasser les filtres", "Dirty filters"), "xDirty", color=AMBER)
    x = 24
    p.card(x, BY, 344, BH, T("REGISTRES ET VENTILATEURS", "DAMPERS AND FANS"))
    p.value(x + 20, BY + 38, 304, T("Registres", "Dampers"), "%s", "wsDamper", size=12)
    p.bar(x + 20, BY + 68, 304, "iPxDamper")
    p.value(x + 20, BY + 90, 304, T("Ventilateurs", "Fans"), "%s", "wsFan", size=12)
    p.bar(x + 20, BY + 120, 304, "iPxSpin")
    p.lamp(x + 20, BY + 138, T("Retour marche", "Feedback"), "fbRuns.Q", GREEN)
    p.lamp(x + 180, BY + 138, T("Pompe chaud", "Heating pump"), "xWater", ORANGE)
    x = 384
    p.card(x, BY, 300, BH, T("RÉCUPÉRATION ET FILTRES", "RECOVERY AND FILTERS"))
    p.value(x + 20, BY + 42, 260, T("Roue", "Wheel"), "%s", "wsWheel", size=11.5)
    p.value(x + 20, BY + 74, 260, T("Gain sur l’air neuf", "Gain on outside air"), "%.1f K", "rSaved", size=11.5)
    p.value(x + 20, BY + 106, 260, T("Filtres", "Filters"), "%s", "wsFilter", size=11.5)
    p.lamp(x + 20, BY + 138, T("Antigel", "Frost"), "fbUnit.xFrostLock", RED, GREEN)
    p.lamp(x + 150, BY + 138, T("Incendie", "Fire"), "fbUnit.xFireLock", RED, GREEN)
    p.events(700, BY, 776, BH)
    p.history()
    p.save()


def floor():
    p = Page(os.path.join(SCREENS, "office-floor"), "PRG_FloorScene", "Visu_OfficeFloor", "FloorImages", ["FB_LightZone", "FB_Shutter", "FB_EventLog", "PRG_FloorScene"], ["SysFile", "SysTimeRtc"])
    P = lambda *a: at(700, 650, 80., *a)
    p.pic("scene")
    for z in "123":
        p.pic("sun%s_1" % z, "axNoSun[%s]" % z, "asSun[%s]" % z)
    for z in "123":
        p.pic("light%s_1" % z, "axLightOff[%s]" % z, "asLight[%s]" % z)
    for z in "123":
        p.pic("shutter%s_01" % z, "axNoShut[%s]" % z, "asShut[%s]" % z)
        p.pic("people" + z, "NOT axPeople[%s]" % z)
        p.pic("presence" + z, "NOT axPeople[%s]" % z)
    names = {"1": T("Réunion", "Meeting room"), "2": T("Plateau", "Open space"), "3": T("Bureau", "Office")}
    for z, (x, y) in {"1": (.9, -5.4), "2": (1.75, .3), "3": (.9, 5.2)}.items():
        a, b = P(x, y)
        p.rect(a - 95, b, 190, 46, CARD, EDGE, 14, toggle=["axChosen[%s]" % z, A(0x1B3044), BLUE])
        p.text(a - 80, b + 2, 110, 24, names[z], 10.5, bold=True)
        p.text(a - 80, b + 21, 110, 22, "%s", 8.5, MUT, textvar="awsZone[%s]" % z)
        p.text(a + 10, b + 2, 72, 42, "%d %%", 13, align="RIGHT", bold=True, textvar="aiLevel[%s]" % z)
        p.rect(a - 95, b, 190, 46, click="%susiZone := %s;" % (p.p, z))
    p.header(T("Étage de bureaux", "Office floor"), T("Éclairement constant et protection solaire par zone", "Constant light and sun protection by zone"))
    p.card(RX, 12, RW, 210, T("JOURNÉE SIMULÉE", "SIMULATED DAY"))
    p.text(RX + 200, 20, RW - 220, 40, "%s", 19, align="RIGHT", bold=True, textvar="sHour")
    import math
    arc = [(12 + 320 * k / 40, 100 - 78 * math.sin(math.pi * k / 40)) for k in range(41)]
    p.draw("arc", RX + 30, 72, 344, 112, [([(0, 100), (344, 100)], 0x3A4A60, 1), (arc, 0xFBBF24, 2)], (arc, 0xFBBF24, .10))
    p.pic("arc")
    p.circle(RX + 42, 172, 11, AMBER, A(0xFFE9B0), lw=2, move=["iSunX", "iSunY"], hide="NOT xSunUp")
    for a, t in ((26, "07 h"), (RW - 66, "20 h")):
        p.text(RX + a, 184, 50, 22, t, 9, DIM)
    y = 238
    p.card(RX, y, RW, 334, T("COMMANDES DE LA ZONE", "ZONE COMMANDS"))
    for i, z in enumerate("123"):
        p.button(RX + 20 + i * 124, y + 44, 116, 48, names[z], "@usiZone := %s;" % z, on="axChosen[%s]" % z, size=10.5)
    grid(p, y + 104, ((p.tap, T("Lumière +", "Light +"), "xBrighter", dict(right="Operator")), (p.tap, T("Lumière −", "Light −"), "xDarker", dict(right="Operator")),
                      (p.tap, T("Monter les stores", "Blinds up"), "xShutUp", dict(right="Operator")), (p.tap, T("Baisser les stores", "Blinds down"), "xShutDown", dict(right="Operator")),
                      (p.tap, T("Stores auto", "Auto blinds"), "xAutoShut", dict(right="Operator", on="xZoneAuto")), (p.tap, T("Tout éteindre", "All lights off"), "xAllOff", dict(right="Operator"))), 62, 72)
    y = 588
    p.card(RX, y, RW, 288, T("SIMULATEUR", "SIMULATOR"))
    for i, z in enumerate("123"):
        p.switch(RX + 20 + i * 124, y + 62, 116, 56, names[z], "axPeople[%s]" % z, color=GREEN, size=10.5)
    p.text(RX + 20, y + 36, 300, 24, T("Présence", "People"), 10, MUT)
    grid(p, y + 134, ((p.switch, T("Nuages", "Clouds"), "xClouds", dict(color=AMBER)), (p.switch, T("Figer l’heure", "Freeze the time"), "xFreeze", dict(color=AMBER))), 56, 66)
    p.tap(RX + 20, y + 206, RW - 40, 60, T("Avancer d’une heure", "One hour later"), "xLater")
    y = 892
    p.card(RX, y, RW, 164, T("ÉCLAIRAGE", "LIGHTING"))
    p.value(RX + 20, y + 42, RW - 40, T("Puissance", "Power"), "%.0f W", "rPower", size=12)
    p.value(RX + 20, y + 76, RW - 40, T("Énergie", "Energy"), "%.2f kWh", "rEnergy", size=12)
    p.value(RX + 20, y + 110, RW - 40, T("Gain, face à 7 h – 19 h allumé", "Saving, against lights on 7 – 19 h"), "%.0f %%", "rSaving", GREEN, 11)
    for i, z in enumerate("123"):
        x = 24 + i * 316
        p.card(x, BY, 300, BH, {k: v.upper() for k, v in names[z].items()})
        p.text(x + 150, BY + 10, 130, 26, "%s", 9.5, MUT, "RIGHT", textvar="awsZone[%s]" % z)
        p.value(x + 20, BY + 40, 260, T("Éclairage", "Light"), "%d %%", "aiLevel[%s]" % z)
        p.bar(x + 20, BY + 66, 260, "aiPxLevel[%s]" % z, AMBER, 6)
        p.value(x + 20, BY + 78, 260, T("Éclairement", "Illuminance"), "%d lux", "aiLux[%s]" % z)
        p.bar(x + 20, BY + 104, 260, "aiPxLux[%s]" % z, BLUE, 6)
        p.rect(x + 20 + 108, BY + 100, 2, 14, A(0xFFFFFF))
        p.value(x + 20, BY + 114, 260, T("Stores fermés", "Blinds closed"), "%d %%", "aiShut[%s]" % z)
        p.lamp(x + 20, BY + 140, T("Présence", "Presence"), "axPeople[%s]" % z, GREEN)
        p.lamp(x + 140, BY + 140, T("Prot. solaire", "Sun protection"), "axGlare[%s]" % z, AMBER)
    p.events(972, BY, 504, BH)
    p.history()
    p.save()


def supply():
    p = Page(os.path.join(SCREENS, "supply-air"), "PRG_SupplyScene", "Visu_SupplyAir", "SupplyImages",
             ["FB_RealGuard", "FB_SupplyAirUnit", "FB_EventLog", "PRG_SupplyScene"], ["SysFile", "SysTimeRtc", "WagoAppBuildingHVAC, * (WAGO)"])
    P = lambda *a: at(748, 632, 79., *a)
    p.pic("scene")
    p.pic("damper_0", var="sDamper")
    p.pic("fan_0", var="sFan")
    p.pic("heat_1", "NOT xHeat", "sHeat")
    p.pic("water_0", "NOT xWater", "sWater")
    for n, v in (("cold", "sCold"), ("warm", "sWarm"), ("blow", "sBlow")):
        p.pic(n + "_0", "NOT xAir", v)
    for n, v in (("filter", "fbUnit.xFilterAlarm"), ("frost", "xFrostLamp"), ("fan_fault", "xFanLamp"), ("damper_fault", "xDampLamp"), ("pump_fault", "xPumpLamp"),
                 ("pump", "xWater"), ("plc_run", "xBlink"), ("plc_fault", "fbUnit.xFault")):
        p.pic(n, "NOT " + v)
    for (x, y, z), dx, dy, w, t, f, v in (((-2.3, -6.0, 1.7), -190, -90, 200, T("Air neuf", "Outside air"), "%.1f °C", "rOutside"), ((-1.7, 4.4, 3.4), -30, -150, 210, T("Soufflage", "Supply"), "%s °C", "sSupply"),
                                          ((-1.05, -2.2, .1), -180, 50, 190, T("Vanne", "Valve"), "%.0f %%", "fbUnit.rValve")):
        a, b = P(x, y, z)
        p.rect(a - 1, min(b, b + dy), 2, abs(dy), A(0x6B7C92))
        p.rect(a + dx, b + dy, w, 34, CARD, EDGE, 17)
        p.text(a + dx + 16, b + dy, 100, 33, t, 10, MUT)
        p.text(a + dx + 90, b + dy, w - 106, 33, f, 11.5, align="RIGHT", bold=True, textvar=v)
    p.header(T("Soufflage d’atelier", "Workshop supply air"), T("Huit blocs de WagoAppBuildingHVAC", "Eight blocks of WagoAppBuildingHVAC"))
    p.card(RX, 12, RW, 376, T("BLOCS WAGO", "WAGO BLOCKS"))
    for i, n in enumerate(("FbStartStop", "Fb2PointDamper", "FbFilterMonitoring", "FbFan_1Level", "FbPIDController", "FbAntifreezeAir", "FbPump", "FbCollectiveMalfunction"), 1):
        y = 50 + (i - 1) * 41
        p.rect(RX + 10, y, RW - 20, 37, A(0x182332) if i % 2 else A(0x141E2B), None, 8)
        p.circle(RX + 28, y + 18, 6, TRACK, toggle=["axOn[%d]" % i, GREEN, GREEN])
        p.circle(RX + 28, y + 18, 6, RED, hide="axFine[%d]" % i)
        p.text(RX + 44, y, 210, 36, n, 11, bold=True)
        p.text(RX + 230, y, RW - 250, 36, "%s", 10.5, MUT, "RIGHT", True, textvar="awsBlock[%d]" % i)
    y = 404
    p.card(RX, y, RW, 236, T("COMMANDES", "COMMANDS"))
    p.text(RX + 20, y + 42, 130, 51, T("Consigne", "Setpoint"), 11, MUT)
    p.tap(RX + 150, y + 42, 56, 52, "−", "xSetDown", size=16, right="Operator")
    p.text(RX + 206, y + 42, RW - 282, 51, "%.0f °C", 17, align="HCENTER", bold=True, textvar="rSet")
    p.tap(RX + RW - 76, y + 42, 56, 52, "+", "xSetUp", size=16, right="Operator")
    p.switch(RX + 20, y + 106, RW - 40, 52, T("Ventilation autorisée", "Ventilation on"), "xEnable", size=12, right="Operator")
    p.tap(RX + 20, y + 170, RW - 40, 52, T("Acquitter les défauts", "Acknowledge faults"), "xQuit", size=12, right="Maintenance")
    y = 656
    p.card(RX, y, RW, 400, T("SIMULATEUR", "SIMULATOR"))
    grid(p, y + 42, ((p.tap, T("Dehors − 3 °C", "Outside − 3 °C"), "xColder"), (p.tap, T("Dehors + 3 °C", "Outside + 3 °C"), "xWarmer"),
                     (p.switch, T("Contact incendie", "Fire contact"), "xFire", dict(color=RED)), (p.switch, T("Antigel", "Frost thermostat"), "xFrost", dict(color=RED)),
                     (p.switch, T("Courroie cassée", "Broken belt"), "xBelt", dict(color=RED)), (p.switch, T("Registre bloqué", "Damper stuck"), "xStuck", dict(color=RED)),
                     (p.switch, T("Pompe en défaut", "Pump tripped"), "xPumpTrip", dict(color=RED)), (p.switch, T("Moteur en défaut", "Fan motor tripped"), "xFanTrip", dict(color=RED)),
                     (p.switch, T("Sonde : NaN", "Sensor: NaN"), "xNan", dict(color=AMBER)), (p.switch, T("Encrasser le filtre", "Dirty filter"), "xDirty", dict(color=AMBER))), 60, 69)
    x = 24
    p.card(x, BY, 300, BH, T("AIR", "AIR"))
    p.value(x + 20, BY + 38, 260, T("Registre", "Damper"), "%.0f %%", "rDamper", size=12)
    p.bar(x + 20, BY + 68, 260, "iPxDamper")
    p.value(x + 20, BY + 90, 260, T("Ventilateur", "Fan"), "%.0f %%", "rSpinPct", size=12)
    p.bar(x + 20, BY + 120, 260, "iPxSpin")
    p.lamp(x + 20, BY + 138, T("Débit d’air", "Air flow"), "xFlow", GREEN)
    p.lamp(x + 160, BY + 138, T("Incendie", "Fire"), "fbUnit.xFireLock", RED, GREEN)
    x = 340
    p.card(x, BY, 344, BH, T("BATTERIE CHAUDE", "HEATING COIL"))
    p.value(x + 20, BY + 38, 304, T("Régulateur", "Controller"), "%.0f %%", "fbUnit.rController", size=12)
    p.bar(x + 20, BY + 68, 304, "iPxCtl")
    p.value(x + 20, BY + 90, 304, T("Vanne", "Valve"), "%.0f %%", "fbUnit.rValve", size=12)
    p.bar(x + 20, BY + 120, 304, "iPxValve", ORANGE)
    p.lamp(x + 20, BY + 138, T("Pompe", "Pump"), "fbUnit.xPump", GREEN)
    p.lamp(x + 180, BY + 138, T("Antigel", "Frost"), "fbUnit.xFrostAlarm", RED, GREEN)
    p.events(700, BY, 776, BH)
    p.history()
    p.save()


ALL = {"supply-air": supply, "vehicle-airlock": airlock, "boiler-room": boilers, "air-handling": air, "office-floor": floor}
if __name__ == "__main__":
    for n in sys.argv[1:] or ALL:
        ALL[n]()
