# Complete applications

Five function blocks to start a plant from, with their test benches. `FB_SupplyAirUnit` is made of WAGO blocks, the four others are one file of plain Structured Text each.

| File | Plant | Scenarios passed in simulation |
| --- | --- | :-: |
| `FB_BoilerRoom.st` | two boilers, heating curve, circuit pump, safety chain | 5 |
| `FB_AirHandling.st` | damper, fans, cooling, recovery, heating, frost, fire | 6 |
| `FB_LightZone.st` | presence, constant light, buttons, daylight | 4 |
| `FB_EnergyLog.st` | day, month, peak, records kept during a network outage | 5 |
| `FB_SupplyAirUnit.st` | supply air with **eight blocks of WagoAppBuildingHVAC**: damper, filter, fan, heating coil, pump, frost, fire. Needs `FB_RealGuard.st` | 18 |
| `PRG_SupplyTest.st` | its test bench: runs by itself in about two minutes, result in `iPassed` | |
| `PRG_Apps.st` | test bench: plays the field with short times | |
| `PRG_AppsBus.st` | DALI, 750-494 meter and MQTT around the blocks | built only |

## What was proven

CODESYS 3.5.22.10, PFC200 750-8212, December 2026. The logic ran in the simulation through `PRG_Apps` and `PRG_SupplyTest`. The header of each file says what was not tested. No module, no real controller. The four screens of `applications.hmi.json` were built in CODESYS and looked at with live values in the preview of the toolkit. Their buttons were not clicked. `FB_SupplyAirUnit` has its own [isometric screen](https://github.com/LouiJI/louiji-codesys-wago/tree/main/screens/supply-air).

## Use one

1. Copy the block into your project and call it from a cyclic task.
2. Set the times, limits and gains for the plant: the defaults are only a start.
3. Inputs named `...Ok`, `xNoFire`, `xNoFrost` and `xDamperOpen` are healthy at TRUE, so a broken wire stops the plant.
4. Test each fault on site before handover.

These blocks are not safety functions. Burner chain, frost thermostat, fire stop and motor protection need their own hardware path.

## Rebuild the test bench

Create the four plain ST blocks and `PRG_Apps`, call it from a 50 ms task, copy `applications.hmi.json` next to the project as `<project>.hmi.json`, then run `hmi_export_codesys`. Put `PRG_Apps.xPlay` to FALSE to set the field values yourself.
