// Checks a setpoint coming from a screen, a bus or the cloud before using it.
// Tested in the CODESYS simulation: accepted, refused without rights, out of
// range, step too big, and NaN refused.

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE E_HmiReply :
(
    NONE := 0,
    ACCEPTED := 1,
    NOT_ALLOWED := 2,
    OUT_OF_RANGE := 3,
    STEP_TOO_BIG := 4
);
END_TYPE

FUNCTION_BLOCK FB_HmiSetpoint
VAR_INPUT
    rRequest : REAL;                    // Value typed by the operator
    xAllowed : BOOL;                    // Rights and machine state, decided in the PLC
    rMin : REAL;
    rMax : REAL := 100.0;
    rMaxStep : REAL;                    // Largest change in one go, 0 = no limit
END_VAR
VAR_IN_OUT
    xApply : BOOL;                      // Set by the button, reset here
    rActive : REAL;                     // Value in use, may be PERSISTENT
END_VAR
VAR_OUTPUT
    eReply : E_HmiReply;                // Show it next to the field
    udiRejected : UDINT;
END_VAR

// ----- implementation -----
IF xApply THEN
    xApply := FALSE;
    // Written so that an invalid REAL (NaN) fails the test and is refused
    IF NOT xAllowed THEN
        eReply := E_HmiReply.NOT_ALLOWED;
    ELSIF NOT (rRequest >= rMin AND rRequest <= rMax) THEN
        eReply := E_HmiReply.OUT_OF_RANGE;
    ELSIF rMaxStep > 0.0 AND ABS(rRequest - rActive) > rMaxStep THEN
        eReply := E_HmiReply.STEP_TOO_BIG;
    ELSE
        rActive := rRequest;
        eReply := E_HmiReply.ACCEPTED;
    END_IF
    IF eReply <> E_HmiReply.ACCEPTED THEN
        udiRejected := udiRejected + 1;
    END_IF
END_IF
