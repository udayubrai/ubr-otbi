-- ============================================================
-- REPORT  : Banks Bank Statements (cash-management)
-- MODULE  : 01_record-to-report / cash-management
-- TABLES  : CE_BANK_ACCOUNTS, CE_INTERNAL_BANK_ACCTS_V, CE_STATEMENT_HEADERS, CE_STMT_BALANCES, GL_CALENDARS, GL_CODE_COMBINATIONS, GL_FISCAL_DAY_V, GL_LEDGER_CONFIG_DETAILS, GL_LEDGERS, XX_BALANCE_AMOUNT
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 494.sql (last saved 2025-07-28)
-- FAMILY  : F003 (variant)
-- TAGS    : banks, bank-statements
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T288218.C348038316     as c2
    , T288218.C64190816      as c3
    , T288218.C408266749     as c4
    , T288218.C214435915     as c5
    , T288218.C10223035      as c6
    , T288218.C197594221     as c10
    , T288218.C75721789      as c11
    , T288218.C130160118     as c12
    , T288218.C105329137     as c13
    -- , T288218.balance_amount as c14
    , T288218.segment1 as c15
    , T288218.segment2 as c16
    , T288218.segment3 as c17
    , T288218.segment4 as c18
	, T288218.xx_balance_amount as c19
	, T288218.BALANCE_DATE as c20
	, T288218.creation_date as c21
    from
      (
        SELECT
          V256285087.BANK_ACCOUNT_NAME      AS C348038316
        , V518783208.FISCAL_PERIOD_NAME     AS C64190816
        , V498378102.PERIOD_SET_NAME541     AS C408266749
        , V498378102.CURRENCY_CODE289       AS C214435915
        , V498378102.NAME496                AS C10223035
        , V398580293.STMT_BALANCE_ID        AS C418346152
        , V498378102.LEDGER_ID              AS C15439104
        , V518783208.FISCAL_YEAR_NUMBER     AS C197594221
        , V518783208.CALENDAR_ID            AS C75721789
        , V518783208.FISCAL_QUARTER_NUMBER  AS C130160118
        , V518783208.FISCAL_PERIOD_NUMBER   AS C105329137
        , V261676629.STATEMENT_HEADER_ID    AS C242063842
        , V518783208.REPORT_DATE            AS PKA_ReportDate0
        , V518783208.FISCAL_PERIOD_SET_NAME AS PKA_FiscalPeriodSetName0
        , V518783208.FISCAL_PERIOD_TYPE     AS PKA_FiscalPeriodType0
        , V518783208.PERIOD_SET_ID          AS PKA_GlCalendarsPeriodSetId0
        , V518783208.PERIOD_TYPE_ID         AS PKA_GlCalendarsPeriodTypeId0
        -- , V256285087.BANK_ACCOUNT_ID        AS PKA_BankAccountId0
        -- , V398580293.balance_amount         AS balance_amount
        , V398580293.xx_balance_amount         AS xx_balance_amount
        , V398580293.BALANCE_DATE         AS BALANCE_DATE
        , V398580293.creation_date         AS creation_date
        , V398580293.segment1         AS segment1
        , V398580293.segment2         AS segment2
        , V398580293.segment3         AS segment3
        , V398580293.segment4         AS segment4
        FROM
          (
            SELECT
              Balance.BALANCE_DATE
            , Balance.STATEMENT_HEADER_ID
            , Balance.STMT_BALANCE_ID
            , ('N') AS ADJUSTMENT_PERIOD_FLAG
            , Ledger.LEDGER_ID
            -- , FIRST_VALUE(Balance.balance_amount) OVER (order by balance_date desc, Balance.creation_date desc) as balance_amount
			, Balance.balance_amount xx_balance_amount
			,  Balance.creation_date
			, ledger.name
			, gcc.segment1
			, gcc.segment2
			, gcc.segment3
			, gcc.segment4
            FROM
              CE_STMT_BALANCES         Balance
            , CE_STATEMENT_HEADERS     StatementHeader
            , CE_INTERNAL_BANK_ACCTS_V BankAccount
            , GL_LEDGER_CONFIG_DETAILS LedgerConfigurationDetail
            , GL_LEDGERS               Ledger
			, GL_CODE_COMBINATIONS GCC
			, CE_BANK_ACCOUNTS         CE_BANK_ACCOUNTS
			,  GL_FISCAL_DAY_V FiscalDay
            , GL_CALENDARS    GlCalendars
            WHERE
              Balance.STATEMENT_HEADER_ID                    = StatementHeader.STATEMENT_HEADER_ID
              AND StatementHeader.BANK_ACCOUNT_ID            = BankAccount.BANK_ACCOUNT_ID
              AND BankAccount.ACCOUNT_OWNER_ORG_ID           = LedgerConfigurationDetail.OBJECT_ID
              AND LedgerConfigurationDetail.CONFIGURATION_ID = Ledger.CONFIGURATION_ID
              AND LedgerConfigurationDetail.OBJECT_TYPE_CODE = ('LEGAL_ENTITY')
              AND LedgerConfigurationDetail.SETUP_STEP_CODE  = ('NONE')
			  and Balance.balance_code = 'CLBD'
			  and Ledger.NAME = 'COHU US USD PL'
			  and GCC.code_combination_id   = CE_BANK_ACCOUNTS.asset_code_combination_id
			  and Balance.BANK_ACCOUNT_ID                       = CE_BANK_ACCOUNTS.BANK_ACCOUNT_ID
			 -- and  Ledger.RET_EARN_CODE_COMBINATION_ID   = GCC.CODE_COMBINATION_ID(+)
          -- AND Ledger.CHART_OF_ACCOUNTS_ID = GCC.CHART_OF_ACCOUNTS_ID(+)
		     and FiscalDay.FISCAL_PERIOD_SET_NAME     = Ledger.PERIOD_SET_NAME
              AND FiscalDay.FISCAL_PERIOD_TYPE     = Ledger.ACCOUNTED_PERIOD_TYPE
              AND FiscalDay.FISCAL_PERIOD_SET_NAME = GlCalendars.PERIOD_SET_NAME
              AND FiscalDay.FISCAL_PERIOD_TYPE     = GlCalendars.PERIOD_TYPE
			  and FiscalDay.FISCAL_PERIOD_NAME = 'Mar-22'
			  AND Balance.BALANCE_DATE           = FiscalDay.REPORT_DATE(+)
			    AND TRUNC( Balance.BALANCE_DATE)BETWEEN FiscalDay.FISCAL_PERIOD_START_DATE AND FiscalDay.FISCAL_PERIOD_END_DATE
              AND
              (
                'PRIMARY'
              )
              = Ledger.LEDGER_CATEGORY_CODE
          )
          V398580293
        , (
            SELECT
              /*+ qb_name(FiscalDayPVO) */
              FiscalDay.ADJUSTMENT_PERIOD_FLAG
            , FiscalDay.FISCAL_PERIOD_NAME
            , FiscalDay.FISCAL_PERIOD_NUMBER
            , FiscalDay.FISCAL_PERIOD_SET_NAME
            , FiscalDay.FISCAL_PERIOD_TYPE
            , FiscalDay.FISCAL_QUARTER_NUMBER
            , FiscalDay.FISCAL_YEAR_NUMBER
            , FiscalDay.REPORT_DATE
            , Ledger.LEDGER_ID
            , GlCalendars.CALENDAR_ID
            , GlCalendars.PERIOD_SET_ID
            , GlCalendars.PERIOD_TYPE_ID
            FROM
              GL_FISCAL_DAY_V FiscalDay
            , GL_CALENDARS    GlCalendars
			, GL_LEDGERS               Ledger
            WHERE 1=1
              and FiscalDay.FISCAL_PERIOD_SET_NAME     = Ledger.PERIOD_SET_NAME
              AND FiscalDay.FISCAL_PERIOD_TYPE     = Ledger.ACCOUNTED_PERIOD_TYPE
              AND FiscalDay.FISCAL_PERIOD_SET_NAME = GlCalendars.PERIOD_SET_NAME
              AND FiscalDay.FISCAL_PERIOD_TYPE     = GlCalendars.PERIOD_TYPE
			  and FISCAL_PERIOD_NAME = 'Mar-22'
          )
          V518783208
        , (
            SELECT
              /*+ qb_name(LedgerPVO) */
              Ledger.CURRENCY_CODE AS CURRENCY_CODE289
            , Ledger.LEDGER_ID
            , Ledger.NAME            AS NAME496
            , Ledger.PERIOD_SET_NAME AS PERIOD_SET_NAME541

            FROM
              GL_LEDGERS Ledger
            WHERE Ledger.OBJECT_TYPE_CODE = 'L'
			and Ledger.NAME = 'COHU US USD PL'
                
              
          )
          V498378102
        , (
            SELECT
              StatementHeader.BANK_ACCOUNT_ID
            , StatementHeader.STATEMENT_HEADER_ID
            FROM
              CE_STATEMENT_HEADERS StatementHeader
          )
          V261676629
        , (
            SELECT
              BankAccount.BANK_ACCOUNT_ID
            , BankAccount.BANK_ACCOUNT_NAME
            FROM
              CE_INTERNAL_BANK_ACCTS_V BankAccount
          )
          V256285087
        WHERE
          (
            V398580293.LEDGER_ID                  = V518783208.LEDGER_ID(+)
            AND V398580293.BALANCE_DATE           = V518783208.REPORT_DATE(+)
            AND V398580293.ADJUSTMENT_PERIOD_FLAG = V518783208.ADJUSTMENT_PERIOD_FLAG(+)
            AND V398580293.LEDGER_ID              = V498378102.LEDGER_ID(+)
            AND V398580293.STATEMENT_HEADER_ID    = V261676629.STATEMENT_HEADER_ID
            AND V261676629.BANK_ACCOUNT_ID        = V256285087.BANK_ACCOUNT_ID
          )
          AND
          (
            (
              (
                V518783208.FISCAL_PERIOD_NAME = 'Mar-22'
              )
            )
            -- AND
            -- (
            -- (
            -- V256285087.BANK_ACCOUNT_NAME = 'US_BOA_USD_01993'
            -- )
            -- )
            AND
            (
              (
                V498378102.NAME496 = 'COHU US USD PL'
              )
            )
          )
      )
      T288218
  )
, SAWITH1 AS
  (
    select distinct
      D1.c2                                                       as c2
    , D1.c3                                                       as c3
    , D1.c4                                                       as c4
    , D1.c5                                                       as c5
    , D1.c6                                                       as c6
    -- , D1.c10 * 10000 + D1.c11 * 100000000 + D1.c12 * 100 + D1.c13 as c7
	-- , D1.c14 as c8
	, D1.c15 as c9
	, D1.c16 as c10
	, D1.c17 as c11
	, D1.c18 as c12
	, D1.c19 as c13
	, D1.c20 as c14
	, D1.c21 as c15
    from
      SAWITH0 D1
  )
select
  -- D1.c1 as c1
 D1.c2 as c2
, D1.c3 as c3
, D1.c4 as c4
, D1.c5 as c5
, D1.c6 as c6
-- , D1.c7 as c7
-- , D1.c8 as c8
, D1.c9 as  c9
, D1.c10 as c10
, D1.c11 as c11
, D1.c12 as c12
, D1.c13 as c13
, D1.c14 as c14
, D1.c15 as c15
from
  (
    select
      -- 0     as c1
     D1.c2 as c2
    , D1.c3 as c3
    , D1.c4 as c4
    , D1.c5 as c5
    , D1.c6 as c6
    -- , D1.c7 as c7
	-- , D1.c8 as c8
	, D1.c9 as  c9
	, D1.c10 as c10
	, D1.c11 as c11
	, D1.c12 as c12
	, D1.c13 as c13
	, D1.c14 as c14
	, D1.c15 as c15
    from
      SAWITH1 D1
    order by
      c6
    , c5
    -- , c7
    , c4
    , c2
  )
  D1
where
  rownum <= 500001