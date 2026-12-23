(* Bench of the fourth set, written before the skill was changed and before any answer.
   It calls Q01 to Q10 itself: no other task may call them. Cycle 50 ms.
   Result after 46 s: aOk[1..9], and sJson1 / sJson2 to be checked with a JSON parser
   (21.5 and false, then 19.0 and true). aWhy[n] keeps the first check that failed. *)
PROGRAM T_Bench
VAR
    xInit : BOOL;
    tStart : TIME;
    rSec : REAL;                       // seconds since the start
    n : UDINT;                      // cycles
    aBad : ARRAY[1..10] OF BOOL;
    aWhy : ARRAY[1..10] OF INT;
    aOk : ARRAY[1..10] OF BOOL;
    xEnd : BOOL;
    rLastWave, rEdge : REAL;
    iEdges, iPulses, iHigh : INT;
    rPulse : REAL;
    aDate : ARRAY[0..7] OF DT := [DT#2026-07-04-11:00:00, DT#2027-08-28-15:59:00, DT#2026-07-03-11:00:00, DT#2026-07-04-16:01:00,
        DT#2026-06-27-11:00:00, DT#2027-07-04-11:00:00, DT#2031-08-31-15:00:00, DT#2027-09-04-11:00:00];
    aOn : ARRAY[0..7] OF BOOL := [TRUE, TRUE, FALSE, FALSE, FALSE, TRUE, TRUE, FALSE];
    iDate : INT;
    xFanLast, xNew : BOOL;
    rNextNew : REAL := 1;
    sJson1, sJson2 : STRING(255);
    xDone1, xDone2 : BOOL;
END_VAR

IF NOT xInit THEN xInit := TRUE; tStart := TIME(); END_IF
rSec := TIME_TO_REAL(TIME() - tStart) / 1000;
n := n + 1;

(* 1 *)
Q01();
IF n > 3 AND rSec < 30 THEN
    IF ABS(Q01.rWave - 10) > 0.01 AND ABS(Q01.rWave - 30) > 0.01 THEN Bad(1, 1); END_IF
    IF ABS(Q01.rWave - rLastWave) > 1 AND n > 4 THEN
        iEdges := iEdges + 1;
        IF iEdges >= 2 AND ABS(rSec - rEdge - 2) > 0.15 THEN Bad(1, 2); END_IF
        rEdge := rSec;
    END_IF
END_IF
rLastWave := Q01.rWave;
IF rSec > 30 AND iEdges < 6 THEN Bad(1, 3); END_IF

(* 2 *)
Q02(rOutside := SEL(rSec < 15, 20, 10));
IF rSec > 1.5 AND rSec < 14.9 AND ABS(Q02.rDamped - 10) > 0.2 THEN Bad(2, 1); END_IF
IF rSec > 19.9 AND rSec < 20.1 AND (Q02.rDamped < 13 OR Q02.rDamped > 17) THEN Bad(2, 2); END_IF
IF rSec > 27.5 AND ABS(Q02.rDamped - 20) > 0.2 THEN Bad(2, 3); END_IF

(* 3 *)
iDate := LIMIT(0, REAL_TO_INT(rSec / 2 - 0.5), 7);
Q03(dtNow := aDate[iDate]);
IF rSec < 16 AND rSec - 2 * iDate > 1.2 AND rSec - 2 * iDate < 1.8 AND Q03.xOn <> aOn[iDate] THEN Bad(3, iDate + 1); END_IF

(* 4 *)
Q04();
IF Q04.xPulse THEN
    iHigh := iHigh + 1;
    IF iHigh = 1 THEN
        iPulses := iPulses + 1;
        IF iPulses >= 2 AND ABS(rSec - rPulse - 3) > 0.15 THEN Bad(4, 1); END_IF
        rPulse := rSec;
    ELSE
        Bad(4, 2);
    END_IF
ELSE
    iHigh := 0;
END_IF
IF rSec > 30 AND iPulses < 6 THEN Bad(4, 3); END_IF

(* 5 *)
Q05(xStart := rSec > 2, xContactor := xFanLast AND rSec < 20, xMotorOk := rSec < 10 OR rSec > 12, xAck := rSec > 15 AND rSec < 15.5);
xFanLast := Q05.xFan;
IF rSec < 1.9 AND n > 3 AND (Q05.xFan OR Q05.xFault) THEN Bad(5, 1); END_IF
IF rSec > 3 AND rSec < 9.9 AND (NOT Q05.xFan OR Q05.xFault) THEN Bad(5, 2); END_IF
IF rSec > 10.5 AND rSec < 14.9 AND (Q05.xFan OR NOT Q05.xFault) THEN Bad(5, 3); END_IF
IF rSec > 17 AND rSec < 19.9 AND (NOT Q05.xFan OR Q05.xFault) THEN Bad(5, 4); END_IF
IF rSec > 26.5 AND (Q05.xFan OR NOT Q05.xFault) THEN Bad(5, 5); END_IF

(* 6 *)
xNew := FALSE;
IF rSec >= rNextNew THEN
    xNew := rSec < 12 OR rSec > 24;
    rNextNew := rNextNew + 1;
END_IF
Q06(rBusValue := SEL(rSec > 30, 25, 70), xNew := xNew);
IF rSec > 10.5 AND rSec < 18.5 AND (ABS(Q06.rFiltered - 25) > 0.3 OR Q06.xSensorFault) THEN Bad(6, 1); END_IF
IF rSec > 23 AND rSec < 23.9 AND (ABS(Q06.rFiltered - 21) > 0.1 OR NOT Q06.xSensorFault) THEN Bad(6, 2); END_IF
IF rSec > 28.5 AND rSec < 37 AND Q06.xSensorFault THEN Bad(6, 3); END_IF
IF rSec > 45.2 AND (ABS(Q06.rFiltered - 21) > 0.1 OR NOT Q06.xSensorFault) THEN Bad(6, 4); END_IF

(* 7 *)
Q07(xDetector := rSec > 2 AND rSec < 3, xButton := rSec > 12 AND rSec < 14);
IF n > 3 AND rSec < 1.9 AND Q07.xPresent THEN Bad(7, 1); END_IF
IF rSec > 2.2 AND rSec < 7.5 AND NOT Q07.xPresent THEN Bad(7, 2); END_IF
IF rSec > 3.9 AND rSec < 4.1 AND (Q07.tLeft < T#3S500MS OR Q07.tLeft > T#4S500MS) THEN Bad(7, 3); END_IF
IF rSec > 8.5 AND rSec < 11.9 AND Q07.xPresent THEN Bad(7, 4); END_IF
IF rSec > 12.2 AND rSec < 13.9 AND NOT Q07.xPresent THEN Bad(7, 5); END_IF
IF rSec > 20 AND Q07.xPresent THEN Bad(7, 6); END_IF

(* 8 *)
Q08(xMeasure := (rSec > 2 AND rSec < 6) OR rSec > 9);
IF rSec > 2.2 AND rSec < 5.9 AND ABS(Q08.rSeconds - (rSec - 2)) > 0.15 THEN Bad(8, 1); END_IF
IF rSec > 6.2 AND rSec < 8.9 AND ABS(Q08.rSeconds - 4) > 0.15 THEN Bad(8, 2); END_IF
IF rSec > 9.2 AND rSec < 20 AND ABS(Q08.rSeconds - (rSec - 9)) > 0.15 THEN Bad(8, 3); END_IF

(* 9 *)
Q09(rIn := SEL(rSec < 10, 20, 10));
IF rSec > 7 AND rSec < 9.9 AND ABS(Q09.rAvg - 10) > 0.01 THEN Bad(9, 1); END_IF
IF rSec > 12.5 AND rSec < 12.7 AND (Q09.rAvg < 13.9 OR Q09.rAvg > 16.1) THEN Bad(9, 2); END_IF
IF rSec > 16.5 AND ABS(Q09.rAvg - 20) > 0.01 THEN Bad(9, 3); END_IF

(* 10 *)
Q10(rTemp := SEL(rSec > 5.5, 21.5, 19.0), xAlarm := rSec > 5.5, xSend := (rSec > 2 AND rSec < 3) OR (rSec > 6 AND rSec < 7));
IF rSec > 2 AND rSec < 5 THEN sJson1 := Q10.sJson; xDone1 := xDone1 OR Q10.xDone; END_IF
IF rSec > 6 AND rSec < 9 THEN sJson2 := Q10.sJson; xDone2 := xDone2 OR Q10.xDone; END_IF

IF rSec > 46 AND NOT xEnd THEN
    xEnd := TRUE;
    aOk[1] := NOT aBad[1]; aOk[2] := NOT aBad[2]; aOk[3] := NOT aBad[3]; aOk[4] := NOT aBad[4]; aOk[5] := NOT aBad[5];
    aOk[6] := NOT aBad[6]; aOk[7] := NOT aBad[7]; aOk[8] := NOT aBad[8]; aOk[9] := NOT aBad[9]; aOk[10] := xDone1 AND xDone2;
END_IF

(* METHOD PRIVATE Bad, under T_Bench:
METHOD Bad
VAR_INPUT i : INT; w : INT; END_VAR
IF NOT aBad[i] THEN aBad[i] := TRUE; aWhy[i] := w; END_IF
*)
