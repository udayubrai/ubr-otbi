-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_CURRENCIES
-- PARAMS  : :P_CURRENCY
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 149.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
        CURRENCY_CODE
from
        fnd_currencies
where
        CURRENCY_CODE in ('USD'
                         ,'GBP'
                         ,'EUR'
                         ,'CAD'
                         ,'MXN')
SELECT
        CURRENCY_CODE
FROM
        fnd_currencies
WHERE
        CURRENCY_CODE IN  CASE WHEN :P_Currency='LC' THEN 'USD' ELSE CURRENCY_CODE
		AND CURRENCY_CODE in ('USD'
                         ,'GBP'
                         ,'EUR'
                         ,'CAD'
                         ,'MXN')