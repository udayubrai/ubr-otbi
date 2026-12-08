-- ============================================================
-- REPORT  : Query (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_PERIODS
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 266.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with Daterange as
        (
                SELECT
                        (:P_AS_OF_DATE) - (LEVEL-1) THEDATE
                FROM
                        DUAL
                CONNECT BY LEVEL < 400) , PREVIOUS_PERIOD AS
        (
                SELECT
                        PERIOD_NAME PREVIOUS_PERIOD_NAME
                        , START_DATE PREVIOUS_START_DATE
                        , END_DATE PREVIOUS_END_DATE
                FROM
                        GL_PERIODS
                WHERE
                        UPPER(PERIOD_SET_NAME)='MD FISCAL'
                AND     START_DATE     <= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-11)
                AND     END_DATE       >= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-11))
				
				select * from PREVIOUS_PERIOD
				