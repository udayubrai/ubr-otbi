-- ============================================================
-- REPORT  : Tax Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICES_ALL, FUN_ALL_BUSINESS_UNITS_V, GL_PERIODS, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, ZX_LINES, ZX_RATES_VL
-- PARAMS  : :P_LEGAL_ENTITY, :P_PERIOD_NAME, :P_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 507.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : tax, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  *
from
  (
  (
    SELECT
      ZRV.TAX_RATE_CODE
      , NVL(SUM (ZX.TAX_AMT),0) TOTAL_TAX_AMOUNT
      , NVL(SUM(ZX.TAXABLE_AMT),0)INVOICE_AMOUNT
      , 'INPUT VAT (Purchases)' TYPE_IO
      , 'INPUT VAT (Purchases)' TYPE_IO1
      , 'Summary' Report_Type
      ,NULL INVOICE_NUM
      ,Null as Adjustment
    FROM
      ZX_LINES ZX
      , ZX_RATES_VL ZRV
      , AP_INVOICES_ALL AIA
      , GL_PERIODS GLP
      , FUN_ALL_BUSINESS_UNITS_V FBU
    WHERE
      1                       =1
    AND ZX.TRX_ID             = AIA.INVOICE_ID(+)
    AND ZRV.TAX_REGIME_CODE   ='KSA_VAT_REGIME'
    AND ZRV.TAX_RATE_ID       = ZX.TAX_RATE_ID(+)
    AND ZX.TAX_RATE_CODE NOT  LIKE '%WHT%'
    AND zx.TAX_RATE_CODE IS NOT NULL
    AND ZX.INTERNAL_ORGANIZATION_ID(+) = FBU.BU_ID
    AND ZX.ENTITY_CODE (            +) = 'AP_INVOICES'
    AND NVL(ZX.TRX_DATE,GLP.START_DATE) BETWEEN GLP.START_DATE AND GLP.END_DATE
    AND AIA.INVOICE_ID=
      (
        SELECT
          AIDA.INVOICE_ID
        FROM
          AP_INVOICE_DISTRIBUTIONS_ALL AIDA
        WHERE
          AIA.INVOICE_ID    =AIDA.INVOICE_ID
        AND AIDA.POSTED_FLAG='Y'
        AND ROWNUM          =1)
    AND (
        GLP.PERIOD_NAME IN (:P_PERIOD_NAME)
      OR COALESCE(:P_PERIOD_NAME, NULL) IS NULL )
    AND (
        FBU.BU_NAME IN (:P_LEGAL_ENTITY)
      OR COALESCE(:P_LEGAL_ENTITY, NULL) IS NULL )
      -- AND AILA.TAX_RATE_CODE='KSA_VAT_EXEMPT'
      GROUP BY ZRV.TAX_RATE_CODE ,'INPUT VAT (Purchases)' , 'Summary'
    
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
      , 'OUTPUT VAT (Sales)' TYPE_IO
      , 'OUTPUT VAT (Sales)' TYPE_IO1
      , 'Summary' Report_Type
      ,Null INVOICE_NUM
      ,Null as Adjustment
    FROM
      (
        SELECT DISTINCT
          ZRV.TAX_RATE_CODE
          , LINE.LINE_TYPE
          , nvl((NVL(LINE.GROSS_EXTENDED_AMOUNT,LINE.EXTENDED_AMOUNT)),0) TOTAL_AMOUNT
          , trx.trx_number
          ,LINE.CUSTOMER_TRX_LINE_ID
          -- ,RCT.NAME
        FROM
          ZX_LINES ZX
          , ZX_RATES_VL ZRV
          , RA_CUSTOMER_TRX_LINES_ALL LINE
          , RA_CUSTOMER_TRX_ALL TRX
          , GL_PERIODS GLP
          , FUN_ALL_BUSINESS_UNITS_V FBU
          , ra_cust_trx_types_all RCT
        WHERE
          1                                = 1
        AND ZX.TRX_ID                      = LINE.CUSTOMER_TRX_ID( +)
        AND TRX.CUSTOMER_TRX_ID            = LINE.CUSTOMER_TRX_ID
        AND ZX.INTERNAL_ORGANIZATION_ID(+) = FBU.BU_ID
        AND TRX.CUST_TRX_TYPE_SEQ_ID       = RCT.CUST_TRX_TYPE_SEQ_ID
        AND ZRV.TAX_REGIME_CODE            ='KSA_VAT_REGIME'
        AND ZRV.TAX_RATE_ID                = ZX.TAX_RATE_ID(+)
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
        GROUP BY
          TAX_RATE_CODE
          , 'OUTPUT VAT (Sales)'
          , 'Summary' )
    
    UNION ALL
    
    (
      SELECT
        ZRV.TAX_RATE_CODE
        , NVL(SUM (ZX.TAX_AMT),0) TOTAL_TAX_AMOUNT
        , NVL(SUM(ZX.TAXABLE_AMT),0)INVOICE_AMOUNT
        , 'INPUT VAT (Purchases)' TYPE_IO
        , 'INPUT VAT (Purchases)' TYPE_IO1
        , 'Details' Report_Type
        , aia.INVOICE_NUM
        ,Null as Adjustment
      FROM
        ZX_LINES ZX
        , ZX_RATES_VL ZRV
        , AP_INVOICES_ALL AIA
        , GL_PERIODS GLP
        , FUN_ALL_BUSINESS_UNITS_V FBU
      WHERE
        1                       =1
      AND ZX.TRX_ID             = AIA.INVOICE_ID(+)
      AND ZX.TAX_RATE_CODE NOT  LIKE '%WHT%'
      AND zx.TAX_RATE_CODE IS NOT NULL
      AND ZRV.TAX_REGIME_CODE         ='KSA_VAT_REGIME'
      AND ZRV.TAX_RATE_ID             = ZX.TAX_RATE_ID(+)
      AND ZX.INTERNAL_ORGANIZATION_ID = FBU.BU_ID
      AND ZX.ENTITY_CODE              = 'AP_INVOICES'
      AND NVL(ZX.TRX_DATE,GLP.START_DATE) BETWEEN GLP.START_DATE AND GLP.END_DATE
      AND AIA.INVOICE_ID=
        (
          SELECT
            AIDA.INVOICE_ID
          FROM
            AP_INVOICE_DISTRIBUTIONS_ALL AIDA
          WHERE
            AIA.INVOICE_ID    =AIDA.INVOICE_ID
          AND AIDA.POSTED_FLAG='Y'
          AND ROWNUM          =1)
      AND (
          GLP.PERIOD_NAME IN (:P_PERIOD_NAME)
        OR COALESCE(:P_PERIOD_NAME, NULL) IS NULL )
      AND (
          FBU.BU_NAME IN (:P_LEGAL_ENTITY)
        OR COALESCE(:P_LEGAL_ENTITY, NULL) IS NULL )
        -- AND AILA.TAX_RATE_CODE='KSA_VAT_EXEMPT'
      GROUP BY
        ZRV.TAX_RATE_CODE
        ,'INPUT VAT (Purchases)'
        , 'Details'
        , aia.INVOICE_NUM
      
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
        , 'OUTPUT VAT (Sales)' TYPE_IO
        , 'OUTPUT VAT (Sales)' TYPE_IO1
        , 'Details' Report_Type
        ,trx_number INVOICE_NUM
        ,Null as Adjustment
      FROM
        (
          SELECT DISTINCT
            ZRV.TAX_RATE_CODE
            , LINE.LINE_TYPE
            , nvl((NVL(LINE.GROSS_EXTENDED_AMOUNT,LINE.EXTENDED_AMOUNT)),0) TOTAL_AMOUNT
            , trx.trx_number
            ,LINE.CUSTOMER_TRX_LINE_ID
            -- ,RCT.NAME
          FROM
            ZX_LINES ZX
            , ZX_RATES_VL ZRV
            , RA_CUSTOMER_TRX_LINES_ALL LINE
            , RA_CUSTOMER_TRX_ALL TRX
            , GL_PERIODS GLP
            , FUN_ALL_BUSINESS_UNITS_V FBU
            ,ra_cust_trx_types_all RCT
          WHERE
            1                             = 1
          AND ZX.TRX_ID                   = LINE.CUSTOMER_TRX_ID( +)
          AND TRX.CUSTOMER_TRX_ID         = LINE.CUSTOMER_TRX_ID
          AND ZX.INTERNAL_ORGANIZATION_ID(+) = FBU.BU_ID
          AND NVL(ZX.TRX_DATE,GLP.START_DATE) BETWEEN GLP.START_DATE AND GLP.END_DATE
          AND ZRV.TAX_REGIME_CODE     ='KSA_VAT_REGIME'
          AND ZRV.TAX_RATE_ID         = ZX.TAX_RATE_ID(+)
          AND TRX.CUST_TRX_TYPE_SEQ_ID=RCT.CUST_TRX_TYPE_SEQ_ID
          AND UPPER(RCT.NAME) IN('INVOICE'
                                 ,'CREDIT MEMO'
                                 ,'DEBIT MEMO')
          AND (
              GLP.PERIOD_NAME IN (:P_PERIOD_NAME)
            OR COALESCE(:P_PERIOD_NAME, NULL) IS NULL )
          AND (
              FBU.BU_NAME IN (:P_LEGAL_ENTITY)
            OR COALESCE(:P_LEGAL_ENTITY, NULL) IS NULL )
          -- and trx.trx_number='700015'
        )
      GROUP BY
        TAX_RATE_CODE
        , 'OUTPUT VAT (Sales)'
        , 'Details'
        ,trx_number)) WHERE Report_Type=:P_TYPE