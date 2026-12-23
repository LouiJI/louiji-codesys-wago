// Cyclic Modbus TCP read of up to 125 registers with fault reporting.
// Library: WagoAppPlcModbus (tested with 1.1.5.15). Call it every cycle.
// Compiled for a PFC200. In simulation only the failure path was run (closed
// port: xFault, xValid stays FALSE). The success path needs a real server.

FUNCTION_BLOCK FB_ModbusTcpRead
VAR_INPUT
    xEnable : BOOL;
    sHost : STRING;                     // IP address of the server
    wPort : WORD := 502;
    bUnitId : BYTE := 1;
    bFunctionCode : BYTE := 3;          // 3 = holding registers, 4 = input registers
    uiAddress : UINT;                   // Check the address offset in the device's manual
    uiCount : UINT := 1;                // 1..125
    tInterval : TIME := T#1S;           // Rest between two requests
    tTimeout : TIME := T#500MS;
END_VAR
VAR_OUTPUT
    xValid : BOOL;                      // awData comes from the last request, which succeeded
    xFault : BOOL;                      // The last request failed
    udiGood : UDINT;
    udiBad : UDINT;
    awData : ARRAY[0..124] OF WORD;
END_VAR
VAR
    fbMaster : WagoAppPlcModbus.FbMbMasterTcp;
    utQuery : WagoAppPlcModbus.typMbQuery;
    utResponse : WagoAppPlcModbus.typMbResponse;
    xTrigger : BOOL;                    // Set here, reset by fbMaster when the job is done
    xWaiting : BOOL;
    fbInterval : TON;
END_VAR

// ----- implementation -----
IF NOT xEnable THEN
    xTrigger := FALSE;
    xWaiting := FALSE;
    xValid := FALSE;
    xFault := FALSE;
END_IF

// Start a request once the previous one is over and the rest time has elapsed
fbInterval(IN := xEnable AND NOT xTrigger AND NOT xWaiting, PT := tInterval);
IF fbInterval.Q THEN
    utQuery.bUnitId := bUnitId;
    utQuery.bFunctionCode := bFunctionCode;
    utQuery.uiReadAddress := uiAddress;
    utQuery.uiReadQuantity := LIMIT(1, uiCount, 125);
    xTrigger := TRUE;
    xWaiting := TRUE;
END_IF

fbMaster(
    xConnect := xEnable,
    sHost := sHost,
    wPort := wPort,
    tTimeOut := tTimeout,
    utQuery := utQuery,
    xTrigger := xTrigger,
    utResponse := utResponse);

// The trigger fell: the job is done, well or badly
IF xWaiting AND NOT xTrigger THEN
    xWaiting := FALSE;
    xFault := fbMaster.xError OR utResponse.wError <> 0;
    xValid := NOT xFault;
    IF xFault THEN
        udiBad := udiBad + 1;           // awData keeps its last good content
    ELSE
        udiGood := udiGood + 1;
        awData := utResponse.awData;
    END_IF
END_IF
