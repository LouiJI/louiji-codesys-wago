// One push button, central on and central off, with a WAGO block.
// Library: WagoAppBuilding (tested with 1.0.3.13). 3/3 simulation tests passed.

PROGRAM PRG_Light
VAR_INPUT
    xButton : BOOL;                     // Map to the push button input
    xAllOn : BOOL;                      // Central on
    xAllOff : BOOL;                     // Central off
END_VAR
VAR_OUTPUT
    xLamp : BOOL;                       // Map to the relay output
END_VAR
VAR
    fbRelay : WagoAppBuilding.FbLatchingRelay;
END_VAR

// ----- implementation -----
fbRelay(xButton := xButton, xCentralOn := xAllOn, xCentralOff := xAllOff, xSwitchActuator => xLamp);
