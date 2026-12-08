-- ============================================================
-- REPORT  : Query (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_DAILY_RATES
-- PARAMS  : :P_FROM_CURRENCY, :P_TO_CURRENCY
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 396.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  -- FROM_CURRENCY
  -- ,TO_CURRENCY
  CONVERSION_DATE SYSTEM_DATE
  -- ,CONVERSION_TYPE
  , CONVERSION_RATE
  -- ,RATE_SOURCE_CODE
FROM
  GL_DAILY_RATES
WHERE
  1=1
AND (
    FROM_CURRENCY IN (:P_FROM_CURRENCY )
  OR COALESCE(:P_FROM_CURRENCY, NULL) IS NULL )
AND (
    TO_CURRENCY IN (:P_TO_CURRENCY )
  OR COALESCE(:P_TO_CURRENCY, NULL) IS NULL )
AND CONVERSION_TYPE = 'Corporate'
-- and CONVERSION_DATE = (:P_Date)
order by  CONVERSION_DATE desc