# Library index

79 WAGO application libraries with 1873 function blocks and functions, plus 42 libraries of WAGO France with 195. For the common ones, start with `solutions.md` and the cards in `blocks*.md`.

- **One block by name or by word:** `grep -i "co2" references/library-index.md`. Each line of the list starts with its library.
- **Pins:** in the order given in `SKILL.md`: `get_signature` in CODESYS, the pins read by `scripts/codesys_pins.py`, a card, then local documentation.

The names come from the documentation of the libraries, often older than the installed version, except the `_FR` ones, read in CODESYS. The list has every documented name, helper blocks included. A name found here is not a proof: compile the call.

**Built**, on a PFC200 750-8212 with CODESYS 3.5.22.10, December 2026:

- `card`: a complete call, in one of the three `blocks*.md` files, at least one block of the library.
- `compatibility.md`: one block of the library, on three controllers.
- `declared`: one instance of the block under "Start with" builds with code generation. No pins were connected, nothing was run.
- `no`: not built.
- `fails`: WagoAppPvForecast 1.0.0.1 stops inside the library itself with C49 (index 16 outside 0..15). Cause not found.

(1) The documentation says that the blocks are not thread-safe: call them from one task only.

## Building

| Library | Use | Start with | Built |
| --- | --- | --- | --- |
| WagoAppBuilding | lighting, dimming, blinds, scenes, presence, sun position, weather protection | `FbLatchingRelay` | card |
| WagoAppBuildingHVAC | heating, ventilation, pumps, valves, boilers, room controllers, signal helpers | `FbHeatingCharacteristics` | card |
| WagoAppBuildingHVAC_BACnet (1) | the HVAC functions with a BACnet side | `FbBACnetHeatingCharacteristics` | declared |
| WagoAppBACnet | screens to operate BACnet objects; no control block to call from ST |  | no |
| WagoAppControlSuite | PID, auto-tuning, ramps, filters, PWM temperature control | `Fb_PID_01` | compatibility.md |
| WagoAppScheduler | weekly schedules, special periods, public holidays | `FbScheduleWeekly` | card |
| WagoAppColorConverter | colour mixing, fading, RGB and HTML colour conversion | `FbColorMixer` | declared |
| WagoSolRoomApp | room segments of the WAGO room application; needs a licence | `FbHVAC_ControlSegments` | declared |
| WagoSolSolutionBuilder | helpers for ApplicationBuilder projects: Modbus connections, recipes | `FbModbusMultiServer` | no |

## Room and field buses

| Library | Use | Start with | Built |
| --- | --- | --- | --- |
| WagoAppDALI | control gear, groups, sensors, emergency lighting, addressing | `FbDaliDimSingleButton` | card |
| WagoAppKNX (1) | data points and push buttons over 753-646; prefer `WagoAppKNX_02` when it is installed | `FbDPT_Bool_pro` | no |
| WagoAppEnocean | EnOcean radio: one block per equipment profile, plus gateways and filters | `FbEnoceanF60201_RockerSwitch_2_Rocker` | card |
| WagoAppMP_Bus | MP-Bus actuators, valves, sensors (Belimo) | `FbMpbusMaster` | card |
| WagoAppSMI (1) | SMI blind motors: move, read back, address | `FbSMI_Master` | card |
| WagoAppM_Bus | M-Bus meters: heat, water, electricity, generic | `FbMBusMaster` | card |
| WagoAppASi (1) | AS-Interface master module | `FbMainAS_Interface` | declared |
| WagoAppDMX | DMX512 stage and show lighting, 750-652 | `FbDmxMaster` | card |
| WagoAppIOLink (1) | IO-Link master module: ports, parameters, status | `FbIOL_Call` | declared |
| WagoAppHART | HART commands to instruments on HART analog modules | `FbHART_CMD3` | declared |
| WagoAppCanLayer2 | raw CAN frames, 11 and 29 bit | `FbCanL2Open` | declared |
| WagoAppCanOpen (1) | CANopen SDO, NMT, node state, diagnosis | `FbCanOpenSdoRead` | declared |
| WagoAppBluetooth | Bluetooth module 750-644: pairing, link quality, settings | `FbGetLocalDeviceName` | declared |

## Networks and IT

| Library | Use | Start with | Built |
| --- | --- | --- | --- |
| WagoAppPlcModbus | Modbus TCP and RTU, master and server | `FbMbMasterTcp` | card |
| WagoAppSocket | TCP server with several connections, ping | `FbPing_base` | declared |
| WagoAppCloud | MQTT and WAGO Cloud: publish, subscribe, commands | `FbPublishMQTT_2` | card |
| WagoAppSparkplug (1) | MQTT Sparkplug B edge node; `FbEdgeNode` takes the connection as `eConnection` in its declaration | `FbEdgeNode` | declared |
| WagoAppHTTP | HTTP and HTTPS GET, POST | `FbHTTPs_Get_2` | card |
| WagoAppJSON | write, parse and change JSON | `Fb_JSON_Writer_01` | card |
| WagoAppMail | e-mail by SMTP, with files | `FbSmtpSendMail` | card |
| WagoAppFTP | FTP, FTPS and FTPES client | `FbFTPS_FileWrite` | card |
| WagoAppSNMP (1) | read, write, traps, own agent values | `FbSnmpManager_Get` | card |
| WagoAppSQL_MySQL | MySQL queries | `FbMySql_Execute` | card |
| WagoAppSQL_MsSQL | Microsoft SQL Server queries | `FbMsSql_Query` | declared |
| WagoAppInfluxDB | time series, InfluxDB 1 and 2 | `FbWriteInfluxV2Measurement` | declared |
| WagoAppSiemensS7Protocol | data blocks of Siemens S7 controllers | `Fb_DB_ReadWrite` | card |
| WagoAppTOPASS | TOPASS client | `FbTOPASS_Client_3` | declared |
| WagoSolWeihenstephan | server for the Weihenstephan standard (beverage and food machines) | `FbWS_WeihenstephanBaseServer` | declared |

## Serial devices

| Library | Use | Start with | Built |
| --- | --- | --- | --- |
| WagoAppCom | basic serial port access | `FbSerialInterface_cpt` | declared |
| WagoAppSerial_3964R_RK512 | 3964R and RK512 | `FbRK512_Active` | declared |
| WagoAppSerial_GENIbus | Grundfos pumps over GENIbus | `FbGENIbusMagna3_Pump` | card |
| WagoAppSerial_ebmBus | ebm-papst fans over ebmBus | `FbEbmBusMaster` | declared |
| WagoAppSerial_Fitron | Fitron devices | `FbFitronMaster` | declared |
| WagoAppSerial_NMEA | NMEA sentences, GPS receivers | `FbNmeaSubscriber` | declared |
| WagoAppSerial_Scanner | barcode readers and simple ASCII telegrams | `FbScanner` | declared |
| WagoAppSerial_Sms | text messages by modem | `FbSimpleSms_8207` | declared |
| WagoAppRFIDReader_phg | phg RFID readers and keypads. `FbSimpleReader` takes a `FbPhgCryptComObject` instance in its declaration | `FbSimpleReader` | declared |

## Energy

| Library | Use | Start with | Built |
| --- | --- | --- | --- |
| WagoAppPowerMeasurement (1) | WAGO 3-phase measurement modules, MID meters | `FbAC_Compact_495` | card |
| WagoAppEnergyDevices (1) | third-party meters, protection relays, inverters, data loggers | `FbPAC4200` | card |
| WagoAppDLMS | DLMS/COSEM meters | `FbSingleData_cpt` | declared |
| WagoAppSunspec (1) | SunSpec inverters over Modbus | `FbSunspecMaster` | declared |
| WagoAppPowerSupply | WAGO 787 power supplies: values and settings | `Fb787_87xGetData` | card |
| WagoAppPvForecast | solar yield forecast from the WAGO Cloud | `FbReceiveForecast` | fails |
| WagoSolMennekes | Mennekes charge point | `FbChargePoint` | declared |

## Function modules

| Library | Use | Start with | Built |
| --- | --- | --- | --- |
| WagoAppStepper (1) | stepper modules 750-670 to -673 | `FbJog_670` | declared |
| WagoAppDCDriveController (1) | DC drive module 750-636 | `FbControlBasic` | declared |
| WagoAppSolenoid | proportional valve modules 750-632, 750-1632 | `FbBasicControl_1632` | declared |
| WagoAppDigitalImpulseInterface | digital impulse interface 750-635 | `FbMainDriver` | declared |
| WagoAppVibrationMonitoring | vibration module 750-645 | `FbConfigurationAndStatus` | declared |
| WagoAppRTC | clock module 750-640 | `FbRtcBaseFunctions` | declared |
| WagoAppSafety | data exchange and diagnosis with safety modules. It is not the safety program | `FbSafetyCom` | declared |

## System

| Library | Use | Start with | Built |
| --- | --- | --- | --- |
| WagoAppTime | time zones, conversions, calendar | `FbElapsedTime` | compatibility.md |
| WagoAppFileDir | files and folders | `FbCheckFileExists` | card |
| WagoAppDatalogger | data logging to a file | `FbDatalogger` | card |
| WagoAppMem | shared memory | `FbSharedMemory_WithReadWrite` | declared |
| WagoAppEvent | system and user events | `FbWagoEventCatcher` | declared |
| WagoAppConfigTool | controller settings: network, NTP, ports, services | `FbGetNtpConfig` | card |
| WagoAppControl | start and stop of applications: ask before using it | `FbWagoApplicationControl` | no |
| WagoAppProcessorLoad | processor load | `FbProcessorLoad` | compatibility.md |
| WagoAppAppLED | user LEDs of the controller | `FbAppLED_SetStatic` | card |
| WagoAppMath | mathematics, suffix `_r` for REAL and `_L` for LREAL | `isWithinTolerance_r` | no |

## Weather and room sensors

| Library | Use | Start with | Built |
| --- | --- | --- | --- |
| WagoAppWeatherForecast | forecast from public web services, account needed | `FbGetOpenWeatherMap` | declared |
| WagoSolHKW (1) | HKW weather station WS-K, Modbus | `FbHKW_WeatherStationCompact` | declared |
| WagoSolElsner | Elsner weather stations | `FbUniversalWeatherStation` | declared |
| WagoSolThies | Thies weather sensors | `FbThiesMaster` | card |
| WagoSolThermokon | Thermokon room units and sensors | `FbThermokonMaster` | declared |
| WagoSolSplusS | S+S Regeltechnik sensors, Modbus | `FbSplusS_Master` | declared |
| WagoSolOppermann | Oppermann sensors, Modbus RTU | `FbOppermannMaster` | declared |
| WagoSolRomutec | Romutec operating units, Modbus RTU | `FbRomutecMaster` | declared |
| WagoSolEAP (1) | EAP room units, Modbus RTU | `FbRBG1` | declared |

## WAGO France

42 libraries of the company WAGO_FR, installed separately. Names and versions read in CODESYS in December 2026, so they are the installed ones. `prg...` names are programs: call them, do not declare them. Descriptions: `get_library_api` with a precise `symbol`. Some need a licence: check before proposing one.

| Library and version | Use | Start with | Built |
| --- | --- | --- | --- |
| WagoApp8217_FR 1.0.5.0 | 4G and SMS of the 750-8217, automatic switch between Ethernet and 4G | `FbSwitchEthernet4G` | no |
| WagoAppBlindModbus_FR 1.0.2.0 | blind module 8003-100/1000-226 on a serial line | `FbBlindMaster` | no |
| WagoAppCAN_FR 1.0.1.0 | CAN configuration and explanations |  | no |
| WagoAppCloud_DigitalTwin_FR 1.0.0.0 | MQTT towards two digital twin platforms | `FbSimpleMQTTImmersive` | no |
| WagoAppCloudConfigurator_FR 1.0.2.0 | MQTT sending configured on screens, with the sampling of WagoAppSampleAdvanced_FR | `FbSimpleNativeMQTT` | no |
| WagoAppCurveModule_FR 1.0.4.0 | logging and curves in SQLite, MySQL, InfluxDB 1 to 3 | `FbSQLite` | no |
| WagoAppDynamicDNS_FR 1.0.5.0 | dynamic DNS. A program, not a block | `prgDynamicDNS` | no |
| WagoAppEcowatt_FR 1.0.2.0 | Ecowatt signal of RTE | `FbEcoWatt` | card |
| WagoAppeDEIE_FR 1.1.3.0 | Enedis eDEIE module of power producers, needs licences | `prgCom_eDEIE` | no |
| WagoAppeDER_FR 1.0.0.0 | EDF eDER module over IEC 61850, needs licences | `prgCom_eDER` | no |
| WagoAppFile_FR 1.0.12.0 | files and folders in one call, CSV read and write | `FuFileCopy` | card |
| WagoAppFilPilote_FR 1.0.1.0 | electric heaters by pilot wire | `FbFilPilote` | card |
| WagoAppFTP_FR 1.0.3.0 | sending of files by FTP, FTPS, FTPES, SFTP, cyclic or manual, with clean-up | `FbFtpManagement` | no |
| WagoAppHTTPsAPI_FR 1.0.4.0 | HTTPS server side: answers GET and POST requests | `FbGetPostHttps` | no |
| WagoAppHTTPSExtended_FR 1.0.5.0 | HTTPS client: GET, POST, PUT, DELETE, file download | `FbHttpsGet` | card |
| WagoAppHVACVisu_FR 1.0.0.0 | ready screen elements for HVAC, no block |  | no |
| WagoAppIntesisGateway_FR 1.0.2.0 | air conditioners through an Intesis gateway | `FbIntesisGateway` | card |
| WagoAppIntruderDetection_FR 1.0.2.0 | contacts with end-of-line resistors | `FbIntruderDetection` | card |
| WagoAppLoRaWAN_FR 1.0.1.0 | LoRaWAN sensors through a ChirpStack server | `PrgLoRaWANChirpStack` | no |
| WagoAppMath_FR 1.0.0.0 | signals, hysteresis, dead band, rounding | `FbHysteresis` | card |
| WagoAppModBusCoupler_FR 1.0.6.0 | makes the controller a Modbus coupler of its I/O | `prgModbus` | no |
| WagoAppModbusGateway_FR 1.0.3.0 | gateway from Modbus TCP to serial Modbus | `FbMultiModbusGateway` | no |
| WagoAppModbusMaster_FR 1.0.5.0 | Modbus master configured on screens | `FbIOScanning_Ethernet` | card |
| WagoAppPermut2Pumps_FR 1.0.1.0 | changeover of two pumps | `FbPermut2Pumps` | card |
| WagoAppPLCInfos_FR 1.0.10.0 | controller information, NTP, firewall, public IP, GSM | `FbSystemInfo` | card |
| WagoAppRegin_FR 1.0.9.0 | Regin controllers, Modbus TCP or serial | `FbReginComEthernet` | no |
| WagoAppSampleAdvanced_FR 1.0.7.0 | sampling of channels for the loggers of other `_FR` libraries | `PrgSample` | no |
| WagoAppScadaFile_FR 1.0.0.0 | writes a Modbus table file for a SCADA | `FbModbusTable_Generic` | no |
| WagoAppScanKbus_FR 1.0.10.0 | reads the module list of the local bus without configuration | `FbScanKbus_Base` | no |
| WagoAppScanKbusCoupler_FR 1.0.3.0 | same on a Modbus TCP coupler | `FbCoupler` | no |
| WagoAppSunblindBox_FR 1.0.10.0 | sunblind box 899-632/501-000 | `FbSunblindBoxCommunication` | no |
| WagoAppTeleinfo_FR 1.0.7.0 | Enedis meter, TIC output | `FbTeleInfoBasic` | card |
| WagoAppTeltonika_FR 1.0.3.0 | SMS and GPS through a Teltonika router | `FbSms` | no |
| WagoAppTopkapi_FR 1.0.1.0 | writes the variable file for the Topkapi SCADA | `prgTopkapi_file` | no |
| WagoAppTransferFileFromVisu_FR 1.0.8.0 | upload and download of files from the WebVisu | `prgTransferFile` | no |
| WagoAppVisuDialogs_FR 1.0.4.0 | user management and dialogs of the visualization | `FbUserAction` | no |
| WagoAppVPN_FR 1.0.1.0 | OpenVPN start and stop | `FbCommandOpenVPN` | card |
| WagoSolAlarms_FR 1.0.6.0 | alarms in SQLite with screens, SMS and mail | `FbAlarmSimple` | no |
| WagoSolEasyConfig_FR 2.1.2.0 | configurable application for HVAC, blinds, DALI | `PrgHVAC` | no |
| WagoSolEnergyLogger_FR 1.0.8.0 | energy logger application | `prgCounters` | no |
| WagoSolFastWater_FR 1.1.5.0 | lifting station application | `prgRelevage` | no |
| WagoSolScheduler_FR 1.0.11.0 | weekly schedules set on screens | `FbScheduleWeekly` | no |
## Not listed

- `WagoSys...` and `WagoTypes...`: lower layers used by the libraries above. Use them only when a WagoApp block does not do the job.

## Names

```
WagoAppBuilding: FbAdvanceWeatherProtection FbAdvancedLatchingRelay FbBasicWeatherProtection FbCalculateSunPosition FbCalculateSunriseSunset FbControlLightScene FbControlSunshadeScene FbDimDoubleButton FbDimSingleButton FbEvaluateMultipleClicks FbEvaluateShortLongPress FbEvaluateShortLongPress_1
WagoAppBuilding: FbEvaluateSingleButton FbEvaluateSingleButton_1 FbFrostAlarm FbHysteresis FbLatchingRelay FbLightControlSegments FbLightControl_02_Segments FbLightControl_03_Segments FbLowPassFilter FbLowPassFilterAI FbLowPassFilterBus FbLowPassFilterTemp
WagoAppBuilding: FbMacroAutomaticLights FbMacroConstantLightControl FbMacroDaylightDependentLighting FbMacroLightControl FbMacroStairwellLightControl FbMacroTwilightControl FbOperatingHours_01 FbPresenceSensor FbSunshadeActuator FbSunshadeAutomaticSolarControl FbSunshadeAutomaticTwilightControl FbSunshadeControlSegments
WagoAppBuilding: FbSunshadeControl_02_Segments FbSunshadeControl_03_Segments FbSunshadeCoolingSupport FbSunshadeHeatingSupport FbSunshadeSlatTracking FbWindAlarm Fu10Point Fu2Point Fu4Point FuAI FuAI_Temp FuAO
WagoAppBuilding: FuGetLightSceneValue FuMUX_2_Sunshade FuMUX_3_Sunshade FuTypSunshade FuTypSunshadePosition FuTypSunshadeSegmentControl
WagoAppBuildingHVAC: Fb2BoilerStrategy Fb2LevelBoiler Fb2PointDamper Fb2PointDriver Fb2PointSingleRoomController FbAnalog3Point FbAntiLegionella FbAntifreezeAir FbAntifreezeWater FbAveragedOutsideTemperature FbBlinker FbBlockingProtectionAnalog
WagoAppBuildingHVAC: FbCalculatedSupplyTemperature FbCalculatedTemperatureCooling FbCascadeController FbCollectiveMalfunction FbContinuousDamper FbContinuousDriver FbCoolingCharacteristics FbDHWController FbDampedTemperature FbEnthalpy FbFan_1Level FbFan_2Level
WagoAppBuildingHVAC: FbFan_3Level FbFan_FC FbFilterMonitoring FbGlobalMalfunction FbHeatingCharacteristics FbHumidifier FbHxControl FbHxControlVisu FbHysteresis FbImpulseCounter FbLimitController FbLowPassFilter
WagoAppBuildingHVAC: FbLowPassFilterAI FbLowPassFilterBus FbLowPassFilterTemp FbMinFreshAir FbMinMidMax FbModulatingBoiler FbOperatingHours_01 FbOptimizedSupplyTemperature FbPIDController FbPIDController2PIDSets FbPIDSingleRoomController FbPWM
WagoAppBuildingHVAC: FbPickerTime FbPlateHeatExchanger FbPump FbPumpFC FbRamp FbRedundancyUnits FbRotaryHeatExchanger FbRunAroundCoil FbSequenceController FbSequenceCooling FbSequenceDehumidifying FbSequenceEnergyRecovery
WagoAppBuildingHVAC: FbSequenceHeating FbSequenceHumidifying FbSequenceMixedAir FbStartStop FbStartStopCoolingCircuit FbStartStopHeatingCircuit FbStartStopOptimization FbSummerNightVentilation FbTCAController FbTemperatureOverride FbValveAndPump FbVolumeFlowRegulator
WagoAppBuildingHVAC: Fu2Point Fu4Point FuAI FuAI_Temp FuAO FuKTY FuStatus FuSummerCompensation Fu_TimeToString
WagoAppBuildingHVAC_BACnet: FbBACnet2BoilerStrategy FbBACnet2LevelBoiler FbBACnet2PointDamper FbBACnet2PointDriver FbBACnet2PointSingleRoomController FbBACnetAnalog3Point FbBACnetAntiFreezeAir FbBACnetAntiFreezeWater FbBACnetAntiLegionella FbBACnetAveragedOutsideTemperature FbBACnetBinaryFault FbBACnetBlockingProtectionAnalog
WagoAppBuildingHVAC_BACnet: FbBACnetCalculatedSupplyTemperature FbBACnetCalculatedTemperatureCooling FbBACnetCascadeController FbBACnetCascadeControllerLoop FbBACnetCheckPIDconfig FbBACnetCollectiveMalfunction FbBACnetContinuousDamper FbBACnetContinuousDriver FbBACnetCoolingCharacteristics FbBACnetDHWController FbBACnetDampedTemperature FbBACnetDampedTemperature_sml
WagoAppBuildingHVAC_BACnet: FbBACnetEasyAnalogDriver FbBACnetEasyAnalogDriver_ext FbBACnetEasyBinaryDriver FbBACnetEasyBinaryDriver_ext FbBACnetEnthalpy FbBACnetFan1Level FbBACnetFan2Level FbBACnetFan3Level FbBACnetFanFC FbBACnetFilterMonitoring FbBACnetGlobalMalfunction FbBACnetHeatingCharacteristics
WagoAppBuildingHVAC_BACnet: FbBACnetHumidifier FbBACnetHxControl FbBACnetHxControlVisu FbBACnetHysteresis FbBACnetImpulseCounter FbBACnetLimitController FbBACnetLimitControllerLoop FbBACnetLowPassFilter FbBACnetLowPassFilter_ext FbBACnetLowPassFilter_sml FbBACnetMinFreshAir FbBACnetMinMidMax
WagoAppBuildingHVAC_BACnet: FbBACnetModulatingBoiler FbBACnetOperatingHours FbBACnetOptimizedSupplyTemperature FbBACnetPIDController FbBACnetPIDController2PIDSets FbBACnetPIDController2PIDSetsLoop FbBACnetPIDControllerLoop FbBACnetPIDSingleRoomController FbBACnetPWM FbBACnetPlateHeatExchanger FbBACnetPump FbBACnetPumpFC
WagoAppBuildingHVAC_BACnet: FbBACnetRamp FbBACnetRotaryHeatExchanger FbBACnetRunAroundCoil FbBACnetSequenceController FbBACnetSequenceControllerLoop FbBACnetSequenceCooling FbBACnetSequenceDehumidifying FbBACnetSequenceEnergyRecovery FbBACnetSequenceHeating FbBACnetSequenceHumidifying FbBACnetSequenceMixedAir FbBACnetSetpointAnalog
WagoAppBuildingHVAC_BACnet: FbBACnetSetpointBinary FbBACnetSetpointMultistate FbBACnetStartStop FbBACnetStartStopCoolingCircuit FbBACnetStartStopHeatingCircuit FbBACnetStartStopOptimization FbBACnetSummerCompensation FbBACnetSummerNightVentilation FbBACnetTCAController FbBACnetTemperatureOverride FbBACnetValveAndPump FbBACnetVolumeFlowRegulator
WagoAppBuildingHVAC_BACnet: FbPickerTime FbPlateHeatExchanger FbResultDescriptionVisualizer FbSmoothing FuBACnetPriority
WagoAppControlSuite: FbAutoTuneControlContinous_01 FbAutoTuneControlContinous_03 FbAutoTuneControlPWM_01 FbAutoTuneControlPWM_03 FbAverageMovingFilter FbControlledSystemIdentification_01 FbDelay FbHysteresis_01 FbRamp_01 FbSaturation FbTemperatureControlContinous_01 FbTemperatureControlContinous_03
WagoAppControlSuite: FbTemperatureControlPWM_01 FbTemperatureControlPWM_03 Fb_D Fb_I Fb_P Fb_PID Fb_PID_01 Fb_PT1 Fb_PWM_01 FuControllerParameterCalculation_PTn FuDeadZone
WagoAppScheduler: FbBaseHolidaySwitch FbBasePriorityTimeSwitch FbBaseTimeSwitch FbMultipleScheduleWeekly FbMultipleSpecialPeriod FbPublicHoliday FbScheduleWeekly FbScheduler FbSpecialPeriod FbTemporalExpression FbWeekend FuAnyEasterHoliday
WagoAppScheduler: FuDayOfPrayerAndRepentanceDate FuDecodeStatusByte FuEasterDate FuEasterOffset FuIsDayOfPrayerAndRepentance FuIsDaylightSavingTimeEU FuIsEaster FuShowStatusByte
WagoAppColorConverter: FbCalculateStepFader FbChaser FbColorCrossFader FbColorFader FbColorMixer FbFadeGenerator FbRecallColorPalette FbSEQ_GEN FbSaveColorPalette FuCOLOR_to_RGB FuHTML_COLOR_to_RGB FuRGB_to_COLOR
WagoAppColorConverter: FuRGB_to_HTML_COLOR FuRGB_to_TEMP FuRGB_to_XYZ FuRGB_to_Yxy FuTEMP_to_RGB FuTRGB_to_COLOR FuTypRGB FuTypXYZ FuTypYxy FuXYZ_to_RGB FuXYZ_to_Yxy FuYxy_to_RGB
WagoAppColorConverter: FuYxy_to_XYZ
WagoSolRoomApp: FbHVAC_ControlSegments
WagoSolSolutionBuilder: FbModbusActiveConnection FbModbusMultiServer FbModbusMultipleConnections FbRecipeManagement Fu2WordToReal FuSwapBytesOfWord
WagoAppDALI: FbButtonStuck FbCfgAutoTest FbCfgEmergencyLighting FbCfgMultiSensorType1 FbCfgMultiSensorType2 FbCfgPushbuttonSensorType1 FbCfgPushbuttonSensorType2 FbControlEmergencyLighting FbDaliAbsoluteInputSensorIT2 FbDaliActiveEnergyAndPower FbDaliActualLevelControlGears FbDaliAddressingControlGears
WagoAppDALI: FbDaliAddressingStandardSensor FbDaliApparentEnergyAndPower FbDaliChangeAddressControlGears FbDaliChangeAddressStandardSensor FbDaliColourTemperatureDayCurve FbDaliCommandsControlDevices FbDaliCommandsControlGears FbDaliConfigControlGears FbDaliConfigGroupControlGears FbDaliConfigSceneControlGears FbDaliConstantLightControl FbDaliControlGearDiagnosticsAndMaintenance
WagoAppDALI: FbDaliDiagnosticControlGears FbDaliDimDayCurve FbDaliDimDoubleButton FbDaliDimSingleButton FbDaliGeneralPurposeSensorIT6 FbDaliIdentifyControlGears FbDaliIdentifyStandardSensor FbDaliLatchingRelay FbDaliLightSensorIT4 FbDaliLightSourceDiagnosticsAndMaintenance FbDaliLoadSideEnergyAndPower FbDaliMacroCommandsControlDevices
WagoAppDALI: FbDaliMacroCommandsControlGears FbDaliMaster FbDaliMemoryBankControlGears FbDaliMemoryBankStandardSensor FbDaliOperatingHours FbDaliPresenceSensorIT3 FbDaliPushButtonSensorIT1 FbDaliPushButtonSensorIT1_Feedback FbDaliRecallColourTemperature FbDaliRecallPrimary FbDaliRecallRGBWAF FbDaliRecallScene
WagoAppDALI: FbDaliRecall_XY_Coordinate FbDaliRestoreActualLevel FbDaliSendDimValue FbDaliSendFadeRate FbDaliSendFadeTime FbDaliSensorLight FbDaliSensorLightPresence FbDaliSensorLightPresencePushbutton2 FbDaliSensorPresence FbDaliSensorPushbutton4 FbDaliSensorPushbutton4_Feedback FbDaliSensorPushbutton8
WagoAppDALI: FbDaliStandardSensor FbDaliStandardSensorHighResolution FbDaliStoreActualLevelAsScene FbDaliSwitchOnOff FbDaliSwitchPowerSupply FbDaliUniversalSensorIT0 FbDaliWriteColourTemperatureScene FbDaliWrite_XY_CoordinateScene FbDaliWritelRGBWAF_Scene FbDurationTest FbFunctionTest FbMultiSensorType1
WagoAppDALI: FbMultiSensorType2 FbOperationTimeEmergencyLighting FbPushbuttonSensorType1 FbPushbuttonSensorType2 FbRawDataPushbuttonSensorType1 FbRawDataPushbuttonSensorType2 FbReadFactorySettings FbStatusEmergencyLighting FuDaliDimValue FuDayCurve FuLuxLevelSensorType2 FuPercentDimValue
WagoAppDALI: FuTypBallast FuTypMultiSensorType1 FuTypMultiSensorType2 FuTypPushButtonSensorType1 FuTypPushbuttonSensorType2
WagoAppKNX: FbBinaryInput_1Button_Dimming FbBinaryInput_1Button_Sunblind FbBinaryInput_2Button_Dimming FbBinaryInput_2Button_Sunblind FbDPT_1_Bit FbDPT_1_Byte FbDPT_2_Bit FbDPT_2_Byte FbDPT_4_Bit FbDPT_4_Byte FbDPT_6_Byte FbDPT_8_Byte
WagoAppKNX: FbDPT_Ack FbDPT_Ack_pro FbDPT_ActiveEnergy FbDPT_ActiveEnergy_V64_pro FbDPT_ActiveEnergy_pro FbDPT_ActuatorConnectType_pro FbDPT_Angle FbDPT_Angle_pro FbDPT_ApparantEnergy FbDPT_ApparantEnergy_V64_pro FbDPT_ApparantEnergy_kVAh FbDPT_ApparantEnergy_kVAh_pro
WagoAppKNX: FbDPT_ApparantEnergy_pro FbDPT_Beaufort_Wind_Force_Scale_pro FbDPT_Bool FbDPT_Bool_Control FbDPT_Bool_Control_pro FbDPT_Bool_pro FbDPT_BuildingMode_pro FbDPT_Char_8859_1_pro FbDPT_Char_ASCII_pro FbDPT_Colour_RGB_pro FbDPT_CombinedInfoOnOff_pro FbDPT_Control_Dimming
WagoAppKNX: FbDPT_Control_Dimming_pro FbDPT_DateTime_pro FbDPT_Date_pro FbDPT_DeltaTime100Msec FbDPT_DeltaTime100Msec_pro FbDPT_DeltaTime10Msec FbDPT_DeltaTime10Msec_pro FbDPT_DeltaTimeHrs FbDPT_DeltaTimeHrs_pro FbDPT_DeltaTimeMin FbDPT_DeltaTimeMin_pro FbDPT_DeltaTimeMsec
WagoAppKNX: FbDPT_DeltaTimeMsec_pro FbDPT_DeltaTimeSec FbDPT_DeltaTimeSec_pro FbDPT_Enable FbDPT_Enable_pro FbDPT_FlowRate_m3_h FbDPT_FlowRate_m3_h_pro FbDPT_HVACMode_pro FbDPT_LanguageCodeAlpha2_ASCII_pro FbDPT_OccMode_pro FbDPT_Occupancy FbDPT_Occupancy_pro
WagoAppKNX: FbDPT_OpenClose FbDPT_OpenClose_pro FbDPT_Percent_V16 FbDPT_Percent_V16_pro FbDPT_Percent_V8 FbDPT_Percent_V8_pro FbDPT_Rain_Amount FbDPT_Rain_Amount_pro FbDPT_ReactiveEnergy FbDPT_ReactiveEnergy_V64_pro FbDPT_ReactiveEnergy_kVARh FbDPT_ReactiveEnergy_kVARh_pro
WagoAppKNX: FbDPT_ReactiveEnergy_pro FbDPT_Reset FbDPT_Reset_pro FbDPT_Scaling FbDPT_Scaling_pro FbDPT_SceneControl FbDPT_SceneControl_pro FbDPT_SceneInfo_pro FbDPT_SceneNumber FbDPT_SceneNumber_pro FbDPT_SensorSelect_pro FbDPT_Start
WagoAppKNX: FbDPT_Start_pro FbDPT_State FbDPT_State_pro FbDPT_StatusGen_pro FbDPT_Step FbDPT_Step_pro FbDPT_String_ASCII_pro FbDPT_Switch FbDPT_Switch_Control FbDPT_Switch_Control_pro FbDPT_Switch_pro FbDPT_Tariff
WagoAppKNX: FbDPT_Tariff_pro FbDPT_TimeOfDay_pro FbDPT_TimePeriod100Msec FbDPT_TimePeriod100Msec_pro FbDPT_TimePeriod10Msec FbDPT_TimePeriod10Msec_pro FbDPT_TimePeriodHrs FbDPT_TimePeriodHrs_pro FbDPT_TimePeriodMin FbDPT_TimePeriodMin_pro FbDPT_TimePeriodMsec FbDPT_TimePeriodMsec_pro
WagoAppKNX: FbDPT_TimePeriodSec FbDPT_TimePeriodSec_pro FbDPT_Trigger FbDPT_Trigger_pro FbDPT_UpDown FbDPT_UpDown_pro FbDPT_Value_1_Count FbDPT_Value_1_Count_pro FbDPT_Value_1_Ucount FbDPT_Value_1_Ucount_pro FbDPT_Value_2_Count FbDPT_Value_2_Count_pro
WagoAppKNX: FbDPT_Value_2_Ucount FbDPT_Value_2_Ucount_pro FbDPT_Value_4_Count FbDPT_Value_4_Count_pro FbDPT_Value_4_Ucount FbDPT_Value_4_Ucount_pro FbDPT_Value_Absolute_Temperature FbDPT_Value_Absolute_Temperature_pro FbDPT_Value_AirQuality FbDPT_Value_AirQuality_pro FbDPT_Value_Common_Temperature FbDPT_Value_Common_Temperature_pro
WagoAppKNX: FbDPT_Value_Energy FbDPT_Value_Energy_pro FbDPT_Value_Humidity FbDPT_Value_Humidity_pro FbDPT_Value_Lux FbDPT_Value_Lux_pro FbDPT_Value_Power FbDPT_Value_Power_pro FbDPT_Value_Pres FbDPT_Value_Pres_pro FbDPT_Value_Temp FbDPT_Value_Temp_F
WagoAppKNX: FbDPT_Value_Temp_F_pro FbDPT_Value_Temp_pro FbDPT_Value_Tempa FbDPT_Value_Tempa_pro FbDPT_Value_Tempd FbDPT_Value_Tempd_pro FbDPT_Value_Time1 FbDPT_Value_Time1_pro FbDPT_Value_Time2 FbDPT_Value_Time2_pro FbDPT_Value_Volt FbDPT_Value_Volt_pro
WagoAppKNX: FbDPT_Value_Wsp FbDPT_Value_Wsp_kmh FbDPT_Value_Wsp_kmh_pro FbDPT_Value_Wsp_pro FbDPT_Window_Door FbDPT_Window_Door_pro FbDimmSignal FbDimming_BinaryInput1Button FbKNX_BinaryInput_Switch_1 FbKNX_BinaryInput_Switch_16 FbKNX_BinaryInput_Switch_8 FbKNX_Dali_753_647_Dimm
WagoAppKNX: FbKNX_DimmSwitch_Evaluation FbKNX_Dimm_actuator_1 FbKNX_Dimm_actuator_16 FbKNX_Dimm_actuator_8 FbKNX_Master FbKNX_Sunblind_actuator_1 FbKNX_Sunblind_actuator_16 FbKNX_Sunblind_actuator_8 FbKNX_Switch_actuator_1 FbKNX_Switch_actuator_16 FbKNX_Switch_actuator_8 FbKNX_TimeStamp_DPTDateTime
WagoAppKNX: FbKNX_TimeStamp_DPTTime_and_DPTDate FbMoveSignal FbSunshade_BinaryInput1Button FbSwitching_BinaryInput1Button Fu2BYTE_to_Real FuFiltertable_Checksum FuPhyAddress FuReal_to_2BYTE Fu_TimeToString
WagoAppEnocean: ESP3_Parser FBD2010C_NodOn_PilotWire FbBaseA502xx_TempSensor FbBaseA504xx_TempHumiditySensor FbBaseA506xx_LightSensor FbBaseA507xx_OccupancySensor FbBaseA508xx_LightTempOccupancySensor FbBaseA509xx_GasSensor FbBaseA510xx_RoomOperatingPanel FbBaseA512xx_AutomatedMeterReading FbBaseA512xx_TempSensor FbBaseA530xx_SingleInputContact
WagoAppEnocean: FbBaseD211xx_RoomOperatingPanel FbBaseD2YYxx_SmartAck FbBaseF602xx_RockerSwitch_2_Rocker FbBaseF603xx_RockerSwitch_4_Rocker FbBaseF604xx_KeyCardActivatedSwitch FbBaseF610xx_WindowHandle FbBaseShowID FbBidirectional FbBidirectional_4BS FbConfigFilterChannel FbConfigGateway_STC65 FbConfig_STC65
WagoAppEnocean: FbD10710_PeopleCounter FbD2010A FbD2010B FbD2010C FbD2010E FbD2010F FbD2010F_NodOn_Multifunction FbD20112 FbD20112_NodOn_Lighting FbD2030A FbD20500_Blind FbD20500_NodOn_RollerShutter_Module
WagoAppEnocean: FbD21500_PeopleActivityCounter FbD24100 FbDeleteSensorFromFilterChannel FbDevice FbESP3_SmartAck FbEnOceanDevice_A5_D5_F6 FbEnOcean_750_940_RS485 FbEnOcean_FillMbx_SMACK FbEnOcean_WriteFilterStatus FbEnoceanA50201_TempSensor FbEnoceanA50202_TempSensor FbEnoceanA50203_TempSensor
WagoAppEnocean: FbEnoceanA50204_TempSensor FbEnoceanA50205_TempSensor FbEnoceanA50206_TempSensor FbEnoceanA50207_TempSensor FbEnoceanA50208_TempSensor FbEnoceanA50209_TempSensor FbEnoceanA5020A_TempSensor FbEnoceanA5020B_TempSensor FbEnoceanA50210_TempSensor FbEnoceanA50211_TempSensor FbEnoceanA50212_TempSensor FbEnoceanA50213_TempSensor
WagoAppEnocean: FbEnoceanA50214_TempSensor FbEnoceanA50215_TempSensor FbEnoceanA50216_TempSensor FbEnoceanA50217_TempSensor FbEnoceanA50218_TempSensor FbEnoceanA50219_TempSensor FbEnoceanA5021A_TempSensor FbEnoceanA5021B_TempSensor FbEnoceanA50220_TempSensor FbEnoceanA50230_TempSensor FbEnoceanA502xx_TempSensor FbEnoceanA50401_TempHumiditySensor
WagoAppEnocean: FbEnoceanA50402_TempHumiditySensor FbEnoceanA50403_TempHumiditySensor FbEnoceanA50501_BarometricSensor FbEnoceanA50601_LightSensor FbEnoceanA50602_LightSensor FbEnoceanA50603_LightSensor FbEnoceanA50701_OccupancySensor FbEnoceanA50702_OccupancySensor FbEnoceanA50703_OccupancySensor FbEnoceanA50801_LightTempOccupancySensor FbEnoceanA50802_LightTempOccupancySensor FbEnoceanA50803_LightTempOccupancySensor
WagoAppEnocean: FbEnoceanA50902_CO2_Sensor FbEnoceanA50904_CO2_Sensor FbEnoceanA50905_VOC_Sensor FbEnoceanA50906_Radon FbEnoceanA50907_Particles FbEnoceanA50908_PureCO2_Sensor FbEnoceanA51001_RoomOperatingPanel FbEnoceanA51002_RoomOperatingPanel FbEnoceanA51003_RoomOperatingPanel FbEnoceanA51004_RoomOperatingPanel FbEnoceanA51005_RoomOperatingPanel FbEnoceanA51006_RoomOperatingPanel
WagoAppEnocean: FbEnoceanA51007_RoomOperatingPanel FbEnoceanA51008_RoomOperatingPanel FbEnoceanA51009_RoomOperatingPanel FbEnoceanA5100A_RoomOperatingPanel FbEnoceanA5100B_RoomOperatingPanel FbEnoceanA5100C_RoomOperatingPanel FbEnoceanA5100D_RoomOperatingPanel FbEnoceanA51010_RoomOperatingPanel FbEnoceanA51011_RoomOperatingPanel FbEnoceanA51012_RoomOperatingPanel FbEnoceanA51013_RoomOperatingPanel FbEnoceanA51014_RoomOperatingPanel
WagoAppEnocean: FbEnoceanA51015_RoomOperatingPanel FbEnoceanA51016_RoomOperatingPanel FbEnoceanA51017_RoomOperatingPanel FbEnoceanA51018_RoomOperatingPanel FbEnoceanA51019_RoomOperatingPanel FbEnoceanA51022_RoomOperatingPanel FbEnoceanA51023_RoomOperatingPanel FbEnoceanA510xx_RoomOperatingPanel FbEnoceanA51101_LightingController FbEnoceanA51200_Counter FbEnoceanA51201_Electricity FbEnoceanA51202_Gas
WagoAppEnocean: FbEnoceanA51203_Water FbEnoceanA51204_TempLoadSensor FbEnoceanA51205_TempContainerSensor FbEnoceanA51301_WeatherStation FbEnoceanA51302_SunIntensity FbEnoceanA51303_DateExchange FbEnoceanA51304_TimeDateExchange FbEnoceanA51305_DirectionExchange FbEnoceanA51306_GeographicPositionExchange FbEnoceanA51310_SunPositionRadiation FbEnoceanA513XX_Universal FbEnoceanA51401_Window_DoorSensor
WagoAppEnocean: FbEnoceanA51402_Window_DoorSensor FbEnoceanA51403_Window_DoorSensor FbEnoceanA51404_Window_DoorSensor FbEnoceanA51405_Window_DoorSensor FbEnoceanA51406_Window_DoorSensor FbEnoceanA51407_Window_DoorSensor FbEnoceanA51408_Window_DoorSensor FbEnoceanA51409_Window_DoorSensor FbEnoceanA5140A_Window_DoorSensor FbEnoceanA52001_BatteryPoweredActuator FbEnoceanA52002_BasicActuator FbEnoceanA52003_LinePoweredActuator
WagoAppEnocean: FbEnoceanA52004_HeatingRadiatorValve FbEnoceanA52006_HarvestingPoweredActuator FbEnoceanA52012_TempControllerInput FbEnoceanA53001_SingleInputContactBateryMonitor FbEnoceanA53002_SingleInputContact FbEnoceanA53003_DigitalInputWakeTemp FbEnoceanA53004_DigitalInput8bits FbEnoceanA53701_DemandResponse FbEnoceanBase FbEnoceanD21101_RoomOperatingPanel FbEnoceanD21102_RoomOperatingPanel FbEnoceanD21103_RoomOperatingPanel
WagoAppEnocean: FbEnoceanD21104_RoomOperatingPanel FbEnoceanD21105_RoomOperatingPanel FbEnoceanD21106_RoomOperatingPanel FbEnoceanD21107_RoomOperatingPanel FbEnoceanD21108_RoomOperatingPanel FbEnoceanD211xx_RoomOperatingPanel FbEnoceanD2FEFE_RoomOperatingPanel FbEnoceanD50001_SingleInputContact FbEnoceanF60201_RockerSwitch_2_Rocker FbEnoceanF60202_RockerSwitch_2_Rocker FbEnoceanF60301_RockerSwitch_4_Rocker FbEnoceanF60302_RockerSwitch_4_Rocker
WagoAppEnocean: FbEnoceanF60401_KeyCardActivatedSwitch FbEnoceanF60402_KeyCardActivatedSwitchERP2 FbEnoceanF61000_WindowHandle FbEnoceanF61001_WindowHandle_ERP2 FbEnoceanSerial FbEnoceanShowID FbEnoceanShowID_EEP FbEnoceanShowPushButtonID FbEnocean_1BS_Receive FbEnocean_1BS_Send FbEnocean_4BS_Bidirectional FbEnocean_4BS_Receive
WagoAppEnocean: FbEnocean_4BS_Send FbEnocean_750_642 FbEnocean_MSC_Receive FbEnocean_MSC_Send FbEnocean_RPS_Receive FbEnocean_RPS_Send FbEnocean_STC65_RS485_EVC FbEnocean_STC65_RS485_EVC_Config FbEnocean_VLD_Receive FbEnocean_VLD_Send FbEnocean_WriteBaseId_750_940 FbFillSmartAckMailbox
WagoAppEnocean: FbFilterTableChannel_STC65 FbGateway FbLearnByButton FbLearnByDeviceID FbManageFilterList_750_940 FbManageSmartAckFilterTable FbReadFilterState FbReadGatewayChipBaseID FbReadGatewayConfig FbReadGatewayFirmwareVersion FbReadGatewayStationAddress FbReadSensorFilterChannel
WagoAppEnocean: FbReceiver FbReceiver_1BS FbReceiver_4BS FbReceiver_RPS FbShow_ID_ByClick FbSmartAckLearnByButton FbTransmitter FbWriteGatewayConfig Fb_EnOceanCom ASCIIByte_TO_HEXByte ByteOffset Bytes_To_Word
WagoAppEnocean: CalculateCrc8 CalculateCrc8_Two_Arrays FuByteID FuEnocean_2Point FuEnocean_4Point FuEnocean_LinearValue_X FuEnocean_STC65_Send_ID FuFW_STC65 FuFanspeed FuSetDevice_ID FuSetStatusField FuSetpointCorrection
WagoAppEnocean: FuSetpointOffset HexArray_To_ByteArray Hex_To_Byte RbIsEmpty RbIsFull RbPop RbPush RbReset
WagoAppMP_Bus: FbAddJob2List FbIncreaseJobTail FbMpBus22Rxxx_19_1 FbMpBusActuator FbMpBusAddressing FbMpBusCommand FbMpBusConfigDataPoolValues FbMpBusDamperAndLinearActuator FbMpBusDamperAndValveActuator_MPL FbMpBusDataPoolValues FbMpBusDevice FbMpBusEPIV_2way_valve
WagoAppMP_Bus: FbMpBusEPIV_6way_valve FbMpBusEnergyValve FbMpBusEnergyValve_TEM FbMpBusFlowMeter FbMpBusGenericDataTransfer FbMpBusGetDataPoolValues FbMpBusHandler FbMpBusPTH_Sensor FbMpBusP_Sensor FbMpBusRoomSensor FbMpBusSensor FbMpBusSetDataPoolValues
WagoAppMP_Bus: FbMpBusSmokeDamper FbMpBusTHC24 FbMpBusThermalEnergyMeter FbMpBusUST3 FbMpBusUST5 FbMpBusVAV_Universal FbMpBusVav FbMpBusWindow FbMpBus_PEEK FbMpBus_POKE FbMpBus_x_22RTx_19xxx_1 FbMpbusCommunication
WagoAppMP_Bus: FbMpbusMaster FbWord2Bytes FuBytes2Word FuMakeStartByte FuWord2Dword Fu_NI1000 Fu_NI1000_LuS Fu_NTC10K Fu_NTC5K Fu_PT1000
WagoAppSMI: FbSMI_Addressing FbSMI_Diagnostic FbSMI_Down FbSMI_Master FbSMI_Motor FbSMI_Move_Pos FbSMI_Move_Pos1 FbSMI_Move_Pos2 FbSMI_Move_Pos_Turn FbSMI_Read_Par FbSMI_Read_Pos FbSMI_Read_Pos1
WagoAppSMI: FbSMI_Read_Pos2 FbSMI_Read_Syn FbSMI_SlaveAdr_Write FbSMI_SlaveId_Read FbSMI_SlaveId_Search FbSMI_Step_Down FbSMI_Step_Up FbSMI_Stop FbSMI_SystemImage FbSMI_Up FbSMI_Write_Par FbSMI_Write_Pos1
WagoAppSMI: FbSMI_Write_Pos2
WagoAppM_Bus: FbMBusCommunication FbMBusElectricity FbMBusGeneral FbMBusHeat FbMBusMaster FbMBusMeter FbMBusMultiTel FbMBusProtocol FbMBusRawData FbMBusScanID FbMBusSendData FbMBusStatus
WagoAppM_Bus: FbMBusWater FbMbusStatistic FbUnitConverter FbUnitConverter_LREAL FuUnitConverter
WagoAppASi: FbGeneralCommand FbMainAS_Interface FbReadAnalogInput_7_3
WagoAppDMX: FbDmxMaster FbDmxSlave FuDmxGetChannel FuDmxSetChannel
WagoAppIOLink: FbIOL_Base FbIOL_Call FbIOL_ConfigurationAndStatus FbIOL_M_Configuration FbIOL_MasterConfiguration FbIOL_MasterConfiguration_1657 FbIOL_PortData FuCalculatePortSize FuConvertIM0
WagoAppHART: FbHART_CMD0 FbHART_CMD1 FbHART_CMD11 FbHART_CMD12 FbHART_CMD13 FbHART_CMD14 FbHART_CMD15 FbHART_CMD16 FbHART_CMD17 FbHART_CMD18 FbHART_CMD19 FbHART_CMD2
WagoAppHART: FbHART_CMD3 FbHART_CMD33 FbHART_CMD34 FbHART_CMD35 FbHART_CMD38 FbHART_CMD40 FbHART_CMD44 FbHART_CMD45 FbHART_CMD46 FbHART_CMD48 FbHART_CMD50 FbHART_CMD51
WagoAppHART: FbHART_CMD53 FbHART_CMD6 FbHART_CMD9 FbHART_CMDCustom FbHART_Current FbHART_FDT
WagoAppCanLayer2: FbCanErrorInfo FbCanL2Close FbCanL2Open FbCanL2Reset FbCanRx11BitFrame FbCanRx11BitFrameAll FbCanRx29BitFrame FbCanRx29BitFrameAll FbCanRxTotal_11Bit FbCanRxTotal_29Bit FbCanSetLed FbCanTx11BitFrame
WagoAppCanLayer2: FbCanTx29BitFrame
WagoAppCanOpen: CIA405_GET_KERNEL_STATE CIA405_GET_LOCAL_NODE_ID CIA405_GET_STATE CIA405_NMT CIA405_RECV_EMCY CIA405_RECV_EMCY_DEV CIA405_SDO_READ4 CIA405_SDO_READxx CIA405_SDO_WRITE4 CIA405_SDO_WRITExx FbCanOpenDiag FbCanOpenGetKernelState
WagoAppCanOpen: FbCanOpenGetLocalNodeId FbCanOpenGetState FbCanOpenGuardError FbCanOpenGuardErrorDev FbCanOpenRecvEmcy FbCanOpenRecvEmcyDev FbCanOpenSdoRead FbCanOpenSdoRead4 FbCanOpenSdoWrite FbCanOpenSdoWrite4 FbCanOpenSendNmt NMT_GUARD_ERROR
WagoAppCanOpen: NMT_GUARD_ERROR_DEV CANOPEN_VERSION FuCanOpenGetVersion
WagoAppBluetooth: FBGetAllowedRemoteDevice FbBindRemoteDevice FbEraseLocalAuthentication FbGetAllAllowedDecives FbGetAllowDeviceEntry FbGetAvailableChannelMap FbGetBoundRemoteDevices FbGetConnectionQualityOfService FbGetHostFwVersion FbGetLinkQuality FbGetLinkSignalStrength FbGetLocalAuthenticationMode
WagoAppBluetooth: FbGetLocalDeviceClass FbGetLocalDeviceConfigLen FbGetLocalDeviceName FbGetLocalDeviceRole FbGetLocalDeviceStatus FbGetLocalEncryptionMode FbGetLocalIPAddress FbGetLocalMacID FbGetLocalOperationMode FbGetLocalPassword FbGetLocalSubnetMask FbGetNetworkStatus
WagoAppBluetooth: FbGetReconnectionTimePeriod FbGetRemoteDeviceMacID FbGetRemoteDeviceName FbGetRemotePiMapping FbGetStatusMessage FbGetUserfriendlyName FbScanRemoteDevices FbSetAllAllowedDecives FbSetAllRemotePiMapping FbSetAllowDeviceEntry FbSetAllowRemoteDevice FbSetConnectionQualityOfService
WagoAppBluetooth: FbSetFactorySettings FbSetLocalAuthenticationMode FbSetLocalDeviceClass FbSetLocalDeviceName FbSetLocalDeviceRole FbSetLocalEncryptionMode FbSetLocalOperationMode FbSetLocalPassword FbSetLocalSubnetMask FbSetReconnectionTimePeriod FbSetRemotePiSize FbSetUserfriendlyName
WagoAppBluetooth: FbUnBindRemoteDevice FbVisuDeviceConfiguration FbVisuDiagnosis FbVisuNetworkConfiguration FbVisuPiMapping FbVisuScanForDevices GetSlotColor RGB
WagoAppPlcModbus: Fb1PortBoolAreaKompositor Fb1PortWordAreaKompositor Fb2PortBoolAreaKompositor Fb2PortModelSwitch Fb2PortWordAreaKompositor Fb3PortBoolAreaKompositor Fb3PortWordAreaKompositor Fb4PortBoolAreaKompositor Fb4PortModelSwitch Fb4PortWordAreaKompositor Fb5PortBoolAreaKompositor Fb5PortWordAreaKompositor
WagoAppPlcModbus: FbDanfossWriteRtc FbDigitalTwinMbSlaveDevice FbFC65 FbFC68 FbIdentifyBaseObject FbIdentifyMember_REAL FbIdentifyMember_STRING FbIdentifyMember_UINT FbIdentifyMember_USINT FbMbAccessInfo FbMbKompositorDataModel FbMbMasterMultiQuerySerial
WagoAppPlcModbus: FbMbMasterMultiQueryTcp FbMbMasterMultiQueryUdp FbMbMasterSerial FbMbMasterTcp FbMbMasterUdp FbMbServerSerial FbMbServerTcp FbMbServerUdp FbMbSimpleServerSerial FbMbSimpleServerTcp FbMbSimpleServerUdp FbMbSlaveDataModel
WagoAppPlcModbus: FbQuery FbShowMbAccessInfo
WagoAppSocket: FbBehaviourModel_Socket_ChannelledTrigger FbBehaviourModel_Socket_Trigger FbPing_base FbTcpServer_Multiconnect_base
WagoAppCloud: FbAgentBusReciever FbAgentBusTransmitter FbCollectionLogger FbCollectionLogger_2 FbCommandConfigurator FbCommandConfigurator_2 FbCommandListener FbCommandListener_2 FbCommandResponder FbCommandResponder_2 FbGetLongTime FbPublishMQTT
WagoAppCloud: FbPublishMQTT_2 FbStatus_NativeMQTT FbStatus_NativeMQTT_2 FbStatus_WagoProtocol FbStatus_WagoProtocol_2 FbSubscribeMQTT FbSubscribeMQTT_2 ASCII_TO_CHAR ComparisionTopic FuCycleDaemonRun FuGetSerializationSize
WagoAppSparkplug: FbDevice FbEdgeNode FbMetric FbProperty FbStatus_Sparkplug FbValue
WagoAppHTTP: FbHTTP_Client_Curl FbHTTP_Get FbHTTP_Get_2 FbHTTP_Post FbHTTP_Post_2 FbHTTPs_Get FbHTTPs_Get_2 FbHTTPs_Post FbHTTPs_Post_2
WagoAppJSON: FbGetSingleKeyValue FbHandleGetSingleKeyValue FbJSON_Handler FbJSON_Sax_Parser FbJsonCreate FbJson_Advanced FbWrite_ToIEC_ByRule Fb_JSON_ParseAndModify Fb_JSON_Writer_01 Fb_JSON_Writer_02
WagoAppMail: FbSmtpSend FbSmtpSendFile FbSmtpSendMail FbSmtpSendRam
WagoAppFTP: FbFTP FbFTPES FbFTPES_DirCreate FbFTPES_DirRemove FbFTPES_FileAppend FbFTPES_FileAppendFromMem FbFTPES_FileRead FbFTPES_FileReadToMem FbFTPES_FileRemove FbFTPES_FileRename FbFTPES_FileWrite FbFTPES_FileWriteFromMem
WagoAppFTP: FbFTPES_List FbFTPS FbFTPS_DirCreate FbFTPS_DirRemove FbFTPS_FileAppend FbFTPS_FileAppendFromMem FbFTPS_FileRead FbFTPS_FileReadToMem FbFTPS_FileRemove FbFTPS_FileRename FbFTPS_FileWrite FbFTPS_FileWriteFromMem
WagoAppFTP: FbFTPS_List FbFTP_DirCreate FbFTP_DirRemove FbFTP_FileAppend FbFTP_FileAppendFromMem FbFTP_FileRead FbFTP_FileReadToMem FbFTP_FileRemove FbFTP_FileRename FbFTP_FileWrite FbFTP_FileWriteFromMem FbFTP_List
WagoAppFTP: FbSFTP FbSFTP_DirCreate FbSFTP_DirRemove FbSFTP_FileAppend FbSFTP_FileAppendFromMem FbSFTP_FileRead FbSFTP_FileReadToMem FbSFTP_FileRemove FbSFTP_FileRename FbSFTP_FileWrite FbSFTP_FileWriteFromMem FbSFTP_List
WagoAppFTP: UNIT_TO_STRING_WITH_AT_LEAST_TWO_CHARS
WagoAppSNMP: FbSnmpManager_Get FbSnmpManager_Get_Timed FbSnmpManager_Get_V3 FbSnmpManager_Get_V3_Timed FbSnmpManager_Set FbSnmpManager_Set_Timed FbSnmpManager_Set_V3 FbSnmpManager_Set_V3_Timed FbSnmpTrap_SendInformToAdr FbSnmpTrap_SendInformToAdr_V3 FuSnmpAgent_CustomOIDGet FuSnmpAgent_CustomOIDRegister
WagoAppSNMP: FuSnmpAgent_CustomOIDSet FuSnmpTrap_Send FuSnmpTrap_SendEnt FuSnmpTrap_SendToAdr_V1 FuSnmpTrap_SendToAdr_V2C FuSnmpTrap_SendToAdr_V3 SNMP_DINT_TO_TLV SNMP_NULL_TO_TLV SNMP_STRING_TO_TLV SNMP_TLV_GET_TYPE SNMP_TLV_TO_DINT SNMP_TLV_TO_STRING
WagoAppSNMP: SNMP_TLV_TO_UDINT SNMP_UDINT_TO_TLV
WagoAppSQL_MySQL: FbMySql_Execute FbMySql_Login FbMySql_Logout FbMySql_Query FuMySql_GetStringValue
WagoAppSQL_MsSQL: FbMsSql_Execute FbMsSql_Login FbMsSql_Logout FbMsSql_Query FuMsSql_GetBOOL FuMsSql_GetBYTEARRAY FuMsSql_GetDATETIME FuMsSql_GetDINT FuMsSql_GetLREAL FuMsSql_GetREAL FuMsSql_GetSTRING
WagoAppInfluxDB: FbBufferAndWriteInfluxMeasurement FbBufferAndWriteInfluxV2Measurement FbCreateBucket FbCreateDatabase FbRealTimeBufferAndWriteInfluxMeasurement FbRealTimeBufferAndWriteInfluxV2Measurement FbWriteInfluxMeasurement FbWriteInfluxV2Measurement
WagoAppSiemensS7Protocol: FbISOonTcpClient FbISOonTcpSingleServer Fb_DB_ReadWrite Fu_DB_DWORD_READ_S7_TO_CoDeSys Fu_DB_DWORD_WRITE_CoDeSys_TO_S7 Fu_DB_REAL_READ_S7_TO_CoDeSys Fu_DB_REAL_WRITE_CoDeSys_TO_S7 Fu_DB_REAL_WRITE_CoDeSys_TO_S7_2 Fu_DB_WORD_READ_S7_TO_CoDeSys Fu_DB_WORD_WRITE_CoDeSys_TO_S7
WagoAppTOPASS: FbTOPASS_Client FbTOPASS_Client_2 FbTOPASS_Client_3
WagoSolWeihenstephan: FbWS_WeihenstephanBaseServer
WagoAppCom: FbSerialInterface_Close_mod FbSerialInterface_Open_mod FbSerialInterface_Read_mod FbSerialInterface_Write_mod FbSerialInterface_cpt FbSerialinterface_WithStatusOutputs
WagoAppSerial_3964R_RK512: FbProcedure_3964R FbRK512_Active FbRK512_ActivePassive FbRK512_Passive
WagoAppSerial_GENIbus: FbGENIbusDataRequest FbGENIbusGet_ConfigValue FbGENIbusGet_MeasuredData FbGENIbusGet_MeasuredData_32Bit FbGENIbusGet_ReferenceValue FbGENIbusMagna3_DataRequest FbGENIbusMagna3_HeatEnergy FbGENIbusMagna3_Pump FbGENIbusMagna3_UnitRequest FbGENIbusMagna_Pump FbGENIbusSet_Command FbGENIbusSet_ConfigValue
WagoAppSerial_GENIbus: FbGENIbusSet_ReferenceValue FbGENIbusSingleUnitRequest_CL14 FbGENIbusSingleUnitRequest_CL2 FbGENIbusUnitRequest FbGenibusMaster FuGENIbusCheckAddress FuGENIbusUnitConverter_1 FuGENIbusUnitConverter_2 FuGENIbusUnitConverter_3 FuGENIbus_CRC
WagoAppSerial_ebmBus: FbEbmBusMaster
WagoAppSerial_Fitron: FbFitronMaster
WagoAppSerial_NMEA: FbNmeaSubscriber
WagoAppSerial_Scanner: FbScanner
WagoAppSerial_Sms: FbGsmSms FbSimpleSms_8207 FbTapSms FbUcpSms
WagoAppRFIDReader_phg: FbPhgCryptCom FbPhgCryptComObject FbPhgFastPoll FbPhgGetTagData FbPhgKeypadInput FbPhgPoll FbPhgReadHwInfo FbPhgReset FbPhgSetParameter FbPhgSetRelais FbPhgUserInterface FbSimpleReader
WagoAppPowerMeasurement: FbAC_Base_MID FbAC_Compact3WireWyeDelta_494 FbAC_Compact3WireWyeDelta_495 FbAC_Compact_3PPT FbAC_Compact_3PPT_MultiQuery FbAC_Compact_3WireWyeDelta_3PPT FbAC_Compact_3WireWyeDelta_3PPT_MultiQuery FbAC_Compact_494 FbAC_Compact_495 FbAC_Compact_495_040_010 FbAC_Compact_MID FbAC_Compact_MID_MultiQuery
WagoAppPowerMeasurement: FbAC_General_3PPT FbAC_General_3PPT_MultiQuery FbAC_Values_494 FbAC_Values_495 FbConfigurationAndStatus_494 FbConfigurationAndStatus_494_Shunt FbConfigurationAndStatus_495 FbConfigurationAndStatus_495_040_010 FbConfiguration_3PPT FbConfiguration_3PPT_MultiQuery FbConfiguration_MID FbConfiguration_MID_MultiQuery
WagoAppPowerMeasurement: FbDC_Values_494 FbHarmonicValues_494 FbHarmonicValues_495 FbMaster1Phase FbMaster3Phase
WagoAppEnergyDevices: Fb7SJ80 FbBaseFree FbBasePM FbBlueLog FbChargePilot FbComPass FbComPassA FbComPassB FbComPassBs FbDataManager FbDataManager_old FbEOR_3D
WagoAppEnergyDevices: FbEOnModbus FbGridInspector FbGridInspectorLight FbION7x50 FbIec60870Base FbIki23 FbJanitza FbMID30x0 FbMRA4 FbMenckeTegtmeyer FbMiCOM FbModbusRTU_Master
WagoAppEnergyDevices: FbModbusSimpleBase FbNA011 FbPAC4200 FbPM5x00 FbSICAM FbSYMAP FbSmart1 FbSmartLogger FbSmartLogger_old FbSunnyIsland FbUmd FbWalm
WagoAppEnergyDevices: IOA_TO_DWORD
WagoAppDLMS: FbMultipleData_cpt FbSingleData_cpt
WagoAppSunspec: FbSunSpec_Model FbSunspecMaster FbSunspecPICS_DER701 FbSunspecPICS_DER702 FbSunspecPICS_DER703 FbSunspecPICS_DER704 FbSunspecPICS_DER705 FbSunspecPICS_DER706 FbSunspecPICS_DER707 FbSunspecPICS_DER708 FbSunspecPICS_DER709 FbSunspecPICS_DER710
WagoAppSunspec: FbSunspecPICS_DER711 FbSunspecPICS_DER712 FbSunspecPICS_DER713 FbSunspecPICS_DER714 FbSunspecPICS_DER715 FbSunspecPICS_E302 FbSunspecPICS_E303 FbSunspecPICS_E304 FbSunspecPICS_E305 FbSunspecPICS_E306 FbSunspecPICS_E307 FbSunspecPICS_E308
WagoAppSunspec: FbSunspecPICS_I101 FbSunspecPICS_I102 FbSunspecPICS_I103 FbSunspecPICS_I111 FbSunspecPICS_I112 FbSunspecPICS_I113 FbSunspecPICS_I160 FbSunspecPICS_IC120 FbSunspecPICS_IC121 FbSunspecPICS_IC122 FbSunspecPICS_IC123 FbSunspecPICS_IC124
WagoAppSunspec: FbSunspecPICS_IC125 FbSunspecPICS_IC126 FbSunspecPICS_IC127 FbSunspecPICS_IC128 FbSunspecPICS_IC129 FbSunspecPICS_IC130 FbSunspecPICS_IC131 FbSunspecPICS_IC132 FbSunspecPICS_IC133 FbSunspecPICS_IC134 FbSunspecPICS_IC135 FbSunspecPICS_IC136
WagoAppSunspec: FbSunspecPICS_IC137 FbSunspecPICS_IC138 FbSunspecPICS_IC139 FbSunspecPICS_IC140 FbSunspecPICS_IC141 FbSunspecPICS_IC142 FbSunspecPICS_IC143 FbSunspecPICS_IC144 FbSunspecPICS_IC145 FbSunspecPICS_M201 FbSunspecPICS_M202 FbSunspecPICS_M203
WagoAppSunspec: FbSunspecPICS_M204 FbSunspecPICS_M211 FbSunspecPICS_M212 FbSunspecPICS_M213 FbSunspecPICS_M214 FbSunspecPICS_NC010 FbSunspecPICS_NC011 FbSunspecPICS_NC012 FbSunspecPICS_NC013 FbSunspecPICS_NC014 FbSunspecPICS_NC015 FbSunspecPICS_NC016
WagoAppSunspec: FbSunspecPICS_NC017 FbSunspecPICS_NC018 FbSunspecPICS_NC019 FbSunspecPICS_S802 FbSunspecPICS_SC401 FbSunspecPICS_SC402 FbSunspecPICS_SC403 FbSunspecPICS_SC404
WagoAppPowerSupply: Fb787_1675GetData Fb787_85xGetData Fb787_86xGetData Fb787_87xGetData FbBinary FbByte FbPowerSupplyIOLink FbPowerSupplyModbusEthernet FbPowerSupplyModbusRTU FbeModeDigitalInputBehavior FbeModeOutputBehavior FbeModeSystemPowerBehavior
WagoAppPowerSupply: FbtypDigitalInputBehavior FbtypDigitalOutputSetting FbtypOutputBehavior FbtypSystemParameter
WagoAppPvForecast: FbDiagram FbReceiveForecast
WagoSolMennekes: FbChargePoint
WagoAppStepper: FbCAM_Table FbJog_670 FbJog_672 FbMoveAbsolute_2 FbMoveTorque2_673 FbMoveTorque_673 FbMoveVelocity_2 FbPWM_Mode_670
WagoAppDCDriveController: FbControlBasic FbPWM
WagoAppSolenoid: FbBasicControl_1632 FbConfigurationAndStatus_1632
WagoAppDigitalImpulseInterface: FbMainDriver
WagoAppVibrationMonitoring: FbConfigurationAndStatus
WagoAppRTC: FbRtcBaseFunctions FbRtcConverter
WagoAppSafety: FbSafetyCom FbSafetyDataCyclic FbSafetyDiagFrame FbSafetyiParameterServer
WagoAppTime: FbElapsedTime FbTimeZoneSetter FbTimeZoneSetter_cpt FbTimeoutWatcher FuAnyDayOfWeek FuCalendarWeek_ISO8601 FuCheckTimeComponentPosixConformity FuCheckTimeComponentValidity FuConvertLStampToLocalTimeComponents FuConvertLStampToTimeComponents FuConvertStampToLocalTimeComponents FuConvertStampToTimeComponents
WagoAppTime: FuConvertTimeComponentsToLStamp FuConvertTimeComponentsToStamp FuCurrMonthWeek FuDateAdjustment FuDateTimeAdjustment FuDay FuDaysInMonth FuDaysSinceJan01 FuDifferenceDATE FuDifferenceDT FuFormatToDATE FuFormatToDT
WagoAppTime: FuFormatToTOD FuGetActualTimeZone FuGetDateAndTime FuGetLTimeDifferenceNanoseconds FuGetLocalDateAndTime FuGetLocalTimeComponents FuGetLongSystemTime FuGetLongTime FuGetSystemTime FuGetTimeDifferenceMilliseconds FuHour FuIs29Feb
WagoAppTime: FuIsActiveDate FuIsActiveDateTime FuIsActiveTime FuIsLeapYear FuIsToday FuMinute FuMonth FuMonthBegin FuMonthEnd FuNextWeekday FuNumDaysYear FuPreviousWeekday
WagoAppTime: FuRTS_SYSTIMEDATE_to_TimeComponents FuSecond FuSetClockFromDateAndTime FuSetClockFromLTime FuSetClockFromLocalDateAndTime FuSetClockFromTimeComponents FuSetDT FuSubtractDATE FuSubtractDT FuTimeAdjustment FuTimeComponents_to_RTS_SYSTIMEDATE FuTimeDifference
WagoAppTime: FuWeekDay_ISO8601 FuWeekdayOfMonth FuWeekdayOfYear FuYear FuYearBegin FuYearEnd
WagoAppFileDir: FbBehaviourModel_FileDir_ChannelledTrigger FbChangeWorkingDirectory FbCheckDirectoryExists FbCheckFileExists FbCopyFile FbDirectoryReader FbDirectoryReader_cpt FbGeneralFile FbGeneralFile_Close_mod FbGeneralFile_GetPos_mod FbGeneralFile_Open_mod FbGeneralFile_ReadByte_mod
WagoAppFileDir: FbGeneralFile_ReadString_mod FbGeneralFile_Read_mod FbGeneralFile_Seek_mod FbGeneralFile_WriteByte_mod FbGeneralFile_WriteString_mod FbGeneralFile_Write_mod FbGetFileProperties FbGetFreeSpaceInDirectory FbGetWorkingDirectory FbMakeDirectory FbMoveDirectory FbMoveFile
WagoAppFileDir: FbReadWholeFile_cpt FbRemoveDirectory FbRemoveFile FbRename FbSetFileProperties FbSimpleReadFile_cpt FbSimpleWriteFile_cpt FbWriteWholeFile_cpt
WagoAppDatalogger: FbDatalogger
WagoAppMem: FbSharedMemory_Base FbSharedMemory_WithReadWrite
WagoAppEvent: FbWagoEventCatcher FbWagoPostEvent_cpt FbWagoSimpleEventCatcher_cpt ComposeEventID DoesEventExist GetNumberOfRegisteredCallbacks WagoPostEvent
WagoAppConfigTool: FbConfigScriptBase FbConfigTool FbDnsServerAdd FbDnsServerDelete FbGetActivePartition FbGetActualHostName FbGetBridgeConfig FbGetClockData FbGetComPortOwner FbGetCouplerDetails FbGetDnsServer FbGetDomainName
WagoAppConfigTool: FbGetDsaMode FbGetFtp FbGetFtps FbGetGateway_1 FbGetGateway_2 FbGetGateway_number FbGetHardwareIndex FbGetHomeDirOnSdCard FbGetHostName FbGetHttp FbGetHttps FbGetNtpActiveState
WagoAppConfigTool: FbGetNtpConfig FbGetRtsInfo FbGetRuntimeConfig FbGetServicePortOwner FbGetSnmpGeneralConfig FbGetSnmpV1V2Community FbGetSnmpV1V2TrapReceiver FbGetSnmpV3TrapReceiverData FbGetSnmpV3UserData FbGetSshConfig FbGetX11_EthernetConfig FbGetX11_NetworkAddress
WagoAppConfigTool: FbGetX12_EthernetConfig FbGetX12_NetworkAddress FbGetX1_ActualNetworkAddress FbGetX1_EthernetConfig FbGetX1_NetworkAddress FbGetX2_ActualNetworkAddress FbGetX2_EthernetConfig FbGetX2_NetworkAddress FbNetworkConfig FbSetBridgeConfig FbSetClockHourFormat FbSetClockLocalDate
WagoAppConfigTool: FbSetClockLocalTime FbSetClockTimeZone FbSetClockUtcTime FbSetComPortOwner FbSetDomainName FbSetDsaMode FbSetFtp FbSetFtps FbSetFwModbusConfigTcp FbSetFwModbusConfigUdp FbSetGateway_1 FbSetGateway_2
WagoAppConfigTool: FbSetGateway_number FbSetHomeDirOnSdCard FbSetHostName FbSetHttp FbSetNtpConfig FbSetServicePortOwner FbSetSshConfig FbSetX11_EthernetConfig FbSetX11_NetworkAddress FbSetX12_EthernetConfig FbSetX12_NetworkAddress FbSetX1_EthernetConfig
WagoAppConfigTool: FbSetX1_NetworkAddress FbSetX2_EthernetConfig FbSetX2_NetworkAddress
WagoAppControl: FbWagoApplicationControl FbWagoPlcOperationControl
WagoAppProcessorLoad: FbProcessorLoad
WagoAppAppLED: FbAppLED FbAppLED_SetBlink FbAppLED_SetFlash FbAppLED_SetOn FbAppLED_SetSequence FbAppLED_SetStatic
WagoAppMath: IsInfinite IsNaN abs_L abs_r angleToDegree_L angleToDegree_r angleToRadiant_L angleToRadiant_r arcCos arcSin arcTan arcTan2
WagoAppMath: binomial cbrt_L cbrt_r ceil_L ceil_r copySign_L copySign_r cos_L cos_r cub_L cub_r degreeToAngle
WagoAppMath: div_L div_r exp_L exp_r factorial floor_L floor_r fmod_L fmod_r fpSplit_L fpSplit_r greatestCommonDivisor
WagoAppMath: isWithinTolerance_L isWithinTolerance_r leastCommonMultiple log10_L log10_r log2_L log2_r logN_L logN_r nearest_L nearest_r normalizeAngle_Positive
WagoAppMath: normalizeAngle_Signed nthroot_L nthroot_r pot_L pot_r radiantToAngle sign_L sign_r sin_L sin_r sqr_L sqr_r
WagoAppMath: sqrt_L sqrt_r tan_L tan_r
WagoAppWeatherForecast: FbGetOpenWeatherMap FbGetWeatherstack FbGetWorldWeatherOnline
WagoSolHKW: FbHKW_SearchCityID FbHKW_WeatherStationCompact FuStringToUCase FuUCase
WagoSolElsner: FbMultipleWeatherStation FbSingleWeatherStation FbUniversalWeatherStation
WagoSolThies: FBThiesChangeAddress FbThiesClimaSensorUS FbThiesMaster FbThiesPyranometerGSM FbThiesWeatherstationCompactWSC11
WagoSolThermokon: FbJOY FbJOYextended FbNovos3 FbNovos3_5_Config FbNovos5 FbNovos7_TouchEVO FbNovos7_TouchEVO_Config FbShortLongButtonBlind FbShortLongButtonLight FbThanos FbThanosModbusData FbThermokonMaster
WagoSolThermokon: FbWRF04 FbWRF04extended FbWRF06 FbWRF06Config FbWRF07 FbWRF07extended FbWRF08 FbWRF08Config EvaluateLongText EvaluateShortText
WagoSolSplusS: FbAERASGARD_ACO2_Modbus FbAERASGARD_AFTM_CO2_Modbus FbAERASGARD_AFTM_LQ_CO2_Modbus FbAERASGARD_ALQ_CO2_Modbus FbAERASGARD_FSFTM_CO2_Modbus FbAERASGARD_KCO2_Modbus FbAERASGARD_KFTM_CO2_Modbus FbAERASGARD_KFTM_LQ_CO2_Modbus FbAERASGARD_KLQ_CO2_Modbus FbAERASGARD_RCO2_Modbus FbAERASGARD_RFTM_CO2_Modbus FbAERASGARD_RFTM_LQ_CO2_Modbus
WagoSolSplusS: FbAERASGARD_RLQ_RCO2_Modbus FbHYGRASGARD_AFTF_Modbus_T3 FbHYGRASGARD_AFTF_SD_Modbus FbHYGRASGARD_FSFTM_Modbus FbHYGRASGARD_KFTF_Modbus FbHYGRASGARD_KFTF_Modbus_T3 FbHYGRASGARD_RFTF_Modbus FbHYGRASGARD_RPFTF_Modbus FbHYGRASGARD_RPFTF_Modbus_T3 FbHYGRASGARD_TW_Modbus FbHYGRASGARD_TW_Modbus_T3 FbHYGRASGARD_VFTF_Modbus
WagoSolSplusS: FbHYGRASGARD_VFTF_Modbus_T3 FbPREMASGARD_121x_Modbus FbPREMASGARD_232x_Modbus FbPREMASGARD_814x_Modbus FbSplusS_Master FbTHERMASGARD_ALTMx_Modbus FbTHERMASGARD_ALTMx_Modbus_T3 FbTHERMASGARD_ATM2_Modbus FbTHERMASGARD_ATM2_Modbus_T3 FbTHERMASGARD_HFTM_Modbus FbTHERMASGARD_HFTM_Modbus_T3 FbTHERMASGARD_MWTM_Modbus
WagoSolSplusS: FbTHERMASGARD_MWTM_Modbus_T3 FbTHERMASGARD_RPTMx_Modbus FbTHERMASGARD_RPTMx_Modbus_T3 FbTHERMASGARD_RTM1_Modbus FbTHERMASGARD_TM65_Modbus FbTHERMASGARD_TM65_Modbus_T3 fuAssign14SegmentPattern
WagoSolOppermann: FbOppermannMaster Fb_C1_MOD_R Fb_CO2TRH_MOD_R Fb_CO2TRH_W Fb_CO2_W_25_MOD Fb_FT_MOD_I Fb_HT_MOD_I Fb_HT_MOD_R Fb_HTa_MOD_I Fb_HTx_MOD_I Fb_IO_MOD_R Fb_IO_MOD_S_AI1DI1
WagoSolOppermann: Fb_IO_MOD_S_DI2 Fb_KM_12_MOD Fb_KRM_MOD Fb_PPX Fb_PV_MOD_AD Fb_P_MOD_W Fb_T_MOD_CO Fb_T_MOD_I Fb_T_MOD_R Fb_VPX Fb_VT_MOD_I
WagoSolRomutec: Fb2LevelSwitchConverter FbBAH4000 FbBAH4001 FbBDH1400 FbBDH1401 FbBDH1402 FbBDH1403 FbBDH2200 FbBDH2201 FbBDH2203 FbBDH4800 FbBDH4800_100
WagoSolRomutec: FbBLM1000 FbBLM1001 FbBZK1000 FbLED_Converter FbRBT10 FbRBT20 FbRBT30 FbRBT40 FbRBT50 FbRomutecMaster FbRomutecMaster_RBT
WagoSolEAP: FbEAP_MasterRTU FbRBG1
WagoApp8217_FR: FbSwitchEthernet4G FbSMS_8217 FbSimpleSms_8217
WagoAppBlindModbus_FR: FbBlindMaster
WagoAppCloud_DigitalTwin_FR: FbSimpleMQTTImmersive prgData FbSimpleMQTTTraceSoftware
WagoAppCloudConfigurator_FR: FuConvertTypChannelToString FbSimpleNativeMQTT FuCleanString prgWagoProtocolCommands FbWagoProtocol
WagoAppCurveModule_FR: FbInfluxDBV3 FuShowAllCurves FbInfluxDBV2 FbInfluxDBV1 FbInfluxDBBase FuCustomURLVisu FuCustomURL FbSQLite FbDbBase FbMySQL
WagoAppDynamicDNS_FR: prgDynamicDNS
WagoAppEcowatt_FR: FbEcoWatt
WagoAppeDEIE_FR: prgCom_eDEIE
WagoAppeDER_FR: FbProcess_IEC61850DM_APC_00 FbProcess_IEC61850DM_APC_01 FbProcess_IEC61850DM_SPC_00 prgCom_eDER
WagoAppFile_FR: FuDirCleanup FuDirList FuFileMove FuFileExists FuFileDelete FuFileCopy FbFileWrite FbFileRead FuDirCreate FbFileAdvanced FuDirExists FuDirDelete
WagoAppFilPilote_FR: FbFilPilote
WagoAppFTP_FR: FuConvertToenum_CleanUp FuConvertToenum_Weekday FuConvertToenum_CyclicSend FuConvertToenum_FtpType FuConvert_STRING_TO_typFTP FuConvert_typFTP_TO_STRING FbFtpManagement
WagoAppHTTPsAPI_FR: FbHTTPsGetPostBase FbGetPostHttps_raw FbGetPostHttps
WagoAppHTTPSExtended_FR: FuByteToenum_Authentication FuByteToenum_ContentType FbHttpsPost FbHttpsGet FbHttpsGetFile FbHttpsPut FbHttpsDelete
WagoAppIntesisGateway_FR: FbIntesisGateway
WagoAppIntruderDetection_FR: FbIntruderDetection
WagoAppLoRaWAN_FR: PrgLoRaWANChirpStack
WagoAppMath_FR: FuCeiling FuDecimalPart FuFloor FuDegreeToRadian FuRadianToDegree FbSawTooth FbPWM FbPulseGenerator FuWhiteNoise FbHysteresis FbTriangle FbTriangleAdvanced
WagoAppMath_FR: FbDeadband FbBlink FuFractionnalPart FbRandomRamp FuRandom_Int FuCos FuSin FuRandom FbRectangleAdvanced FbCustomWaveFromArray FbRectangle
WagoAppModBusCoupler_FR: prgModbus prgModbusSerial
WagoAppModbusGateway_FR: FbMultiModbusGateway
WagoAppModbusMaster_FR: FbIOScanning_Serial FbIOScanning_Ethernet FbIOScanningBase
WagoAppPermut2Pumps_FR: FbPermut2Pumps
WagoAppPLCInfos_FR: FbFirewallConfig FbNTPconfig FuConvertByteToEnum_AuthType FbGSMInfo FuCheckAddressFormat FbInhibeSwitch FbGetMyPublicIP FbSystemInfo
WagoAppRegin_FR: FbReginRCXControl FbReginComEthernet FbReginComSerial
WagoAppSampleAdvanced_FR: FuSourcePresetNextIndex FbMappingData PrgLogger PrgSample
WagoAppScadaFile_FR: FbModbusTable_Generic
WagoAppScanKbus_FR: Fb75x_631 FbScanKbus_Base FbScanKbus_Advanced FbGet_I_Port_750_667 FbGet_I_Port_750_666 Fb75x_491 FbGet_I_Port_75x_1491 FbGet_I_Port_75x_632 Fb75x_630 FbGet_I_Port_75x_1657 FbGet_I_Port_75x_658 FbGet_I_Port_75x_655
WagoAppScanKbus_FR: FbGet_I_Port_75x_657 FbGet_I_Port_750_642 FbGet_I_Port_753_646 Fb75x_637 FbGet_I_Port_750_677 FbGet_I_Port_SerialByNumber FbGet_I_Port_75x_645 Fb75x_638 FbGet_I_Port_Serial FbGet_I_Port_75x_67x FbGet_I_Port_753_163x FbGet_I_Port_750_511
WagoAppScanKbus_FR: FbGet_I_Port_753_48x FbGet_I_Port_75x_494 FbGet_I_Port_75x_495 FbGet_I_Port_75x_493 FbGet_I_Port_750_643 FbGet_I_Port_753_649 FbGet_I_Port_75x_636 FbGet_I_Port FbScanKbus FbGet_I_Port_753_647
WagoAppScanKbusCoupler_FR: FbCoupler
WagoAppSunblindBox_FR: FbSunblindBoxCommunication
WagoAppTeleinfo_FR: FbTeleInfoBasic FbTeleInfo
WagoAppTeltonika_FR: FbSMS_Teltonika FbSmsAndGps FbSms
WagoAppTopkapi_FR: prgTopkapi_file
WagoAppTransferFileFromVisu_FR: prgTransferFile FbTransferFileVisu
WagoAppVisuDialogs_FR: FuUserGroupList FuUserList FuUserActionStatus FbUserAction FuPasswordCyber
WagoAppVPN_FR: FbCommandOpenVPN
WagoSolAlarms_FR: FuConvertClassTypeToString FuConvertSolAlarmStateToString FuConvertByteToSolAlarmState FuConvertByteToAlarmSend FuConvertByteToClassType FuConvertByteToAckMode FbAlarmSimple FbAlarm
WagoSolEasyConfig_FR: FbCustomModbusTableFile_DALI FbCustomModbusTableFile_HVAC FbCustomModbusServer_Blinds PrgBlindsModbusTable FbCustomModbusTableFile_Blinds PrgHVACModbusTable FbCustomModbusServer_HVAC PrgDALIModbusTable FbCustomModbusServer_DALI PrgBlinds PrgSQLite PrgSocket
WagoSolEasyConfig_FR: PrgScheduler PrgHVAC PrgEnocean PrgEmail PrgDateTime PrgDALI PrgKBus
WagoSolEnergyLogger_FR: FuConvert_eLang_To_String fuResetDone prgCounters prgSystem
WagoSolFastWater_FR: prgSupervisor prgRelevage prgArchivage prgKbus
WagoSolScheduler_FR: FbScheduleWeekly FbSchedulers
```
