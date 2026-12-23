// Energy log: day and month totals, mean and peak power, records kept during a network cut.
// No WAGO library needed. Tested in the CODESYS simulation, 5 scenarios: mean, midnight and
// new year, new meter, meter lost, delivery after a cut.
// Declare the instance RETAIN, or totals and waiting records are lost at power off.
// Not tested: a full buffer (96 records, one day at 15 minutes). The oldest record then goes,
// and one more can be lost if it was just being sent.

FUNCTION_BLOCK FB_EnergyLog
VAR_INPUT
    xValid : BOOL;                      // The meter answers and its values are usable
    lrCounter : LREAL;                  // Energy counter of the meter, kWh
    dtNow : DT;                         // Local time, from a synchronized clock
    xOnline : BOOL;                     // Connection to the server
    xSent : BOOL;                       // Rising edge: sPayload was delivered
    xQuit : BOOL;                       // Rising edge: acknowledge
    rPowerLimit : REAL := 36.0;         // kW, mean of the period
    uiPeriod : UINT := 15;              // Minutes
    tMeterLost : TIME := T#1M;
    sName : STRING(20) := 'meter1';
END_VAR
VAR_OUTPUT
    lrDay : LREAL;                      // kWh since midnight
    lrMonth : LREAL;
    rMean : REAL;                       // Last period, kW
    rPeak : REAL;                       // Highest period of the month, kW
    xSend : BOOL;                       // sPayload waits for delivery
    sPayload : STRING(160);
    uiWaiting : UINT;                   // Records not delivered yet
    udiLost : UDINT;                    // Records overwritten because the buffer was full
    xPeakAlarm : BOOL;
    xMeterAlarm : BOOL;
END_VAR
VAR
    atRecord : ARRAY[0..95] OF DT;      // One day at 15 min
    arMean : ARRAY[0..95] OF REAL;
    alrDay : ARRAY[0..95] OF LREAL;
    uiOldest, uiNew : UINT;
    lrLast : LREAL;
    lrPeriod : LREAL;                   // kWh in the current period
    lrDelta : LREAL;
    udiPeriod, udiPeriodLast : UDINT;
    uiDay, uiDayLast, uiMonth, uiMonthLast : UINT;
    sDate : STRING(30);
    xStarted, xCounterKnown : BOOL;
    xGap : BOOL;                        // Energy of a blind time: counts for the day, not for the power
    fbSent, fbQuit : R_TRIG;
    fbLost : TON;
END_VAR

// ----- implementation -----
fbSent(CLK := xSent);
fbQuit(CLK := xQuit);
fbLost(IN := NOT xValid, PT := tMeterLost, Q => xMeterAlarm);

// Energy since the last call. A counter that goes back means a new meter: count from there.
lrDelta := 0.0;
IF xValid THEN
    IF xCounterKnown AND lrCounter >= lrLast THEN
        lrDelta := lrCounter - lrLast;
    END_IF
    lrLast := lrCounter;
    xCounterKnown := TRUE;
ELSE
    xGap := TRUE;
END_IF

udiPeriod := DT_TO_UDINT(dtNow) / (UINT_TO_UDINT(MAX(uiPeriod, 1)) * 60);
sDate := DT_TO_STRING(dtNow);                       // DT#2026-12-23-14:05:00
uiMonth := STRING_TO_UINT(MID(sDate, FIND(MID(sDate, 5, 9), '-') - 1, 9));
uiDay := UDINT_TO_UINT((DT_TO_UDINT(dtNow) / 86400) MOD 65536);
IF NOT xStarted THEN
    udiPeriodLast := udiPeriod;
    uiDayLast := uiDay;
    uiMonthLast := uiMonth;
    xStarted := TRUE;
END_IF

// End of a period: mean power, peak, record
IF udiPeriod <> udiPeriodLast THEN
    rMean := LREAL_TO_REAL(lrPeriod * 60.0 / UINT_TO_LREAL(MAX(uiPeriod, 1)));
    rPeak := MAX(rPeak, rMean);
    IF rMean > rPowerLimit THEN
        xPeakAlarm := TRUE;
    END_IF
    IF uiWaiting > 95 THEN                          // Full: the oldest record goes
        uiOldest := (uiOldest + 1) MOD 96;
        uiWaiting := uiWaiting - 1;
        udiLost := udiLost + 1;
        xSend := FALSE;
    END_IF
    uiNew := (uiOldest + uiWaiting) MOD 96;
    atRecord[uiNew] := dtNow;
    arMean[uiNew] := rMean;
    alrDay[uiNew] := lrDay;
    uiWaiting := uiWaiting + 1;
    lrPeriod := 0.0;
    xGap := xGap OR udiPeriod <> udiPeriodLast + 1; // Controller stopped, or clock set
    udiPeriodLast := udiPeriod;
END_IF
IF uiDay <> uiDayLast THEN
    lrDay := 0.0;
    uiDayLast := uiDay;
END_IF
IF uiMonth <> uiMonthLast THEN
    lrMonth := 0.0;
    rPeak := 0.0;
    uiMonthLast := uiMonth;
END_IF
lrDay := lrDay + lrDelta;
lrMonth := lrMonth + lrDelta;
IF NOT xGap THEN
    lrPeriod := lrPeriod + lrDelta;
ELSIF xValid THEN
    xGap := FALSE;
END_IF
IF fbQuit.Q THEN
    xPeakAlarm := FALSE;
END_IF

// Delivery, oldest first. A record only goes away once it was delivered.
IF fbSent.Q AND xSend THEN
    uiOldest := (uiOldest + 1) MOD 96;
    uiWaiting := uiWaiting - 1;
    xSend := FALSE;
ELSIF NOT xSend AND uiWaiting > 0 AND xOnline AND NOT xSent THEN
    sPayload := CONCAT('{"id":"', sName);
    sPayload := CONCAT(sPayload, '","t":');
    sPayload := CONCAT(sPayload, UDINT_TO_STRING(DT_TO_UDINT(atRecord[uiOldest])));
    sPayload := CONCAT(sPayload, ',"kW":');
    sPayload := CONCAT(sPayload, REAL_TO_STRING(arMean[uiOldest]));
    sPayload := CONCAT(sPayload, ',"kWh_day":');
    sPayload := CONCAT(sPayload, LREAL_TO_STRING(alrDay[uiOldest]));
    sPayload := CONCAT(sPayload, '}');
    xSend := TRUE;
END_IF
