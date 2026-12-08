-- ============================================================
-- REPORT  : Receipts (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : AR_CASH_RECEIPT_HISTORY_ALL, AR_CASH_RECEIPTS_ALL, GL_CODE_COMBINATIONS, GL_LEDGERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 545.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  /*+ qb_name(SubledgerJournalDistributionPVO) */
  -- Xladistlink.AE_HEADER_ID
  -- , Xladistlink.REF_AE_HEADER_ID
  -- , Xladistlink.SOURCE_DISTRIBUTION_ID_NUM_1
  -- , Xladistlink.SOURCE_DISTRIBUTION_TYPE
  -- , Xladistlink.TEMP_LINE_NUM
  -- , Xlalines.CODE_COMBINATION_ID
  -- , Ledgers.CHART_OF_ACCOUNTS_ID
  (decode(BIFlexfieldEO.CHART_OF_ACCOUNTS_ID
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
          , null)) AS CONCAT_VALUES
  -- , BIFlexfieldEO.SEGMENT1
  -- , BIFlexfieldEO.SEGMENT2
  -- , BIFlexfieldEO.SEGMENT3
  -- , BIFlexfieldEO.SEGMENT4
  -- , BIFlexfieldEO.SEGMENT5
  -- , BIFlexfieldEO.SEGMENT6
  -- , BIFlexfieldEO.SEGMENT7
  -- , fun.bu_name
  -- , Receipt.RECEIPT_NUMBER invoice_number
  -- , Xladistlink.SOURCE_DISTRIBUTION_TYPE
  -- , xah.description
-- , CashDistribution.line_id
, Xladistlink.SOURCE_DISTRIBUTION_ID_NUM_1
FROM
  XLA_DISTRIBUTION_LINKS      Xladistlink
, XLA_AE_LINES                Xlalines
, GL_LEDGERS                  Ledgers
-- , AR_DISTRIBUTIONS_ALL        CashDistribution
-- , AR_CASH_RECEIPT_HISTORY_ALL History
-- , AR_CASH_RECEIPTS_ALL        Receipt
-- , fun_fin_business_units_v    fun
, GL_CODE_COMBINATIONS        BIFlexfieldEO
  -- , xla_ae_headers           xah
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
  -- and CashDistribution.SOURCE_ID    = History.CASH_RECEIPT_HISTORY_ID
  -- AND History.CASH_RECEIPT_ID       = Receipt.CASH_RECEIPT_ID
  -- AND Receipt.ORG_ID                = fun.BU_ID
  -- AND CashDistribution.SOURCE_TABLE = 'CRH'
  -- and Xladistlink.SOURCE_DISTRIBUTION_ID_NUM_1=CashDistribution.line_id(+)
  -- and Xladistlink.SOURCE_DISTRIBUTION_TYPE    ='AR_DISTRIBUTIONS_ALL'
  AND Xlalines.CODE_COMBINATION_ID = BIFlexfieldEO.CODE_COMBINATION_ID(+)
  AND ledgers.CHART_OF_ACCOUNTS_ID = BIFlexfieldEO.CHART_OF_ACCOUNTS_ID(+)
  -- AND xah.ae_header_id = Xlalines.ae_header_id
  and BIFlexfieldEO.SEGMENT2 ='239000'
  -- and BIFlexfieldEO.SEGMENT5 ='404'
  and BIFlexfieldEO.SEGMENT1 ='200'
  -- and Receipt.RECEIPT_NUMBER='Oct21 - 002'
  -- and CashDistribution.line_id is not null
  
  select * from AR_CASH_RECEIPTS_ALL where RECEIPT_NUMBER='401'
  
  
  select * from AR_CASH_RECEIPT_HISTORY_ALL where CASH_RECEIPT_ID=300000153758326
  
  
  
  
  select * from  GL_CODE_COMBINATIONS        BIFlexfieldEO 
  where 1=1 
  and BIFlexfieldEO.SEGMENT2 ='239000' 
  and BIFlexfieldEO.SEGMENT1 ='200'
  and BIFlexfieldEO.SEGMENT5 ='000'
 
  
