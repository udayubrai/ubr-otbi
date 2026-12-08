-- ============================================================
-- REPORT  : Payments (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL
-- PARAMS  : :P_INPUT_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 272@2025-01-24_110122 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================

SELECT 
select
       due_date dd
     , sysdate sd
     , :p_input_date pid
    -- ,:p_input_date - due_date duration
from
       ar_payment_schedules_all
fetch first 20 rows only