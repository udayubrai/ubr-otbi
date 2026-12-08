-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_CASH_RECEIPT_HISTORY_ALL, AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_CUST_PROFILE_AMTS_F, HZ_CUSTOMER_PROFILES_F, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_TERMS_TL, ZX_PARTY_TAX_PROFILE
-- PARAMS  : :P_AS_OF_DATE, :P_BU_NAME, :P_CUST_NO, :P_REPORT_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 701.sql (last saved 2025-07-28)
-- FAMILY  : F154 (variant)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH ACC_DET AS
  (
    SELECT
      HCPF.CUST_ACCOUNT_ID
      , HCPF.CREDIT_LIMIT
      , RT.NAME
	    ,decode(RT.NAME,'30 Net','30','IMMEDIATE','0','ADVANCE','0','ORA_HES','0',RT.NAME) Credit_days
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
  ,CUST_PROFILE AS
  (
    SELECT
      SUM(CustomerFinancialProfile.OVERALL_CREDIT_LIMIT)CREDIT_LIMIT
      ,CustomerFinancialProfile.ATTRIBUTE2 SEASONAL_LIMIT
      ,CustomerFinancialProfile.ATTRIBUTE1 INSURANCE_CEILING
      ,HCPF.SITE_USE_ID
    FROM
      HZ_CUSTOMER_PROFILES_F HCPF
      ,HZ_CUST_PROFILE_AMTS_F CustomerFinancialProfile
    WHERE
      1 =1
    AND HCPF.SITE_USE_ID IS NOT NULL
    AND TRUNC(SYSDATE)BETWEEN TRUNC(HCPF.EFFECTIVE_START_DATE)
    AND TRUNC(HCPF.EFFECTIVE_END_DATE)
    AND HCPF.CUST_ACCOUNT_PROFILE_ID = CustomerFinancialProfile.CUST_ACCOUNT_PROFILE_ID(+)
      -- AND HCA.ACCOUNT_NUMBER           ='<ACCOUNT_NUMBER>'
    GROUP BY
      CustomerFinancialProfile.ATTRIBUTE2
	  ,CustomerFinancialProfile.ATTRIBUTE1
      ,HCPF.SITE_USE_ID)
	  ,PAY_SITE AS(
    SELECT
      HCPF.SITE_USE_ID
      , HCPF.CREDIT_LIMIT
      , RT.NAME
      -- ,decode(RT.NAME,'30 Net','30','IMMEDIATE','0','ADVANCE','0','ORA_HES','0',RT.NAME) Credit_days
    FROM
      HZ_CUSTOMER_PROFILES_F HCPF
      ,RA_TERMS_TL RT
    WHERE
      1                    =1
    AND HCPF.STANDARD_TERMS=RT.TERM_ID(+)
      -- AND HCPF.SITE_USE_ID IS NULL
    AND TRUNC(SYSDATE)BETWEEN TRUNC(HCPF.EFFECTIVE_START_DATE)
    AND TRUNC(HCPF.EFFECTIVE_END_DATE)
    AND RT.LANGUAGE         ='US'
    AND HCPF.CUST_ACCOUNT_ID!=-1)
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
      ,'Customer Summary' REPORT_TYPE
      , PRIMARY_SALESREP_NAME
      , PAYMENT_TERM
	  ,Credit_days
      , CREDIT_LIMIT
      ,SEASONAL_LIMIT
      , To_Number(VAT_Number) VAT_Number
	  ,AR_INSURANCE
	  ,Bank_Guarantee
	  ,Promise_note
	  ,SITE_PAYMENT_TERM
	  ,INSURANCE_CEILING
      , TRX_NUMBER
      , LOWER_UNION
      -- , ACCOUNT_CLASS
    FROM
      (
        select
          SHORT_CUST_NAME
          ,CUST_NO
          ,PAYMENT_TERM
		  ,Credit_days
          ,primary_salesrep_name
          ,sum(AMT_DUE_REMAINING)AMT_DUE_REMAINING
          ,SUM(DAYS_PAST_DUE)DAYS_PAST_DUE
          ,CREDIT_LIMIT
          ,SEASONAL_LIMIT
          , VAT_Number
		  ,AR_INSURANCE
		  ,Bank_Guarantee
		  ,Promise_note
		  ,SITE_PAYMENT_TERM
		  ,INSURANCE_CEILING
          -- ,NULL AS INVOICE_TYPE
          ,TRX_NUMBER AS TRX_NUMBER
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
          , LOWER_UNION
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
              , PS.AMT_DUE_REMAINING* NVL (PS.EXCHANGE_RATE, 1) AMT_DUE_REMAINING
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
              ,PS.Credit_days
              ,PS.INVOICE_CURRENCY_CODE
              ,HCSU.ATTRIBUTE2 primary_salesrep_name
              -- ,PS.CREDIT_LIMIT
              ,TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE DAYS_PAST_DUE
              , LOWER_UNION
              , VAT_Number
              ,CP.CREDIT_LIMIT
              ,CP.SEASONAL_LIMIT
              ,CP.INSURANCE_CEILING
              -- , GLD.ACCOUNT_CLASS
			  ,CUST_ACCT.ATTRIBUTE_NUMBER2 AR_INSURANCE
			  ,CUST_ACCT.ATTRIBUTE_NUMBER1 Bank_Guarantee
			  ,CUST_ACCT.ATTRIBUTE_NUMBER3 Promise_note
			  ,PAY_SITE.NAME SITE_PAYMENT_TERM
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
                  , A.Credit_days
                  , A.primary_salesrep_name
                  -- , A.CREDIT_LIMIT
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
                      , PT.Credit_days 
                      , NULL                   AS primary_salesrep_name
                      , VN.REGISTRATION_NUMBER AS VAT_Number
                    FROM
                      AR_PAYMENT_SCHEDULES_ALL PS
                      , AR_ADJUSTMENTS_ALL ADJ
                      , HZ_CUST_ACCOUNTS CUST_ACCT
                      , RA_CUST_TRX_TYPES_ALL RCT
                      , ACC_DET pt
                      , VAT_Number VN
                      ,FUN_ALL_BUSINESS_UNITS_V FUB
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
                    -- AND PS.GL_DATE_CLOSED        > (:P_AS_OF_DATE)
                    AND FUB.BU_ID                =PS.ORG_ID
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
					  , PT.Credit_days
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
                      , SUM(APP.AMOUNT_APPLIED) AMOUNT_DUE_REMAINING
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
					  , PT.Credit_days 
                      , NULL                   AS primary_salesrep_name
                      , VN.REGISTRATION_NUMBER AS VAT_Number
                    FROM
                      AR_PAYMENT_SCHEDULES_ALL PS
                      , AR_RECEIVABLE_APPLICATIONS_ALL APP
                      , HZ_CUST_ACCOUNTS CUST_ACCT
                      , ACC_DET pt
                      , VAT_Number VN
                      , FUN_ALL_BUSINESS_UNITS_V FUB
                      , AR_CASH_RECEIPTS_ALL RCPT
                    WHERE
                      1                        =1
                    AND PS.GL_DATE             <= (:P_AS_OF_DATE)
                    AND CUST_ACCT.PARTY_ID     = VN.PARTY_ID(+)
                    AND RCPT.PAY_FROM_CUSTOMER = CUST_ACCT.CUST_ACCOUNT_ID
                    AND CUST_ACCT.STATUS       = 'A'
                    AND PS.CUSTOMER_ID         =PT.CUST_ACCOUNT_ID(+)
                    AND FUB.BU_ID              =PS.ORG_ID
                    AND APP.CASH_RECEIPT_ID    =RCPT.CASH_RECEIPT_ID
                    and RCPT.CASH_RECEIPT_ID   = PS.CASH_RECEIPT_ID
                    AND Not EXISTS
                      (
                        select
                          1
                        from
                          AR_CASH_RECEIPT_HISTORY_ALL History
                        where
                          1                         =1
                        AND History.CASH_RECEIPT_ID = RCPT.CASH_RECEIPT_ID
                        AND History.STATUS          <> 'REMITTED' )
                    AND (
                        (
                          FUB.bu_name ) IN (:P_bu_name)
                      OR COALESCE (:P_bu_name,NULL) IS NULL )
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
                      , PT.NAME
					  , PT.Credit_days 
                      , 'UNION 2'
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
                      , (
                        Case
                          PS.CLASS
                        When
                          'CM'
                        Then
                          (ps.amount_due_original + nvl(
                          (
                            SELECT
                              SUM (NVL (ara.amount_applied, 0))
                            FROM
                              ar_receivable_applications_all ara
                            WHERE
                              1=1
                              --                               AND ara.applied_customer_trx_id = aps.customer_trx_id
                              --                               AND ara.applied_payment_schedule_id = aps.payment_schedule_id
                            AND ara.customer_trx_id     = ps.customer_trx_id
                            AND ara.payment_schedule_id = ps.payment_schedule_id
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
					  , PT.Credit_days 
                      ,NULL                    AS primary_salesrep_name
                      , VN.REGISTRATION_NUMBER AS VAT_Number
                    FROM
                      AR_PAYMENT_SCHEDULES_ALL PS
                      , RA_CUSTOMER_TRX_ALL CT
                      , HZ_CUST_ACCOUNTS CUST_ACCT
                      , RA_CUST_TRX_TYPES_ALL RCT
                      , ACC_DET pt
                      , VAT_Number VN
                      , FUN_ALL_BUSINESS_UNITS_V FUB
                    WHERE
                      1                          =1
                    AND PS.GL_DATE               <= (:P_AS_OF_DATE)
                    -- AND PS.GL_DATE_CLOSED        > (:P_AS_OF_DATE)
                    AND PS.CUSTOMER_TRX_ID       = CT.CUSTOMER_TRX_ID
                    AND CUST_ACCT.ACCOUNT_NUMBER = CUST_ACCT.ACCOUNT_NUMBER
                    AND PS.CUSTOMER_ID           = CUST_ACCT.CUST_ACCOUNT_ID
                    AND PS.CUSTOMER_ID           = PT.CUST_ACCOUNT_ID(+)
                    AND PS.CUST_TRX_TYPE_SEQ_ID  =rct.CUST_TRX_TYPE_SEQ_ID
                    AND CUST_ACCT.PARTY_ID       = VN.PARTY_ID(+)
                    AND FUB.BU_ID                =PS.ORG_ID
                      -- AND PS.CLASS                 !='CM'
                    AND (
                        (
                          FUB.bu_name ) IN (:P_bu_name)
                      OR COALESCE (:P_bu_name,NULL) IS NULL )
                    ---AND PS.CLASS IN('INV'
                    ---            ,'DM')
                    
                    UNION ALL
                    
                    SELECT
                      PS.CUSTOMER_ID
                      , PS.CUSTOMER_SITE_USE_ID
                      , PS.CUSTOMER_TRX_ID
                      , PS.PAYMENT_SCHEDULE_ID
                      , PS.CLASS
                      , 0 PRIMARY_SALESREP_ID
                      , PS.DUE_DATE
                        ,  ( -NVL(
                                             (
                                                    SELECT
                                                           SUM(ara.amount_applied)
                                                    FROM
                                                           -- ar_cash_receipts_all           acr1
                                                         AR_RECEIVABLE_APPLICATIONS_ALL ara
                                                    WHERE
                                                           1                        =1
                                                           -- AND acr1.CASH_RECEIPT_ID = ara.CASH_RECEIPT_ID
                                                           AND ps.CASH_RECEIPT_ID = ara.cash_receipt_id
                                                           AND ara.status IN ( 'ACC'
                                                                            , 'UNAPP' )
                                                           AND
                                                           (
                                                                  (
                                                                         ara.REVERSAL_GL_DATE IS NULL
                                                                  )
                                                                  OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date
                                                           )
                                                           AND ara.gl_date <= :p_as_of_date
                                            )
                                            ,0) ) AMOUNT_DUE_REMAINING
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
                      , 'Risk' AS INVOICE_TYPE
                      , 'UNION 4'LOWER_UNION
                      , PT.NAME
					  , PT.Credit_days 
                      , NULL                   AS primary_salesrep_name
                      , VN.REGISTRATION_NUMBER AS VAT_Number
                    FROM
                      AR_PAYMENT_SCHEDULES_ALL PS
                      , ACC_DET pt
                      , FUN_ALL_BUSINESS_UNITS_V FUB
                      , VAT_Number VN
                      , HZ_CUST_ACCOUNTS CUST_ACCT
                    WHERE
                      1                =1
                    AND PS.CUSTOMER_ID = PT.CUST_ACCOUNT_ID(+)
                    AND FUB.BU_ID      =PS.ORG_ID
                    AND CUST_ACCT.PARTY_ID = VN.PARTY_ID(+)
                    AND PS.CUSTOMER_ID     = CUST_ACCT.CUST_ACCOUNT_ID
                    AND PS.CLASS           = 'PMT'
					AND PS.GL_DATE <= (:P_AS_OF_DATE)
                  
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
                  , A.Credit_days
                  , A.primary_salesrep_name
                  -- ,A.CREDIT_LIMIT
                  , A.VAT_Number ) PS
                  ,AR_DISPUTE_HISTORY DH
              -- , RA_CUST_TRX_LINE_GL_DIST_ALL GLD
              -- , GL_CODE_COMBINATIONS C
              , HZ_CUST_ACCOUNTS CUST_ACCT
              , HZ_PARTIES PARTY
              ,HZ_CUST_SITE_USES_ALL HCSU
              , HZ_CUST_ACCT_SITES_ALL HCAS
              ,CUST_PROFILE CP
			  ,PAY_SITE 
            WHERE
              PS.PAYMENT_SCHEDULE_ID     = DH.PAYMENT_SCHEDULE_ID(+)
            AND CUST_ACCT.PARTY_ID       = PARTY.PARTY_ID
            AND CUST_ACCT.ACCOUNT_NUMBER = CUST_ACCT.ACCOUNT_NUMBER
            AND PS.CUSTOMER_ID           = CUST_ACCT.CUST_ACCOUNT_ID
            AND HCAS.CUST_ACCT_SITE_ID   = HCSU.CUST_ACCT_SITE_ID
            AND HCAS.CUST_ACCOUNT_ID     = CUST_ACCT.CUST_ACCOUNT_ID
            AND HCAS.BILL_TO_FLAG        = 'P'
            AND HCSU.SITE_USE_CODE       = 'BILL_TO'
            AND HCSU.PRIMARY_FLAG        = 'Y'
            AND HCAS.STATUS              = 'A'
            AND HCSU.STATUS              = 'A'
            AND CUST_ACCT.STATUS         = 'A'
            AND HCSU.SITE_USE_ID         = CP.SITE_USE_ID( +) 
			and PAY_SITE.SITE_USE_ID(+)  =HCSU.SITE_USE_ID)
        GROUP BY
          SHORT_CUST_NAME
          , CUST_NO
          , primary_salesrep_name
          , PAYMENT_TERM
		  ,Credit_days
          , CREDIT_LIMIT
          ,SEASONAL_LIMIT
          , VAT_Number
		  ,Insurance_ceiling
	  ,Bank_Guarantee
	  ,Promise_note
	  ,SITE_PAYMENT_TERM
	  ,AR_INSURANCE
        , TRX_NUMBER
        , LOWER_UNION
        -- , ACCOUNT_CLASS
      )
    GROUP BY
      SHORT_CUST_NAME
      , CUST_NO
      , DAYS_PAST_DUE
      , primary_salesrep_name
      , PAYMENT_TERM
	  ,Credit_days
      , CREDIT_LIMIT
      , SEASONAL_LIMIT
      , to_number(VAT_Number)
	  ,Insurance_ceiling
	  ,Bank_Guarantee
	  ,Promise_note
	  ,SITE_PAYMENT_TERM
	  ,AR_INSURANCE
    , TRX_NUMBER
    , LOWER_UNION
    -- , ACCOUNT_CLASS
  )
WHERE
  1=1
AND REPORT_TYPE IN(:P_REPORT_TYPE)
AND (
    (
      CUST_NO ) IN (:P_CUST_NO)
  OR COALESCE (:P_CUST_NO,NULL) IS NULL )
  AND CUST_NO= '410066'
AND AMT_DUE_REMAINING<> 0
order by
  SHORT_CUST_NAME, 