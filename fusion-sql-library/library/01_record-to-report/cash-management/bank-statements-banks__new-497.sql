-- ============================================================
-- REPORT  : Bank Statements Banks (cash-management)
-- MODULE  : 01_record-to-report / cash-management
-- TABLES  : CE_INTERNAL_BANK_ACCTS_V, CE_STATEMENT_HEADERS, CE_STMT_BALANCES, GL_LEDGER_CONFIG_DETAILS, GL_LEDGERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 497.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : bank-statements, banks
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
 SELECT
   Balance.BALANCE_DATE
 , Balance.STATEMENT_HEADER_ID
 , Balance.STMT_BALANCE_ID
 , ('N') AS ADJUSTMENT_PERIOD_FLAG
 , Ledger.LEDGER_ID
 , FIRST_VALUE(Balance.balance_amount) OVER (order by balance_date desc, Balance.creation_date desc) as balance_amount
 , ledger.name
 FROM
   CE_STMT_BALANCES         Balance
 , CE_STATEMENT_HEADERS     StatementHeader
 , CE_INTERNAL_BANK_ACCTS_V BankAccount
 , GL_LEDGER_CONFIG_DETAILS LedgerConfigurationDetail
 , GL_LEDGERS               Ledger
 WHERE
   Balance.STATEMENT_HEADER_ID                    = StatementHeader.STATEMENT_HEADER_ID
   AND StatementHeader.BANK_ACCOUNT_ID            = BankAccount.BANK_ACCOUNT_ID
   AND BankAccount.ACCOUNT_OWNER_ORG_ID           = LedgerConfigurationDetail.OBJECT_ID
   AND LedgerConfigurationDetail.CONFIGURATION_ID = Ledger.CONFIGURATION_ID
   AND LedgerConfigurationDetail.OBJECT_TYPE_CODE = ('LEGAL_ENTITY')
   AND LedgerConfigurationDetail.SETUP_STEP_CODE  = ('NONE')
   and Balance.balance_code = 'CLBD'
   AND
   (
     'PRIMARY'
   )
   = Ledger.LEDGER_CATEGORY_CODE