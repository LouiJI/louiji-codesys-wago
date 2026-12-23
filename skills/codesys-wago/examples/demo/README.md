# Demo: one screen per example

`PRG_Demo.st` calls the ten examples and plays the field: broken sensor wire, pump fault, cut link. `demo.hmi.json` describes the ten screens, in French. Simulation only.

| Screen | Example | Try |
| --- | --- | --- |
| Éclairage | `PRG_Light` | press, then switch everything off |
| Volet | `FB_Shutter` | full travel up, then go to 40 %, then lock |
| Modbus | `FB_ModbusTcpRead` | start: no server answers, so the fault is expected |
| Consigne | `FB_HmiSetpoint` | apply without rights, then with, then too large a step |
| Liaison | `FB_CommWatchdog` | cut: loss reported after 3 s |
| Pompes | `FB_TwoPumps` | run, wait 15 s, then fault one pump, then both |
| Analogique | `FB_AnalogInput` | cut the wire: value kept 3 s, then 5 % |
| Alarme | `FB_Alarm` | cause it, remove it without acknowledging |
| Chauffage | `FB_HeatingCircuit` | stop at 0 degC, sensor fault, underfloor curve |
| Escalier | `PRG_StairLight` | press: 12 s, with a warning at 30 % for the last 4 s |

## Rebuild it

Tested with CODESYS 3.5.22.10, a 750-8212 project and codesys-mcp-toolkit 2.16.1.

1. Create a project for your WAGO controller. Add the libraries WagoAppBuilding, WagoAppBuildingHVAC and WagoAppPlcModbus.
2. Create the ten examples and `PRG_Demo` in it. Call only `PRG_Demo` from a 50 ms task.
3. Copy `demo.hmi.json` next to the project as `<project>.hmi.json`, then run `hmi_export_codesys`. Ten visualizations appear, linked by the menu on the left.
4. Turn on *Online > Simulation* **before** logging in, then log in and start.

## Tested by clicking in CODESYS

Navigation and the scenarios of the table above ran on all ten native screens. Not clicked: "Tout allumer", "Stop" and the room setpoint of the heating. Afterwards the header texts of Consigne, Liaison and Alarme were reworded. Those three compile, and were checked in the toolkit's preview with live values, not clicked again.

Known limits: no level bars, because the toolkit does not link them on a French CODESYS; the word "Set" stays in English; letters can look clipped in the CODESYS editor while online.
