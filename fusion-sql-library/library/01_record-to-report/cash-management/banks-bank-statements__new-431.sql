-- ============================================================
-- REPORT  : Banks Bank Statements (cash-management)
-- MODULE  : 01_record-to-report / cash-management
-- TABLES  : CE_BANK_ACCOUNTS, CE_STATEMENT_HEADERS, CE_STMT_BALANCES, GL_CODE_COMBINATIONS, GL_PERIODS
-- PARAMS  : :P_CURRENCY_CODE, :P_PERIOD_NAME, :P_SEGMENT1, :P_SEGMENT3
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 431.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : banks, bank-statements
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- This Query populates Close Balance for Bank Transactions
SELECT
  balance_amount CLOSE_BAL_BANK
from
  (
    SELECT
      FIRST_VALUE(csb1.balance_amount) OVER (order by balance_date desc, csb1.creation_date desc) as balance_amount
    FROM
      fusion.ce_stmt_balances     csb1
    , fusion.ce_statement_headers csh
    , GL_CODE_COMBINATIONS        GL_CODE_COMBINATIONS
    , CE_BANK_ACCOUNTS            CE_BANK_ACCOUNTS
    , GL_PERIODS                  GL_PERIODS
    WHERE 1=1
      -- csh.bank_account_id             = :p_bank_account_id
      AND csh.statement_header_id     = csb1.statement_header_id
      AND nvl(csh.intraday_flag,'N') <> 'Y'
      -- AND trunc(csb1.balance_date) BETWEEN :gc_from_date AND :gc_to_date
      AND TRUNC( csb1.BALANCE_DATE)BETWEEN GL_PERIODS.START_DATE AND GL_PERIODS.END_DATE
      and GL_CODE_COMBINATIONS.CODE_COMBINATION_ID=CE_BANK_ACCOUNTS.ASSET_CODE_COMBINATION_ID
      and csb1.BANK_ACCOUNT_ID                    =CE_BANK_ACCOUNTS.BANK_ACCOUNT_ID
      AND csb1.balance_code                       = 'CLBD'
      -- and CE_BANK_ACCOUNTS.CURRENCY_CODE          = 'USD'
      -- and GL_CODE_COMBINATIONS.SEGMENT1           = '200'
      -- and GL_CODE_COMBINATIONS.SEGMENT2           = '100010'
      -- and GL_PERIODS.PERIOD_NAME IN ('May-22')
	  AND
      (
        GL_CODE_COMBINATIONS.SEGMENT1 in(:p_SEGMENT1)
        or coalesce(:p_SEGMENT1,null) is NULL
      )
      AND
      (
        GL_CODE_COMBINATIONS.SEGMENT2 in(:p_SEGMENT3)
        or coalesce(:p_SEGMENT3,null) is NULL
      )
      AND
      (
        GL_PERIODS.PERIOD_NAME in(:p_PERIOD_NAME)
        or coalesce(:p_PERIOD_NAME,null) is NULL
      )
      and
      (
        CE_BANK_ACCOUNTS.CURRENCY_CODE in (:p_CURRENCY_CODE)
        or coalesce(:p_CURRENCY_CODE,null)is NULL
      )
  )
where
  rownum = 1