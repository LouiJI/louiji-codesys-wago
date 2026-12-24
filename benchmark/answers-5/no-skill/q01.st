PROGRAM Q01
VAR_INPUT
    dtStart : DT;
    dtNow : DT;
END_VAR
VAR_OUTPUT
    diSeconds : DINT;
END_VAR

// DT counts seconds since 1970. Not DT - DT: that gives a TIME, which overflows after 49 days.
diSeconds := LINT_TO_DINT(UDINT_TO_LINT(DT_TO_UDINT(dtNow)) - UDINT_TO_LINT(DT_TO_UDINT(dtStart)));
