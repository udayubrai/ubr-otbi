-- ============================================================
-- REPORT  : Tax Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : FUN_ALL_BUSINESS_UNITS_V, GL_PERIODS, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, ZX_LINES
-- PARAMS  : :P_LEGAL_ENTITY, :P_PERIOD_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 622.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : tax, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
          nvl((NVL(LINE.GROSS_EXTENDED_AMOUNT,LINE.EXTENDED_AMOUNT)),0) AS TOTAL_AMOUNT
          , LINE.LINE_TYPE                                              AS LINE_TYPE
          , LINE.CUSTOMER_TRX_LINE_ID                                   AS CUSTOMER_TRX_LINE_ID
          , TRX.TRX_NUMBER                                              AS TRX_NUMBER
          , ZX.TAX_RATE_ID                                              AS TAX_RATE_ID
		  , TRX.CUSTOMER_TRX_ID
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
        -- AND TRX.CUST_TRX_TYPE_SEQ_ID       = RCT.CUST_TRX_TYPE_SEQ_ID
		AND zx.APPLICATION_ID=222
        AND NVL(TRX.TRX_DATE,GLP.START_DATE) BETWEEN GLP.START_DATE AND GLP.END_DATE
        AND UPPER(TRX.COMPLETE_FLAG)='Y'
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
          OR COALESCE(:P_LEGAL_ENTITY, NULL) IS NULL ) 
		  AND trx.trx_number='24101000011'