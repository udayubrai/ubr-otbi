-- ============================================================
-- REPORT  : Banks Payments (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, CE_BANK_ACCOUNTS, CE_BANK_ACCT_USES_ALL, CE_BANK_BRANCHES_V, IBY_EXT_BANK_ACCOUNTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : AP to Bank Join.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : banks, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      distinct T3676880.C155027229 as c2
      , T3676880.C408552189        as c3
      , T3676880.C390840822        as c4
      , T3676880.C166217844        as c5
      , T3676880.C197835478        as c6
    from
      (
        SELECT
          V420737864.INVOICE_NUM            AS C155027229
          , V360131283.BANK_ACCOUNT_NUM_063 AS C408552189
          , V360131283.IBAN_NUMBER1         AS C390840822
          , V335728927.BANK_ACCOUNT_NAME    AS C166217844
          , V335728927.BANK_NAME            AS C197835478
          , V360131283.INVOICE_PAYMENT_ID   AS C24299545
          , V335728927.BANK_ACCOUNT_ID      AS PKA_BankAccountId0
          , V335728927.BRANCH_PARTY_ID      AS PKA_BankBranchBranchPartyId0
          , V420737864.INVOICE_ID           AS PKA_InvoiceId0
        FROM
          (
            SELECT
              InvoicePayment.BANK_ACCOUNT_NUM AS BANK_ACCOUNT_NUM_063
                                 , InvoicePayment.INVOICE_ID
                                 , InvoicePayment.INVOICE_PAYMENT_ID
                                 , (DECODE(ExtBnkAcct.BA_MASK_SETTING
                                 ,'DISPLAY_FIRST',ExtBnkAcct.MASKED_IBAN
                  ,'DISPLAY_LAST',ExtBnkAcct.MASKED_IBAN
                    ,ExtBnkAcct.IBAN))         AS IBAN_NUMBER1
              , BankAccountUse.BANK_ACCOUNT_ID AS BANK_ACCOUNT_ID1
              , ExtBnkAcct.BA_MASK_SETTING
              , ExtBnkAcct.MASKED_IBAN
              , ExtBnkAcct.IBAN
            FROM
              AP_INVOICE_PAYMENTS_ALL InvoicePayment
              , AP_CHECKS_ALL Checks
              , IBY_EXT_BANK_ACCOUNTS ExtBnkAcct
              , CE_BANK_ACCT_USES_ALL BankAccountUse
            WHERE
              (
                InvoicePayment.CHECK_ID           = Checks.CHECK_ID
              AND Checks.EXTERNAL_BANK_ACCOUNT_ID = ExtBnkAcct.EXT_BANK_ACCOUNT_ID( +)
              AND Checks.CE_BANK_ACCT_USE_ID      = BankAccountUse.BANK_ACCT_USE_ID(+))
            AND (
                (
                  InvoicePayment.INV_ORG_ID = 300000002753001
                OR InvoicePayment.ORG_ID    = 300000002753001 ))) V360131283
          , (
            SELECT
              BankAccountReport.BANK_ACCOUNT_ID
              , BankAccountReport.BANK_ACCOUNT_NAME
              , BankBranch.BANK_NAME
              , BankBranch.BRANCH_PARTY_ID
            FROM
              CE_BANK_ACCOUNTS BankAccountReport
              , CE_BANK_BRANCHES_V BankBranch
            WHERE
              BankAccountReport.BANK_BRANCH_ID = BankBranch.BRANCH_PARTY_ID) V335728927
          , (
            SELECT
              InvoiceHeader.INVOICE_ID
              , InvoiceHeader.INVOICE_NUM
            FROM
              AP_INVOICES_ALL InvoiceHeader) V420737864
        WHERE
          V360131283.BANK_ACCOUNT_ID1 = V335728927.BANK_ACCOUNT_ID(+)
        AND V360131283.INVOICE_ID     = V420737864.INVOICE_ID) T3676880)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
  , D1.c4 as c4
  , D1.c5 as c5
  , D1.c6 as c6
from
  (
    select
      0       as c1
      , D1.c2 as c2
      , D1.c3 as c3
      , D1.c4 as c4
      , D1.c5 as c5
      , D1.c6 as c6
    from
      SAWITH0 D1
    order by
      c5
      , c3
      , c2
      , c6
      , c4 ) D1
where
  rownum <= 75001