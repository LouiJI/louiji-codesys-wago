// Event history for a visualization: last 200 events with date and kind, pages of 12 rows, filter on
// alarms, optional CSV file with one line for each event, clock.
// Libraries: SysFile, SysTimeRtc.
// Tested in the CODESYS simulation: dates, pages, filter, 130 events in a row, lines added to the file.
// Declare the instance RETAIN to keep the history after a power cut. The file is written in the calling
// task: use a slow task, and on a WAGO controller prefer the SD card, flash memory wears out.

FUNCTION_BLOCK FB_EventLog
VAR_INPUT
    xWrite : BOOL;                      // One event for each cycle at TRUE
    wsText : WSTRING(60);
    usiKind : USINT;                    // 0 information, 1 warning, 2 alarm
    tZone : TIME := T#1H;               // Local time minus UTC: 1 h in France in winter, 2 h in summer
    xOnlyAlarms : BOOL;                 // Page: alarms only
    xOlder : BOOL;                      // Rising edge: next page
    xNewer : BOOL;                      // Rising edge: page before
    xToFile : BOOL;                     // Also append to the file
    sFile : STRING(80) := 'events.csv';
END_VAR
VAR_OUTPUT
    asTime : ARRAY[1..12] OF STRING(20);
    awsText : ARRAY[1..12] OF WSTRING(60);
    axWarning : ARRAY[1..12] OF BOOL;
    axAlarm : ARRAY[1..12] OF BOOL;
    uiCount : UINT;                     // Events kept
    uiPage : UINT := 1;
    uiPages : UINT := 1;
    udiAlarms : UDINT;                  // Alarms since the start
    udiLines : UDINT;                   // Lines written to the file
    xFileFault : BOOL;                  // Last line not written
    dtNow : DT;                         // Clock of the controller plus tZone
    sClock : STRING(10);
    sPage : STRING(60);
    sFileState : STRING(100);
    axHideAlarm : ARRAY[1..12] OF BOOL;
    asLast : ARRAY[1..5] OF STRING(20); // Last five events, whatever the page and the filter
    awsLast : ARRAY[1..5] OF WSTRING(60);
    axLastAlarm : ARRAY[1..5] OF BOOL;
END_VAR
VAR
    asKept : ARRAY[0..199] OF STRING(20);
    awsKept : ARRAY[0..199] OF WSTRING(60);
    ausiKind : ARRAY[0..199] OF USINT;
    uiNext : UINT;                      // Place of the next event
    fbOlder : R_TRIG;
    fbNewer : R_TRIG;
    xFilterOld : BOOL;
    i : INT;
    j : INT;
    k : INT;
    iSkip : INT;
    iFound : INT;
    udiDay : UDINT;                     // Seconds since midnight
    resClock : SysTimeRtc.RTS_IEC_RESULT;
    sStamp : STRING(20);
    sLine : STRING(120);
    sText : STRING(60);
    hFile : SysFile.RTS_IEC_HANDLE;
    resOpen : SysFile.RTS_IEC_RESULT;
    resWrite : SysFile.RTS_IEC_RESULT;
END_VAR

// ----- implementation -----
dtNow := DWORD_TO_DT(SysTimeRtc.SysTimeRtcGet(resClock)) + tZone;
udiDay := DT_TO_UDINT(dtNow) MOD 86400;
sClock := CONCAT(SEL(udiDay / 3600 < 10, '', '0'), UDINT_TO_STRING(udiDay / 3600));
sClock := CONCAT(sClock, CONCAT(SEL((udiDay / 60) MOD 60 < 10, ':', ':0'), UDINT_TO_STRING((udiDay / 60) MOD 60)));
sClock := CONCAT(sClock, CONCAT(SEL(udiDay MOD 60 < 10, ':', ':0'), UDINT_TO_STRING(udiDay MOD 60)));
IF xWrite THEN
    sStamp := CONCAT(MID(DATE_TO_STRING(DT_TO_DATE(dtNow)), 10, 3), CONCAT(' ', sClock));
    asKept[uiNext] := sStamp;
    awsKept[uiNext] := wsText;
    ausiKind[uiNext] := usiKind;
    uiNext := (uiNext + 1) MOD 200;
    uiCount := MIN(uiCount + 1, 200);
    IF usiKind = 2 THEN
        udiAlarms := udiAlarms + 1;
    END_IF
    IF xToFile THEN
        // Letters above 255 have no place in a STRING: apostrophe for the typographic one, else a question mark
        sText := '';
        FOR k := 0 TO 59 DO
            IF wsText[k] = 0 THEN
                EXIT;
            END_IF
            sText[k] := SEL(wsText[k] < 256, SEL(wsText[k] = 16#2019, 16#3F, 16#27), WORD_TO_BYTE(wsText[k]));
            sText[k + 1] := 0;
        END_FOR
        sLine := CONCAT(sStamp, CONCAT(SEL(usiKind = 2, SEL(usiKind = 1, ';information;', ';warning;'), ';alarm;'), CONCAT(sText, '$R$N')));
        hFile := SysFile.SysFileOpen(sFile, SysFile.ACCESS_MODE.AM_APPEND_PLUS, ADR(resOpen));
        xFileFault := hFile = SysFile.RTS_INVALID_HANDLE;
        IF NOT xFileFault THEN
            SysFile.SysFileWrite(hFile, ADR(sLine), INT_TO_UDINT(LEN(sLine)), ADR(resWrite));
            SysFile.SysFileClose(hFile);
            udiLines := udiLines + 1;
        END_IF
    END_IF
END_IF

// Page shown, newest first
fbOlder(CLK := xOlder);
fbNewer(CLK := xNewer);
iFound := 0;
FOR i := 0 TO UINT_TO_INT(uiCount) - 1 DO
    IF NOT xOnlyAlarms OR ausiKind[i] = 2 THEN
        iFound := iFound + 1;
    END_IF
END_FOR
uiPages := INT_TO_UINT(MAX(1, (iFound + 11) / 12));
IF fbOlder.Q THEN
    uiPage := uiPage + 1;
END_IF
IF fbNewer.Q AND uiPage > 1 THEN
    uiPage := uiPage - 1;
END_IF
IF xOnlyAlarms <> xFilterOld THEN
    uiPage := 1;
    xFilterOld := xOnlyAlarms;
END_IF
uiPage := MIN(uiPage, uiPages);
iSkip := UINT_TO_INT(uiPage - 1) * 12;
j := 0;
FOR i := 1 TO UINT_TO_INT(uiCount) DO
    k := (UINT_TO_INT(uiNext) - i + 200) MOD 200;
    IF NOT xOnlyAlarms OR ausiKind[k] = 2 THEN
        IF iSkip > 0 THEN
            iSkip := iSkip - 1;
        ELSE
            j := j + 1;
            asTime[j] := asKept[k];
            awsText[j] := awsKept[k];
            axWarning[j] := ausiKind[k] = 1;
            axAlarm[j] := ausiKind[k] = 2;
            IF j = 12 THEN
                EXIT;
            END_IF
        END_IF
    END_IF
END_FOR
FOR i := j + 1 TO 12 DO
    asTime[i] := '';
    awsText[i] := "";
    axWarning[i] := FALSE;
    axAlarm[i] := FALSE;
END_FOR
FOR i := 1 TO 12 DO
    axHideAlarm[i] := NOT axAlarm[i];
END_FOR
FOR i := 1 TO MIN(5, UINT_TO_INT(uiCount)) DO
    k := (UINT_TO_INT(uiNext) - i + 200) MOD 200;
    asLast[i] := asKept[k];
    awsLast[i] := awsKept[k];
    axLastAlarm[i] := ausiKind[k] = 2;
END_FOR
sPage := CONCAT('Page ', CONCAT(UINT_TO_STRING(uiPage), CONCAT(' / ', CONCAT(UINT_TO_STRING(uiPages), CONCAT('   -   ', CONCAT(UINT_TO_STRING(uiCount), ' / 200'))))));
IF xFileFault THEN
    sFileState := CONCAT(sFile, ' : error');
ELSIF udiLines > 0 THEN
    sFileState := CONCAT(sFile, CONCAT(' : ', UDINT_TO_STRING(udiLines)));
ELSE
    sFileState := '';
END_IF
