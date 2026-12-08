-- ============================================================
-- REPORT  : Query (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_CALENDARS, GL_FISCAL_DAY_V, GL_LEDGERS
-- PARAMS  : :P_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 117.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
                                                       FiscalDay.*
                                                      , Ledger.LEDGER_ID
                                                      , GlCalendars.CALENDAR_ID
                                                      , GlCalendars.PERIOD_SET_ID
                                                      , GlCalendars.PERIOD_TYPE_ID
                                                FROM
                                                        GL_FISCAL_DAY_V FiscalDay
                                                      , GL_LEDGERS Ledger
                                                      , GL_CALENDARS GlCalendars
                                                WHERE
                                                        FiscalDay.FISCAL_PERIOD_SET_NAME = Ledger.PERIOD_SET_NAME
                                                AND     FiscalDay.FISCAL_PERIOD_TYPE     = Ledger.ACCOUNTED_PERIOD_TYPE
                                                AND     FiscalDay.FISCAL_PERIOD_SET_NAME = GlCalendars.PERIOD_SET_NAME
                                                AND     FiscalDay.FISCAL_PERIOD_TYPE     = GlCalendars.PERIOD_TYPE
                                                        -- and FISCAL_PERIOD_NAME              <= 'Feb-23'
                                                        and     FiscalDay.DAY_OF_MONTH        =1
                                                and     trunc(FISCAL_PERIOD_END_DATE) = TRUNC(:P_date)
                                                and     Ledger.NAME IN ('METCO MX PL MXN'
                                                                     , 'TTI MEX PL MXN')