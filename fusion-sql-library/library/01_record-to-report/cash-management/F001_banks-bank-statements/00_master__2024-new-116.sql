-- ============================================================
-- REPORT  : Banks Bank Statements (cash-management)
-- MODULE  : 01_record-to-report / cash-management
-- TABLES  : CE_BANK_ACCOUNTS, CE_INTERNAL_BANK_ACCTS_V, CE_STATEMENT_HEADERS, CE_STMT_BALANCES, GL_CALENDARS, GL_CODE_COMBINATIONS, GL_FISCAL_DAY_V, GL_LEDGER_CONFIG_DETAILS, GL_LEDGERS
-- PARAMS  : :P_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 116.sql (last saved 2025-07-28)
-- FAMILY  : F001 (master)
-- TAGS    : banks, bank-statements
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
        (
                SELECT DISTINCT
                        -- T288218.C348038316     as c2
                        -- , T288218.C408266749     as c4
                        -- T288218.C10223035 AS Ledger_name
                        T288218.segment1              AS Entity
                      , T288218.segment2              AS Account
                      , T288218.segment3              AS Cost_Center
                      , T288218.segment5              AS Intercompany
                      , NVL(T288218.balance_amount,0) AS Functional_Amount
                      , T288218.C214435915            AS Functional_Currency
                        -- , T288218.C64190816             as c3
                        -- , balance_date
                        -- , T288218.C197594221     as c10
                        -- , T288218.C75721789      as c11
                        -- , T288218.C130160118     as c12
                        -- , T288218.C105329137     as c13
                FROM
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
                                      , V518783208.REPORT_DATE            AS PKA_ReportDate0q
                                      , V518783208.FISCAL_PERIOD_SET_NAME AS PKA_FiscalPeriodSetName0
                                      , V518783208.FISCAL_PERIOD_TYPE     AS PKA_FiscalPeriodType0
                                      , V518783208.PERIOD_SET_ID          AS PKA_GlCalendarsPeriodSetId0
                                      , V518783208.PERIOD_TYPE_ID         AS PKA_GlCalendarsPeriodTypeId0
                                        -- , V256285087.BANK_ACCOUNT_ID        AS PKA_BankAccountId0
                                      , V398580293.balance_amount AS balance_amount
                                      , V398580293.segment1       AS segment1
                                      , V398580293.segment2       AS segment2
                                      , V398580293.segment3       AS segment3
                                      , V398580293.segment5       AS segment5
                                      , V398580293.balance_date
                                FROM
                                        (
                                                SELECT
                                                        Balance.BALANCE_DATE
                                                      , Balance.STATEMENT_HEADER_ID
                                                      , Balance.STMT_BALANCE_ID
                                                      , ('N') AS ADJUSTMENT_PERIOD_FLAG
                                                      , Ledger.LEDGER_ID
                                                      , FIRST_VALUE(Balance.balance_amount) OVER
                                                                                                 (
                                                                                                         PARTITION BY Balance.BANK_ACCOUNT_ID
                                                                                                         ORDER BY balance_date DESC
                                                                                                               , Balance.creation_date DESC
                                                                                                 )
													  /* , FIRST_VALUE(Balance.balance_amount) OVER (order by balance_date desc, Balance.creation_date desc)*/
                                                        AS balance_amount 
                                                      , ledger.name
                                                      , gcc.segment1
                                                      , gcc.segment2
                                                      , gcc.segment3
                                                      , gcc.segment5
                                                FROM
                                                        CE_STMT_BALANCES Balance
                                                      , CE_STATEMENT_HEADERS StatementHeader
                                                      , CE_INTERNAL_BANK_ACCTS_V BankAccount
                                                      , GL_LEDGER_CONFIG_DETAILS LedgerConfigurationDetail
                                                      , GL_LEDGERS Ledger
                                                      , GL_CODE_COMBINATIONS GCC
                                                      , CE_BANK_ACCOUNTS CE_BANK_ACCOUNTS
                                                      , GL_FISCAL_DAY_V FiscalDay
                                                      , GL_CALENDARS GlCalendars
                                                WHERE
                                                        Balance.STATEMENT_HEADER_ID                = StatementHeader.STATEMENT_HEADER_ID
                                                AND     StatementHeader.BANK_ACCOUNT_ID            = BankAccount.BANK_ACCOUNT_ID
                                                AND     BankAccount.ACCOUNT_OWNER_ORG_ID           = LedgerConfigurationDetail.OBJECT_ID
                                                AND     LedgerConfigurationDetail.CONFIGURATION_ID = Ledger.CONFIGURATION_ID
                                                AND     LedgerConfigurationDetail.OBJECT_TYPE_CODE = ('LEGAL_ENTITY')
                                                AND     LedgerConfigurationDetail.SETUP_STEP_CODE  = ('NONE')
                                                AND     Balance.balance_code                       = 'CLBD'
                                                and     Ledger.NAME IN ('METCO MX PL MXN'
                                                                     , 'TTI MEX PL MXN')
                                                        -- AND ( Ledger.NAME IN(:p_SEGMENT1) OR COALESCE(:p_SEGMENT1,NULL) IS NULL )
                                                AND     GCC.code_combination_id = CE_BANK_ACCOUNTS.asset_code_combination_id
                                                AND     Balance.BANK_ACCOUNT_ID = CE_BANK_ACCOUNTS.BANK_ACCOUNT_ID
                                                AND     (
                                                                'PRIMARY' )              = Ledger.LEDGER_CATEGORY_CODE
                                                AND     FiscalDay.FISCAL_PERIOD_SET_NAME = Ledger.PERIOD_SET_NAME
                                                AND     FiscalDay.FISCAL_PERIOD_TYPE     = Ledger.ACCOUNTED_PERIOD_TYPE
                                                AND     FiscalDay.FISCAL_PERIOD_SET_NAME = GlCalendars.PERIOD_SET_NAME
                                                AND     FiscalDay.FISCAL_PERIOD_TYPE     = GlCalendars.PERIOD_TYPE
                                                and     Ledger.NAME IN ('METCO MX PL MXN'
                                                                     , 'TTI MEX PL MXN')
                                                AND     nvl(StatementHeader.intraday_flag,'N') <> 'Y'
                                                        -- and FISCAL_PERIOD_NAME               <= 'Feb-23'
                                                and     trunc(FISCAL_PERIOD_END_DATE) <= TRUNC(:P_date)
												AND Balance.BALANCE_DATE           = FiscalDay.REPORT_DATE
                                                        -- AND
                                                        -- (
                                                        -- (
                                                        -- TRUNC(:P_date)
                                                        -- )
                                                        -- BETWEEN TRUNC(FiscalDay.FISCAL_PERIOD_START_DATE) AND TRUNC(FiscalDay.FISCAL_PERIOD_END_DATE)
                                                        -- )
                                                AND     TRUNC(Balance.balance_date) BETWEEN TRUNC(FiscalDay.FISCAL_PERIOD_START_DATE)
                                                AND     TRUNC(FiscalDay.FISCAL_PERIOD_END_DATE) ) V398580293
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
                                                      , FiscalDay.FISCAL_PERIOD_START_DATE
                                                      , FiscalDay.FISCAL_PERIOD_END_DATE
                                                      , Ledger.LEDGER_ID
                                                      , GlCalendars.CALENDAR_ID
                                                      , GlCalendars.PERIOD_SET_ID
                                                      , GlCalendars.PERIOD_TYPE_ID
                                                      , FiscalDay.DAY_OF_MONTH
                                                FROM
                                                        GL_FISCAL_DAY_V FiscalDay
                                                      , GL_LEDGERS Ledger
                                                      , GL_CALENDARS GlCalendars
                                                WHERE
                                                        FiscalDay.FISCAL_PERIOD_SET_NAME = Ledger.PERIOD_SET_NAME
                                                AND     FiscalDay.FISCAL_PERIOD_TYPE     = Ledger.ACCOUNTED_PERIOD_TYPE
                                                AND     FiscalDay.FISCAL_PERIOD_SET_NAME = GlCalendars.PERIOD_SET_NAME
                                                AND     FiscalDay.FISCAL_PERIOD_TYPE     = GlCalendars.PERIOD_TYPE
                                                        -- and FISCAL_PERIOD_NAME              <= 'Feb-23'
                                                        -- and     FiscalDay.DAY_OF_MONTH        =1
                                                and     trunc(FISCAL_PERIOD_END_DATE) <= TRUNC(:P_date)
                                                and     Ledger.NAME IN ('METCO MX PL MXN'
                                                                     , 'TTI MEX PL MXN')
                                                -- AND
                                                -- (
                                                -- (
                                                -- TRUNC(:P_date)
                                                -- )
                                                -- BETWEEN TRUNC(FiscalDay.FISCAL_PERIOD_START_DATE) AND TRUNC(FiscalDay.FISCAL_PERIOD_END_DATE)
                                                -- )
                                        ) V518783208
                                      , (
                                                SELECT
                                                        /*+ qb_name(LedgerPVO) */
                                                        Ledger.CURRENCY_CODE AS CURRENCY_CODE289
                                                      , Ledger.LEDGER_ID
                                                      , Ledger.NAME            AS NAME496
                                                      , Ledger.PERIOD_SET_NAME AS PERIOD_SET_NAME541
                                                FROM
                                                        GL_LEDGERS Ledger
                                                WHERE
                                                        Ledger.OBJECT_TYPE_CODE = 'L'
                                                and     Ledger.NAME IN ('METCO MX PL MXN'
                                                                     , 'TTI MEX PL MXN')
                                                -- AND ( Ledger.NAME IN(:p_SEGMENT1) OR COALESCE(:p_SEGMENT1,NULL) IS NULL )
                                        ) V498378102
                                      , (
                                                SELECT
                                                        StatementHeader.BANK_ACCOUNT_ID
                                                      , StatementHeader.STATEMENT_HEADER_ID
                                                FROM
                                                        CE_STATEMENT_HEADERS StatementHeader ) V261676629
                                      , (
                                                SELECT
                                                        BankAccount.BANK_ACCOUNT_ID
                                                      , BankAccount.BANK_ACCOUNT_NAME
                                                FROM
                                                        CE_INTERNAL_BANK_ACCTS_V BankAccount ) V256285087
                                WHERE
                                        (
                                                V398580293.LEDGER_ID          = V518783208.LEDGER_ID( +)
                                        AND V398580293.BALANCE_DATE           = V518783208.REPORT_DATE(+)
                                        AND V398580293.ADJUSTMENT_PERIOD_FLAG = V518783208.ADJUSTMENT_PERIOD_FLAG(+)
                                        AND V398580293.LEDGER_ID              = V498378102.LEDGER_ID(             +)
                                        AND V398580293.STATEMENT_HEADER_ID    = V261676629.STATEMENT_HEADER_ID(   +)
                                        AND V261676629.BANK_ACCOUNT_ID        = V256285087.BANK_ACCOUNT_ID(       +) )
                                        -- AND
                                        -- (
                                        -- (
                                        -- (
                                        -- AND V518783208.FISCAL_PERIOD_NAME <= 'Feb-23'
                                and     trunc(V518783208.FISCAL_PERIOD_END_DATE) <= TRUNC(:P_date)
                                        -- AND (
                                        -- (
                                        -- TRUNC(:P_date)
                                        -- )
                                        -- BETWEEN TRUNC(V518783208.FISCAL_PERIOD_START_DATE) AND TRUNC(V518783208.FISCAL_PERIOD_END_DATE)
                                        -- )
                                        -- )
                                        -- )
                                        --
                                        -- (
                                        -- (
                                AND     V498378102.NAME496 IN ('METCO MX PL MXN'
                                                            , 'TTI MEX PL MXN') ) T288218 )
SELECT
        Entity
      ,Account
      ,Cost_Center
      ,Intercompany
      ,Functional_Amount AS FUNCTIONAL_AMOUNT
      ,Functional_Currency
FROM
        SAWITH0
WHERE
        1=1
-- GROUP BY
        -- Entity
      -- ,Account
      -- ,Cost_Center
      -- ,Intercompany
      -- ,Functional_Currency