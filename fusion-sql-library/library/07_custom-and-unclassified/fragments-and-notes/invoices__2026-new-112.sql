-- ============================================================
-- REPORT  : Invoices (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 112.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?TOTAL_INV_AMT - sum(TOTAL_NB_BILL_RATE)?>

 <?format-currency:TOTAL_INV_AMT - sum(TOTAL_NB_BILL_RATE);INVOICE_CURRENCY_CODE;'true'?>