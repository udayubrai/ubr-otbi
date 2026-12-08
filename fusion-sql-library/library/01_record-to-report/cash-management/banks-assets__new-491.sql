-- ============================================================
-- REPORT  : Banks Assets (cash-management)
-- MODULE  : 01_record-to-report / cash-management
-- TABLES  : CE_BANK_ACCOUNTS, CE_INTERNAL_BANK_ACCTS_V, CE_STATEMENT_HEADERS, GL_FISCAL_DAY_V, GL_LEDGER_CONFIG_DETAILS, GL_LEDGERS
-- PARAMS  : :P_DATE, :P_SEGMENT1
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 491.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : banks, assets
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  -- FIRST_VALUE(csb1.balance_amount) OVER (order by balance_date desc, csb1.creation_date desc) as balance_amount
  Ledger.LEDGER_ID
-- , GL_CODE_COMBINATIONS.SEGMENT1
-- , GL_CODE_COMBINATIONS.SEGMENT2
, CE_BANK_ACCOUNTS.CURRENCY_CODE
, GL_PERIODS.FISCAL_PERIOD_NAME
-- , FIRST_VALUE(csb1.balance_amount) OVER (order by balance_date desc, csb1.creation_date desc) as balance_amount
, ledger.name
, CE_BANK_ACCOUNTS.BANK_ACCOUNT_NAME
, CE_BANK_ACCOUNTS.asset_code_combination_id
, CE_BANK_ACCOUNTS.BANK_ACCOUNT_ID
FROM
GL_LEDGERS               Ledger
  -- ,GL_LEDGER_SEGMENT_VALUES GLE
-- , ce_stmt_balances         csb1
, ce_statement_headers     csh
-- , GL_CODE_COMBINATIONS     GL_CODE_COMBINATIONS
, CE_BANK_ACCOUNTS         CE_BANK_ACCOUNTS

, CE_INTERNAL_BANK_ACCTS_V BankAccount
, GL_LEDGER_CONFIG_DETAILS LedgerConfigurationDetail
, GL_FISCAL_DAY_V          GL_PERIODS
WHERE
  1=1
  -- csh.bank_account_id = :p_bank_account_id
  -- and csh.statement_header_id                    = csb1.statement_header_id
  -- and csb1.bank_account_id                       = csh.bank_account_id
  AND BankAccount.ACCOUNT_OWNER_ORG_ID           = LedgerConfigurationDetail.OBJECT_ID
  AND LedgerConfigurationDetail.CONFIGURATION_ID = Ledger.CONFIGURATION_ID
  -- and GL_CODE_COMBINATIONS.code_combination_id   = CE_BANK_ACCOUNTS.asset_code_combination_id
  -- and csb1.BANK_ACCOUNT_ID                       = CE_BANK_ACCOUNTS.BANK_ACCOUNT_ID
  AND LedgerConfigurationDetail.OBJECT_TYPE_CODE = ('LEGAL_ENTITY')
  AND LedgerConfigurationDetail.SETUP_STEP_CODE  = ('NONE')
  AND Ledger.LEDGER_CATEGORY_CODE                ='PRIMARY'
  and ADJUSTMENT_PERIOD_FLAG = 'N'
  AND BankAccount.BANK_ACCOUNT_ID                = csh.BANK_ACCOUNT_ID
  AND nvl(csh.intraday_flag,'N')                <> 'Y'
  -- AND   trunc(csb1.balance_date) BETWEEN :gc_from_date AND :gc_to_date
  -- AND csb1.balance_code             = 'CLBD'
  -- and GL_CODE_COMBINATIONS.SEGMENT1 = '100'
  -- and GL_CODE_COMBINATIONS.SEGMENT2 = '100018'
  -- AND TRUNC( csb1.BALANCE_DATE)BETWEEN GL_PERIODS.FISCAL_PERIOD_START_DATE AND GL_PERIODS.FISCAL_PERIOD_END_DATE
  AND TRUNC( GL_PERIODS.REPORT_DATE)BETWEEN GL_PERIODS.FISCAL_PERIOD_START_DATE AND GL_PERIODS.FISCAL_PERIOD_END_DATE
  and GL_PERIODS.FISCAL_PERIOD_SET_NAME = Ledger.PERIOD_SET_NAME
  AND GL_PERIODS.FISCAL_PERIOD_TYPE     = Ledger.ACCOUNTED_PERIOD_TYPE
  -- and csb1.BALANCE_DATE                 = GL_PERIODS.REPORT_DATE
  -- and GL_CODE_COMBINATIONS.segment1     = GLE.segment_value
  -- and Ledger.ledger_id                  = GLE.ledger_id
  and CE_BANK_ACCOUNTS.CURRENCY_CODE     = 'USD'
  AND GL_PERIODS.FISCAL_PERIOD_SET_NAME  = 'COHU GLOBAL CAL'
  and CE_BANK_ACCOUNTS.BANK_ACCOUNT_NAME = 'US_BOA_USD_01993'
  and FISCAL_PERIOD_NAME = 'Mar-22'
  and ledger.name = 'COHU US USD PL'
  -- AND
  -- (
  -- GL_PERIODS.PERIOD_NAME in(:p_PERIOD_NAME)
  -- or coalesce(:p_PERIOD_NAME,null) is NULL
  -- )
  AND
  (
    Ledger.LEDGER_ID in(:p_SEGMENT1)
    or coalesce(:p_SEGMENT1,null) is NULL
  )
  AND
  (
    (
      TRUNC(:P_date)
    )
    BETWEEN TRUNC(GL_PERIODS.FISCAL_PERIOD_START_DATE) AND TRUNC(GL_PERIODS.FISCAL_PERIOD_END_DATE)
  )