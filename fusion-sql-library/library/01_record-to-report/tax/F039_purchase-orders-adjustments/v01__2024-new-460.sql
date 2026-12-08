-- ============================================================
-- REPORT  : Purchase Orders Adjustments (tax)
-- MODULE  : 01_record-to-report / tax
-- TABLES  : AP_INVOICES_ALL, FUN_ALL_BUSINESS_UNITS_V, GL_PERIODS, RA_CUSTOMER_TRX_LINES_ALL, ZX_LINES, ZX_RATES_VL
-- PARAMS  : :P_LEGAL_ENTITY, :P_PERIOD_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 460.sql (last saved 2025-07-28)
-- FAMILY  : F039 (variant)
-- TAGS    : purchase-orders, adjustments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- select * FROM
SELECT
  ZRV.TAX_RATE_CODE
  , NVL(SUM (ZX.TAX_AMT),0) TOTAL_TAX_AMOUNT
  , NVL(SUM(ZX.TAXABLE_AMT),0)INVOICE_AMOUNT
  , 'INPUT VAT' TYPE_IO
  , 'INPUT VAT' TYPE_IO1
  , 'Summary' Report_Type
  , 'Total Purchases' Sum_type
  , NULL Adjustment
FROM
  ZX_RATES_VL ZRV
  , ZX_LINES ZX
  , AP_INVOICES_ALL AIA
  , GL_PERIODS GLP
  , FUN_ALL_BUSINESS_UNITS_V FBU
WHERE
  1                                         =2
AND ZRV.TAX_REGIME_CODE                     ='KSA_VAT_REGIME'
AND ZRV.TAX_RATE_ID                         = ZX.TAX_RATE_ID(+)
AND ZX.TRX_ID                               = AIA.INVOICE_ID(+)
AND ZX.INTERNAL_ORGANIZATION_ID(         +) = FBU.BU_ID
AND ZX.ENTITY_CODE(                      +) = 'AP_INVOICES'
AND NVL(ZX.TRX_DATE,GLP.START_DATE) BETWEEN GLP.START_DATE AND GLP.END_DATE
AND (
    GLP.PERIOD_NAME IN (:P_PERIOD_NAME)
  OR COALESCE(:P_PERIOD_NAME, NULL) IS NULL )
AND (
    FBU.BU_NAME IN (:P_LEGAL_ENTITY)
  OR COALESCE(:P_LEGAL_ENTITY, NULL) IS NULL )
  -- AND AILA.TAX_RATE_CODE='KSA_VAT_EXEMPT'
GROUP BY
  ZRV.TAX_RATE_CODE
  ,'INPUT VAT'
  , 'Summary'
  , 'Total Purchases'

UNION ALL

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
  , 'OUTPUT VAT' TYPE_IO
  , 'OUTPUT VAT' TYPE_IO1
  , 'Summary' Report_Type
  ,'Total Sales' sum_type
  , NULL Adjustment
FROM
  (
    SELECT
      ZRV.TAX_RATE_CODE
      , LINE.LINE_TYPE
      , nvl(SUM(NVL(LINE.GROSS_EXTENDED_AMOUNT,LINE.EXTENDED_AMOUNT)),0) TOTAL_AMOUNT
      -- , trx.trx_number
    FROM
      ZX_RATES_VL ZRV
      , ZX_LINES ZX
      , RA_CUSTOMER_TRX_LINES_ALL LINE
      , GL_PERIODS GLP
      , FUN_ALL_BUSINESS_UNITS_V FBU
    WHERE
      1                                                = 1
    AND ZRV.TAX_REGIME_CODE                            ='KSA_VAT_REGIME'
    AND ZRV.TAX_RATE_ID                                = ZX.TAX_RATE_ID(       +)
    AND ZX.TRX_ID                                      = LINE.CUSTOMER_TRX_ID( +)
    AND ZX.INTERNAL_ORGANIZATION_ID(                +) = FBU.BU_ID
    AND NVL(ZX.TRX_DATE,GLP.START_DATE) BETWEEN GLP.START_DATE AND GLP.END_DATE
    AND (
        GLP.PERIOD_NAME IN (:P_PERIOD_NAME)
      OR COALESCE(:P_PERIOD_NAME, NULL) IS NULL )
    AND (
        FBU.BU_NAME IN (:P_LEGAL_ENTITY)
      OR COALESCE(:P_LEGAL_ENTITY, NULL) IS NULL )
      -- and trx.trx_number='700015'
    GROUP BY
      ZRV.TAX_RATE_CODE
      ,LINE.LINE_TYPE )
GROUP BY
  TAX_RATE_CODE
  , 'OUTPUT VAT'
  , 'Summary'
  ,'Total Sales'
  -- )
  -- order by type_IO1 Desc