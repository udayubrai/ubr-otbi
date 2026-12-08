-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, XLE_FIRSTPARTY_INFORMATION_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/CIH AR Pending Revenue Recognition.sql (last saved 2026-10-27)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT xle.name
      ,COUNT(rcta.customer_trx_id) transaction_count
  FROM ra_customer_trx_all          rcta
      ,xle_firstparty_information_v xle
 WHERE xle.legal_entity_id = rcta.legal_entity_id
   AND EXISTS(SELECT 1
                FROM ra_customer_trx_lines_all rctla
               WHERE rcta.customer_trx_id      = rctla.customer_trx_id
                 AND rctla.accounting_rule_id IS NOT NULL
                 AND NVL(rctla.extended_amount,0) >
                     (
                       SELECT NVL(SUM(NVL(rctlgd.amount,0)),0)
                         FROM ra_cust_trx_line_gl_dist_all rctlgd
                        WHERE rctlgd.customer_trx_line_id = rctla.customer_trx_line_id
                          AND rctlgd.account_class        = 'REV'
                     )
			  )
 GROUP BY xle.name