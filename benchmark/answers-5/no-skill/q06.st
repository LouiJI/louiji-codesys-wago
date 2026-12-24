PROGRAM Q06
VAR_INPUT
    dtNow : DT;
    xHoliday : BOOL;
END_VAR
VAR_OUTPUT
    xWeekend : BOOL;
END_VAR
VAR
    udiWeekday : UDINT;         // 0 = Monday .. 6 = Sunday
END_VAR

// 1970-01-01, day 0, was a Thursday (3)
udiWeekday := (DT_TO_UDINT(dtNow) / 86400 + 3) MOD 7;
xWeekend := xHoliday OR udiWeekday >= 5;
