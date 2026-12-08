-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_LOOKUP_VALUES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1220.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       UPPER(TRIM(flv.lookup_code)) AS charge_type
     , TRIM(flv.meaning)            AS natural_account
FROM   fnd_lookup_values            flv
WHERE  1                =1
AND    flv.lookup_type  = 'CUST_FREIGHT_TARIFF_ACCOUNT'
AND    flv.language     = USERENV('LANG')
AND    flv.enabled_flag = 'Y'