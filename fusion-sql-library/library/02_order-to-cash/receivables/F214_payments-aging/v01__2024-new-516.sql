-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_PAYMENT_SCHEDULES_ALL, GL_CODE_COMBINATIONS, HZ_CUST_ACCOUNTS, HZ_PARTIES, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_TERMS
-- PARAMS  : :P_AS_OF_DATE, :P_REPORT_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 516.sql (last saved 2025-07-28)
-- FAMILY  : F214 (variant)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  *
FROM
  (
    SELECT
      SUBSTRB (PARTY.PARTY_NAME, 1, 50)          AS SHORT_CUST_NAME
      , CUST_ACCT.CUST_ACCOUNT_ID                AS CUST_ID
      , CUST_ACCT.ACCOUNT_NUMBER                 AS CUST_NO
      , PS.PAYMENT_SCHEDULE_ID                   AS PAYMENT_SCHED_ID
      , PS.TRX_NUMBER                             AS TRX_NUMBER
      , PS.CLASS                                 AS CLASS
      , PS.DUE_DATE                              AS DUE_DATE
      , PS.AMT_DUE_REMAINING                     AS AMT_DUE_REMAINING
      , PS.AMOUNT_ADJUSTED                       AS AMOUNT_ADJUSTED
      , PS.AMOUNT_APPLIED                        AS AMOUNT_APPLIED
      , PS.AMOUNT_CREDITED                       AS AMOUNT_CREDITED
      , PS.GL_DATE                               AS GL_DATE
      , NVL (PS.EXCHANGE_RATE, 1)                AS PS_EXCHANGE_RATE
      , PS.INVOICE_TYPE                           AS INVOICE_TYPE
      , PS.TRX_DATE                               AS TRX_DATE
      , PS.PAYMENT_TERM                           AS PAYMENT_TERM
      , PS.INVOICE_CURRENCY_CODE                  AS INVOICE_CURRENCY_CODE
      , PS.primary_salesrep_name                  AS primary_salesrep_name
      , TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE AS DAYS_PAST_DUE
      , 'DETAIL'                                  AS REPORT_TYPE
      , (
        SELECT
          (
            SELECT
              SEGMENT1||'-'||SEGMENT2||'-'||SEGMENT3||'-'||SEGMENT4||'-'||SEGMENT5||'-'||SEGMENT6 AC
            FROM
              GL_CODE_COMBINATIONS
            WHERE
              CODE_COMBINATION_ID = X.CODE_COMBINATION_ID) ACCOUNT_NO
        FROM
          ra_cust_trx_line_gl_dist_all X
          , RA_CUSTOMER_TRX_ALL T
        WHERE
          (
            X.CUSTOMER_TRX_ID = PS.CUSTOMER_TRX_ID)
        AND X.CUSTOMER_TRX_ID = T.CUSTOMER_TRX_ID
        AND (
            ACCOUNT_SET_FLAG      = 'N')
        AND UPPER(X.ACCOUNT_CLASS)='REC'
        AND ROWNUM                =1) AS ACC_NO
    FROM
      (
        SELECT
          A.CUSTOMER_ID
          , A.CUSTOMER_SITE_USE_ID
          , A.CUSTOMER_TRX_ID
          , A.PAYMENT_SCHEDULE_ID
          , A.CLASS
          , SUM (A.PRIMARY_SALESREP_ID) PRIMARY_SALESREP_ID
          , A.DUE_DATE
          , SUM (A.AMOUNT_DUE_REMAINING) AMT_DUE_REMAINING
          , A.TRX_NUMBER
          , A.AMOUNT_ADJUSTED
          , A.AMOUNT_APPLIED
          , A.AMOUNT_CREDITED
          , A.AMOUNT_ADJUSTED_PENDING
          , A.GL_DATE
          , A.ORG_ID
          , A.INVOICE_CURRENCY_CODE
          , A.EXCHANGE_RATE
          ,A.INVOICE_TYPE
          ,A.LOWER_UNION
          ,A.TRX_DATE
          ,A.PAYMENT_TERM
          ,A.primary_salesrep_name
        FROM
          (
            /*ADJUSTMENT QUERY*/
            SELECT
              PS.CUSTOMER_ID
              , PS.CUSTOMER_SITE_USE_ID
              , PS.CUSTOMER_TRX_ID
              , PS.PAYMENT_SCHEDULE_ID
              , PS.CLASS
              , 0 PRIMARY_SALESREP_ID
              , PS.DUE_DATE
              , NVL (SUM (ADJ.AMOUNT), 0 ) * (-1) AMOUNT_DUE_REMAINING
              , PS.TRX_NUMBER
              , PS.TRX_DATE
              ,PS.INVOICE_CURRENCY_CODE
              , PS.AMOUNT_ADJUSTED
              , PS.AMOUNT_APPLIED
              , PS.AMOUNT_CREDITED
              , PS.AMOUNT_ADJUSTED_PENDING
              , PS.GL_DATE
              , PS.ORG_ID
              , NVL (PS.EXCHANGE_RATE, 1) EXCHANGE_RATE
              ,RCT.NAME INVOICE_TYPE
              ,'UNION 1'LOWER_UNION
              ,PT.NAME PAYMENT_TERM
              ,NULL AS primary_salesrep_name
            FROM
              AR_PAYMENT_SCHEDULES_ALL PS
              , AR_ADJUSTMENTS_ALL ADJ
              , HZ_CUST_ACCOUNTS CUST_ACCT
              , RA_CUST_TRX_TYPES_ALL RCT
              , ra_terms pt
            WHERE
              1                          =1
            AND ADJ.PAYMENT_SCHEDULE_ID  = PS.PAYMENT_SCHEDULE_ID
            AND ADJ.STATUS               = 'A'
            AND CUST_ACCT.ACCOUNT_NUMBER =CUST_ACCT.ACCOUNT_NUMBER
            AND PS.CUSTOMER_ID           = CUST_ACCT.CUST_ACCOUNT_ID
            AND PS.CUST_TRX_TYPE_SEQ_ID  =rct.CUST_TRX_TYPE_SEQ_ID
            AND PS.TERM_ID               =PT.TERM_ID(+)
            GROUP BY
              PS.CUSTOMER_ID
              , PS.CUSTOMER_SITE_USE_ID
              , PS.CUSTOMER_TRX_ID
              , PS.CLASS
              , PS.DUE_DATE
              , PS.TRX_NUMBER
              , PS.TRX_DATE
              ,PS.INVOICE_CURRENCY_CODE
              , PS.AMOUNT_ADJUSTED
              , PS.AMOUNT_APPLIED
              , PS.AMOUNT_CREDITED
              , PS.AMOUNT_ADJUSTED_PENDING
              , PS.GL_DATE
              , PS.ORG_ID
              , NVL (PS.EXCHANGE_RATE, 1)
              , PS.PAYMENT_SCHEDULE_ID
              , RCT.NAME
              ,'UNION 1'
              ,PT.NAME
            
            UNION ALL
            
            SELECT
              PS.CUSTOMER_ID
              , PS.CUSTOMER_SITE_USE_ID
              , PS.CUSTOMER_TRX_ID
              , PS.PAYMENT_SCHEDULE_ID
              , PS.CLASS CLASS_INV
              , NVL (CT.PRIMARY_RESOURCE_SALESREP_ID, -3 ) PRIMARY_SALESREP_ID
              , PS.DUE_DATE DUE_DATE_INV
              , PS.AMOUNT_DUE_REMAINING AMT_DUE_REMAINING_INV
              , PS.TRX_NUMBER
              , PS.TRX_DATE
              ,PS.INVOICE_CURRENCY_CODE
              , PS.AMOUNT_ADJUSTED
              , PS.AMOUNT_APPLIED
              , PS.AMOUNT_CREDITED
              , PS.AMOUNT_ADJUSTED_PENDING
              , PS.GL_DATE
              , PS.ORG_ID
              , NVL (PS.EXCHANGE_RATE, 1) EXCHANGE_RATE
              , RCT.NAME INVOICE_TYPE
              , 'UNION 3'LOWER_UNION
              ,PT.NAME PAYMENT_TERM
              ,(
                SELECT
                  party.party_name
                FROM
                  JTF_RS_SALESREPS sales
                  , Hz_parties party
                WHERE
                  sales.RESOURCE_SALESREP_ID = CT.PRIMARY_RESOURCE_SALESREP_ID
                AND sales.RESOURCE_ID        = party.party_id) primary_salesrep_name
            FROM
              AR_PAYMENT_SCHEDULES_ALL PS
              , RA_CUSTOMER_TRX_ALL CT
              , HZ_CUST_ACCOUNTS CUST_ACCT
              , RA_CUST_TRX_TYPES_ALL RCT
              ,ra_terms pt
            WHERE
              1                          =1
            AND PS.CUSTOMER_TRX_ID       = CT.CUSTOMER_TRX_ID
            AND CUST_ACCT.ACCOUNT_NUMBER = CUST_ACCT.ACCOUNT_NUMBER
            AND PS.CUSTOMER_ID           = CUST_ACCT.CUST_ACCOUNT_ID
            AND PS.CUST_TRX_TYPE_SEQ_ID  =rct.CUST_TRX_TYPE_SEQ_ID
            -- AND PS.CLASS IN('INV'
                            -- ,'DM')
            AND PS.TERM_ID=PT.TERM_ID(+) )A
        GROUP BY
          A.CUSTOMER_ID
          , A.CUSTOMER_SITE_USE_ID
          , A.CUSTOMER_TRX_ID
          , A.PAYMENT_SCHEDULE_ID
          , A.CLASS
          , A.DUE_DATE
          , A.TRX_NUMBER
          , A.AMOUNT_ADJUSTED
          , A.AMOUNT_APPLIED
          , A.AMOUNT_CREDITED
          , A.AMOUNT_ADJUSTED_PENDING
          , A.GL_DATE
          , A.ORG_ID
          , A.INVOICE_CURRENCY_CODE
          , A.EXCHANGE_RATE
          , A.INVOICE_TYPE
          , A.LOWER_UNION
          , A.TRX_DATE
          , A.PAYMENT_TERM
          , A.primary_salesrep_name )PS
          , AR_DISPUTE_HISTORY DH
          , RA_CUST_TRX_LINE_GL_DIST_ALL GLD
          , GL_CODE_COMBINATIONS C
          , HZ_CUST_ACCOUNTS CUST_ACCT
          , HZ_PARTIES PARTY
    WHERE
      PS.PAYMENT_SCHEDULE_ID     = DH.PAYMENT_SCHEDULE_ID(+)
    AND GLD.ACCOUNT_CLASS        = 'REC'
    AND GLD.LATEST_REC_FLAG      = 'Y'
    AND GLD.CODE_COMBINATION_ID  = C.CODE_COMBINATION_ID
    AND CUST_ACCT.PARTY_ID       = PARTY.PARTY_ID
    AND CUST_ACCT.ACCOUNT_NUMBER = CUST_ACCT.ACCOUNT_NUMBER
    AND PS.CUSTOMER_ID           = CUST_ACCT.CUST_ACCOUNT_ID
    AND PS.CUSTOMER_TRX_ID       = GLD.CUSTOMER_TRX_ID )
WHERE
  1=1
AND REPORT_TYPE IN(:P_REPORT_TYPE)
AND CUST_NO='450023'