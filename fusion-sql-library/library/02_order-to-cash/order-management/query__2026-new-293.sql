-- ============================================================
-- REPORT  : Query (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_DOCUMENT_REFERENCES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 293.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       dcr.HEADER_ID
     , dcr.LINE_ID
     , dcr.FULFILL_LINE_ID
     , dcr.DOC_USER_KEY
FROM   DOO_DOCUMENT_REFERENCES dcr
WHERE  dcr.DOC_REF_TYPE = 'ORIGINAL_SALES_ORDER'