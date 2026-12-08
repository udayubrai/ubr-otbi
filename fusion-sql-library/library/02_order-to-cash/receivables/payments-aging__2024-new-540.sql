-- ============================================================
-- REPORT  : Payments Aging (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, HZ_CUST_ACCOUNTS, HZ_CUSTOMER_PROFILES_F, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_SALESREPS, RA_TERMS_TL, ZX_PARTY_TAX_PROFILE
-- PARAMS  : :P_AS_OF_DATE, :P_REPORT_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 540.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, aging
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH ACC_DET AS
  (
    SELECT
      HCPF.CUST_ACCOUNT_ID
      , HCPF.CREDIT_LIMIT
      , RT.NAME
    FROM
      HZ_CUSTOMER_PROFILES_F HCPF
      ,RA_TERMS_TL RT
    WHERE
      1                    =1
    AND HCPF.STANDARD_TERMS=RT.TERM_ID(+)
    AND HCPF.SITE_USE_ID IS NULL
    AND TRUNC(SYSDATE)BETWEEN TRUNC(HCPF.EFFECTIVE_START_DATE)
    AND TRUNC(HCPF.EFFECTIVE_END_DATE)
    AND RT.LANGUAGE         ='US'
    AND HCPF.CUST_ACCOUNT_ID!=-1)
  ----VAT---
  , VAT_Number AS
  (
    SELECT
      PartyTaxProfile.PARTY_ID
      , PartyTaxProfile.REP_REGISTRATION_NUMBER REGISTRATION_NUMBER
    FROM
      ZX_PARTY_TAX_PROFILE PartyTaxProfile
    WHERE
      1                                 =1
    AND PartyTaxProfile.PARTY_TYPE_CODE = 'THIRD_PARTY' )
SELECT
  *
from
  (
    SELECT
      SHORT_CUST_NAME
      ,CUST_NO
      ,SUM(AMT_DUE_REMAINING) AMT_DUE_REMAINING
      ,
      CASE
      WHEN
        DAYS_PAST_DUE <0
      THEN
        SUM(NVL(AMT_DUE_REMAINING,0))
      END CURRENT_BAL
      ,
      CASE
      WHEN
        DAYS_PAST_DUE BETWEEN 0
        AND 14
      THEN
        SUM(NVL(AMT_DUE_REMAINING,0))
      END "0 TO 14"
      ,
      case
      when
        DAYS_PAST_DUE between 15
        and 29
      then
        SUM(NVL(AMT_DUE_REMAINING,0))
      end "15 to 29"
      ,
      case
      when
        DAYS_PAST_DUE between 30
        and 44
      then
        SUM(NVL(AMT_DUE_REMAINING,0))
      end "30 to 44"
      ,
      case
      when
        DAYS_PAST_DUE between 45
        and 59
      then
        SUM(NVL(AMT_DUE_REMAINING,0))
      end "45 to 59"
      ,
      case
      when
        DAYS_PAST_DUE between 60
        and 89
      then
        SUM(NVL(AMT_DUE_REMAINING,0))
      end "60 to 89"
      ,
      case
      when
        DAYS_PAST_DUE between 90
        and 119
      then
        SUM(NVL(AMT_DUE_REMAINING,0))
      end "90 to 119"
      ,
      case
      when
        DAYS_PAST_DUE between 120
        and 149
      then
        SUM(NVL(AMT_DUE_REMAINING,0))
      end "121 to 149"
      ,
      case
      when
        DAYS_PAST_DUE between 150
        and 180
      then
        SUM(NVL(AMT_DUE_REMAINING,0))
      end "151 to 180"
      ,
      case
      when
        DAYS_PAST_DUE > to_number('180')
      then
        SUM(NVL(AMT_DUE_REMAINING,0))
      end "181 to 99999"
      ,'SUMMARY' REPORT_TYPE
      , PRIMARY_SALESREP_NAME
      , PAYMENT_TERM
      , CREDIT_LIMIT
      , To_Number(VAT_Number) VAT_Number
      -- , TRX_NUMBER
      -- , LOWER_UNION
      -- , ACCOUNT_CLASS
    FROM
      (
        select
          SHORT_CUST_NAME
          ,CUST_NO
          ,PAYMENT_TERM
          ,primary_salesrep_name
          ,sum(AMT_DUE_REMAINING)AMT_DUE_REMAINING
          ,SUM(DAYS_PAST_DUE)DAYS_PAST_DUE
          ,CREDIT_LIMIT
          , VAT_Number
          -- ,NULL AS INVOICE_TYPE
          -- ,TRX_NUMBER AS TRX_NUMBER
          -- ,NULL AS TRX_DATE
          -- ,NULL AS CLASS
          -- ,NULL AS DUE_DATE
          -- ,NULL AS GL_DATE
          -- ,NULL AS AMOUNT_ADJUSTED
          -- ,NULL AS AMOUNT_APPLIED
          -- ,NULL AS AMOUNT_CREDITED
          -- ,NULL AS INVOICE_CURRENCY_CODE
          -- ,NULL AS PS_EXCHANGE_RATE
          -- ,NULL AS ACC_NO
          -- , ACCOUNT_CLASS
          -- , LOWER_UNION
        from
          (
            SELECT
              SUBSTRB (PARTY.PARTY_NAME, 1, 50) SHORT_CUST_NAME
              , CUST_ACCT.CUST_ACCOUNT_ID CUST_ID
              , CUST_ACCT.ACCOUNT_NUMBER CUST_NO
              , PS.PAYMENT_SCHEDULE_ID PAYMENT_SCHED_ID
              , PS.TRX_NUMBER
              , PS.CLASS CLASS
              , PS.DUE_DATE DUE_DATE
              , PS.AMT_DUE_REMAINING
              -- , CEIL (TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy') - PS.DUE_DATE) DAYS_PAST_DUE
              , PS.AMOUNT_ADJUSTED AMOUNT_ADJUSTED
              , PS.AMOUNT_APPLIED AMOUNT_APPLIED
              , PS.AMOUNT_CREDITED AMOUNT_CREDITED
              , PS.GL_DATE GL_DATE
              , NVL (PS.EXCHANGE_RATE, 1) PS_EXCHANGE_RATE
              ,PS.INVOICE_TYPE
              /* , (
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
              AND ROWNUM                =1)ACC_NO */
              ,PS.TRX_DATE
              ,PS.PAYMENT_TERM
              ,PS.INVOICE_CURRENCY_CODE
              ,PS.primary_salesrep_name
              ,PS.CREDIT_LIMIT
              ,TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE DAYS_PAST_DUE
              , LOWER_UNION
              , VAT_Number
              -- , GLD.ACCOUNT_CLASS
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
                  , A.INVOICE_TYPE
                  , A.LOWER_UNION
                  , A.TRX_DATE
                  , A.PAYMENT_TERM
                  , A.primary_salesrep_name
                  , A.CREDIT_LIMIT
                  , A.VAT_Number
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
                      , PS.INVOICE_CURRENCY_CODE
                      , PS.AMOUNT_ADJUSTED
                      , PS.AMOUNT_APPLIED
                      , PS.AMOUNT_CREDITED
                      , PS.AMOUNT_ADJUSTED_PENDING
                      , PS.GL_DATE
                      , PS.ORG_ID
                      , NVL (PS.EXCHANGE_RATE, 1) EXCHANGE_RATE
                      , RCT.NAME INVOICE_TYPE
                      , 'UNION 1'LOWER_UNION
                      , PT.NAME PAYMENT_TERM
                      , NULL AS primary_salesrep_name
                      , PT.CREDIT_LIMIT
                      , VN.REGISTRATION_NUMBER AS VAT_Number
                    FROM
                      AR_PAYMENT_SCHEDULES_ALL PS
                      , AR_ADJUSTMENTS_ALL ADJ
                      , HZ_CUST_ACCOUNTS CUST_ACCT
                      , RA_CUST_TRX_TYPES_ALL RCT
                      , ACC_DET pt
                      , VAT_Number VN
                    WHERE
                      1                          =1
                    AND ADJ.PAYMENT_SCHEDULE_ID  = PS.PAYMENT_SCHEDULE_ID
                    AND ADJ.STATUS               = 'A'
                    AND CUST_ACCT.ACCOUNT_NUMBER = CUST_ACCT.ACCOUNT_NUMBER
                    AND PS.CUSTOMER_ID           = CUST_ACCT.CUST_ACCOUNT_ID
                    AND PS.CUSTOMER_ID           = PT.CUST_ACCOUNT_ID(+)
                    AND PS.CUST_TRX_TYPE_SEQ_ID  = rct.CUST_TRX_TYPE_SEQ_ID
                    AND CUST_ACCT.PARTY_ID       = VN.PARTY_ID(+)
                    AND PS.GL_DATE               <= (:P_AS_OF_DATE)
                    AND PS.GL_DATE_CLOSED        > (:P_AS_OF_DATE)
                    GROUP BY
                      PS.CUSTOMER_ID
                      , PS.CUSTOMER_SITE_USE_ID
                      , PS.CUSTOMER_TRX_ID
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
                      , PS.PAYMENT_SCHEDULE_ID
                      , RCT.NAME
                      ,'UNION 1'
                      , PT.NAME
                      , PT.CREDIT_LIMIT
					  , VN.REGISTRATION_NUMBER
                    
                    UNION ALL
                    
                    SELECT
                      PS.CUSTOMER_ID
                                      , PS.CUSTOMER_SITE_USE_ID
                                      , PS.CUSTOMER_TRX_ID
                                      , PS.PAYMENT_SCHEDULE_ID
                                      , PS.CLASS
                                      , 0 PRIMARY_SALESREP_ID
                                      , PS.DUE_DATE
                                      , NVL (SUM ( DECODE (NULL
                                      , 'Y', ( DECODE (PS.CLASS
                            , 'CM'    , DECODE (APP.APPLICATION_TYPE
                                , 'CM', APP.ACCTD_AMOUNT_APPLIED_FROM
                                  , (APP.ACCTD_AMOUNT_APPLIED_TO) )
                              , (APP.ACCTD_AMOUNT_APPLIED_TO) ) + NVL (APP.ACCTD_EARNED_DISCOUNT_TAKEN, 0 ) + NVL (APP.ACCTD_UNEARNED_DISCOUNT_TAKEN, 0 ) )
                              , ( (APP.AMOUNT_APPLIED)          + NVL (APP.EARNED_DISCOUNT_TAKEN, 0 ) + NVL (APP.UNEARNED_DISCOUNT_TAKEN, 0 ) ) ) * -1 )-(nvl(PS.AMOUNT_APPLIED,0)), 0 ) AMOUNT_DUE_REMAINING_INV
                              , PS.TRX_NUMBER
                              , PS.TRX_DATE
                              , PS.INVOICE_CURRENCY_CODE
                              , PS.AMOUNT_ADJUSTED
                              , PS.AMOUNT_APPLIED
                              , PS.AMOUNT_CREDITED
                              , PS.AMOUNT_ADJUSTED_PENDING
                              , PS.GL_DATE GL_DATE_INV
                              , PS.ORG_ID
                              , NVL (PS.EXCHANGE_RATE, 1) EXCHANGE_RATE
                              , NULL AS INVOICE_TYPE
                              , 'UNION 2'LOWER_UNION
                              , PT.NAME
                              , NULL AS primary_salesrep_name
                              , PT.CREDIT_LIMIT
                              , VN.REGISTRATION_NUMBER AS VAT_Number
                    FROM
                      AR_PAYMENT_SCHEDULES_ALL PS
                      , AR_RECEIVABLE_APPLICATIONS_ALL APP
                      , HZ_CUST_ACCOUNTS CUST_ACCT
                      , ACC_DET pt
                      , VAT_Number VN
                    WHERE
                      1                   =1
                    AND PS.GL_DATE        <= (:P_AS_OF_DATE)
                    AND PS.GL_DATE_CLOSED > (:P_AS_OF_DATE)
                    AND PS.CLASS          ='PMT'
                    AND (
                        APP.APPLIED_PAYMENT_SCHEDULE_ID = PS.PAYMENT_SCHEDULE_ID
                      OR APP.PAYMENT_SCHEDULE_ID        = PS.PAYMENT_SCHEDULE_ID )
                    AND CUST_ACCT.PARTY_ID              = VN.PARTY_ID(+)
                      -- AND APP.STATUS IN ('APP'
                      -- , 'ACTIVITY')
                      -- AND NVL (APP.CONFIRMED_FLAG, 'Y') = 'Y'
                      -- AND APP.GL_DATE                   > (:P_AS_OF_DATE)
                    AND PS.CUSTOMER_ID = CUST_ACCT.CUST_ACCOUNT_ID
                    AND PS.CUSTOMER_ID =PT.CUST_ACCOUNT_ID(+)
                      -- AND CUST_ACCT.ACCOUNT_NUMBER='<ACCOUNT_NUMBER>'
                    GROUP BY
                      PS.CUSTOMER_ID
                      , PS.CUSTOMER_SITE_USE_ID
                      , PS.CUSTOMER_TRX_ID
                      , PS.CLASS
                      , PS.DUE_DATE
                      , PS.TRX_NUMBER
                      , PS.TRX_DATE
                      , PS.AMOUNT_ADJUSTED
                      , PS.AMOUNT_APPLIED
                      , PS.AMOUNT_CREDITED
                      , PS.AMOUNT_ADJUSTED_PENDING
                      , PS.GL_DATE
                      , PS.ORG_ID
                      , PS.INVOICE_CURRENCY_CODE
                      , NVL (PS.EXCHANGE_RATE, 1)
                      , PS.PAYMENT_SCHEDULE_ID
                      ,PT.NAME
                      ,PT.CREDIT_LIMIT
                      ,'UNION 2'
					  , VN.REGISTRATION_NUMBER
                    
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
                      , PS.INVOICE_CURRENCY_CODE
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
                          sales.name
                        FROM
                          RA_SALESREPS sales
                          -- , Hz_parties party
                        WHERE
                          sales.RESOURCE_SALESREP_ID = CT.PRIMARY_RESOURCE_SALESREP_ID
                        -- AND sales.RESOURCE_ID        = party.party_id
                      ) primary_salesrep_name
                      ,PT.CREDIT_LIMIT
                      , VN.REGISTRATION_NUMBER AS VAT_Number
                    FROM
                      AR_PAYMENT_SCHEDULES_ALL PS
                      , RA_CUSTOMER_TRX_ALL CT
                      , HZ_CUST_ACCOUNTS CUST_ACCT
                      , RA_CUST_TRX_TYPES_ALL RCT
                      ,ACC_DET pt
                      , VAT_Number VN
                    WHERE
                      1                          =1
                    AND PS.GL_DATE               <= (:P_AS_OF_DATE)
                    AND PS.GL_DATE_CLOSED        > (:P_AS_OF_DATE)
                    AND PS.CUSTOMER_TRX_ID       = CT.CUSTOMER_TRX_ID
                    AND CUST_ACCT.ACCOUNT_NUMBER = CUST_ACCT.ACCOUNT_NUMBER
                    AND PS.CUSTOMER_ID           = CUST_ACCT.CUST_ACCOUNT_ID
                    AND PS.CUSTOMER_ID           = PT.CUST_ACCOUNT_ID(+)
                    AND PS.CUST_TRX_TYPE_SEQ_ID  =rct.CUST_TRX_TYPE_SEQ_ID
                    AND CUST_ACCT.PARTY_ID       = VN.PARTY_ID(+)
                    ---AND PS.CLASS IN('INV'
                    ---            ,'DM')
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
                  ,A.INVOICE_TYPE
                  ,A.LOWER_UNION
                  ,A.TRX_DATE
                  ,A.PAYMENT_TERM
                  ,A.primary_salesrep_name
                  ,A.CREDIT_LIMIT
                  , A.VAT_Number ) PS
                  ,AR_DISPUTE_HISTORY DH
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
            -- AND PS.CUSTOMER_TRX_ID       = GLD.CUSTOMER_TRX_ID
          )
        GROUP BY
          SHORT_CUST_NAME
          , CUST_NO
          , primary_salesrep_name
          , PAYMENT_TERM
          , CREDIT_LIMIT
          , VAT_Number
        -- , TRX_NUMBER
        -- , LOWER_UNION
        -- , ACCOUNT_CLASS
      )
    GROUP BY
      SHORT_CUST_NAME
      , CUST_NO
      , DAYS_PAST_DUE
      , primary_salesrep_name
      , PAYMENT_TERM
      , CREDIT_LIMIT
      , to_number(VAT_Number)
    -- , TRX_NUMBER
    -- , LOWER_UNION
    -- , ACCOUNT_CLASS
  )
WHERE
  1=1
AND REPORT_TYPE IN(:P_REPORT_TYPE)
  -- and CUST_NO= '410003'
  -- order by
  -- SHORT_CUST_NAME,TRX_NUMBER