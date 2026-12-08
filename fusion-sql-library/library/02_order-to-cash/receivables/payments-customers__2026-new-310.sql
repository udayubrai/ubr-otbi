-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 310.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
         CUSTOMER_ID
       , sum (AMOUNT_DUE_ORIGINAL)
from     AR_PAYMENT_SCHEDULES_ALL
GROUP BY CUSTOMER_ID
HAving sum (AMOUNT_DUE_ORIGINAL)>100000