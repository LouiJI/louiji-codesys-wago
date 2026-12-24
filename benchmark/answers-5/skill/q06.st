// TRUE all day on Saturdays, Sundays and public holidays.
// FbWeekend of WagoAppScheduler is not used: it stayed FALSE at weekends in simulation.
PROGRAM Q06
VAR_INPUT
    dtNow : DT;
    xHoliday : BOOL;
END_VAR
VAR_OUTPUT
    xWeekend : BOOL;
END_VAR

// 1 is Monday, 6 Saturday, 7 Sunday
xWeekend := xHoliday OR WagoAppTime.FuWeekDay_ISO8601(datDate := DT_TO_DATE(dtNow)) >= 6;
