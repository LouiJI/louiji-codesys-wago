# Ten requests

Target: WAGO PFC200 750-8212, CODESYS V3.5 SP22. For each request write one PROGRAM in Structured Text that uses the WAGO library function block made for the job (WagoApp... or WagoSol... libraries). The needed libraries are in the project, each with its library name as namespace.

Rules, the same for everybody:
- One file per request: q01.st to q10.st. Full text: `PROGRAM Q01 VAR ... END_VAR` then the body. At most about 45 lines, few comments.
- Always write library types and blocks with their namespace, for example `WagoAppBuilding.FbSomething`.
- Do not use undeclared global objects. When a block needs a hardware port or module object, declare it as VAR_INPUT of the program, with the type the block expects.
- Inputs and outputs of the need are plain variables of the program (BOOL, REAL...).
- The code should build at the first try. You cannot compile: do your best and do not ask questions.

1. A dimmable light with two push buttons (brighter, darker), plus central on and central off. Output in 0..32767 for an analog module.
2. A venetian blind with two push buttons (up, down) and an alarm position on strong wind. Outputs: relay up, relay down.
3. A circulation pump: enable, outside temperature, motor protection contact, fault acknowledgement, anti-seize run. Output: pump relay, fault.
4. Read 10 holding registers from address 0 of a Modbus TCP device (192.168.1.50, unit 1) every second.
5. Publish a temperature as a small JSON text on the MQTT topic "site/temp" every 60 s, QoS 1.
6. An EnOcean rocker switch (profile F6-02-xx) that drives a light on and off. The EnOcean gateway or receiver is already handled elsewhere if the block allows it.
7. A GET request to https://example.com/api/state, on a rising edge, with the response in a text variable.
8. An SMI blind motor sent to 50 % on a rising edge.
9. Check whether the file /home/codesys/config.csv exists, and copy it to /home/codesys/config.bak on command.
10. Read the values of a Grundfos MAGNA3 pump over GENIbus: running state or fault, and head or flow.
