# Commissioning and troubleshooting

## First connection

1. Install the WAGO package that matches both the CODESYS version and the controller's firmware. Side-by-side CODESYS installations avoid breaking old projects.
2. Put the PC in the same subnet as the controller.
   - BC100: DIP switches, 192.168.1.x.
   - PFC, CC100, Edge Controller, TP600: for a temporary 192.168.1.17, switch on **STOP** (not RESET), then hold RST for more than 8 s until SYS blinks orange. A power cycle cancels it.
   - Without network: WAGO Ethernet Settings with the service cable (750-920 or 750-923). **Never plug or unplug that cable under power.**
3. Open Web-Based Management at `https://<address>`. **Change the default password at once**, then set the clock, NTP and time zone.
4. In CODESYS, scan the network from the device, then log in.
5. On PFC and CC100 the two ports act as a switch by default. Choose separate networks (DSA mode) to split machine and building networks.

## Before leaving the site

- **Create the boot application** (*Online > Create boot application*). Without it the program is lost at the next power cycle.
- Switch on RUN, then power-cycle and watch the restart.
- Only compiled code is stored by default. Also download the source code, or archive the project (`.projectarchive`).
- Pin the library versions, so that another PC builds the same program.
- Make a backup: *Package Server > Firmware Backup* or an SD card image. Create the boot application first, and do not rely on a backup you have never restored.
- Note firmware, package version, CODESYS version and IP plan.

## LEDs (PFC, CC100, Edge Controller, TP600)

| LED | State | Meaning |
| --- | --- | --- |
| SYS | green | ready |
| SYS | orange | starting |
| SYS | blinking orange | temporary address 192.168.1.17 active |
| SYS | blinking green/red | firmware update or factory reset in progress: do not cut the power |
| SYS | blinking orange/red | demo licence running |
| SYS | blinking red | licence missing or expired, that function is blocked |
| RUN | green | program running |
| RUN | blinking green | no program |
| RUN | blinking green/red | one application runs, another is stopped |
| RUN | red | program stopped |
| RUN | blinking red | exception |
| RUN | blinking orange/green | CPU load between 80 and 90 % |
| RUN | orange | stopped on a breakpoint |
| RUN | off | no runtime selected |
| I/O | green | local bus running |
| I/O | red | hardware fault |
| I/O | blinking red at 2 Hz | error that a power cycle may clear |
| I/O | red blink sequence | local bus error, read the code: module order, module fault, end module 750-600 |

I/O blink code: fast blinking (10 Hz), pause, slow blinks = error code, pause, slow blinks = argument. Count both and look them up in the manual.

## Reset switch and button (PFC, CC100, Edge Controller, TP600)

The effect of RST depends on the switch position. **Look at the switch before pressing.**

| Switch | Action | Effect |
| --- | --- | --- |
| RESET held 2 to 7 s | release | warm reset of the application |
| RESET held over 7 s | release | cold reset, **RETAIN values are lost** |
| RUN or STOP | RST 1 to 8 s | restart, like a power cycle |
| STOP | RST over 8 s | temporary address 192.168.1.17 |
| RESET | RST over 8 s | **factory reset: program and settings are erased.** Never cut the power meanwhile |

## Symptom to cause

| Symptom | Check |
| --- | --- |
| Not found in the scan | subnet, PC firewall, runtime disabled, wrong package version |
| Device version mismatch at login | update the device in the project to the installed firmware, on a copy |
| Program gone after a power cut | no boot application |
| Program loaded but nothing moves | switch on STOP, program not called by a task, output not mapped |
| I/O all zero | module list differs from the real order, supply modules missing from the tree, no field supply |
| Values lost at power cycle | RETAIN or PERSISTENT missing, or cold reset |
| Exception | log in and read the call stack and device log; suspects are array index, pointer, division by zero, endless loop |
| High CPU load | cycle time too short, heavy visualization, file writes each cycle |
| Wrong schedule | clock, time zone, NTP |
| Modbus gives shifted values | zero-based or one-based address, word order, function code 3 or 4 |

Read the logs in Web-Based Management under Diagnostic. The files can be downloaded.

## Firmware update

Read the release notes, make a backup, plan the downtime, and keep a way back.

- WAGOupload with a `.wup` file keeps the network settings. It needs ping, and ports 22 and 6626 open in TCP and UDP.
- An SD card image (`.img`) resets the controller to factory settings.
- BC100: from Web-Based Management.
- Afterwards: update the device in CODESYS, rebuild, create the boot application again, test.
- Never cut the power during the update.

## Security

Before handing over: no default password, unused services off, HTTPS, firmware compared with the advisories, nothing reachable from the internet. Full list in `security.md`.
