-- ============================================================
-- REPORT  : Banks Bank Statements (cash-management)
-- MODULE  : 01_record-to-report / cash-management
-- TABLES  : CE_BANK_ACCOUNTS, CE_INTERNAL_BANK_ACCTS_V, CE_STATEMENT_HEADERS, CE_STMT_BALANCES, GL_CODE_COMBINATIONS, GL_LEDGER_CONFIG_DETAILS, GL_LEDGER_SEGMENT_VALUES, GL_LEDGERS, GL_PERIODS
-- PARAMS  : :P_PERIOD_NAME, :P_SEGMENT1
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 488.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : banks, bank-statements
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  -- FIRST_VALUE(csb1.balance_amount) OVER (order by balance_date desc, csb1.creation_date desc) as balance_amount
  Ledger.LEDGER_ID
, GL_CODE_COMBINATIONS.SEGMENT1
, GL_CODE_COMBINATIONS.SEGMENT2
, CE_BANK_ACCOUNTS.CURRENCY_CODE
, GL_PERIODS.PERIOD_NAME
, FIRST_VALUE(csb1.balance_amount) OVER (order by balance_date desc, csb1.creation_date desc) as balance_amount
, ledger.name
, CE_BANK_ACCOUNTS.BANK_ACCOUNT_NAME
, CE_BANK_ACCOUNTS.asset_code_combination_id
, CE_BANK_ACCOUNTS.BANK_ACCOUNT_ID
FROM
  GL_LEDGER_SEGMENT_VALUES GLE
, ce_stmt_balances         csb1
, ce_statement_headers     csh
, GL_CODE_COMBINATIONS     GL_CODE_COMBINATIONS
, CE_BANK_ACCOUNTS         CE_BANK_ACCOUNTS
, GL_LEDGERS               Ledger
, CE_INTERNAL_BANK_ACCTS_V BankAccount
, GL_LEDGER_CONFIG_DETAILS LedgerConfigurationDetail
, GL_PERIODS               GL_PERIODS
WHERE
  1=1
  -- csh.bank_account_id = :p_bank_account_id
  and csh.statement_header_id                    = csb1.statement_header_id
  and csb1.bank_account_id                       = csh.bank_account_id
  AND BankAccount.ACCOUNT_OWNER_ORG_ID           = LedgerConfigurationDetail.OBJECT_ID
  AND LedgerConfigurationDetail.CONFIGURATION_ID = Ledger.CONFIGURATION_ID
  and GL_CODE_COMBINATIONS.code_combination_id   = CE_BANK_ACCOUNTS.asset_code_combination_id
  and csb1.BANK_ACCOUNT_ID                       = CE_BANK_ACCOUNTS.BANK_ACCOUNT_ID
  AND LedgerConfigurationDetail.OBJECT_TYPE_CODE = ('LEGAL_ENTITY')
  AND LedgerConfigurationDetail.SETUP_STEP_CODE  = ('NONE')
  AND nvl(csh.intraday_flag,'N')                <> 'Y'
  -- AND   trunc(csb1.balance_date) BETWEEN :gc_from_date AND :gc_to_date
  AND csb1.balance_code = 'CLBD'
  -- and GL_CODE_COMBINATIONS.SEGMENT1   = '200'
  AND TRUNC( csb1.BALANCE_DATE)BETWEEN GL_PERIODS.START_DATE AND GL_PERIODS.END_DATE
  -- and GL_CODE_COMBINATIONS.segment1=GLE.segment_value
  -- and Ledger.ledger_id             =GLE.ledger_id
  AND
  (
  GL_PERIODS.PERIOD_NAME in(:p_PERIOD_NAME)
  or coalesce(:p_PERIOD_NAME,null) is NULL
  )
  AND
  (
    GL_CODE_COMBINATIONS.SEGMENT1 in(:p_SEGMENT1)
    or coalesce(:p_SEGMENT1,null) is NULL
  )