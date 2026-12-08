-- ============================================================
-- REPORT  : Banks Receipts (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_RECEIPT_METHOD_ACCOUNTS_ALL, AR_RECEIPT_METHODS, CE_BANK_ACCOUNTS, HZ_PARTIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 215.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : banks, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  cba.bank_account_num             Description
  , arm.name||'  '||               cba.bank_account_name
FROM ar_receipt_methods            arm
  , ar_receipt_method_accounts_all rma
  , ce_bank_accounts               cba
  , hz_parties                     hp
Where 1                 =1 arm.receipt_method_id = rma.receipt_method_id
AND rma.bank_account_id = cba.bank_account_id
AND cba.bank_id         = hp.party_id
AND rma.ORG_ID          = :{PARAMETER.OrgId}
AND least(arm.end_date, rma.end_date, cba.end_date)
AND greatest(arm.start_date , rma.start_date, cba.start_date)
  cba.bank_account_num