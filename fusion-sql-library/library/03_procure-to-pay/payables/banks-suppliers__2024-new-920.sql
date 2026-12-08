-- ============================================================
-- REPORT  : Banks Suppliers (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, HZ_PARTIES, IBY_ACCT_PMT_PROFILES_TL, IBY_EXT_BANK_ACCOUNTS, IBY_EXTERNAL_PAYEES_ALL, IBY_PMT_INSTR_USES_ALL, POZ_SUPPLIER_SITES_ALL_M
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 920.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : banks, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH  Supplier_email AS
  (
    SELECT
      Payee.EXT_PAYEE_ID
      , Payee.SUPPLIER_SITE_ID
      , Payee.REMIT_ADVICE_EMAIL
      , BankAccount.EXT_BANK_ACCOUNT_ID
      , SupplierSite.VENDOR_SITE_CODE
    FROM
      IBY_EXTERNAL_PAYEES_ALL Payee
      , IBY_PMT_INSTR_USES_ALL Use
      , IBY_EXT_BANK_ACCOUNTS BankAccount
      , POZ_SUPPLIER_SITES_ALL_M SupplierSite
    WHERE
      Payee.EXT_PAYEE_ID       = Use.EXT_PMT_PARTY_ID(           +)
    AND Use.INSTRUMENT_ID      = BankAccount.EXT_BANK_ACCOUNT_ID(+)
    AND Payee.SUPPLIER_SITE_ID = SupplierSite.VENDOR_SITE_ID
    AND Payee.SUPPLIER_SITE_ID IS NOT NULL )
select
  PayProfi.PAYMENT_PROFILE_NAME
  , Checks.CHECK_NUMBER
  , Checks.CHECKRUN_NAME
  , Checks.VENDOR_NAME
  , Checks.VENDOR_ID
  , Checks.VENDOR_SITE_ID
  , SE.REMIT_ADVICE_EMAIL
  , SE.VENDOR_SITE_CODE
  , Party.PARTY_NAME
from
  IBY_ACCT_PMT_PROFILES_TL PayProfi
  , AP_CHECKS_ALL Checks
  , Supplier_email SE
  , HZ_PARTIES Party
where
  PayProfi.PAYMENT_PROFILE_NAME = 'SN US OPS CCD EFT PPP Account'
  AND CHECKRUN_NAME='SGACHUSD062124'
AND Checks.PAYMENT_PROFILE_ID   = PayProfi.PAYMENT_PROFILE_ID(+)
and PayProfi.LANGUAGE           ='US'
AND Checks.VENDOR_SITE_ID       = SE.SUPPLIER_SITE_ID
AND Checks.PARTY_ID             = Party.PARTY_ID
-- AND Party.PARTY_NAME            ='CM LOGISTICS'
order by CHECK_NUMBER