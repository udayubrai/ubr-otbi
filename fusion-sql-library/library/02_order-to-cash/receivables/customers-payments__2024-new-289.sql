-- ============================================================
-- REPORT  : Customers Payments (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : GL_DATE, GL_DATE_CLOSED, RA_BATCH_SOURCES_ALL, RA_CUSTOMER_TRX_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 289.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : customers, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  Sum (amount_due_original) amount_due_original
  ,Sum (AMOUNT_APPLIED) AMOUNT_APPLIED
  ,Sum (AMOUNT_ADJUSTED) AMOUNT_ADJUSTED
  ,Sum (AMOUNT_CREDITED) AMOUNT_CREDITED
from
  (
    select
      -- sum(nvl(aps.amount_due_original,0)) due_amt
      aps.amount_due_original
      ,aps.trx_number
      ,aps.trx_date
      ,aps.gl_date
      ,aps.gl_date_closed
      ,aps.AMOUNT_APPLIED
      ,aps.AMOUNT_ADJUSTED
      ,aps.AMOUNT_CREDITED
    from
      ar_payment_schedules_all aps
      , ra_customer_trx_all rct
      , ra_batch_sources_all rbs
    where
      1                         =1
    and aps.class               = 'INV'
    and aps.customer_trx_id     = rct.customer_trx_id
    and rct.BATCH_SOURCE_SEQ_ID = rbs.BATCH_SOURCE_SEQ_ID(+)
    and (
        case
          rbs.name
        when
          'MD Conversion Century Transaction'
        then
          APS.trx_date
        when
          'MD Century Transaction'
        then
          aps.trx_date
        else
          APS.gl_date
        end )                  <= sysdate
    and aps.gl_date_closed     <= trunc(sysdate)
    and aps.customer_id        = 100000032515713
    -- and aps.amount_due_original>=30
	)