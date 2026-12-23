// One alarm with delay and acknowledgement, for a list or a visualization.
// Tested in the CODESYS simulation (6 cases): delay, acknowledgement, held button,
// alarm that goes away before being acknowledged.

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE E_AlarmState :
(
    NORMAL := 0,
    ACTIVE := 1,                        // Present, not acknowledged
    ACKNOWLEDGED := 2,                  // Present, acknowledged
    GONE := 3                           // Went away before being acknowledged
);
END_TYPE

FUNCTION_BLOCK FB_Alarm
VAR_INPUT
    xCondition : BOOL;                  // TRUE: abnormal
    tDelay : TIME := T#2S;              // Condition present this long before the alarm
    xAck : BOOL;                        // Rising edge: acknowledge
END_VAR
VAR_OUTPUT
    eState : E_AlarmState := E_AlarmState.NORMAL;
    xPresent : BOOL;                    // ACTIVE or ACKNOWLEDGED
    xUnacknowledged : BOOL;             // ACTIVE or GONE: blink, horn
    udiCount : UDINT;                   // Number of times the alarm came
END_VAR
VAR
    fbDelay : TON;
    fbCome : R_TRIG;
    fbAck : R_TRIG;
END_VAR

// ----- implementation -----
fbDelay(IN := xCondition, PT := tDelay);
fbCome(CLK := fbDelay.Q);
fbAck(CLK := xAck);                     // A button held down does not acknowledge the next alarm

IF fbCome.Q THEN
    eState := E_AlarmState.ACTIVE;
    udiCount := udiCount + 1;
ELSE
    CASE eState OF
        E_AlarmState.ACTIVE:
            IF fbAck.Q THEN
                eState := E_AlarmState.ACKNOWLEDGED;
            ELSIF NOT xCondition THEN
                eState := E_AlarmState.GONE;
            END_IF
        E_AlarmState.ACKNOWLEDGED:
            IF NOT xCondition THEN
                eState := E_AlarmState.NORMAL;
            END_IF
        E_AlarmState.GONE:
            IF fbAck.Q THEN
                eState := E_AlarmState.NORMAL;
            END_IF
    END_CASE
END_IF

xPresent := eState = E_AlarmState.ACTIVE OR eState = E_AlarmState.ACKNOWLEDGED;
xUnacknowledged := eState = E_AlarmState.ACTIVE OR eState = E_AlarmState.GONE;
