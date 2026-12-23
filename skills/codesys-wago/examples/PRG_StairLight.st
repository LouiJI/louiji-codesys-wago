// Stairwell light with a warning before switching off, with a WAGO block.
// Library: WagoAppBuilding (tested with 1.0.3.13).
// Tested in the CODESYS simulation with 4 s and a 2 s warning: on, warning at 30 %, off
// after 4.05 s, second press during the warning restarts the full time.

PROGRAM PRG_StairLight
VAR_INPUT
    xButton : BOOL;                     // Map to the push buttons, wired in parallel
    tHolding : TIME := T#3M;            // Total time on
    tPrewarning : TIME := T#15S;        // Warning this long before the end
    rPrewarningLevel : REAL := 30.0;    // Light level during the warning, %
END_VAR
VAR_OUTPUT
    xLamp : BOOL;                       // Relay output
    rLevel : REAL;                      // Dimmed output, %
END_VAR
VAR
    typConfig : WagoAppBuilding.typConfigStairwellLightControl;
    fbStair : WagoAppBuilding.FbMacroStairwellLightControl;
END_VAR

// ----- implementation -----
typConfig.typStairwellLightControl.tHoldingTime := tHolding;
typConfig.typStairwellLightControl.tPrewarning := tPrewarning;
typConfig.typStairwellLightControl.rPrewarningLevel := rPrewarningLevel;

fbStair(xButton := xButton, typConfigParameters := typConfig, xSwitchActuator => xLamp, rActuator => rLevel);
