-- ============================================================
-- REPORT  : Query (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_DAILY_RATES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : currency_conversion.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Conversion_Rate AS
  (
    SELECT
      to_number(round(gdr.conversion_rate, 5)) rate
      , gdr.from_currency
      , conversion_date
    FROM
      gl_daily_rates gdr
    WHERE
      1 = 1
      -- AND gdr.from_currency   = 'SAR'
    AND gdr.to_currency     = 'SAR'
    AND gdr.conversion_type = 'Corporate' )
select
  *
from
  Conversion_Rate 
  
