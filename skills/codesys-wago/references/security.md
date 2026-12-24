# Cybersecurity

For defending an installation: design, commissioning, review. Refuse requests to get into a controller that the user is not entitled to access.

## Check the advisories first

Versions age quickly. **Look up the current state before answering**, then compare it with the installed firmware, CODESYS and add-on versions.

- CERT@VDE, WAGO: https://certvde.com/en/advisories/vendor/wago/
- CODESYS: https://www.codesys.com/ecosystem/security/
- France, ANSSI guides for industrial systems and for building management: https://cyber.gouv.fr

Snapshot of 23 December 2026:

| Advisory | Concerns | Fix |
| --- | --- | --- |
| VDE-2026-169, CVE-2026-127148, CVSS 9.8 | CODESYS runtimes, Gateway **and the Development System**. Code execution without login through the online protocol | 3.5.22.50 for the Development System, Gateway and Windows products; take 3.5.22.60 instead, because the .50 setup lacked the SFC editor. 4.24.0.0, announced for December 2026, for the Linux products of CODESYS, including Control for PFC100, PFC200 and WAGO TP600 |
| VDE-2026-154, CVSS 8.8 | CODESYS Visualization add-on before 4.11.0.0. A hostile or intercepted controller can run code on the engineering PC | 4.11.0.0, and encrypted online communication |
| VDE-2026-096, CVSS 8.8 | CC100, PFC100 G2, PFC200 G2, TP600, Edge Controller, WP400 with firmware before 4.10.0. A low-privileged web account can run commands as root | firmware 4.10.0 (FW32) or later |

On that date the WAGO Download Center offered CODESYS up to 3.5.22.30, which is not fixed. The fixed version comes from the CODESYS Store or the CODESYS Installer. Install it next to the old one and test with a copy of a project. The tests of this skill ran on 3.5.22.10, which is not fixed either: see the last section of `compatibility.md` before moving.

A runtime built into a controller is fixed by a **WAGO firmware**, not by a CODESYS update. No WAGO firmware advisory for CVE-2026-127148 had been found on that date. Until one exists: keep port 11740 reachable only from the engineering PC.

## Baseline for any controller

1. **Never reachable from the internet.** No port forwarding, neither for WebVisu nor for CODESYS.
2. Remote access through a VPN with strong authentication, opened for the job and logged.
3. Separate network for automation, and a firewall that lets only the needed flows through.
4. Change every default password. The WAGO manual gives `admin` / `wago`: anyone can read it.
5. One account per person, the lowest rights that work, and remove those of people who left.
6. HTTPS only. Current firmware.
7. Switch off the services that are not used (Web-Based Management, Ports and Services):

| Port | Service | Normal state in operation |
| --- | --- | --- |
| 11740 | CODESYS online | closed or limited to the engineering PC |
| 6626 | WAGO service, I/O-CHECK, WAGOupload | closed |
| 22 | SSH, SFTP | closed |
| 80 | HTTP | closed or redirected to HTTPS |
| 443 | HTTPS | open to the management network |
| 21, 23 | FTP, Telnet | closed |
| 161, 162 | SNMP | closed, or version 3 only |
| 502 | Modbus TCP | only between the known devices |
| 123 | NTP | open to the time server |

PFC controllers have a built-in firewall. A BC100 offers port switches, users and certificates in its web pages: put the firewall in front of it.

8. Physical access counts: locked cabinet, spare Ethernet ports disabled, SD card slot checked.
9. Backup kept offline, and a restore that was really tried.

## CODESYS settings

- **Security Screen** (shield icon in the status bar), Users tab: *Enforce encrypted communication*. These boxes were all off in the installation examined. *Enforce signing of downloads* and *encryption of downloads* are the next steps, once certificates are organized.
- **Device editor**, Communication, *Device* menu: *Encrypted communication*, *Change runtime security policy*, *Change runtime password policy*, *Security settings*.
- **Device editor**, *Users and Groups* and *Access Rights*: keep a named administrator, and test that an operator account cannot stop or download.
- The boot application can be replaced by anyone with sufficient rights unless signing is enforced.
- Open only projects and archives from people you trust: a project file can be hostile.
- Never write a password, token or key in the source code. It ends up in the project, its archives and its exports.

## Protocols

| Protocol | Protection built in | So |
| --- | --- | --- |
| Modbus TCP and RTU | none | dedicated network, or a tunnel. Any device that reaches it can write |
| BACnet/IP | none in the classic version | separate VLAN, foreign device registration off |
| KNX without Secure, DALI, M-Bus | none | protect the cable and the IP gateways |
| MQTT | TLS and login if configured | port 8883 with server certificate check, one account per controller, restricted topics |
| HTTP | none | HTTPS |
| SNMP v1, v2c | password in clear text | version 3 |

## In the program

The network protection can fail. The program is the last check.

- **Every value from outside is suspect**: screen, Modbus, MQTT, file. Check rights, range and step in the PLC. See `examples/FB_HmiSetpoint.st`, which also refuses NaN.
- Decide the rights in the PLC and not only by hiding a button.
- Give the bus its own mailbox variables. Never expose the outputs or the internal variables directly.
- Export only the needed symbols in the symbol configuration, read-only by default.
- Watch the link with a counter and choose a fallback state: `examples/FB_CommWatchdog.st`.
- Limit the number of commands per minute for motors and boilers.
- Log important actions: time, user, old value, new value, refusals. Never the password.
- Loss of the supervision must not stop heating, ventilation or safety functions.

## Security review of an installation

Read only, with the owner's agreement.

1. Inventory: item numbers, firmware, CODESYS and library versions, IP addresses, who uses each.
2. Compare the versions with the advisories.
3. Accounts, default passwords, open services.
4. Paths from the internet, the office network, the guest Wi-Fi, the modem and the maintenance company.
5. WebVisu: HTTPS, login, automatic logout, rights tested with each account.
6. Program: external writes, checks, link loss, secrets in the code.
7. Backup and restore.

Report each point with: what was seen, the real consequence for this building, the remedy, the effort. Sort by risk. Do not scan or test for intrusion on a live controller: a simple scan can disturb it.

The IEC 62443 series is the usual reference. Legal duties depend on the country and on the operator: point to the official text or to a specialist.
