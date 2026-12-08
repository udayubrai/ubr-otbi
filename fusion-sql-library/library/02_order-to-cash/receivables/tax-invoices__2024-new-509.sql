-- ============================================================
-- REPORT  : Tax Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_INVOICE_DETAILS, FUN_ALL_BUSINESS_UNITS_V, GL_PERIODS, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, ZX_LINES, ZX_RATES_VL
-- PARAMS  : :P_LEGAL_ENTITY, :P_PERIOD_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 509.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : tax, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH AR_INVOICE_DETAILS AS
  (
    SELECT
      nvl((NVL(LINE.GROSS_EXTENDED_AMOUNT,LINE.EXTENDED_AMOUNT)),0) TOTAL_AMOUNT
      , LINE.LINE_TYPE
      , trx.trx_number
      ,LINE.CUSTOMER_TRX_LINE_ID
      , TAX_RATE_ID
    FROM
      RA_CUSTOMER_TRX_LINES_ALL LINE
      , RA_CUSTOMER_TRX_ALL TRX
      , GL_PERIODS GLP
      , FUN_ALL_BUSINESS_UNITS_V FBU
      , ra_cust_trx_types_all RCT
      , ZX_LINES ZX
    WHERE
      1                                =1
    AND ZX.TRX_ID                      = LINE.CUSTOMER_TRX_ID( +)
    AND TRX.CUSTOMER_TRX_ID            = LINE.CUSTOMER_TRX_ID
    AND ZX.INTERNAL_ORGANIZATION_ID(+) = FBU.BU_ID
    AND TRX.CUST_TRX_TYPE_SEQ_ID       = RCT.CUST_TRX_TYPE_SEQ_ID
    AND NVL(ZX.TRX_DATE,GLP.START_DATE) BETWEEN GLP.START_DATE AND GLP.END_DATE
    AND UPPER(RCT.NAME) IN('INVOICE'
                           ,'CREDIT MEMO'
                           ,'DEBIT MEMO')
    AND (
        GLP.PERIOD_NAME IN (:P_PERIOD_NAME)
      OR COALESCE(:P_PERIOD_NAME, NULL) IS NULL )
    AND (
        FBU.BU_NAME IN (:P_LEGAL_ENTITY)
      OR COALESCE(:P_LEGAL_ENTITY, NULL) IS NULL ) )
SELECT
  TAX_RATE_CODE
  , SUM(
    CASE
    WHEN
      LINE_TYPE ='TAX'
    THEN
      TOTAL_AMOUNT
    ELSE
      0
    END ) TOTAL_TAX_AMOUNT
  , SUM(
    CASE
    WHEN
      LINE_TYPE ='LINE'
    THEN
      TOTAL_AMOUNT
    ELSE
      0
    END ) INVOICE_AMOUNT
  , 'OUTPUT VAT (Sales)' TYPE_IO
  , 'OUTPUT VAT (Sales)' TYPE_IO1
  , 'Summary' Report_Type
  ,Null INVOICE_NUM
  ,Null as Adjustment
FROM
  (
    SELECT DISTINCT
      ZRV.TAX_RATE_CODE
      , ZX.LINE_TYPE
      , nvl(ZX.TOTAL_AMOUNT,0) TOTAL_AMOUNT
      , ZX.trx_number
      ,ZX.CUSTOMER_TRX_LINE_ID
      -- ,RCT.NAME
    FROM
      AR_INVOICE_DETAILS ZX
      , ZX_RATES_VL ZRV
      -- , RA_CUSTOMER_TRX_LINES_ALL LINE
      -- , RA_CUSTOMER_TRX_ALL TRX
      -- , GL_PERIODS GLP
      -- , FUN_ALL_BUSINESS_UNITS_V FBU
      -- , ra_cust_trx_types_all RCT
    WHERE
      1 = 1
      -- AND ZX.TRX_ID                      = LINE.CUSTOMER_TRX_ID( +)
      -- AND TRX.CUSTOMER_TRX_ID            = LINE.CUSTOMER_TRX_ID
      -- AND ZX.INTERNAL_ORGANIZATION_ID(+) = FBU.BU_ID
      -- AND TRX.CUST_TRX_TYPE_SEQ_ID       = RCT.CUST_TRX_TYPE_SEQ_ID
    AND ZRV.TAX_REGIME_CODE ='KSA_VAT_REGIME'
    AND ZRV.TAX_RATE_ID     = ZX.TAX_RATE_ID(+)
    -- AND NVL(ZX.TRX_DATE,GLP.START_DATE) BETWEEN GLP.START_DATE AND GLP.END_DATE
    -- AND UPPER(RCT.NAME) IN('INVOICE'
    -- ,'CREDIT MEMO'
    -- ,'DEBIT MEMO')
    -- AND (
    -- GLP.PERIOD_NAME IN (:P_PERIOD_NAME)
    -- OR COALESCE(:P_PERIOD_NAME, NULL) IS NULL )
    -- AND (
    -- FBU.BU_NAME IN (:P_LEGAL_ENTITY)
    -- OR COALESCE(:P_LEGAL_ENTITY, NULL) IS NULL )
  )
GROUP BY
  TAX_RATE_CODE
  , 'OUTPUT VAT (Sales)'
  , 'Summary'