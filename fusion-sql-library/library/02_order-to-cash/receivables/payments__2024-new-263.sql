-- ============================================================
-- REPORT  : Payments (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 263.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  gl_date dte
  , trx_number
  , trx_date
from
  AR_PAYMENT_SCHEDULES_ALL
where
  trunc(trx_date) between trunc(sysdate-60) and trunc(sysdate)
-- and trunc(gl_date) <= trunc(sysdate-334)
order by
  gl_date desc