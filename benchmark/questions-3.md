# Ten requests, third set

Target: WAGO PFC200 750-8212, CODESYS V3.5 SP22. For each request write one PROGRAM in Structured Text that uses the WAGO library function block made for the job (WagoApp... or WagoSol... libraries). The needed libraries are in the project, each with its library name as namespace.

Rules, the same for everybody:
- One file per request: q01.st to q10.st. Full text: `PROGRAM Q01 VAR ... END_VAR` then the body. At most 30 lines, no comments.
- Always write library types and blocks with their namespace, for example `WagoAppBuilding.FbSomething`.
- Do not use undeclared global objects. When a block needs a hardware port or module object, declare it as VAR_INPUT of the program, with the type the block expects.
- Inputs and outputs of the need are plain variables of the program (BOOL, REAL...).
- The code should build at the first try. You cannot compile: do your best and do not ask questions.

1. A weekly schedule with a switch output and the time left before the next switching, from a date and time given in input.
2. Be the passive partner of an RK512 link on a serial port at 9600 baud, 8 data bits, even parity: receive data from the partner in an array of 100 bytes.
3. Log four temperatures in a CSV file every 60 seconds, plus a line on an event.
4. Scan all the I/O modules of a WAGO Modbus TCP coupler at 192.168.1.50.
5. Read a file of the controller, /home/codesys/config.csv, on command.
6. Read the units that a Grundfos Magna3 pump uses on its GENIbus link, address 231, on command.
7. Detect an intrusion on a contact with end-of-line resistors, from the raw current and voltage of an analog input.
8. Read a barcode reader on a serial port at 9600 baud, 8 data bits, no parity, with STX and ETX around the code.
9. Repeat a waveform of 24 values stored in an array of REAL, over a period of 24 hours.
10. A continuous temperature controller with setpoint and measured value in REAL and an output in percent.
