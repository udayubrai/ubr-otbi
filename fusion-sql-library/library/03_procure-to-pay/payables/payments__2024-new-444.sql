-- ============================================================
-- REPORT  : Payments (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : IBY_PAYMENTS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 444.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- select
  -- *
-- from
  -- ap_invoices_all
-- where
  -- invoice_num='COUPA_111'
select
  *
from
  iby_payments_all
where 1=1
  -- invoice_num='COUPA_111'