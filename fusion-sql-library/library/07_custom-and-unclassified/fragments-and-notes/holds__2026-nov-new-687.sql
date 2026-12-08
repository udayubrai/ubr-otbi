-- ============================================================
-- REPORT  : Holds (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : ESS_REQUEST_HISTORY, ESS_REQUEST_PROPERTY
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 687.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : holds
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
    final.requestid,
    final.name,
    final.scheduled  scheduled_time,
    final.submission submission_time,
    final.submitter,
    final.request_state,
    final.parent_child,
    final.parentid,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 1)   param1,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 2)   param2,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 3)   param3,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 4)   param4,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 5)   param5,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 6)   param6,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 7)   param7,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 8)   param8,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 9)   param9,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 10)  param10,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 11)  param11,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 12)  param12,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 13)  param13,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 14)  param14,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 15)  param15,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 16)  param16,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 17)  param17,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 18)  param18,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 19)  param19,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 20)  param20,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 21)  param21,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 22)  param22,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 23)  param23,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 24)  param24,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 25)  param25,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 26)  param26,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 27)  param27,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 28)  param28,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 29)  param29,
    regexp_substr(final.parameters, '[^'
                                    || CHR(10)
                                    || ']+', 1, 30)  param30
FROM
    (
        SELECT
            requestid,
            nvl(name, substr(definition, instr(definition, '/', - 1) + 1))                                                                                                                                                                                                                                                                                         name,
            to_char(scheduled, 'DD-MM-YY HH24:MI:SS', 'NLS_DATE_LANGUAGE=AMERICAN')                                                                                                                                                                                                                                                                                scheduled,
            to_char(submission, 'DD-MM-YY HH24:MI:SS', 'NLS_DATE_LANGUAGE=AMERICAN')                                                                                                                                                                                                                                                                               submission,
            to_char(processstart, 'DD-MM-YY HH24:MI:SS', 'NLS_DATE_LANGUAGE=AMERICAN')                                                                                                                                                                                                                                                                             processstart,
            to_char(processend, 'DD-MM-YY HH24:MI:SS', 'NLS_DATE_LANGUAGE=AMERICAN')                                                                                                                                                                                                                                                                               processend,
            round((EXTRACT(DAY FROM nvl(processend, systimestamp) - processstart) * 24 * 60 * 60 * 1000 + EXTRACT(HOUR FROM nvl(processend,
            systimestamp) - processstart) * 60 * 60 * 1000 + EXTRACT(MINUTE FROM nvl(processend, systimestamp) - processstart) * 60 *
            1000 + EXTRACT(SECOND FROM nvl(processend, systimestamp) - processstart) * 1000) / 60000, 2) numberofminutestorun,
            submitter,
            decode(state, 1, 'Wait', 11, 'Warning',
                   2, 'Ready', 12, 'Succeeded', 3,
                   'Running', 13, 'Paused', 4, 'Completed',
                   14, 'Pending Validation', 5, 'Blocked', 15,
                   'Validation Failed', 6, 'Hold', 16, 'Schedule Ended',
                   7, 'Canceling', 17, 'Finished', 8,
                   'Expired', 18, 'Error Auto-Retry', 9, 'Canceled',
                   19, 'Error Manual Recovery', 10, 'Error', state)                                                                                                                                                                                                                                                                                                request_state,
            decode(absparentid, requestid, 'Parent', 'Child')                                                                                                                                                                                                                                                                                                      parent_child,
            absparentid                                                                                                                                                                                                                                                                                                                                            parentid,
            (
                SELECT
                    LISTAGG(parameters, CHR(10)) WITHIN GROUP(
                    ORDER BY
                        lel
                    )
                FROM
                    (
                        SELECT
                            nvl((
                                SELECT
                                    substr(value, instr(value, '.', 101) + 1, instr(value, '.', 101, 2) - 1 - instr(value, '.', 101))
                                    || '('
                                    || 'argument'
                                    || lel
                                    || ')'
                                FROM
                                    ess_request_property
                                WHERE
                                        requestid = erh.requestid
                                    AND name = 'display.attribute'
                                               || lel
                                               || '.label'
                                    AND ROWNUM = 1
                            ),(
                                SELECT
                                    'argument' || lel value
                                FROM
                                    ess_request_property
                                WHERE
                                        requestid = erh.requestid
                                    AND name = 'submit.argument' || lel
                                    AND ROWNUM = 1
                            ))
                            || '-'
                            || nvl((
                                SELECT
                                    value len
                                FROM
                                    ess_request_property
                                WHERE
                                        requestid = erh.requestid
                                    AND name = 'display.attribute'
                                               || lel
                                               || '.value'
                                    AND ROWNUM = 1
                            ),(
                                SELECT
                                    value
                                FROM
                                    ess_request_property
                                WHERE
                                        requestid = erh.requestid
                                    AND name = 'submit.argument' || lel
                                    AND ROWNUM = 1
                            )) parameters,
                            lel
                        FROM
                            (
                                SELECT
                                    level lel
                                FROM
                                    dual
                                CONNECT BY
                                    level <= 50
                            )
                    )
                WHERE
                    parameters <> '-'
            )                                                                                                                                                                                                                                                                                                                                                      parameters
        FROM
            ess_request_history erh
    ) final
WHERE
        1 = 1
    AND final.request_state = 'Wait'
    AND ( final.submitter NOT LIKE 'FUSION%'
          AND final.submitter NOT IN ( 'FAAdmin', 'FXLOADER_USER' ) )
    AND final.scheduled IS NULL
    --and final.requestid in (1252589,1253430)
ORDER BY
    processstart