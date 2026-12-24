# From need to WAGO library

Block names were seen in the library documentation or in an installed library. 240 blocks have a card with a compiled call: `grep -n "^### " references/blocks*.md`. For the others, confirm the pins as described in `SKILL.md` before writing code. The 79 WAGO libraries and the 42 of WAGO France are listed with their block names in `library-index.md`. "BC100: no" means that the block tested did not compile there: see compatibility.md.

## Complete applications

| Need | Start from |
| --- | --- |
| Two boilers, heating curve, circuit pump, safety chain | `examples/applications/FB_BoilerRoom.st` |
| Air handling unit: damper, fans, cooling, recovery, heating, frost, fire | `examples/applications/FB_AirHandling.st` |
| Supply air unit with the WAGO blocks: damper, filter, fan, heating coil, pump, frost, fire | `examples/applications/FB_SupplyAirUnit.st` |
| Office or classroom light: presence, constant light, buttons, DALI | `examples/applications/FB_LightZone.st` |
| Meter: day, month, peak, records kept during a network outage, MQTT | `examples/applications/FB_EnergyLog.st` |

## Building

| Need | Library | Start with | Notes |
| --- | --- | --- | --- |
| On/off light, push button, central on/off | WagoAppBuilding | `FbLatchingRelay` | See `examples/PRG_Light.st` |
| Dimming, one or two buttons | WagoAppBuilding | `FbDimSingleButton`, `FbDimDoubleButton` | Outputs percent and 0..32767 |
| Stairwell light | WagoAppBuilding | `FbMacroStairwellLightControl` | See `examples/PRG_StairLight.st` |
| Constant light | WagoAppBuilding | `FbMacroConstantLightControl` | |
| Presence | WagoAppBuilding | `FbPresenceSensor` | |
| On/off light by daylight and presence | WagoAppBuilding | `FbMacroDaylightDependentLighting` | Calibrate `rGain` |
| Movable walls, 2, 3 or more rooms | WagoAppBuilding | `FbLightControl_02_Segments`, `FbSunshadeControl_02_Segments` | TRUE: wall closed |
| Shades that help heating or cooling, dusk | WagoAppBuilding | `FbSunshadeCoolingSupport`, `FbSunshadeHeatingSupport`, `FbSunshadeAutomaticTwilightControl` | Merge with `FuMUX_3_Sunshade` |
| Invalid value (NaN) from a bus before a controller | own code | `examples/FB_RealGuard.st` | One NaN blocks the WAGO controllers and filters for good |
| Vehicle barrier, airlock with two barriers | own code | `examples/FB_Barrier.st`, `examples/FB_BarrierAirlock.st`, isometric [screen](https://github.com/LouiJI/louiji-codesys-wago/tree/main/screens) | No WAGO block for it. Safety edge and force limit stay in the barrier |
| RGB, white temperature | WagoAppColorConverter | `FbColorFader`, `FuTEMP_to_RGB` | |
| Blinds and shutters with slats, priorities, manual override | WagoAppBuilding | `FbSunshadeActuator` | `typSunshadePosition` is an in-out: declare a variable and pass it |
| Simple two-relay shutter with a position | own code | `examples/FB_Shutter.st` | When you want readable, small logic |
| Weather protection, sun position, sunrise | WagoAppBuilding | `FbAdvanceWeatherProtection`, `FbCalculateSunPosition`, `FbCalculateSunriseSunset` | Both sun blocks gave wrong values in simulation: see their cards |
| Scenes | WagoAppBuilding | `FbControlLightScene`, `FbControlSunshadeScene` | |
| Linear scaling | WagoAppBuilding | `Fu2Point` | Needs rX1 < rX2 |
| Weekly schedule, holidays | WagoAppScheduler | `FbScheduler`, `FbScheduleWeekly`, `FbPublicHoliday` | The PLC clock must be right: NTP |

## HVAC

| Need | Library | Start with |
| --- | --- | --- |
| Heating curve, full circuit in `examples/FB_HeatingCircuit.st` | WagoAppBuildingHVAC | `FbHeatingCharacteristics` |
| Supply temperature, cascade | WagoAppBuildingHVAC | `FbCalculatedSupplyTemperature`, `FbCascadeController` |
| Start/stop optimization | WagoAppBuildingHVAC | `FbStartStopHeatingCircuit`, `FbStartStopOptimization` |
| Pumps, fans, dampers | WagoAppBuildingHVAC | `FbPump`, `FbPumpFC`, `FbFan_1Level`, `FbFan_FC`, `Fb2PointDamper`, `FbContinuousDamper` |
| Three-point valve, PWM | WagoAppBuildingHVAC | `FbAnalog3Point`, `FbPWM` |
| Air handling in sequence: cooling, recovery, heating | WagoAppBuildingHVAC | `FbSequenceController` and the `FbSequence...` blocks |
| Variable air volume box | WagoAppBuildingHVAC | `FbVolumeFlowRegulator` |
| Several pumps, chillers or boilers with standby | WagoAppBuildingHVAC | `FbRedundancyUnits` |
| Filter and limits on a sensor | WagoAppBuildingHVAC | `FbLowPassFilterTemp`, `FbLowPassFilterAI`, `FbLowPassFilterBus` |
| Frost protection | WagoAppBuildingHVAC | `FbAntifreezeAir`, `FbAntifreezeWater` |
| Hot water, legionella | WagoAppBuildingHVAC | `FbDHWController`, `FbAntiLegionella` |
| Boilers, `bLeadBoiler` left at 0 on the boiler blocks | WagoAppBuildingHVAC | `Fb2LevelBoiler`, `FbModulatingBoiler`, `Fb2BoilerStrategy` |
| Single room | WagoAppBuildingHVAC | `Fb2PointSingleRoomController`, `FbPIDSingleRoomController` |
| Generic PID, auto-tuning | WagoAppControlSuite | `Fb_PID_01`, `FbTemperatureControlPWM_01`, `FbAutoTuneControlPWM_01` |

Own code, small and readable: `examples/FB_TwoPumps.st` (changeover, standby pump on fault), `examples/FB_AnalogInput.st` (scaling, filter, sensor fault), `examples/FB_Alarm.st` (delay, acknowledgement).

WagoAppBuildingHVAC_BACnet is documented as not thread-safe: call its blocks from a single task.

## Buses and protocols

| Need | Library | Start with | Hardware, notes |
| --- | --- | --- | --- |
| Modbus TCP or RTU master | WagoAppPlcModbus | `FbMbMasterTcp`, `FbMbMasterSerial` | `examples/FB_ModbusTcpRead.st` |
| Modbus server in the program | WagoAppPlcModbus | `FbMbSimpleServerTcp`, `FbMbSimpleServerSerial` | |
| DALI | WagoAppDALI | `FbDaliMaster`, `FbDaliDimSingleButton`, `FbDaliAddressingControlGears` | DALI module or CC100 DALI variant |
| KNX | WagoAppKNX_02, else WagoAppKNX | `FbDPT_Bool_pro` | 753-646. Not every `FbDPT_x` of the old library exists in `_02` |
| EnOcean | WagoAppEnocean | `FbGateway`, `FbEnoceanF60201_RockerSwitch_2_Rocker` | One block per profile |
| SMI blinds | WagoAppSMI | `FbSMI_Master`, `FbSMI_Move_Pos` | |
| MP-Bus (Belimo) | WagoAppMP_Bus | `FbMpbusMaster`, `FbMpBusDamperAndLinearActuator`, `FbMpBusEnergyValve` | 750-643 |
| M-Bus meters | WagoAppM_Bus | `FbMBusMaster`, `FbMBusHeat`, `FbMBusWater`, `FbMBusElectricity` | 753-649. One master instance per module |
| IO-Link | WagoAppIOLink | `FbIOL_Call` | 750-657 |
| MQTT, cloud | WagoAppCloud | `FbPublishMQTT_2`, `FbSubscribeMQTT_2` | The connection is declared in the instance, see st-and-tests.md |
| Sparkplug B | WagoAppSparkplug | `FbEdgeNode` | |
| HTTP, REST | WagoAppHTTP | `FbHTTPs_Get_2`, `FbHTTPs_Post_2` | BC100: no |
| JSON | WagoAppJSON | `Fb_JSON_Writer_01`, `Fb_JSON_ParseAndModify` | `FbJsonCreate` is abstract |
| E-mail | WagoAppMail | `FbSmtpSendMail` | BC100: no |
| FTP | WagoAppFTP | `FbFTPS` and its `FbFTPS_File...` blocks | BC100: no |
| SNMP | WagoAppSNMP | `FbSnmpManager_Get`, `FuSnmpTrap_Send` | BC100: no for the manager |
| SQL, InfluxDB | WagoAppSQL_MySQL, WagoAppSQL_MsSQL, WagoAppInfluxDB | `FbMySql_Login`, `FbMySql_Execute`, `FbMsSql_Query`, `FbWriteInfluxV2Measurement` | Not tested on BC100 |
| Siemens S7 | WagoAppSiemensS7Protocol | `Fb_DB_ReadWrite` | |
| SMS | WagoAppSerial_Sms | `FbSimpleSms_8207` | 750-8207. For the 750-8217 see WagoApp8217_FR |
| CAN, CANopen | WagoAppCanLayer2, WagoAppCanOpen | `FbCanL2Open`, `FbCanOpenSdoRead` | |
| Grundfos, ebm-papst | WagoAppSerial_GENIbus, WagoAppSerial_ebmBus | `FbGENIbusMagna3_Pump`, `FbEbmBusMaster` | |
| DMX, HART, AS-Interface | WagoAppDMX, WagoAppHART, WagoAppASi | `FbDmxMaster`, `FbHART_CMD3`, `FbMainAS_Interface` | Dedicated module |
| Room and weather sensors by brand | WagoSolThermokon, WagoSolSplusS, WagoSolThies... | | See library-index.md |

## Energy

| Need | Library | Start with |
| --- | --- | --- |
| 750-493, -494, -495 and MID meters | WagoAppPowerMeasurement | `FbAC_Compact_494`, `FbAC_Compact_495`, `FbAC_Compact_MID` |
| Third-party meters | WagoAppEnergyDevices | `FbPAC4200`, `FbJanitza`, `FbPM5x00` |
| Pulse meters | WagoAppBuildingHVAC | `FbImpulseCounter` |
| Solar, SunSpec | WagoAppSunspec, WagoAppPvForecast | `FbSunspecMaster`. PvForecast 1.0.0.1 did not build |
| Charge point | WagoSolMennekes | `FbChargePoint` |

## System

| Need | Library | Start with | Notes |
| --- | --- | --- | --- |
| Time zones, date math | WagoAppTime | `FbTimeZoneSetter`, `FuGetDateAndTime` | |
| Files | WagoAppFileDir | `FbCheckFileExists`, `FbCopyFile`, `FbGeneralFile` | Started by a method, no `xTrigger` |
| CSV or data logging | WagoAppDatalogger | `FbDatalogger` | Limit writes: flash memory wears |
| CPU load | WagoAppProcessorLoad | `FbProcessorLoad` | |
| Read or change controller settings | WagoAppConfigTool | `FbGetNtpConfig`, `FbGetActualHostName` | BC100: no |

## France

WAGO France publishes extra libraries with the suffix `_FR`, company WAGO_FR. They are installed separately and may be absent from the general documentation. `get_library_api` describes them. All 42 are listed in `library-index.md`, 12 of them have a card.

| Need | Library | Notes |
| --- | --- | --- |
| Enedis meter, TIC output | WagoAppTeleinfo_FR | `FbTeleInfoBasic`, card, `FbTeleInfo`. TIC modules 8003-100/000-1044 (RS-232), 8003-099/000-195 (RS-485) |
| Electric heaters, pilot wire | WagoAppFilPilote_FR | `FbFilPilote`, card, two relay outputs, interface 5109-7068 |
| Two pumps, changeover | WagoAppPermut2Pumps_FR | `FbPermut2Pumps`, card |
| Dynamic DNS | WagoAppDynamicDNS_FR | `prgDynamicDNS`, a program. Not tested |
| OpenVPN connection | WagoAppVPN_FR | `FbCommandOpenVPN`, card: start, stop, restart |
| Ecowatt signal from RTE | WagoAppEcowatt_FR | `FbEcoWatt`, card. Needs an RTE API account |
| Modbus master configured from a visualization | WagoAppModbusMaster_FR | `FbIOScanning_Ethernet`, card, `FbIOScanning_Serial` |
| Controller information, NTP, firewall | WagoAppPLCInfos_FR | `FbSystemInfo`, `FbNTPconfig`, cards, `FbFirewallConfig` |
| HTTPS client, simpler pins | WagoAppHTTPSExtended_FR | `FbHttpsGet`, card, `FbHttpsPost` |
| Files in one call | WagoAppFile_FR | `FuFileCopy`, card |
| Air conditioners, Intesis gateway | WagoAppIntesisGateway_FR | `FbIntesisGateway`, card |
| Alarms, schedules, energy logs with screens | WagoSolAlarms_FR, WagoSolScheduler_FR, WagoSolEnergyLogger_FR | |
| Others | WagoAppBlindModbus_FR, WagoAppSunblindBox_FR, WagoAppModbusGateway_FR, WagoAppTopkapi_FR, WagoAppeDEIE_FR, WagoAppRegin_FR, WagoAppLoRaWAN_FR | |

## `_S` libraries

Some installations also have `WagoAppPlcModbus_S`, `WagoAppCom_S`, `WagoAppJSON_S`, `WagoAppFileDir_S`, `WagoAppTime_S`, `WagoAppDeviceConfig_S` and others. They share the namespace of the full library, so do not reference both. Which controllers they are meant for was not verified: ask WAGO or read their description before choosing one. `WagoAppDeviceConfig_S` reads and writes controller settings through the WDX data model.
