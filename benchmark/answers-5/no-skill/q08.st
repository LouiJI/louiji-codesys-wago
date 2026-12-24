PROGRAM Q08
VAR_INPUT
    xReq : BOOL;
    xOk1 : BOOL;
    xOk2 : BOOL;
    udiMin1 : UDINT;
    udiMin2 : UDINT;
END_VAR
VAR_OUTPUT
    xPump1 : BOOL;
    xPump2 : BOOL;
    xNoPump : BOOL;
END_VAR
VAR CONSTANT
    MAX_DIFF : LINT := 1440;    // 24 h in minutes
END_VAR
VAR
    iPump : INT := 0;           // running pump, 0 = none
    liDiff : LINT;              // running time of pump 1 minus pump 2
END_VAR

liDiff := UDINT_TO_LINT(udiMin1) - UDINT_TO_LINT(udiMin2);
xNoPump := NOT xOk1 AND NOT xOk2;

IF NOT xReq OR xNoPump THEN
    iPump := 0;
ELSIF NOT xOk1 THEN
    iPump := 2;
ELSIF NOT xOk2 THEN
    iPump := 1;
ELSIF iPump = 0 THEN
    // Start: the pump with the shorter running time
    IF liDiff <= 0 THEN
        iPump := 1;
    ELSE
        iPump := 2;
    END_IF
ELSIF iPump = 1 AND liDiff > MAX_DIFF THEN
    iPump := 2;
ELSIF iPump = 2 AND -liDiff > MAX_DIFF THEN
    iPump := 1;
END_IF

xPump1 := iPump = 1;
xPump2 := iPump = 2;
