-- ============================================================
-- REPORT  : Payments Applications (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_RECEIVABLE_APPLICATIONS_ALL
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 177@2024-10-10_224756 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, applications
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
                      SUM (NVL (ara.amount_applied, 0))
                    FROM
                      ar_receivable_applications_all ara
                    WHERE
                      1                                 =1
                    -- AND ara.applied_customer_trx_id     = ps.customer_trx_id
                    -- AND ara.applied_payment_schedule_id = 284430
                      -- AND ara.customer_trx_id     = ps.customer_trx_id
                      AND ara.payment_schedule_id = 284430
                    AND (
                        (
                          ara.REVERSAL_GL_DATE is Null)
                      OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                    AND TRUNC (ara.gl_date)          <= :p_as_of_date 