-- ============================================================
-- REPORT  : Payments Applications (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 375.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, applications
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
              aps.*
            FROM
              ar_receivable_applications_all ara
              , ar_payment_schedules_all aps
            WHERE
              1                                 =1
            and aps.customer_id                 = 100000040813138
            and ara.applied_payment_schedule_id = aps.payment_schedule_id
            -- and ara.customer_trx_id = aps.customer_trx_id
            AND ara.gl_date                     <= trunc(sysdate)
