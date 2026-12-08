-- ============================================================
-- REPORT  : Customers Invoices (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 590.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  ROWNUM AS LOV_ID
  ,VAL
FROM
  (
    SELECT
    'CUSTOMER SUMMARY' VAL
    FROM
      DUAL
    
    UNION ALL
    
    SELECT
     'INVOICE SUMMARY' VAL
    FROM
      DUAL)
	  