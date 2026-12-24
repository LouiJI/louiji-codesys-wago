PROGRAM Q04
VAR_INPUT
    iSpeed : INT;
    xMotorOk : BOOL;
    xAck : BOOL;
END_VAR
VAR_OUTPUT
    xK1 : BOOL;
    xK2 : BOOL;
    xK3 : BOOL;
    xFault : BOOL;
END_VAR
VAR
    iWanted : INT;
    iStage : INT := 0;          // contactor closed now, 0 = all open
    iStageOld : INT := -1;
    tonStage : TON;             // ET = time since the last change of stage
    trigAck : R_TRIG;
END_VAR

trigAck(CLK := xAck);
IF NOT xMotorOk THEN
    xFault := TRUE;
ELSIF trigAck.Q THEN
    xFault := FALSE;
END_IF

iWanted := LIMIT(0, iSpeed, 3);

IF xFault THEN
    iStage := 0;
ELSIF iStage = 0 THEN
    // Always restart in speed 1, after at least 1 s with all contactors open
    IF iWanted > 0 AND tonStage.ET >= T#1100MS THEN
        iStage := 1;
    END_IF
ELSIF iWanted < iStage THEN
    iStage := 0;
ELSIF iWanted > iStage AND tonStage.ET >= T#3100MS THEN
    iStage := iStage + 1;
END_IF

IF iStage <> iStageOld THEN
    tonStage(IN := FALSE, PT := T#1H);
    iStageOld := iStage;
END_IF
tonStage(IN := TRUE, PT := T#1H);

xK1 := iStage = 1;
xK2 := iStage = 2;
xK3 := iStage = 3;
