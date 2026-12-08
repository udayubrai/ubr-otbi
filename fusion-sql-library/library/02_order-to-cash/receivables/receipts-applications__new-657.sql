-- ============================================================
-- REPORT  : Receipts Applications (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPTS_ALL, AR_RECEIVABLE_APPLICATIONS_ALL
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 657.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts, applications
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
 select
   -- sum(ara.amount_applied)
   ara.*
 from
   ar_cash_receipts_all           acr1
 , AR_RECEIVABLE_APPLICATIONS_ALL ara
 where
   1                        =1
   AND acr1.CASH_RECEIPT_ID = ara.CASH_RECEIPT_ID
   -- AND acr1.CASH_RECEIPT_ID = acr.cash_receipt_id
   AND ara.status IN ( 'ACC'
                    , 'UNAPP' )
   AND
   (
     (
       ara.REVERSAL_GL_DATE is Null
     )
     OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date
   )
   AND ara.gl_date <= :p_as_of_date