-- ============================================================
-- REPORT  : Banks Payments (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : HZ_CONTACT_POINTS, HZ_ORGANIZATION_PROFILES, IBY_EXT_BANK_ACCOUNTS, IBY_EXTERNAL_PAYERS_ALL, IBY_PMT_INSTR_USES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 597.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : banks, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
      BankBranch.*
    FROM
      IBY_PMT_INSTR_USES_ALL   Use
    , IBY_EXTERNAL_PAYERS_ALL  Payers
    , IBY_EXT_BANK_ACCOUNTS    BankAccount
    , HZ_ORGANIZATION_PROFILES BankBranch
    , HZ_ORGANIZATION_PROFILES Bank
    , HZ_CONTACT_POINTS        BankBranchContact
    WHERE
      Use.EXT_PMT_PARTY_ID                  = Payers.EXT_PAYER_ID(+)
      AND Use.INSTRUMENT_ID                 = BankAccount.EXT_BANK_ACCOUNT_ID(+)
      AND BankAccount.BRANCH_ID             = BankBranch.PARTY_ID(+)
      AND BankAccount.BANK_ID               = Bank.PARTY_ID
      AND Use.INSTRUMENT_TYPE               = 'BANKACCOUNT'
      AND Use.PAYMENT_FLOW                  = 'FUNDS_CAPTURE'
      AND Payers.ACCT_SITE_USE_ID IS NOT NULL
      AND BankAccount.BANK_ID               = BankBranchContact.OWNER_TABLE_ID(+)