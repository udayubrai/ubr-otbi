-- ============================================================
-- REPORT  : Tax Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AP_INVOICE_DETAILS, AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICES_ALL, AR_INVOICE_DETAILS, FUN_ALL_BUSINESS_UNITS_V, GL_PERIODS, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, ZX_LINES, ZX_RATES_VL
-- PARAMS  : :P_LEGAL_ENTITY, :P_PERIOD_NAME, :P_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 619.sql (last saved 2025-07-28)
-- FAMILY  : F165 (variant)
-- TAGS    : tax, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  (sum(Out_inv)  -sum(in_INV))Total_inv_df
  , (sum(Out_tax)-sum(in_tax))total_tax_df
FROM
  (
    select
      nvl(
        case
        when
          type_io = 'Purchases'
        then
          sum(INVOICE_AMOUNT)
        end,0) in_INV
      ,NVL(
        case
        when
          type_io = 'Sales'
        then
          nvl(sum(INVOICE_AMOUNT),0)
        end,0)Out_inv
      ,nvl(
        case
        when
          type_io = 'Purchases'
        then
          sum(TOTAL_TAX_AMOUNT)
        end,0) in_tax
      ,NVL(
        case
        when
          type_io = 'Sales'
        then
          nvl(sum(TOTAL_TAX_AMOUNT),0)
        end,0)Out_tax
      , TYPE_IO
    from
      (
        -------/*ALL THE AR DETAILS */---
        WITH AP_INVOICE_DETAILS AS
          (
            select
              invoice_id
              , ZX.TAX_RATE_ID             AS TAX_RATE_ID
              , ZX.TRX_DATE                AS TRX_DATE
              , ZX.TAX_RATE_CODE           AS TAX_RATE_CODE
              , AIA.INVOICE_NUM            AS INVOICE_NUM
              , NVL(SUM (ZX.TAX_AMT),0)    AS TOTAL_TAX_AMOUNT
              , NVL(SUM(ZX.TAXABLE_AMT),0) AS INVOICE_AMOUNT
            from
              AP_INVOICES_ALL AIA
              , ZX_LINES ZX
              , FUN_ALL_BUSINESS_UNITS_V FBU
              , GL_PERIODS GLP
            where
              1                             =1
            AND ZX.TRX_ID                   = AIA.INVOICE_ID
            AND ZX.INTERNAL_ORGANIZATION_ID = FBU.BU_ID
            AND ZX.ENTITY_CODE              = 'AP_INVOICES'
            AND NVL(AIA.INVOICE_DATE,GLP.START_DATE) BETWEEN GLP.START_DATE AND GLP.END_DATE
            AND (
                GLP.PERIOD_NAME IN (:P_PERIOD_NAME)
              OR COALESCE(:P_PERIOD_NAME, NULL) IS NULL )
            AND (
                FBU.BU_NAME IN (:P_LEGAL_ENTITY)
              OR COALESCE(:P_LEGAL_ENTITY, NULL) IS NULL )
            AND AIA.INVOICE_ID =
              (
                SELECT
                  AIDA.INVOICE_ID
                FROM
                  AP_INVOICE_DISTRIBUTIONS_ALL AIDA
                WHERE
                  AIA.INVOICE_ID    =AIDA.INVOICE_ID
                AND AIDA.POSTED_FLAG='Y'
                AND ROWNUM          =1)
            GROUP BY
              invoice_id
              , ZX.TAX_RATE_ID
              , ZX.TRX_DATE
              , ZX.TAX_RATE_CODE
              , AIA.INVOICE_NUM ) --
          -------/*ALL THE AR DETAILS */---
          , AR_INVOICE_DETAILS AS
          (
            SELECT
              nvl((NVL(LINE.GROSS_EXTENDED_AMOUNT,LINE.EXTENDED_AMOUNT)),0) AS TOTAL_AMOUNT
              , LINE.LINE_TYPE                                              AS LINE_TYPE
              , LINE.CUSTOMER_TRX_LINE_ID                                   AS CUSTOMER_TRX_LINE_ID
              , TRX.TRX_NUMBER                                              AS TRX_NUMBER
              , ZX.TAX_RATE_ID                                              AS TAX_RATE_ID
            FROM
              RA_CUSTOMER_TRX_LINES_ALL LINE
              , RA_CUSTOMER_TRX_ALL TRX
              , GL_PERIODS GLP
              , FUN_ALL_BUSINESS_UNITS_V FBU
              , RA_CUST_TRX_TYPES_ALL RCT
              , ZX_LINES ZX
              -- , RA_BATCH_SOURCES_ALL BATCH
            WHERE
              1                                =1
            AND ZX.TRX_ID                      = LINE.CUSTOMER_TRX_ID( +)
            AND TRX.CUSTOMER_TRX_ID            = LINE.CUSTOMER_TRX_ID
            AND ZX.INTERNAL_ORGANIZATION_ID(+) = FBU.BU_ID
            AND TRX.CUST_TRX_TYPE_SEQ_ID       = RCT.CUST_TRX_TYPE_SEQ_ID
            AND NVL(TRX.TRX_DATE,GLP.START_DATE) BETWEEN GLP.START_DATE AND GLP.END_DATE
            AND UPPER(TRX.COMPLETE_FLAG)='Y'
			AND ZX.ENTITY_CODE              = 'TRANSACTIONS'
            AND exists
              (
                Select
                  1
                from
                  RA_CUST_TRX_LINE_GL_DIST_ALL RCTLD
                where
                  RCTLD.CUSTOMER_TRX_ID = TRX.CUSTOMER_TRX_ID
                AND GL_POSTED_DATE is not null)
            AND UPPER(RCT.NAME) IN('INVOICE'
                                   ,'CREDIT MEMO'
                                   ,'DEBIT MEMO')
            AND (
                GLP.PERIOD_NAME IN (:P_PERIOD_NAME)
              OR COALESCE(:P_PERIOD_NAME, NULL) IS NULL )
            AND (
                FBU.BU_NAME IN (:P_LEGAL_ENTITY)
              OR COALESCE(:P_LEGAL_ENTITY, NULL) IS NULL ) )
          ----------THIS IS THE SUMMARY UNION FOR AP AND AR ------------
          (
            SELECT
              ZRV.TAX_RATE_CODE                  AS TAX_RATE_CODE
              , NVL(SUM (ZX.TOTAL_TAX_AMOUNT),0) AS TOTAL_TAX_AMOUNT
              , NVL(SUM(ZX.INVOICE_AMOUNT),0)    AS INVOICE_AMOUNT
              , 'Purchases'                      AS TYPE_IO
              , 'Input VAT'                      AS TYPE_IO1
              , 'Summary'                        AS Report_Type
              , NULL                             AS INVOICE_NUM
              , Null                             AS Adjustment
            FROM
              AP_INVOICE_DETAILS ZX
              , ZX_RATES_VL ZRV
            WHERE
              1                     =1
            AND ZRV.TAX_REGIME_CODE ='KSA_VAT_REGIME'
            AND ZRV.TAX_RATE_ID     = ZX.TAX_RATE_ID(+)
			
            GROUP BY
              ZRV.TAX_RATE_CODE
              ,'Purchases'
              ,'Input VAT'
              , 'Summary'
            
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
              , 'Sales' TYPE_IO
              , 'Output VAT' TYPE_IO1
              , 'Summary' Report_Type
              ,Null INVOICE_NUM
              ,Null as Adjustment
            FROM
              (
                SELECT DISTINCT
                  ZRV.TAX_RATE_CODE
                  , ZX.LINE_TYPE
                  , nvl(TOTAL_AMOUNT,0) TOTAL_AMOUNT
                  , ZX.trx_number
                  , ZX.CUSTOMER_TRX_LINE_ID
                FROM
                  AR_INVOICE_DETAILS ZX
                  , ZX_RATES_VL ZRV
                WHERE
                  1                      = 1
                AND ZRV.TAX_REGIME_CODE  ='KSA_VAT_REGIME'
                AND ZRV.TAX_RATE_ID      = ZX.TAX_RATE_ID(+)
               )
            GROUP BY
              TAX_RATE_CODE
              , 'Sales'
              , 'Output VAT'
              , 'Summary' )
        
        UNION ALL
        ----------THIS IS THE DETAILS UNION FOR AP AND AR ------------
        (
          SELECT
            ZRV.TAX_RATE_CODE                  AS TAX_RATE_CODE
            , NVL(SUM (ZX.TOTAL_TAX_AMOUNT),0) AS TOTAL_TAX_AMOUNT
            , NVL(SUM(ZX.INVOICE_AMOUNT),0)    AS INVOICE_AMOUNT
            , 'Purchases'                      AS TYPE_IO
            , 'Input VAT'                      AS TYPE_IO1
            , 'Details'                        AS Report_Type
            , ZX.INVOICE_NUM                   AS INVOICE_NUM
            , Null                             as Adjustment
          FROM
            AP_INVOICE_DETAILS ZX
            , ZX_RATES_VL ZRV
          WHERE
            1                      =1
          AND ZRV.TAX_REGIME_CODE  ='KSA_VAT_REGIME'
          AND ZRV.TAX_RATE_ID      = ZX.TAX_RATE_ID(+)
   
          GROUP BY
            ZRV.TAX_RATE_CODE
            ,'Purchases'
            ,'Input VAT'
            , 'Details'
            , ZX.INVOICE_NUM
          -- order by ZX.INVOICE_NUM
          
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
              END ) AS TOTAL_TAX_AMOUNT
            , SUM(
              CASE
              WHEN
                LINE_TYPE ='LINE'
              THEN
                TOTAL_AMOUNT
              ELSE
                0
              END )        AS INVOICE_AMOUNT
            , 'Sales'      AS TYPE_IO
            , 'Output VAT' AS TYPE_IO1
            , 'Details'    AS REPORT_TYPE
            , TRX_NUMBER   AS INVOICE_NUM
            , Null         AS ADJUSTMENT
          FROM
            (
              SELECT DISTINCT
                ZRV.TAX_RATE_CODE
                , ZX.LINE_TYPE
                , nvl(TOTAL_AMOUNT,0) TOTAL_AMOUNT
                , ZX.trx_number
                , ZX.CUSTOMER_TRX_LINE_ID
              FROM
                AR_INVOICE_DETAILS ZX
                , ZX_RATES_VL ZRV
              WHERE
                1                      = 1
              AND ZRV.TAX_REGIME_CODE  ='KSA_VAT_REGIME'
              AND ZRV.TAX_RATE_ID      = ZX.TAX_RATE_ID(+)
               )
          GROUP BY
            TAX_RATE_CODE
            , 'Output VAT'
            , 'Sales'
            , 'Details'
            ,trx_number)
        -- order by TRX_NUMBER
      )
    WHERE
      Report_Type=:P_TYPE
    GROUP by
      TYPE_IO )