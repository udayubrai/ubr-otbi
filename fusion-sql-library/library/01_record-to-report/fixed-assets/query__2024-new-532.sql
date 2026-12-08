-- ============================================================
-- REPORT  : Query (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_TRANSACTION_HEADERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 532.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select 
  *
from
  fa_transaction_headers fth1
where
AND
    -- fth1.transaction_type_code = 'REINSTATEMENT'
	AND fth1.asset_id in (2134,2045
                    ,2333)