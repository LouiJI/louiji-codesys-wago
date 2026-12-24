# Compatibility, tested by compiling

Test conditions: CODESYS V3.5 SP22 Patch 1 (3.5.22.10), December 2026. **It is the version of the tests, not a recommendation**: it is affected by the advisories in `security.md`, which name the fixed versions. For Patch 6, see [the last section](#moving-a-project-from-patch-1-to-patch-6). One block per library was declared in a program called by a task, then built **with code generation**. "OK" means that the block compiles for that controller. It does not prove that it runs, nor that every block of the library compiles. Other firmware and package versions can differ, so rebuild on the real target.

PFC100: not built. Block cards and applications: built on the PFC200 only.

Devices: 750-8001 (description 1.3.0.6), 751-9301 (6.4.6.11), 750-8212 (6.4.6.11).

| Library (version) | Block tested | BC100 750-8001 | CC100 751-9301 | PFC200 750-8212 |
| --- | --- | --- | --- | --- |
| WagoAppBuilding 1.0.3.13 | `FbLatchingRelay` | OK | OK | OK, simulated |
| WagoAppBuildingHVAC 1.0.5.20 | `FbHeatingCharacteristics` | OK | OK | OK |
| WagoAppControlSuite 1.0.2.2 | `Fb_PID_01` | OK (a) | OK | OK (a) |
| WagoAppScheduler 1.1.2.20 | `FbScheduler` | OK | OK | OK |
| WagoAppDALI 1.3.1.15 | `FbDaliDimSingleButton` | OK | OK | OK |
| WagoAppKNX_02 1.0.6.13 | `FbDPT_Bool_pro` | OK | OK | OK |
| WagoAppM_Bus 1.2.3.2 | `FbMBusMaster` | OK | OK | OK |
| WagoAppMP_Bus 1.2.3.1 | `FbMpBusActuator` | OK | OK | OK |
| WagoAppSMI 1.2.0.7 | `FbSMI_Master` | OK | OK | OK |
| WagoAppPlcModbus 1.1.5.15 | `FbMbMasterTcp` | OK | OK | OK |
| WagoAppCloud 1.3.5.9 | `FbPublishMQTT_2` | OK | OK | OK |
| WagoAppJSON 1.1.0.40 | `Fb_JSON_Writer_01` | OK | OK | OK |
| WagoAppPowerMeasurement 1.7.4.15 | `FbAC_Compact_495` | OK | OK | OK |
| WagoAppEnergyDevices 2.0.7.0 | `FbPAC4200` | OK | OK | OK |
| WagoAppTime 1.7.3.5 | `FbElapsedTime` | OK | OK | OK |
| WagoAppFileDir 1.6.2.3 | `FbCheckFileExists` | OK | OK | OK |
| WagoAppDatalogger 1.0.5.8 | `FbDatalogger` | OK | OK | OK |
| WagoAppProcessorLoad 2.0.1.3 | `FbProcessorLoad` | OK | OK | OK |
| WagoAppTeleinfo_FR 1.0.7.0 | `FbTeleInfo` | OK | OK | OK |
| WagoAppFilPilote_FR 1.0.1.0 | `FbFilPilote` | OK | OK | OK |
| **WagoAppHTTP** 1.7.3.5 | `FbHTTPs_Get_2` | **no** | OK | OK |
| **WagoAppMail** 1.1.1.3 | `FbSmtpSendMail` | **no** | OK | OK |
| **WagoAppFTP** 1.3.1.8 | `FbFTPS` | **no** | OK | OK |
| **WagoAppSNMP** 1.2.2.1 | `FbSnmpManager_Get` | **no** | OK | OK |
| **WagoAppConfigTool** 2.0.3.2 | `FbGetNtpConfig` | **no** | OK | OK |

A block that compiles for a bus module still needs that module, and the controller must support it: check the hardware side separately, above all for the CC100, whose I/O is on board.

## Why the BC100 refuses them

- HTTP, Mail and FTP use an internal curl component that is not resolved for the 750-8001 (`WagoSysCurlInternal.FbCurl_Internal`, unknown type, then dozens of follow-up errors in `FbCurl`).
- The SNMP manager lacks `WagoSysSNMPInternal.SNMP_GET`.
- ConfigTool calls `SysProcessExecuteCommand2`, which is undefined there.

So on a BC100: send data with Modbus or MQTT, or pick a CC100 or PFC when HTTP, mail or FTP is required.

## (a) Missing WagoVisuIcons

On one PC, a project with WagoAppControlSuite stopped with "library WagoVisuIcons, 1.1.0.8 is not installed" while 1.1.0.9 was. It appeared when building for the BC100 **and when starting the simulation of a PFC200 project**. The CODESYS window also reported it on the CC100 project. Remedies: download the missing library from the Library Manager, or install the WAGO package that contains it. If the block is not needed, remove the library reference.

Seen again on a PFC200 project with about seventy WAGO and `_FR` libraries, without WagoAppControlSuite. Removing five of the `_FR` libraries did not clear it. The library that asks for it was not found: add libraries a few at a time and build in between.

## Reproduce it

Declare one instance, call the program from a task, build with code generation (*Build > Generate code*). A plain build skips programs that no task calls.

## Moving a project from Patch 1 to Patch 6

Tested in December 2026 on copies, in simulation only: CODESYS 3.5.22.60 with the package "WAGO Devices and Libraries" 2.0.10.6 (device descriptions 6.5.0.10, meant for firmware 32). The table above was **not** redone with these versions.

| Project | Result in 3.5.22.60 |
| --- | --- |
| PFC200 750-8212 | Builds with 0 errors. `FbLatchingRelay` simulated: on, stays on, off. `WagoAppPlcModbus` builds, communication not tested |
| CC100 751-9301 | Device found. One build error, because `WagoAppTeleinfo_FR` was not installed. Not rebuilt since |
| Visualization on Control Win V3 | Builds with 0 errors and answers in simulation, after the steps below |
| BC100 750-8001 | Not tested. It has its own device package |

Steps:

1. Work on a copy and keep the original for the old version.
2. When the project opens, set the compiler, libraries and visualization profile to the newest versions in *Project Environment*.
3. Right-click the controller, then *Update Device*. Do this **before** reading the error list: a missing device description leaves system libraries unresolved. One visualization project went from 501 errors to 0.
4. If the Visualization Manager shows the style as not installed, install its package or select another style. This caused about 100 warnings, not errors.
5. Build with code generation, simulate, and check that the controller firmware matches the new device description before any download.

A new CODESYS installation has its own repositories, so add-ons and packages of the old one must be installed again:

| Missing item | Install |
| --- | --- |
| WAGO devices and `WagoApp...` libraries | WAGO Devices and Libraries |
| `WagoAppTeleinfo_FR`, `WagoAppFilPilote_FR` | the WAGO France add-on package |
| `WagoFlatStyle` | WAGO FlatStyle add-on |
| Visualization, CFC, Modbus, code generators | the CODESYS add-ons, in the CODESYS Installer |
| `IecSfc`, `Analyzation` | probably the CODESYS SFC add-on (not confirmed). The build passed without them in a project that uses no SFC |
