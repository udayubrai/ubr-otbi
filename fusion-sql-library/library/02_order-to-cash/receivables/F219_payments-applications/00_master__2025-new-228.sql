-- ============================================================
-- REPORT  : Payments Applications (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, RA_CUST_TRX_TYPES_ALL
-- PARAMS  : :P_AS_OF_DATE, :P_BU_NAME, :P_CUST_NAME, :P_CUST_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 228@2024-11-04_105733 (last saved 2025-07-28)
-- FAMILY  : F219 (master)
-- TAGS    : payments, applications
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  PS.CUSTOMER_ID
  ,PS.CUSTOMER_TRX_ID
  , PS.TRX_NUMBER
  , PS.TRX_NUMBER REF_TRX
  , PS.GL_DATE
  , PS.CLASS
  , PS.AMOUNT_DUE_ORIGINAL AMOUNT_DUE_ORIGINAL
  , PS.ORG_ID
  , RCT.NAME INVOICE_TYPE
  -- ,nvl(PS.AMOUNT_APPLIED,0) AMOUNT_APPLIED
  ,nvl(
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
    AND TRUNC (ara.gl_date)          <= :p_as_of_date ),0) AMOUNT_APPLIED
  ,nvl(PS.AMOUNT_CREDITED,0) AMOUNT_CREDITED
  --,TO_CHAR(PS.DUE_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')DUE_DATE
  -----------ADDED TO CORRECT THE DUE DATE FOR THE BELOW CUSTOMERS DUE TO THE WRONG UPLOAD OF DUE DATE FOR PAYMENT TERM 60 DAYS
  , PS.DUE_DATE DUE_DATE
  ,PS.TRX_DATE TRX_DATE
  , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
  ,PARTY.PARTY_NAME CUST_NAME
  ,(ps.amount_due_original - nvl(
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
    AND aaa.gl_date           <= :p_as_of_date ),0) ) AMOUNT_DUE
  ,'UNION 1'UNIONS
  ,TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE DAYS_PAST_DUE
  ,PS.EXCHANGE_RATE
  , FUB.BU_ID
  , PartySite.PARTY_SITE_NUMBER
  , Location.ADDRESS1||','|| Location.ADDRESS2 Site_Address
  , HCSU.LOCATION Location_name
  ,PS.INVOICE_CURRENCY_CODE
FROM
  AR_PAYMENT_SCHEDULES_ALL PS
  , RA_CUST_TRX_TYPES_ALL RCT
  , HZ_CUST_ACCOUNTS CUST_ACCT
  , HZ_CUST_ACCT_SITES_ALL HCAS
  , HZ_CUST_SITE_USES_ALL HCSU
  , HZ_PARTIES PARTY
  , HZ_PARTY_SITES PartySite
  , HZ_LOCATIONS Location
  , FUN_ALL_BUSINESS_UNITS_V FUB
WHERE
  1                         =1
AND PS.GL_DATE              <=(:P_AS_OF_DATE)
AND PS.CLASS                != 'PMT'
AND PS.CUST_TRX_TYPE_SEQ_ID = rct.CUST_TRX_TYPE_SEQ_ID
AND PS.CUSTOMER_ID          = CUST_ACCT.CUST_ACCOUNT_ID
AND HCAS.CUST_ACCOUNT_ID    = HCAS.CUST_ACCOUNT_ID
AND CUST_ACCT.PARTY_ID      = PARTY.PARTY_ID
AND PartySite.PARTY_ID      = PARTY.PARTY_ID
AND FUB.BU_ID               = PS.ORG_ID
AND HCAS.PARTY_SITE_ID      = PartySite.PARTY_SITE_ID
AND PS.CUSTOMER_SITE_USE_ID = HCSU.SITE_USE_ID
AND HCAS.CUST_ACCT_SITE_ID  = HCSU.CUST_ACCT_SITE_ID
AND PartySite.LOCATION_ID   = Location.LOCATION_ID
AND HCAS.status             = 'A'
AND (
    (
      FUB.bu_name ) IN (:P_BU_NAME)
  OR COALESCE (:P_BU_NAME,NULL) IS NULL )
AND (
    (
      CUST_ACCT.ACCOUNT_NUMBER ) IN (:P_CUST_NUMBER)
  OR COALESCE (:P_CUST_NUMBER,NULL) IS NULL )
AND (
    (
      PARTY.PARTY_NAME ) IN (:P_CUST_NAME)
  OR COALESCE (:P_CUST_NAME,NULL) IS NULL )