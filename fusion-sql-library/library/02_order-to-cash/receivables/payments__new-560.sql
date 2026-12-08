-- ============================================================
-- REPORT  : Payments (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 560.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         *
        FROM
          ar_payment_schedules_all
		  
        WHERE
          1                         =1
          AND CLASS                !='PMT'
          AND AMOUNT_DUE_REMAINING != 0
		  and trx_number='200400043810'