-- ============================================================
-- REPORT  : Payments Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, RA_CUSTOMER_TRX_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 539.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select arps.*, AMOUNT_DUE_REMAINING Balance_amt, rct.trx_number invoice_number
from
  ar_payment_schedules_all arps
, ra_customer_trx_all      rct
where
  1                           =1
  AND arps.customer_trx_id(+) = rct.customer_trx_id
  and rct.trx_number in ( '200400014944', '200400013632', '200400033410','200400016807','200400045435','200400047298', 'Oct21 - 002', '200400013632')
  
  
  select * from ar_payment_schedules_all where TRX_NUMBER= 'DEC-027'
  
  
  select * from ar_payment_schedules_all where CLASS NOT IN ('INV','CM','PMT')
  select * from ar_payment_schedules_all where CLASS  IN ('PMT') and CASH_RECEIPT_ID is null
  
   select count(CLASS) cnt ,class from ar_payment_schedules_all group by class
  CLASS
  
  
  
  300000669662740 , 300000662916706