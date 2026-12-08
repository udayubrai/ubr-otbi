-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_CUST_PROFILE_AMTS_F, HZ_CUSTOMER_PROFILES_F, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_TERMS_TL, ZX_PARTY_TAX_PROFILE
-- PARAMS  : :P_AS_OF_DATE, :P_BU_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 702.sql (last saved 2025-07-28)
-- FAMILY  : F151 (variant)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH ACC_DET AS
  (
    SELECT
      HCPF.CUST_ACCOUNT_ID
                        , HCPF.CREDIT_LIMIT
                        , RT.NAME
                        ,decode(RT.NAME
                        ,'30 Net','30'
          ,'IMMEDIATE'  ,'0'
            ,'ADVANCE'  ,'0'
              ,'ORA_HES','0'
                ,RT.NAME) Credit_days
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
      ,PAY_SITE AS
  (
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
  1            =1
AND PS.GL_DATE <= (:P_AS_OF_DATE)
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
  AND CUST_ACCT.ACCOUNT_NUMBER= '<ACCOUNT_NUMBER>'
  ---AND PS.CLASS IN('INV'
  ---            ,'DM')