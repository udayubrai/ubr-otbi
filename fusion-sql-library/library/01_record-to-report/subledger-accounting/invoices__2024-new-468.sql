-- ============================================================
-- REPORT  : Invoices (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, FUN_BU_PERF_V, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_LOOKUPS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 468.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH DIST_Amount AS
  (
    SELECT
      /*+ qb_name(SubledgerJournalDistributionPVO) */
      XDL.AE_HEADER_ID
      , XDL.REF_AE_HEADER_ID
      , XDL.SOURCE_DISTRIBUTION_ID_NUM_1
      , XDL.SOURCE_DISTRIBUTION_TYPE
      , XDL.TEMP_LINE_NUM
      , XDL.UNROUNDED_ACCOUNTED_CR
      , XDL.UNROUNDED_ACCOUNTED_DR
      , XAL.ACCOUNTING_CLASS_CODE
    FROM
      XLA_DISTRIBUTION_LINKS XDL
      , XLA_AE_LINES XAL
    WHERE
      (
        XDL.AE_HEADER_ID        = XAL.AE_HEADER_ID
      AND XDL.AE_LINE_NUM       = XAL.AE_LINE_NUM
      AND XDL.APPLICATION_ID    = XAL.APPLICATION_ID)
    AND XAL.CODE_COMBINATION_ID <> -1 )
  , Invoice_Details AS
  (
    SELECT
      AIDA.INVOICE_DISTRIBUTION_ID
      , AIA.INVOICE_CURRENCY_CODE
      , AIA.INVOICE_ID AS INVOICE_ID2
      , AIA.INVOICE_NUM
      , ('AP_INV_DIST') AS SOURCEDISTRIBUTIONTYPE
    FROM
      AP_INVOICE_DISTRIBUTIONS_ALL AIDA
      , AP_INVOICE_LINES_ALL AILA
      , AP_INVOICES_ALL AIA
      , FUN_BU_PERF_V BusinessUnit
    WHERE
      AIDA.INVOICE_ID            = AILA.INVOICE_ID
    AND AIDA.INVOICE_LINE_NUMBER = AILA.LINE_NUMBER
    AND AILA.INVOICE_ID          = AIA.INVOICE_ID
    AND AIDA.ORG_ID              = BusinessUnit.BU_ID )
  , CLASS_CODE AS
  (
    SELECT
      LookupPEO.LOOKUP_CODE
      , LookupPEO.LOOKUP_TYPE
      , LookupPEO.MEANING
    FROM
      XLA_LOOKUPS LookupPEO
    WHERE
      LookupPEO.LOOKUP_TYPE = 'XLA_ACCOUNTING_CLASS')
  , AMOUNT_DEATILS AS
  (
    SELECT
      SUM(UNROUNDED_ACCOUNTED_CR) ACC_CR
      , SUM(UNROUNDED_ACCOUNTED_DR) ACC_DR
      , CURRENCY_CODE
      , MEANING
      , INVOICE_ID
    FROM
      DIST_Amount
      , Invoice_Details
      , CLASS_CODE
    WHERE
      1                                         =1
    AND Invoice_Details.INVOICE_DISTRIBUTION_ID = DIST_Amount.SOURCE_DISTRIBUTION_ID_NUM_1(+)
    AND Invoice_Details.SOURCEDISTRIBUTIONTYPE  = DIST_Amount.SOURCE_DISTRIBUTION_TYPE(    +)
    AND DIST_Amount.ACCOUNTING_CLASS_CODE       = CLASS_CODE.LOOKUP_CODE(                  +)
    GROUP BY
      CURRENCY_CODE
      , MEANING
      , INVOICE_ID )