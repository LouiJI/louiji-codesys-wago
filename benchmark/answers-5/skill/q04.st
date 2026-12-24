// Three-speed fan, one contactor for each speed.
// The contactors also need a mechanical interlock, and the protection must cut them in hardware.
PROGRAM Q04
VAR_INPUT
    iSpeed : INT;                       // 0 to 3
    xMotorOk : BOOL;                    // TRUE: protection healthy
    xAck : BOOL;
END_VAR
VAR_OUTPUT
    xK1 : BOOL;
    xK2 : BOOL;
    xK3 : BOOL;
    xFault : BOOL;
END_VAR
VAR
    fbFan : WagoAppBuildingHVAC.FbFan_3Level;
    // 4 s in each speed: speed 3 after about 9 s. 2 s all open when it goes down
    typFan : WagoAppBuildingHVAC.typConfigFan := (tStartUpPeriod := T#4S, tSwitchOverTime := T#2S);
    fbRest : TOF;
    dwFanMin : DWORD;
    xLevel1 : BOOL;
    xLevel2 : BOOL;
    xLevel3 : BOOL;
    xFanFault : BOOL;
END_VAR

// After a stop, no new start before the contactors have been open for more than 1 s
fbRest(IN := iSpeed <= 0, PT := T#1200MS);

fbFan(xEnableSystem := TRUE, xEnableFan := NOT fbRest.Q,
    xSpeedLevel1 := iSpeed = 1, xSpeedLevel2 := iSpeed = 2, xSpeedLevel3 := iSpeed >= 3,
    xRepairSwitch := TRUE, xMotorProtection := xMotorOk, typConfigParameters := typFan,
    xQuit := xAck, dwOperatingMinutes := dwFanMin,
    xLevel1 => xLevel1, xLevel2 => xLevel2, xLevel3 => xLevel3, xErrorFan => xFanFault);

// Last lock: a trip opens everything in the same cycle, and one contactor at most
xFault := xFanFault OR NOT xMotorOk;
xK3 := xLevel3 AND NOT xFault;
xK2 := xLevel2 AND NOT xLevel3 AND NOT xFault;
xK1 := xLevel1 AND NOT xLevel2 AND NOT xLevel3 AND NOT xFault;
