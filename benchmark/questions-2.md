# Ten requests, second set

Target: WAGO PFC200 750-8212, CODESYS V3.5 SP22. For each request write one PROGRAM in Structured Text that uses the WAGO library function block made for the job (WagoApp... or WagoSol... libraries). The needed libraries are in the project, each with its library name as namespace.

Rules, the same for everybody:
- One file per request: q01.st to q10.st. Full text: `PROGRAM Q01 VAR ... END_VAR` then the body. At most 30 lines, no comments.
- Always write library types and blocks with their namespace, for example `WagoAppBuilding.FbSomething`.
- Do not use undeclared global objects. When a block needs a hardware port or module object, declare it as VAR_INPUT of the program, with the type the block expects.
- Inputs and outputs of the need are plain variables of the program (BOOL, REAL...).
- The code should build at the first try. You cannot compile: do your best and do not ask questions.

1. A two-speed fan with repair switch, motor protection, acknowledgement and running time. Outputs: speed 1, speed 2, fault.
2. A Modbus TCP server on port 502 for a SCADA, with 100 holding registers and 16 coils.
3. An e-mail to service@example.com on the rising edge of an alarm, with encryption.
4. Read the energy of a heat meter over M-Bus, primary address 5, on command.
5. Switch a DALI group (group 2) on and off.
6. Sunrise and sunset times for a place at latitude 47, longitude 1, with the time in UTC.
7. Read 10 words of a data block of a Siemens S7 controller at 192.168.1.20, on command.
8. Run an INSERT on a MySQL server, on command.
9. Send three DMX channels (red, green, blue, 0..255) to a DMX line.
10. Read the active power from an Enedis Linky meter over the TIC output.
