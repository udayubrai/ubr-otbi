-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_CASH_RECEIPT_HISTORY_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, HZ_CUST_ACCOUNTS, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_SALESREPS, RA_TERMS
-- PARAMS  : :P_AS_OF_DATE, :P_BU_NAME, :P_CUST_NO, :P_REPORT_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 237@2024-11-06_130055 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  *
FROM
  (
    SELECT
      SUBSTRB (PARTY.PARTY_NAME, 1, 50)                  AS SHORT_CUST_NAME
      , CUST_ACCT.CUST_ACCOUNT_ID                        AS CUST_ID
      , CUST_ACCT.ACCOUNT_NUMBER                         AS CUST_NO
      , PS.PAYMENT_SCHEDULE_ID                           AS PAYMENT_SCHED_ID
      , NVL(RCTA.ATTRIBUTE1,PS.TRX_NUMBER)               AS TRX_NUMBER
      , PS.CLASS                                         AS CLASS
      , PS.DUE_DATE                                      AS DUE_DATE
      , PS.AMT_DUE_REMAINING * NVL (PS.EXCHANGE_RATE, 1) AS AMT_DUE_REMAINING
      , PS.AMOUNT_ADJUSTED                               AS AMOUNT_ADJUSTED
      , PS.AMOUNT_APPLIED                                AS AMOUNT_APPLIED
      , PS.AMOUNT_CREDITED                               AS AMOUNT_CREDITED
      , PS.GL_DATE                                       AS GL_DATE
      , NVL (PS.EXCHANGE_RATE, 1)                        AS PS_EXCHANGE_RATE
      , PS.INVOICE_TYPE                                  AS INVOICE_TYPE
      , PS.TRX_DATE                                      AS TRX_DATE
      , PS.PAYMENT_TERM                                  AS PAYMENT_TERM
      , PS.INVOICE_CURRENCY_CODE                         AS INVOICE_CURRENCY_CODE
      , PS.primary_salesrep_name                         AS primary_salesrep_name
      , TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE        AS DAYS_PAST_DUE
      , 'Invoice Summary'                                AS REPORT_TYPE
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
      , LOWER_UNION
      , PS.CUSTOMER_TRX_ID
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
              , FUN_ALL_BUSINESS_UNITS_V FUB
            WHERE
              1                          =1
            AND ADJ.PAYMENT_SCHEDULE_ID  = PS.PAYMENT_SCHEDULE_ID
            AND ADJ.STATUS               = 'A'
            AND CUST_ACCT.ACCOUNT_NUMBER =CUST_ACCT.ACCOUNT_NUMBER
            AND PS.CUSTOMER_ID           = CUST_ACCT.CUST_ACCOUNT_ID
            AND PS.CUST_TRX_TYPE_SEQ_ID  =rct.CUST_TRX_TYPE_SEQ_ID
            AND PS.TERM_ID               =PT.TERM_ID(+)
            AND PS.GL_DATE               <= (:P_AS_OF_DATE)
              -- AND PS.GL_DATE_CLOSED        > (:P_AS_OF_DATE)
            AND FUB.BU_ID =PS.ORG_ID
            AND (
                (
                  FUB.bu_name ) IN (:P_bu_name)
              OR COALESCE (:P_bu_name,NULL) IS NULL )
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
              --, PS.DUE_DATE DUE_DATE_INV
              --, PS.DUE_DATE
              -----------ADDED TO CORRECT THE DUE DATE FOR THE BELOW CUSTOMERS DUE TO THE WRONG UPLOAD OF DUE DATE FOR PAYMENT TERM 60 DAYS
              ,
              CASE
              WHEN
                PS.CLASS       = 'INV'
                AND PS.GL_DATE = TO_DATE('31-08-2024','DD-MM-YYYY')
                AND CUST_ACCT.ACCOUNT_NUMBER IN ('600198'
                                                ,'600843'
                                                ,'602793'
                                                ,'602649'
                                                ,'601775'
                                                ,'104790'
                                                ,'104796'
                                                ,'108155'
                                                ,'108476'
                                                ,'110895'
                                                ,'110902'
                                                ,'110995'
                                                , '111007'
                                                ,'115259'
                                                ,'115879'
                                                ,'115909'
                                                ,'116047'
                                                ,'122233'
                                                ,'122284'
                                                ,'122285'
                                                ,'122287'
                                                ,'122509'
                                                ,'123227'
                                                ,'123230'
                                                ,'125101'
                                                ,'125235'
                                                ,'125373'
                                                ,'125717'
                                                , '126613'
                                                ,'130026'
                                                ,'130436'
                                                ,'131148'
                                                ,'131578'
                                                ,'131580'
                                                ,'131585'
                                                ,'207840'
                                                ,'207851'
                                                ,'222011'
                                                ,'222012'
                                                ,'222015'
                                                ,'222017'
                                                ,'222018'
                                                ,'222023'
                                                ,'222027'
                                                , '222028'
                                                ,'222029'
                                                ,'222030'
                                                ,'222031'
                                                ,'222032'
                                                ,'222034'
                                                ,'222036'
                                                ,'222040'
                                                ,'222041'
                                                ,'222046'
                                                ,'222051'
                                                ,'222052'
                                                ,'222056'
                                                ,'222059'
                                                ,'222108'
                                                ,'222112'
                                                , '222115'
                                                ,'222116'
                                                ,'222123'
                                                ,'222134'
                                                ,'222136'
                                                ,'222141'
                                                ,'222147'
                                                ,'222148'
                                                ,'222149'
                                                ,'222150'
                                                ,'222152'
                                                ,'222157'
                                                ,'222160'
                                                ,'222165'
                                                ,'222171'
                                                ,'222181'
                                                , '222184'
                                                ,'222185'
                                                ,'222186'
                                                ,'222198'
                                                ,'222212'
                                                ,'222227'
                                                ,'222248'
                                                ,'222252'
                                                ,'222254'
                                                ,'222255'
                                                ,'222257'
                                                ,'222259'
                                                ,'222265'
                                                ,'222266'
                                                ,'222272'
                                                ,'222273'
                                                , '222281'
                                                ,'222288'
                                                ,'222315'
                                                ,'222356'
                                                ,'500062'
                                                ,'600182'
                                                ,'600190'
                                                ,'600191'
                                                ,'602987'
                                                ,'603178'
                                                ,'604684'
                                                ,'604698'
                                                ,'604701'
                                                ,'604714'
                                                ,'604718'
                                                ,'604719'
                                                , '604722'
                                                ,'604753'
                                                ,'604754'
                                                ,'604755'
                                                ,'604760'
                                                ,'604762'
                                                ,'604768'
                                                ,'604779'
                                                ,'604802'
                                                ,'604804'
                                                ,'604810'
                                                ,'604826'
                                                ,'604833'
                                                ,'604860'
                                                ,'604884'
                                                ,'604894'
                                                , '604895'
                                                ,'604909'
                                                ,'604910'
                                                ,'604919'
                                                ,'604940'
                                                ,'604942'
                                                ,'604969'
                                                ,'604977'
                                                ,'604979'
                                                ,'604980'
                                                ,'604981'
                                                ,'604982'
                                                ,'604999')
              THEN
                PS.DUE_DATE +60
              ELSE
                PS.DUE_DATE
              END AS DUE_DATE_INV      ----------------------------------------------------------------------------
              , (
                Case
                  PS.CLASS
                When
                  'CM'
                Then
                  (ps.amount_due_original - nvl(
                  (
                    SELECT
                      SUM (NVL (ara.amount_applied, 0))
                    FROM
                      ar_receivable_applications_all ara
                    WHERE
                      1                                 =1
                    AND ara.applied_customer_trx_id     = ps.customer_trx_id
                    AND ara.applied_payment_schedule_id = ps.payment_schedule_id
                      -- AND ara.customer_trx_id     = ps.customer_trx_id
                      -- AND ara.payment_schedule_id = ps.payment_schedule_id
                    AND (
                        (
                          ara.REVERSAL_GL_DATE is Null)
                      OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                    AND TRUNC (ara.gl_date)          <= :p_as_of_date ),0) + nvl(
                  (
                    SELECT
                      SUM (NVL (ara.amount_applied, 0))
                    FROM
                      ar_receivable_applications_all ara
                    WHERE
                      1                         =1
                    AND ara.customer_trx_id     = ps.customer_trx_id
                    AND ara.payment_schedule_id = ps.payment_schedule_id
                      -- AND ara.customer_trx_id     = ps.customer_trx_id
                      -- AND ara.payment_schedule_id = ps.payment_schedule_id
                    AND (
                        (
                          ara.REVERSAL_GL_DATE is Null)
                      OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                    AND TRUNC (ara.gl_date)          <= :p_as_of_date ),0) + NVL(
                  (
                    SELECT
                      sum(nvl(aaa.amount,0))
                    FROM
                      ar_adjustments_all aaa
                    WHERE
                      aaa.payment_schedule_id = ps.payment_schedule_id
                    AND aaa.postable          = 'Y'
                    AND aaa.gl_date           <= :p_as_of_date ),0) )
                else
                  (ps.amount_due_original - nvl(
                  (
                    SELECT
                      SUM (NVL (ara.amount_applied, 0))
                    FROM
                      ar_receivable_applications_all ara
                    WHERE
                      1                                 =1
                    AND ara.applied_customer_trx_id     = ps.customer_trx_id
                    AND ara.applied_payment_schedule_id = ps.payment_schedule_id
                      --                               AND ara.customer_trx_id = aps.customer_trx_id
                      --                               AND ara.payment_schedule_id = aps.payment_schedule_id
                    AND (
                        (
                          ara.REVERSAL_GL_DATE is Null)
                      OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                    AND TRUNC (ara.gl_date)          <= :p_as_of_date ),0) + NVL(
                  (
                    SELECT
                      sum(nvl(aaa.amount,0))
                    FROM
                      ar_adjustments_all aaa
                    WHERE
                      aaa.payment_schedule_id = ps.payment_schedule_id
                    AND aaa.postable          = 'Y'
                    AND aaa.gl_date           <= :p_as_of_date ),0) )
                end ) AMOUNT_DUE_REMAINING
              , PS.TRX_NUMBER
              , PS.TRX_DATE
              ,PS.INVOICE_CURRENCY_CODE
              , PS.AMOUNT_ADJUSTED
              , nvl(
              (
                SELECT
                  SUM (NVL (ara.amount_applied, 0))
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                                 =1
                AND ara.applied_customer_trx_id     = ps.customer_trx_id
                AND ara.applied_payment_schedule_id = ps.payment_schedule_id
                  -- AND ara.customer_trx_id     = ps.customer_trx_id
                  -- AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                AND TRUNC (ara.gl_date)          <= :p_as_of_date ),0) + nvl(
              (
                SELECT
                  SUM (NVL (ara.amount_applied, 0))
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                         =1
                AND ara.customer_trx_id     = ps.customer_trx_id
                AND ara.payment_schedule_id = ps.payment_schedule_id
                  -- AND ara.customer_trx_id     = ps.customer_trx_id
                  -- AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                AND TRUNC (ara.gl_date)          <= :p_as_of_date ),0) AMOUNT_APPLIED-- ADDED on 6-Nov-24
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
                  SALES.name
                FROM
                  RA_SALESREPS sales
                  -- , Hz_parties party
                WHERE
                  sales.RESOURCE_SALESREP_ID = CT.PRIMARY_RESOURCE_SALESREP_ID
                -- AND sales.RESOURCE_ID        = party.party_id
              ) primary_salesrep_name
            FROM
              AR_PAYMENT_SCHEDULES_ALL PS
              , RA_CUSTOMER_TRX_ALL CT
              , HZ_CUST_ACCOUNTS CUST_ACCT
              , RA_CUST_TRX_TYPES_ALL RCT
              ,ra_terms pt
              , FUN_ALL_BUSINESS_UNITS_V FUB
            WHERE
              1                          =1
            AND PS.CUSTOMER_TRX_ID       = CT.CUSTOMER_TRX_ID
            AND CUST_ACCT.ACCOUNT_NUMBER = CUST_ACCT.ACCOUNT_NUMBER
            AND PS.CUSTOMER_ID           = CUST_ACCT.CUST_ACCOUNT_ID
            AND PS.CUST_TRX_TYPE_SEQ_ID  =rct.CUST_TRX_TYPE_SEQ_ID
              -- AND PS.CLASS                 !='CM'
            AND PS.TERM_ID =PT.TERM_ID(+)
            AND PS.GL_DATE <= (:P_AS_OF_DATE)
            AND FUB.BU_ID  =PS.ORG_ID
            AND (
                (
                  FUB.bu_name ) IN (:P_bu_name)
              OR COALESCE (:P_bu_name,NULL) IS NULL )
            
            UNION ALL
            
            SELECT
              PS.CUSTOMER_ID
              , PS.CUSTOMER_SITE_USE_ID
              , PS.CUSTOMER_TRX_ID
              , PS.PAYMENT_SCHEDULE_ID
              , PS.CLASS
              , 0 PRIMARY_SALESREP_ID
              , PS.DUE_DATE
              , -1*((abs(ps.amount_due_original) - nvl(
              (
                SELECT
                  round(SUM (NVL (ara.amount_applied, 0)* nvl(ara.TRANS_TO_RECEIPT_RATE,1)),2)
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                         =1
                AND ara.status              ='APP'
                AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                AND TRUNC (ara.gl_date)          <= :p_as_of_date ),0))) AMOUNT_DUE_REMAINING--- ADDED on 6-Nov-24
              , PS.TRX_NUMBER
              , PS.TRX_DATE
              , PS.INVOICE_CURRENCY_CODE
              , PS.AMOUNT_ADJUSTED
              , nvl(
              (
                SELECT
                  round(SUM (NVL (ara.amount_applied, 0)* nvl(ara.TRANS_TO_RECEIPT_RATE,1)),2)
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                         =1
                AND ara.status              ='APP'
                AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                AND TRUNC (ara.gl_date)          <= :p_as_of_date ),0) AMOUNT_APPLIED --ADDED on 6-Nov-24
              , PS.AMOUNT_CREDITED
              , PS.AMOUNT_ADJUSTED_PENDING
              , PS.GL_DATE GL_DATE_INV
              , PS.ORG_ID
              , NVL (PS.EXCHANGE_RATE, 1) EXCHANGE_RATE
              , 'Payment' AS INVOICE_TYPE
              , 'UNION 4'LOWER_UNION
              , PT.NAME
              , NULL AS primary_salesrep_name
            FROM
              AR_PAYMENT_SCHEDULES_ALL PS
              -- , AR_RECEIVABLE_APPLICATIONS_ALL APP
              , ra_terms pt
              , FUN_ALL_BUSINESS_UNITS_V FUB
            WHERE
              1 =1
              -- AND APP.STATUS             IN ('UNAPP')
            AND PS.TERM_ID =PT.TERM_ID(+)
            AND FUB.BU_ID  =PS.ORG_ID
            AND PS.CLASS   = 'PMT'
            AND PS.GL_DATE <= (:P_AS_OF_DATE)
            AND NOT EXists
              (
                Select
                  1
                From
                  ar_cash_receipt_history_all acr_hist
                Where
                  acr_hist.CASH_RECEIPT_ID = PS.CASH_RECEIPT_ID
                and acr_hist.STATUS        = 'REVERSED'
                and acr_hist.creation_date =
                  (
                    Select
                      max(acr_hist1.creation_date)
                    From
                      ar_cash_receipt_history_all acr_hist1
                    Where
                      1                          =1
                    and acr_hist1.CASH_RECEIPT_ID=PS.CASH_RECEIPT_ID))-- ADDED on 6-Nov-24
                AND (
                    (
                      FUB.bu_name ) IN (:P_bu_name)
                  OR COALESCE (:P_bu_name,NULL) IS NULL )
                -- AND (
                -- APP.APPLIED_PAYMENT_SCHEDULE_ID = PS.PAYMENT_SCHEDULE_ID
                -- OR APP.PAYMENT_SCHEDULE_ID        = PS.PAYMENT_SCHEDULE_ID )
                -- AND PS.TRX_NUMBER                   IN ('DR_RUN_001','2148','7336-D', 'RCPT-000234')
                /* GROUP BY
                PS.CUSTOMER_ID
                , PS.CUSTOMER_SITE_USE_ID
                , PS.CUSTOMER_TRX_ID
                , PS.PAYMENT_SCHEDULE_ID
                , PS.CLASS
                , PS.DUE_DATE
                , PS.TRX_NUMBER
                , PS.TRX_DATE
                , PS.INVOICE_CURRENCY_CODE
                , PS.AMOUNT_ADJUSTED
                , PS.AMOUNT_APPLIED
                , PS.AMOUNT_CREDITED
                , PS.AMOUNT_ADJUSTED_PENDING
                , PS.GL_DATE
                , PS.ORG_ID
                , NVL (PS.EXCHANGE_RATE, 1)
                , 'UNION 4'
                , 'RISK'
                , PT.NAME */
              )A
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
              , RA_CUSTOMER_TRX_ALL RCTA
              , AR_DISPUTE_HISTORY DH
          -- , RA_CUST_TRX_LINE_GL_DIST_ALL GLD
          -- , GL_CODE_COMBINATIONS C
          , HZ_CUST_ACCOUNTS CUST_ACCT
          , HZ_PARTIES PARTY
        WHERE
          PS.PAYMENT_SCHEDULE_ID = DH.PAYMENT_SCHEDULE_ID(+)
          -- AND GLD.ACCOUNT_CLASS        = 'REC'
          -- AND GLD.LATEST_REC_FLAG      = 'Y'
          -- AND GLD.CODE_COMBINATION_ID  = C.CODE_COMBINATION_ID
        AND CUST_ACCT.PARTY_ID       = PARTY.PARTY_ID
        AND CUST_ACCT.ACCOUNT_NUMBER = CUST_ACCT.ACCOUNT_NUMBER
        AND PS.CUSTOMER_ID           = CUST_ACCT.CUST_ACCOUNT_ID
        AND PS.CUSTOMER_TRX_ID       = RCTA.CUSTOMER_TRX_ID(+) )
    WHERE
      1=1
    AND REPORT_TYPE IN(:P_REPORT_TYPE)
    AND (
        (
          CUST_NO ) IN (:P_CUST_NO)
      OR COALESCE (:P_CUST_NO,NULL) IS NULL )
    AND round(AMT_DUE_REMAINING)<>0 									--ADDED round on 6-Nov-24
      -- and TRX_NUMBER='2025182'
    ORDER BY
      TRX_NUMBER