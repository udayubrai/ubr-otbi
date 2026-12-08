-- ============================================================
-- REPORT  : Receipts Accounting (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPT_HISTORY_ALL, AR_CASH_RECEIPTS_ALL, AR_DISTRIBUTIONS_ALL, AR_PAYMENT_SCHEDULES_ALL, FUN_FIN_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_LEDGERS, HZ_CUST_ACCOUNTS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 565.sql (last saved 2025-07-28)
-- FAMILY  : F232 (master)
-- TAGS    : receipts, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Amount AS
  (
    SELECT *
    FROM
      (
        SELECT
          AMOUNT_DUE_REMAINING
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
          AND AMOUNT_DUE_REMAINING != 0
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
        FROM
          ar_payment_schedules_all
        WHERE
          1                         =1
          AND CLASS                 ='PMT'
          AND AMOUNT_DUE_REMAINING != 0
      )
  )
-- select sum(AMOUNT_DUE_REMAINING),ACCOUNT_NUMBER from (
SELECT
  /*+ qb_name(SubledgerJournalDistributionPVO) */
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
  -- , BIFlexfieldEO.SEGMENT3
  -- , BIFlexfieldEO.SEGMENT4
, BIFlexfieldEO.SEGMENT5
  -- , BIFlexfieldEO.SEGMENT6
  -- , BIFlexfieldEO.SEGMENT7
, fun.bu_name            bu_name
, Receipt.RECEIPT_NUMBER invoice_number
, ledgers.name
, Receipt.CASH_RECEIPT_ID common_id
, Ledgers.CURRENCY_CODE   CURRENCY_CODE
, AMOUNT_DUE_REMAINING
, hz.status
, HZ.ACCOUNT_NUMBER
, HZ.cust_account_id
  -- ,RECEIPT.RECON_FLAG
FROM
  XLA_DISTRIBUTION_LINKS      Xladistlink
, XLA_AE_LINES                Xlalines
, GL_LEDGERS                  Ledgers
, AR_DISTRIBUTIONS_ALL        CashDistribution
, AR_CASH_RECEIPT_HISTORY_ALL History
, AR_CASH_RECEIPTS_ALL        Receipt
, fun_fin_business_units_v    fun
, GL_CODE_COMBINATIONS        BIFlexfieldEO
, AMOUNT
, HZ_CUST_ACCOUNTS HZ
  -- , Ar_Receivable_Applications_All ARAL
  -- ,gl_periods glp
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
  AND
  (
    CashDistribution.SOURCE_ID  = History.CASH_RECEIPT_HISTORY_ID
    AND History.CASH_RECEIPT_ID = Receipt.CASH_RECEIPT_ID
    AND Receipt.ORG_ID          = fun.BU_ID
  )
  AND Receipt.pay_from_customer                  = HZ.cust_account_id
  AND CashDistribution.SOURCE_TABLE              = 'CRH'
  AND Xladistlink.SOURCE_DISTRIBUTION_ID_NUM_1(+)=CashDistribution.line_id
  AND Xladistlink.SOURCE_DISTRIBUTION_TYPE       ='AR_DISTRIBUTIONS_ALL'
  AND Xlalines.CODE_COMBINATION_ID               = BIFlexfieldEO.CODE_COMBINATION_ID(+)
  AND ledgers.CHART_OF_ACCOUNTS_ID               = BIFlexfieldEO.CHART_OF_ACCOUNTS_ID(+)
  -- and AMOUNT_DUE_REMAINING != 0
  AND Xlalines.accounting_class_code ='UNAPP'
  and Receipt.STATUS                 = 'UNAPP'
  /*   and Receipt.CASH_RECE IPT_ID not in
  (
  select
  ARAL.CASH_RECEIPT_ID
  from
  Ar_Receivable_Applications_All ARAL
  where
  1=1
  AND ARAL.Status IN ('ACC')
  AND ARAL.CASH_RECEIPT_ID              = Receipt.CASH_RECEIPT_ID
  -- AND BIFlexfieldEO.CODE_COMBINATION_ID = ARAL.CODE_COMBINATION_ID
  ) */
  AND amount.common_id =Receipt.CASH_RECEIPT_ID
  -- AND Xlalines.ACCOUNTING_DATE      <=:p_as_of_date
  -- AND ledgers.ledger_id              =(:P_ledger)
  -- and  ledgers.period_set_name=glp.period_set_name
  and BIFlexfieldEO.SEGMENT2 ='120159'
  and BIFlexfieldEO.SEGMENT5 ='000'
  and BIFlexfieldEO.SEGMENT1 ='200'
  -- and ACCOUNT_NUMBER         = '<ACCOUNT_NUMBER>'
  -- AND RECEIPT.RECON_FLAG='Y'
  -- AND Receipt.pay_from_customer=100000018023540
  -- AND RECEIPT_NUMBER='5_CR002'
  -- )where 1=1
  -- group by ACCOUNT_NUMBER
order by
  ACCOUNT_NUMBER