// Two pumps, one at a time: shorter running time first, changeover above 24 h, takeover on fault.
PROGRAM Q08
VAR_INPUT
    xReq : BOOL;
    xOk1 : BOOL;                        // TRUE: healthy
    xOk2 : BOOL;
    udiMin1 : UDINT;                    // Running time, minutes
    udiMin2 : UDINT;
END_VAR
VAR_OUTPUT
    xPump1 : BOOL;
    xPump2 : BOOL;
    xNoPump : BOOL;
END_VAR
VAR CONSTANT
    MAX_DIFF : UDINT := 1440;           // 24 h in minutes
END_VAR
VAR
    usiDuty : USINT;                    // Running pump: 0 none, 1 or 2
END_VAR

// 1. The running pump stops without request or on its fault
IF NOT xReq OR (usiDuty = 1 AND NOT xOk1) OR (usiDuty = 2 AND NOT xOk2) THEN
    usiDuty := 0;
END_IF

// 2. Which pump. Compare before the subtraction: a UDINT cannot be negative
CASE usiDuty OF
    0:
        IF xReq AND xOk1 AND (udiMin1 <= udiMin2 OR NOT xOk2) THEN
            usiDuty := 1;
        ELSIF xReq AND xOk2 THEN
            usiDuty := 2;
        END_IF
    1:
        IF xOk2 AND udiMin1 > udiMin2 AND udiMin1 - udiMin2 > MAX_DIFF THEN
            usiDuty := 2;
        END_IF
    2:
        IF xOk1 AND udiMin2 > udiMin1 AND udiMin2 - udiMin1 > MAX_DIFF THEN
            usiDuty := 1;
        END_IF
END_CASE

// 3. One selected pump: both outputs can never be on together
xPump1 := usiDuty = 1;
xPump2 := usiDuty = 2;
xNoPump := NOT xOk1 AND NOT xOk2;
