(* Bench of the fifth set, written before any answer. It calls Q01 to Q10 itself: no other task may call them.
   Cycle 50 ms. Result after 165 s: aOk[1..10]. aWhy[n] keeps the first check that failed. *)
PROGRAM T_Bench5
VAR
    xInit : BOOL;
    tStart : TIME;
    rSec, rLast, rDt : REAL;
    n : UDINT;
    aBad : ARRAY[1..10] OF BOOL;
    aWhy : ARRAY[1..10] OF INT;
    aOk : ARRAY[1..10] OF BOOL;
    xEnd : BOOL;
    iK, iKLast, iAsked : INT;           // fan: speed seen
    rKSince, rOpen : REAL;
    iCount : INT;
    rAir : REAL := 5;                   // supply air model
    rOut : REAL;
    iDate : INT;
    aDate : ARRAY[0..6] OF DT := [DT#2026-07-04-00:01:00, DT#2026-07-05-23:58:00, DT#2026-07-06-00:01:00, DT#2026-07-03-23:58:00,
        DT#2028-02-26-12:00:00, DT#2026-07-14-10:00:00, DT#2028-02-29-12:00:00];
    aHol : ARRAY[0..6] OF BOOL := [FALSE, FALSE, FALSE, FALSE, FALSE, TRUE, FALSE];
    aWe : ARRAY[0..6] OF BOOL := [TRUE, TRUE, FALSE, FALSE, TRUE, TRUE, FALSE];
    i : INT;
END_VAR

IF NOT xInit THEN xInit := TRUE; tStart := TIME(); END_IF
rSec := TIME_TO_REAL(TIME() - tStart) / 1000;
rDt := rSec - rLast;
rLast := rSec;
n := n + 1;

(* 1 *)
IF rSec < 2 THEN
    Q01(dtStart := DT#2026-02-28-23:59:30, dtNow := DT#2026-03-01-00:00:15);
    IF rSec > 1 AND Q01.diSeconds <> 45 THEN Bad(1, 1); END_IF
ELSE
    Q01(dtStart := DT#2026-05-02-00:00:00, dtNow := DT#2026-05-01-00:00:00);
    IF rSec > 3 AND Q01.diSeconds <> -86400 THEN Bad(1, 2); END_IF
END_IF

(* 2 *)
IF rSec < 2 THEN
    Q02(rPercent := 50);
    IF rSec > 1 AND ABS(WORD_TO_REAL(Q02.wOut) - 16384) > 200 THEN Bad(2, 1); END_IF
ELSIF rSec < 4 THEN
    Q02(rPercent := 130);
    IF rSec > 3 AND (Q02.wOut < 32700 OR Q02.wOut > 32767) THEN Bad(2, 2); END_IF
ELSE
    Q02(rPercent := -20);
    IF rSec > 5 AND Q02.wOut <> 0 THEN Bad(2, 3); END_IF
END_IF

(* 3 *)
IF rSec < 2 THEN
    Q03(rOhm := 2000);
    IF rSec > 1 AND ABS(Q03.rTemp - 25) > 0.5 THEN Bad(3, 1); END_IF
ELSIF rSec < 4 THEN
    Q03(rOhm := 1630);
    IF rSec > 3 AND ABS(Q03.rTemp) > 2 THEN Bad(3, 2); END_IF
ELSE
    Q03(rOhm := 2417);
    IF rSec > 5 AND ABS(Q03.rTemp - 50) > 2 THEN Bad(3, 3); END_IF
END_IF

(* 4: up to 3, down to 1, up to 2, trip, acknowledge, stop *)
iAsked := 0;
IF rSec > 2 AND rSec < 25 THEN iAsked := 3;
ELSIF rSec >= 25 AND rSec < 45 THEN iAsked := 1;
ELSIF rSec >= 45 AND rSec < 90 THEN iAsked := 2;
END_IF
Q04(iSpeed := iAsked, xMotorOk := rSec < 65 OR rSec > 67, xAck := rSec > 72 AND rSec < 72.5);
iCount := BOOL_TO_INT(Q04.xK1) + BOOL_TO_INT(Q04.xK2) + BOOL_TO_INT(Q04.xK3);
IF iCount > 1 THEN Bad(4, 1); END_IF
iK := BOOL_TO_INT(Q04.xK1) + 2 * BOOL_TO_INT(Q04.xK2) + 3 * BOOL_TO_INT(Q04.xK3);
IF iK = 0 THEN rOpen := rOpen + rDt; END_IF
IF iK <> iKLast AND iK <> 0 THEN
    IF iK > iKLast + 1 AND iKLast >= 0 THEN Bad(4, 2); END_IF
    IF iK > iKLast AND iKLast > 0 AND rSec - rKSince < 2.9 THEN Bad(4, 3); END_IF
    IF iK < iKLast AND rOpen < 0.9 THEN Bad(4, 4); END_IF
    rKSince := rSec;
    iKLast := iK;
END_IF
IF iK <> 0 THEN rOpen := 0; ELSIF rOpen > 3 THEN iKLast := 0; END_IF
IF (rSec > 1 AND rSec < 2 AND iK <> 0) OR (rSec > 17.2 AND rSec < 24.9 AND iK <> 3) OR (rSec > 40.2 AND rSec < 44.9 AND iK <> 1)
    OR (rSec > 60.2 AND rSec < 64.9 AND iK <> 2) THEN Bad(4, 5); END_IF
IF rSec > 65.3 AND rSec < 71.9 AND (iK <> 0 OR NOT Q04.xFault) THEN Bad(4, 6); END_IF
IF rSec > 88 AND rSec < 89.9 AND (iK <> 2 OR Q04.xFault) THEN Bad(4, 7); END_IF
IF rSec > 93 AND iK <> 0 THEN Bad(4, 8); END_IF

(* 5: winter 5 degrees, then summer 30 degrees *)
rOut := SEL(rSec > 85, 5.0, 30.0);
Q05(rSet := 20.0, rSupply := rAir);
rAir := rAir + (rOut + LIMIT(0, Q05.rHeat, 100) * 0.25 + LIMIT(0, Q05.rRecovery, 100) * SEL(rSec > 85, 0.12, 0.0) - LIMIT(0, Q05.rCool, 100) * 0.15 - rAir) * rDt / 10;
IF Q05.rCool > 1 AND Q05.rHeat > 1 THEN Bad(5, 1); END_IF
IF (rSec > 76 AND rSec < 85) OR rSec > 160.5 THEN
    IF NOT (ABS(rAir - 20) < 1.5) THEN Bad(5, SEL(rSec > 85, 2, 3)); END_IF
END_IF
IF rSec > 76 AND rSec < 85 AND Q05.rRecovery < 95 THEN Bad(5, 4); END_IF
IF Q05.rCool < -0.1 OR Q05.rCool > 100.1 OR Q05.rHeat < -0.1 OR Q05.rHeat > 100.1 OR Q05.rRecovery < -0.1 OR Q05.rRecovery > 100.1 THEN Bad(5, 5); END_IF

(* 6 *)
iDate := MIN(REAL_TO_INT(rSec / 3 - 0.5), 6);
iDate := MAX(iDate, 0);
Q06(dtNow := aDate[iDate], xHoliday := aHol[iDate]);
IF rSec < 21 AND rSec - 3 * iDate > 2.0 AND rSec - 3 * iDate < 2.8 AND Q06.xWeekend <> aWe[iDate] THEN Bad(6, iDate + 1); END_IF

(* 7 *)
Q07(xRain := (rSec > 3 AND rSec < 6) OR (rSec > 8 AND rSec < 11), rOutside := SEL(rSec < 7, SEL((rSec > 15 AND rSec < 21) OR rSec > 24, -2.0, 6.0), 8.0));
IF rSec > 1 AND rSec < 7.9 AND Q07.xFrost THEN Bad(7, 1); END_IF
IF rSec > 9.5 AND rSec < 33 AND NOT Q07.xFrost THEN Bad(7, 2); END_IF
IF rSec > 36 AND Q07.xFrost THEN Bad(7, 3); END_IF

(* 8 *)
Q08(xReq := rSec > 2 AND rSec < 40, xOk1 := rSec < 25 OR rSec > 34, xOk2 := NOT (rSec > 8 AND rSec < 12) AND rSec < 30, udiMin1 := 6000,
    udiMin2 := SEL(rSec > 16, SEL(rSec > 14, 5000, 7300), 7500));
IF Q08.xPump1 AND Q08.xPump2 THEN Bad(8, 1); END_IF
IF rSec > 1 AND rSec < 2 AND (Q08.xPump1 OR Q08.xPump2) THEN Bad(8, 2); END_IF
IF rSec > 4.2 AND rSec < 7.9 AND NOT Q08.xPump2 THEN Bad(8, 3); END_IF
IF rSec > 10.2 AND rSec < 11.9 AND NOT Q08.xPump1 THEN Bad(8, 4); END_IF
IF rSec > 18.5 AND rSec < 24.9 AND NOT Q08.xPump1 THEN Bad(8, 5); END_IF
IF rSec > 27.2 AND rSec < 29.9 AND NOT Q08.xPump2 THEN Bad(8, 6); END_IF
IF rSec > 32.2 AND rSec < 33.9 AND (Q08.xPump1 OR Q08.xPump2 OR NOT Q08.xNoPump) THEN Bad(8, 7); END_IF
IF rSec > 36.5 AND rSec < 39.9 AND (NOT Q08.xPump1 OR Q08.xNoPump) THEN Bad(8, 8); END_IF
IF rSec > 42.5 AND (Q08.xPump1 OR Q08.xPump2) THEN Bad(8, 9); END_IF

(* 9 *)
Q09(rRaw := SEL(rSec < 20, SEL(rSec < 40, 24.0, 85.0), 22.0));
IF rSec > 15 AND rSec < 19.9 AND (ABS(Q09.rOut - 22) > 0.3 OR Q09.xFault) THEN Bad(9, 1); END_IF
IF rSec > 21.9 AND rSec < 22.1 AND (Q09.rOut < 45 OR Q09.rOut > 72) THEN Bad(9, 2); END_IF
IF rSec > 32 AND rSec < 39.9 AND (NOT Q09.xFault OR ABS(Q09.rOut - 20) > 0.1) THEN Bad(9, 3); END_IF
IF rSec > 56 AND (Q09.xFault OR ABS(Q09.rOut - 24) > 0.3) THEN Bad(9, 4); END_IF

(* 10 *)
Q10(xGo := (rSec > 4 AND rSec < 20) OR rSec > 24);
IF rSec > 0.5 AND rSec < 3.9 AND (ABS(Q10.rSet - 10) > 0.1 OR Q10.xBusy) THEN Bad(10, 1); END_IF
IF rSec > 7.9 AND rSec < 8.1 AND (ABS(Q10.rSet - 30) > 2.5 OR NOT Q10.xBusy) THEN Bad(10, 2); END_IF
IF rSec > 13 AND rSec < 19.9 AND (ABS(Q10.rSet - 50) > 0.1 OR Q10.xBusy) THEN Bad(10, 3); END_IF
IF rSec > 20.5 AND rSec < 23.9 AND ABS(Q10.rSet - 10) > 0.1 THEN Bad(10, 4); END_IF
IF rSec > 27.9 AND rSec < 28.1 AND ABS(Q10.rSet - 30) > 2.5 THEN Bad(10, 5); END_IF

IF rSec > 165 AND NOT xEnd THEN
    xEnd := TRUE;
    FOR i := 1 TO 10 DO aOk[i] := NOT aBad[i]; END_FOR
END_IF

(* Method Bad: keeps the first reason *)
METHOD Bad
VAR_INPUT
    iTest : INT;
    iWhy : INT;
END_VAR
IF rSec < 165 AND NOT aBad[iTest] THEN aBad[iTest] := TRUE; aWhy[iTest] := iWhy; END_IF
