-- ============================================================
-- REPORT  : Journals (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_HEADERS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 551.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : journals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
    SELECT
      XTE.*
    , XL.CODE_COMBINATION_ID
    -- , XL.ENTERED_DR
    -- , XL.ENTERED_CR
    -- , XL.ACCOUNTED_DR
    -- , XL.ACCOUNTED_CR
    , GCC.SEGMENT2
    -- , Receipt.RECEIPT_NUMBER
	, (decode(gcc.CHART_OF_ACCOUNTS_ID, 1117, gcc.SEGMENT1 ||
                '.'                                                            ||
                  gcc.SEGMENT2                                       ||
                '.'                                                            ||
                  gcc.SEGMENT3                                       ||
                '.'                                                            ||
                  gcc.SEGMENT4                                       ||
                '.'                                                            ||
                  gcc.SEGMENT5                                       ||
                '.'                                                            ||
                  gcc.SEGMENT6                                       ||
                '.'                                                            ||
                  gcc.SEGMENT7
              , null)) AS CONCAT_VALUES
    FROM
      XLA_AE_HEADERS           XH
    , XLA_AE_LINES             XL
    , XLA_TRANSACTION_ENTITIES XTE
    , XLA_EVENTS               XEA
    , GL_CODE_COMBINATIONS     GCC
    , gl_import_references     glimp
    , gl_je_headers            glh
      -----------------
    -- , AR_DISTRIBUTIONS_ALL        CashDistribution
    -- , AR_CASH_RECEIPT_HISTORY_ALL History
    -- , AR_CASH_RECEIPTS_ALL        Receipt
    -- , fun_fin_business_units_v    fun
    , XLA_DISTRIBUTION_LINKS      Xladistlink
    WHERE
      XH.AE_HEADER_ID            = XL.AE_HEADER_ID
      AND XTE.ENTITY_ID          = XH.ENTITY_ID
      AND XL.CODE_COMBINATION_ID = GCC.CODE_COMBINATION_ID
      AND XEA.EVENT_ID           = XH.EVENT_ID
      -- AND XH.JE_CATEGORY_NAME       = 'RECEIVING'
      AND XL.ACCOUNTED_DR IS NOT NULL
      AND glimp.gl_sl_link_id       = XL.gl_sl_link_id
      -- and glh.name                  ='Apr-22 Receiving'
      -- and glh.JE_SOURCE             ='Receipt Accounting'
      AND glimp.je_header_id  = glh.je_header_id
      AND GCC.segment2 IN('239000')
      AND GCC.segment1 IN('200')
      ----------------
      -- and
      -- (
        -- CashDistribution.SOURCE_ID  = History.CASH_RECEIPT_HISTORY_ID
        -- AND History.CASH_RECEIPT_ID = Receipt.CASH_RECEIPT_ID
        -- AND Receipt.ORG_ID          = fun.BU_ID
      -- )
      -- AND CashDistribution.SOURCE_TABLE              = 'CRH'
      -- and Xladistlink.SOURCE_DISTRIBUTION_ID_NUM_1=CashDistribution.line_id(+)
      and Xladistlink.AE_HEADER_ID                   = XL.AE_HEADER_ID
      AND Xladistlink.AE_LINE_NUM                    = XL.AE_LINE_NUM
      AND Xladistlink.APPLICATION_ID                 = XL.APPLICATION_ID