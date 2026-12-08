-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_PAYMENT_SCHEDULES_ALL, RA_BATCH_SOURCES_ALL, RA_CUSTOMER_TRX_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 328.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with Conversion_Century AS
  (
    select
      rct.trx_number
      , rct.customer_trx_id
      , rct.trx_date
      , aps.gl_date
      , aps.gl_date_closed
    from
      ra_customer_trx_all rct
      , ra_batch_sources_all rbs
      , ar_payment_schedules_all aps
    where
      1                         =1
    and aps.customer_trx_id     = rct.customer_trx_id
    and rbs.name                = 'MD Conversion Century Transaction'
    and rbs.BATCH_SOURCE_SEQ_ID = rct.BATCH_SOURCE_SEQ_ID)
-- order by
-- 4 desc
select
  CC.*
from
  Conversion_Century CC
  , ar_adjustments_all AAA
where
  cc.customer_trx_id = aaa.customer_trx_id