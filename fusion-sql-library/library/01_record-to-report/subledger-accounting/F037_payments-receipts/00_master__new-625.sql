-- ============================================================
-- REPORT  : Payments Receipts (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, FUN_FIN_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_LEDGERS, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUSTOMER_TRX_ALL, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_AS_OF_DATE, :P_LEDGER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 625.sql (last saved 2025-07-28)
-- FAMILY  : F037 (master)
-- TAGS    : payments, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Amount AS
  (
    SELECT *
    FROM
      (
        SELECT
          AMOUNT_DUE_ORIGINAL
        , TRX_NUMBER
        , CLASS
        , STATUS
        , PAYMENT_SCHEDULE_ID
        , CUSTOMER_TRX_ID
        , ORG_ID
        , CASH_RECEIPT_ID
        , CUSTOMER_TRX_ID Common_id
        FROM
          ar_payment_schedules_all
        WHERE
          1                         =1
          AND CLASS                !='PMT'
          AND AMOUNT_DUE_ORIGINAL != 0
        UNION
        SELECT
          AMOUNT_DUE_REMAINING AMOUNT_DUE_ORIGINAL
        , TRX_NUMBER
        , CLASS
        , STATUS
        , PAYMENT_SCHEDULE_ID
        , CUSTOMER_TRX_ID
        , ORG_ID
        , CASH_RECEIPT_ID
        , CASH_RECEIPT_ID Common_id
        FROM
          ar_payment_schedules_all
        WHERE
          1                         =1
          AND CLASS                 ='PMT'
          AND AMOUNT_DUE_REMAINING != 0
      )
  )
/* SELECT DISTINCT
  -- concat_values
  name     Ledger_Name
, segment1 Entity
, segment2 Account
, Segment3 Cost_Center
, segment5 Intercompany
-- , bu_name
-- , invoice_number
-- , tab.common_id
, SUM(AMOUNT_DUE_ORIGINAL) Functional_Amount
, CURRENCY_CODE            Functional_Currency
  -- , SOURCE_DISTRIBUTION_TYPE
FROM
  ( */
    SELECT
      -- /*+ qb_name(SubledgerJournalDistributionPVO) */
      -- Xladistlink.AE_HEADER_ID
      -- , Xladistlink.REF_AE_HEADER_ID
      -- , Xladistlink.SOURCE_DISTRIBUTION_ID_NUM_1
      -- Xladistlink.SOURCE_DISTRIBUTION_TYPE
      -- , Xladistlink.TEMP_LINE_NUM
      -- , Xlalines.CODE_COMBINATION_ID
      -- , Ledgers.CHART_OF_ACCOUNTS_ID
      -- , BIFlexfieldEO.CODE_COMBINATION_ID  AS s_g_0
      -- , BIFlexfieldEO.CHART_OF_ACCOUNTS_ID AS s_g_1
      (DECODE(BIFlexfieldEO.CHART_OF_ACCOUNTS_ID
              , 1117, BIFlexfieldEO.SEGMENT1 ||
                '.'                          ||
                  BIFlexfieldEO.SEGMENT2     ||
                '.'                          ||
                  BIFlexfieldEO.SEGMENT3     ||
                '.'                          ||
                  BIFlexfieldEO.SEGMENT4     ||
                '.'                          ||
                  BIFlexfieldEO.SEGMENT5     ||
                '.'                          ||
                  BIFlexfieldEO.SEGMENT6     ||
                '.'                          ||
                  BIFlexfieldEO.SEGMENT7
              , NULL)) AS CONCAT_VALUES
    , BIFlexfieldEO.SEGMENT1
    , BIFlexfieldEO.SEGMENT2
    , BIFlexfieldEO.SEGMENT3
      -- , BIFlexfieldEO.SEGMENT4
    , BIFlexfieldEO.SEGMENT5
      -- , BIFlexfieldEO.SEGMENT6
      -- , BIFlexfieldEO.SEGMENT7
    , fun.bu_name                      bu_name
    , TransactionHeaderDist.TRX_NUMBER invoice_number
    , ledgers.name
    , TransactionHeaderDist.customer_trx_id common_id
    , Ledgers.CURRENCY_CODE                 CURRENCY_CODE
    , AMOUNT_DUE_ORIGINAL
    FROM
      XLA_DISTRIBUTION_LINKS       Xladistlink
    , XLA_AE_LINES                 Xlalines
    , GL_LEDGERS                   Ledgers
    , GL_CODE_COMBINATIONS         BIFlexfieldEO
    , fun_fin_business_units_v     fun
    , RA_CUSTOMER_TRX_ALL          TransactionHeaderDist
    , RA_CUST_TRX_LINE_GL_DIST_ALL TransactionLineDistribution
    , xla_transaction_entities     xte
    , Amount
      -- ,gl_periods glp
    WHERE
      (
        Xladistlink.AE_HEADER_ID       = Xlalines.AE_HEADER_ID
        AND Xladistlink.AE_LINE_NUM    = Xlalines.AE_LINE_NUM
        AND Xladistlink.APPLICATION_ID = Xlalines.APPLICATION_ID
        AND Xlalines.LEDGER_ID         = Ledgers.LEDGER_ID
      )
      AND Xlalines.CODE_COMBINATION_ID <> -1
      AND Xlalines.CODE_COMBINATION_ID  = BIFlexfieldEO.CODE_COMBINATION_ID(+)
      AND ledgers.CHART_OF_ACCOUNTS_ID  = BIFlexfieldEO.CHART_OF_ACCOUNTS_ID(+)
      and BIFlexfieldEO.SEGMENT2                              ='195000'
      and BIFlexfieldEO.SEGMENT5                              ='203'
      and BIFlexfieldEO.SEGMENT1                              ='200'
      AND SOURCE_DISTRIBUTION_TYPE IN ('RA_CUST_TRX_LINE_GL_DIST_ALL')
      AND fun.bu_id                                           =TransactionHeaderDist.org_id
      AND TransactionLineDistribution.CUSTOMER_TRX_ID         = TransactionHeaderDist.CUSTOMER_TRX_ID
      AND TransactionLineDistribution.ORG_ID                  = fun.BU_ID
      AND TransactionLineDistribution.CUST_TRX_LINE_GL_DIST_ID= Xladistlink.SOURCE_DISTRIBUTION_ID_NUM_1
      AND xte.SECURITY_ID_INT_1                               =TransactionHeaderDist.org_id
      AND TransactionHeaderDist.customer_trx_id               = xte.source_id_int_1
      -- and  AMOUNT_DUE_REMAINING != 0
      AND Xlalines.accounting_class_code='RECEIVABLE'
      and xte.ENTITY_CODE               = 'TRANSACTIONS'
      AND amount.common_id              =TransactionHeaderDist.customer_trx_id
      AND Xlalines.ACCOUNTING_DATE     <=:p_as_of_date
      AND ledgers.name                  = (:P_ledger)
    and TransactionHeaderDist.TRX_NUMBER IN( '200400028687')
    -- ,'200400050298'
    -- ,'200400050299'
    -- ,'200400050359'
    -- ,'200400050731'
    -- ,'200400050995')
    -- and ledgers.period_set_name=gl.period_set_name