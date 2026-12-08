-- ============================================================
-- REPORT  : Banks Flexfields (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : CE_BANK_BRANCHES_V, HZ_PARTIES, IBY_ACCOUNT_OWNERS, IBY_EXT_BANK_ACCOUNTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 561.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : banks, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
(select
  IEBA.COUNTRY_CODE
, IEBA.BANK_NAME
, IEBA.BANK_NUMBER
, IEBA.BANK_ACCOUNT_NUM
, IEBA.BANK_ACCOUNT_NAME
, IEBA.CURRENCY_CODE
, IEBA.DESCRIPTION
, IEBA.CHECK_DIGITS
, IEBA.BANK_BRANCH_NAME
, IEBA.BRANCH_NUMBER
, IEBA.ATTRIBUTE_CATEGORY
, IEBA.ATTRIBUTE1
, IEBA.ATTRIBUTE2
, IEBA.ATTRIBUTE3
, IEBA.ATTRIBUTE4
, IEBA.ATTRIBUTE5
, IEBA.ATTRIBUTE6
, IEBA.ATTRIBUTE7
, IEBA.ATTRIBUTE8
, IEBA.ATTRIBUTE9
, IEBA.ATTRIBUTE10
, IEBA.ATTRIBUTE11
, IEBA.ATTRIBUTE12
, IEBA.ATTRIBUTE13
, IEBA.ATTRIBUTE14
, IEBA.ATTRIBUTE15
, HP.party_id
from
  IBY_EXT_BANK_ACCOUNTS IEBA
, IBY_ACCOUNT_OWNERS    IAO
, hz_parties            HP
, ce_bank_branches_v    CBBV
where
  1 =1
  -- and hp.party_number           = '150002'
  and IEBA.ext_bank_account_id   = IAO.ext_bank_account_id
  and IAO.Account_owner_party_id = HP.party_id
  and IEBA.bank_id               = CBBV.bank_party_id
  and IEBA.branch_id             = CBBV.branch_party_id
  )