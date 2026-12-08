-- ============================================================
-- REPORT  : Receipts Applications (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPTS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 800.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts, applications
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select *
from
  ar_cash_receipts_all
where
  receipt_number ='2002'
  
  
  AR_RECEIVABLE_APPLICATIONS_ALL