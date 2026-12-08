-- ============================================================
-- REPORT  : Aging Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_AGING_GT
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 74.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : aging, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT aia.party_name vendor_name
       , aia.party_site_name party_site_name
       , aia.invoice_num invoice_number
       , aia.invoice_id
       , aia.trx_currency_code inv_curr
       , aia.entered_rem_amount
       , aia.accounted_rem_amount
       , aia.PAYABLE_INV_BASE_AMOUNT ai_base_amount
       , aia.acctd_gross_total
       , aia.COLUMN1 bucket_1
       , aia.COLUMN2 bucket_2
       , aia.COLUMN3 bucket_3
       , aia.COLUMN4 bucket_4
       , aia.COLUMN5 bucket_5
       , aia.AI_APS_ROUNDING_AMOUNT ai_aps_Rounding
       , aia.TB_APS_ROUNDING_AMOUNT tb_aps_catch_all
    FROM ap_invoice_aging_gt aia