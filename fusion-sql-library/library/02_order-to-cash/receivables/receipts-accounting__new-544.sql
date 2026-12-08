-- ============================================================
-- REPORT  : Receipts Accounting (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPT_HISTORY_ALL, AR_CASH_RECEIPTS_ALL, AR_DISTRIBUTIONS_ALL, AR_PAYMENT_SCHEDULES_ALL, FUN_FIN_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_LEDGERS, HZ_CUST_ACCOUNTS, HZ_PARTIES, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUSTOMER_TRX_ALL, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 544.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With Amount AS
  (
    select *
    from
      (
        select
          AMOUNT_DUE_REMAINING
        , TRX_NUMBER
        , CLASS
        , STATUS
        , PAYMENT_SCHEDULE_ID
        , CUSTOMER_TRX_ID
        , ORG_ID
        , CASH_RECEIPT_ID
        , CUSTOMER_TRX_ID Common_id
        from
          ar_payment_schedules_all
        WHERE
          1          =1
          AND CLASS !='PMT'
		  and AMOUNT_DUE_REMAINING<>0
        UNION
        SELECT
          AMOUNT_DUE_REMAINING
        , TRX_NUMBER
        , CLASS
        , STATUS
        , PAYMENT_SCHEDULE_ID
        , CUSTOMER_TRX_ID
        , ORG_ID
        , CASH_RECEIPT_ID
        , CASH_RECEIPT_ID Common_id
        from
          ar_payment_schedules_all
        WHERE
          1         =1
          AND CLASS ='PMT'
		  and AMOUNT_DUE_REMAINING<>0
      )
  )
select distinct
  concat_values
, segment1
, segment2
, segment5
, bu_name
  -- , invoice_number
, name
,Cust_Name
  -- , tab.common_id
, sum(Amount.AMOUNT_DUE_REMAINING) AMOUNT_DUE_REMAINING
from
  (
    SELECT
      -- /*+ qb_name(SubledgerJournalDistributionPVO) */
      -- Xladistlink.AE_HEADER_ID
      -- , Xladistlink.REF_AE_HEADER_ID
      -- , Xladistlink.SOURCE_DISTRIBUTION_ID_NUM_1
      -- , Xladistlink.SOURCE_DISTRIBUTION_TYPE
      -- , Xladistlink.TEMP_LINE_NUM
      -- , Xlalines.CODE_COMBINATION_ID
      -- , Ledgers.CHART_OF_ACCOUNTS_ID
      -- , BIFlexfieldEO.CODE_COMBINATION_ID  AS s_g_0
      -- , BIFlexfieldEO.CHART_OF_ACCOUNTS_ID AS s_g_1
      (decode(BIFlexfieldEO.CHART_OF_ACCOUNTS_ID, 1117, BIFlexfieldEO.SEGMENT1 ||
                '.'                                                            ||
                  BIFlexfieldEO.SEGMENT2                                       ||
                '.'                                                            ||
                  BIFlexfieldEO.SEGMENT3                                       ||
                '.'                                                            ||
                  BIFlexfieldEO.SEGMENT4                                       ||
                '.'                                                            ||
                  BIFlexfieldEO.SEGMENT5                                       ||
                '.'                                                            ||
                  BIFlexfieldEO.SEGMENT6                                       ||
                '.'                                                            ||
                  BIFlexfieldEO.SEGMENT7
              , null)) AS CONCAT_VALUES
    , BIFlexfieldEO.SEGMENT1
    , BIFlexfieldEO.SEGMENT2
      -- , BIFlexfieldEO.SEGMENT3
      -- , BIFlexfieldEO.SEGMENT4
    , BIFlexfieldEO.SEGMENT5
      -- , BIFlexfieldEO.SEGMENT6
      -- , BIFlexfieldEO.SEGMENT7
    , fun.bu_name                      bu_name
    , TransactionHeaderDist.TRX_NUMBER invoice_number
    , ledgers.name
    , TransactionHeaderDist.customer_trx_id common_id
	, Party_name Cust_Name
    FROM
      XLA_DISTRIBUTION_LINKS       Xladistlink
    , XLA_AE_LINES                 Xlalines
    , GL_LEDGERS                   Ledgers
    , GL_CODE_COMBINATIONS         BIFlexfieldEO
    , fun_fin_business_units_v     fun
    , RA_CUSTOMER_TRX_ALL          TransactionHeaderDist
    , RA_CUST_TRX_LINE_GL_DIST_ALL TransactionLineDistribution
    , xla_transaction_entities     xte
	,  HZ_CUST_ACCOUNTS    PayingCustAcct
	, HZ_PARTIES HPZ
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
      -- and BIFlexfieldEO.SEGMENT2                              ='195000'
      -- and BIFlexfieldEO.SEGMENT5                              ='201'
      -- and BIFlexfieldEO.SEGMENT1                              ='100'
      and SOURCE_DISTRIBUTION_TYPE                            ='RA_CUST_TRX_LINE_GL_DIST_ALL'
      and fun.bu_id                                           =TransactionHeaderDist.org_id
      and TransactionLineDistribution.CUSTOMER_TRX_ID         = TransactionHeaderDist.CUSTOMER_TRX_ID
      AND TransactionLineDistribution.ORG_ID                  = fun.BU_ID
      and TransactionLineDistribution.CUST_TRX_LINE_GL_DIST_ID= Xladistlink.SOURCE_DISTRIBUTION_ID_NUM_1
      and xte.SECURITY_ID_INT_1                               =TransactionHeaderDist.org_id
      AND TransactionHeaderDist.customer_trx_id               = xte.source_id_int_1
	  AND TransactionHeaderDist.PAYING_CUSTOMER_ID = PayingCustAcct.CUST_ACCOUNT_ID(+)
	  AND PayingCustAcct.PARTY_ID = HPZ.PARTY_ID(+)
    -- )
    -- where 1=1
    -- and CONCAT_VALUES = '200.120159.0000.0000.000.0000.0000'
    union ALL
    SELECT
      /*+ qb_name(SubledgerJournalDistributionPVO) */
      -- Xladistlink.AE_HEADER_ID
      -- , Xladistlink.REF_AE_HEADER_ID
      -- , Xladistlink.SOURCE_DISTRIBUTION_ID_NUM_1
      -- , Xladistlink.SOURCE_DISTRIBUTION_TYPE
      -- , Xladistlink.TEMP_LINE_NUM
      -- , Xlalines.CODE_COMBINATION_ID
      -- , Ledgers.CHART_OF_ACCOUNTS_ID
      (decode(BIFlexfieldEO.CHART_OF_ACCOUNTS_ID, 1117, BIFlexfieldEO.SEGMENT1 ||
                '.'                                                            ||
                  BIFlexfieldEO.SEGMENT2                                       ||
                '.'                                                            ||
                  BIFlexfieldEO.SEGMENT3                                       ||
                '.'                                                            ||
                  BIFlexfieldEO.SEGMENT4                                       ||
                '.'                                                            ||
                  BIFlexfieldEO.SEGMENT5                                       ||
                '.'                                                            ||
                  BIFlexfieldEO.SEGMENT6                                       ||
                '.'                                                            ||
                  BIFlexfieldEO.SEGMENT7
              , null)) AS CONCAT_VALUES
    , BIFlexfieldEO.SEGMENT1
    , BIFlexfieldEO.SEGMENT2
      -- , BIFlexfieldEO.SEGMENT3
      -- , BIFlexfieldEO.SEGMENT4
    , BIFlexfieldEO.SEGMENT5
      -- , BIFlexfieldEO.SEGMENT6
      -- , BIFlexfieldEO.SEGMENT7
    , fun.bu_name            bu_name
    , Receipt.RECEIPT_NUMBER invoice_number
    , ledgers.name
    , Receipt.CASH_RECEIPT_ID common_id
	, Null As Cust_Name
    FROM
      XLA_DISTRIBUTION_LINKS      Xladistlink
    , XLA_AE_LINES                Xlalines
    , GL_LEDGERS                  Ledgers
    , AR_DISTRIBUTIONS_ALL        CashDistribution
    , AR_CASH_RECEIPT_HISTORY_ALL History
    , AR_CASH_RECEIPTS_ALL        Receipt
    , fun_fin_business_units_v    fun
    , GL_CODE_COMBINATIONS        BIFlexfieldEO
    WHERE
      (
        Xladistlink.AE_HEADER_ID       = Xlalines.AE_HEADER_ID
        AND Xladistlink.AE_LINE_NUM    = Xlalines.AE_LINE_NUM
        AND Xladistlink.APPLICATION_ID = Xlalines.APPLICATION_ID
        AND Xlalines.LEDGER_ID         = Ledgers.LEDGER_ID
      )
      AND
      (
        (
          (
            Xlalines.CODE_COMBINATION_ID <> -1
          )
        )
      )
      and
      (
        CashDistribution.SOURCE_ID  = History.CASH_RECEIPT_HISTORY_ID
        AND History.CASH_RECEIPT_ID = Receipt.CASH_RECEIPT_ID
        AND Receipt.ORG_ID          = fun.BU_ID
      )
      AND CashDistribution.SOURCE_TABLE              = 'CRH'
      and Xladistlink.SOURCE_DISTRIBUTION_ID_NUM_1(+)=CashDistribution.line_id
      and Xladistlink.SOURCE_DISTRIBUTION_TYPE       ='AR_DISTRIBUTIONS_ALL'
      AND Xlalines.CODE_COMBINATION_ID               = BIFlexfieldEO.CODE_COMBINATION_ID(+)
      AND ledgers.CHART_OF_ACCOUNTS_ID               = BIFlexfieldEO.CHART_OF_ACCOUNTS_ID(+)
      -- and BIFlexfieldEO.SEGMENT2                  ='120159'
      -- and BIFlexfieldEO.SEGMENT5                  ='000'
      -- and BIFlexfieldEO.SEGMENT1                  ='200'
  )
  tab
, Amount
where
  name                ='COHU US USD PL'
  and amount.common_id=tab.common_id
group by
  concat_values
, segment1
, segment2
, segment5
, bu_name
  -- , invoice_number
, name
, Cust_Name
  -- , tab.common_id
order by
  -- concat_values
  segment1
, segment2
, segment5
, Cust_Name
  -- concat_values='100.195000.0000.0000.201.0000.0000'