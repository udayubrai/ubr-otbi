-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : FUN_FIN_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_PERIODS, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, XLE_FIRSTPARTY_INFORMATION_V
-- PARAMS  : :P_BU_NAME, :P_NATURAL_ACCOUNT, :P_PERIOD_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/fais_generated_artifact_8.CIH - Pending Revenue Recognition Plans JE for the Current Month Results - Report Specification Document _1_.sql (last saved 2026-11-12)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT xle.name AS SUBSIDIARY,
       COUNT(rcta.customer_trx_id) AS COUNT
FROM ra_customer_trx_all          rcta
      ,xle_firstparty_information_v xle
      ,fun_fin_business_units_v     fbu
 WHERE xle.legal_entity_id = rcta.legal_entity_id
   AND fbu.bu_id = rcta.org_id
   AND (fbu.bu_name = :P_BU_NAME OR :P_BU_NAME IS NULL)
   AND EXISTS(SELECT 1
                FROM ra_customer_trx_lines_all rctla
               WHERE rcta.customer_trx_id      = rctla.customer_trx_id
                 AND rctla.accounting_rule_id IS NOT NULL
                 AND NVL(rctla.extended_amount,0) >
                     (
                       SELECT NVL(SUM(NVL(rctlgd.amount,0)),0)
                         FROM ra_cust_trx_line_gl_dist_all rctlgd
                             ,gl_code_combinations         gcc
                             ,gl_periods                   glp
                        WHERE rctlgd.customer_trx_line_id = rctla.customer_trx_line_id
                          AND rctlgd.account_class        = 'REV'
                          AND rctlgd.code_combination_id  = gcc.code_combination_id
                          AND glp.period_set_name         = 'CORPORATE'
                          AND TRUNC(rctlgd.gl_date) BETWEEN glp.start_date AND glp.end_date
                          AND glp.period_name             = :P_PERIOD_NAME
                          AND (gcc.segment4 = :P_NATURAL_ACCOUNT OR :P_NATURAL_ACCOUNT IS NULL)
                     )
			  )
 GROUP BY xle.name
 ORDER BY xle.name
FETCH FIRST 100 ROWS ONLY