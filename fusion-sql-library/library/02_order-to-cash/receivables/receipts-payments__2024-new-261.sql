-- ============================================================
-- REPORT  : Receipts Payments (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, HR_ALL_ORGANIZATION_UNITS_VL, HZ_CUST_ACCOUNTS, IBY_CREDITCARD, IBY_EXTERNAL_PAYERS_ALL, IBY_PMT_INSTR_USES_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL
-- PARAMS  : :P_ACCOUNT_NAME, :P_ACCOUNT_NUMBER, :P_BU, :P_INVOICE_NUM, :P_RECEIPT_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 261.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH CARD_Details AS
  (
    SELECT
      ipiu.payment_flow
        , ipiu.instrument_type
        , ic.ccnumber
        , ic.MASKED_CC_NUMBER
        , ic.card_issuer_code
        , ic.CHNAME
        , ic.FINAME
        , ipiu.payment_function
        , DECODE (ipiu.order_of_preference
        , 1, 'Yes'
          , 'NO' ) primary_flag
      , ipiu.start_date
      , ipiu.end_date
      , iep.cust_account_id
      , iep.acct_site_use_id
    FROM
      iby_pmt_instr_uses_all ipiu
      , iby_creditcard ic
      , iby_external_payers_all iep
    WHERE
      1                       = 1
    AND ipiu.instrument_id    = ic.instrid
    AND ipiu.ext_pmt_party_id = iep.ext_payer_id )
SELECT
  HC.ACCOUNT_NUMBER
  , HC.ACCOUNT_NAME
   , RA.TRX_NUMBER INVOICE_NUMBER
  , RA.TRX_DATE INVOICE_DATE
  , APS.AMOUNT_DUE_ORIGINAL
  , APS.AMOUNT_DUE_REMAINING
  , APS.STATUS PAYMENT_STATUS
  , APS.INVOICE_CURRENCY_CODE
  , APS.CLASS PAYMENT_CLASS
  , ACR.AMOUNT RECEIPT_AMOUNT
  , ACR.RECEIPT_NUMBER
  , ACR.RECEIPT_DATE
  , ACR.TYPE RECEIPT_TYPE
  , CD.CCNUMBER
  , CD.MASKED_CC_NUMBER
  , CD.CARD_ISSUER_CODE
  , CD.CHNAME
  , CD.FINAME
  -- , HPS.PARTY_SITE_NAME
  , HRO.NAME BUSINESS_UNIT
FROM
  RA_CUSTOMER_TRX_ALL RA
  , AR_PAYMENT_SCHEDULES_ALL APS
  , AR_CASH_RECEIPTS_ALL ACR
  , AR_RECEIVABLE_APPLICATIONS_ALL ARAA
  , RA_CUST_TRX_TYPES_ALL RT
  , HZ_CUST_ACCOUNTS HC
  -- , HZ_PARTY_SITES HPS
  -- , HZ_CUST_ACCT_SITES_ALL HCAS
  , CARD_DETAILS CD
  , HR_ALL_ORGANIZATION_UNITS_VL HRO
WHERE
  1                              = 1
AND RA.CUSTOMER_TRX_ID           = APS.CUSTOMER_TRX_ID
AND RA.CUST_TRX_TYPE_SEQ_ID      = RT.CUST_TRX_TYPE_SEQ_ID
AND RT.TYPE                      = 'INV'
AND RA.BILL_TO_CUSTOMER_ID       = HC.CUST_ACCOUNT_ID(+)
AND HC.STATUS                    = 'A'
AND ARAA.APPLIED_CUSTOMER_TRX_ID = RA.CUSTOMER_TRX_ID
AND ARAA.CASH_RECEIPT_ID         = ACR.CASH_RECEIPT_ID
-- AND HC.CUST_ACCOUNT_ID           = HCAS.CUST_ACCOUNT_ID
-- AND HPS.PARTY_SITE_ID            = HCAS.PARTY_SITE_ID
-- AND HCAS.BILL_TO_FLAG            = 'Y'
AND HC.CUST_ACCOUNT_ID         = CD.CUST_ACCOUNT_ID (+)
AND (
    HC.ACCOUNT_NAME IN (:P_ACCOUNT_NAME )
  OR COALESCE(:P_ACCOUNT_NAME, NULL) IS NULL )
AND (
    HC.ACCOUNT_NUMBER IN (:P_ACCOUNT_NUMBER )
  OR COALESCE(:P_ACCOUNT_NUMBER, NULL) IS NULL )
AND (
    :P_INVOICE_NUM IS NULL
  OR (
      UPPER(RA.TRX_NUMBER) LIKE UPPER('%' || :P_INVOICE_NUM || '%') ) )
AND (
    :P_RECEIPT_NUMBER IS NULL
  OR (
      UPPER(ACR.RECEIPT_NUMBER) LIKE UPPER('%' || :P_RECEIPT_NUMBER || '%') ) )
AND HRO.NAME                     =(:P_BU)
AND RA.ORG_ID                   = HRO.ORGANIZATION_ID
  -- and CCNUMBER IS NOT NULL
  -- AND HCAS.PARTY_SITE_ID           = CD.acct_site_use_id(+)