-- ============================================================
-- REPORT  : Accounting Invoices (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_CODE_COMBINATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1071.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : accounting, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
INVOICE_TYPE_LOOKUP_CODE AP_INVOICES_ALL AP_LOOKUP_CODES LOOKUP_TYPE = 'INVOICE TYPE' DISPLAYED_FIELD
---------
SEGMENT1
||SEGMENT2
||SEGMENT3
||SEGMENT4
||SEGMENT5
||SEGMENT6 FROM
 GL_CODE_COMBINATIONS