-- ============================================================
-- REPORT  : Applications Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_RECEIVABLE_APPLICATIONS_ALL
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 207@2024-10-28_171815 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : applications, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================

              
                SELECT
                  SUM (NVL (ara.amount_applied, 0))
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                                 =1
                AND ara.applied_customer_trx_id     = 417127
                -- AND ara.applied_payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                AND TRUNC (ara.gl_date)          <= :p_as_of_date ),0) + nvl(
              
                SELECT
                  SUM (NVL (ara.amount_applied, 0))
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                         =1
                AND ara.customer_trx_id     = 417127
                -- AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                AND TRUNC (ara.gl_date)          <= :p_as_of_date ),0) 