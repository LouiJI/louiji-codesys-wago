# Controllers

Figures come from public WAGO manuals and the device descriptions. Check the data sheet of the exact item number before ordering.

## BC100 (750-8000, 750-8001)

| | 750-8000 ECO | 750-8001 |
| --- | --- | --- |
| Program / data memory | 16 MB / 16 MB | 16 MB / 32 MB |
| Retentive memory | 64 kB | 96 kB retain and persistent, plus 32 kB flags |
| SD card | no | yes, SD or SDHC up to 32 GB |
| Field supply | needs a supply module, e.g. 750-602 | separate field supply |

Both: 600 MHz, 256 MB RAM, two 10/100 Ethernet ports, 64 I/O modules, 250 with bus extension, clock kept for at least 6 days.

- DIP switches set the last octet of 192.168.1.x. All on: DHCP. All off: address set in Web-Based Management. A change needs a power cycle.
- **Outputs keep their state when the switch goes from RUN to STOP.** Plan for it before anyone uses that switch on a live machine.
- Several network libraries do not compile: see compatibility.md.

## CC100 (751-9x01 and variants)

Compact controller with on-board I/O. 751-9301 is the base model, 751-9401 adds CAN, 751-9403 is the DALI variant. Some documents print "750-9x0x": the item numbers start with 751.

## PFC100 (750-811x) and PFC200 (750-821x)

Modular controllers with the 750/753 local bus (Kbus). 750-8212/000-100 is a BACnet variant and 750-8217 has a mobile network modem. Clock kept for about 7 days (PFC100) and 30 days (PFC200); CC100 6 days.

## WAGO OS 2.0 devices

751-9412 and PFC400 750-8400 use a separate device generation. Nothing here was tested on them.

## Defaults worth knowing

A new standard project created here had a cyclic task of 10 ms on the BC100 and 50 ms on the CC100 and PFC200. Set the interval on purpose, and never derive durations from a cycle count.

## Analog values

| Module | Signal | Raw value |
| --- | --- | --- |
| 750-455 | 4..20 mA in | about 0 at 4 mA, about 32752 at 20 mA. Status 0x41 below range, 0x42 above |
| 750-555 | 4..20 mA out | 0..32767. Status 0x40 on wire break |

Read the status byte before trusting the value: 0 can mean 4 mA or a broken loop.

```
IF bStatus = 0 THEN
    rTemp := WagoAppBuilding.Fu2Point(rInput := INT_TO_REAL(iRaw), rX1 := 0.0, rY1 := -20.0, rX2 := 32752.0, rY2 := 80.0);
END_IF
xSensorFault := bStatus <> 0;
```

`Fu2Point` needs rX1 < rX2. The status byte is only in the process image if the module is configured to show it.
