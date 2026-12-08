-- ============================================================
-- REPORT  : Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, GL_FISCAL_DAY_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1208.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
                fiscal_period_name
              , fiscal_period_start_date
FROM            gl_fiscal_day_v, ap_invoice_distributions_all aida
WHERE           TRUNC(report_date)            <= TRUNC(aida.accounting_date)
AND             UPPER(fiscal_period_name) NOT LIKE 'ADJ%'
ORDER BY        fiscal_period_start_date DESC
FETCH FIRST 4 ROWS ONLY