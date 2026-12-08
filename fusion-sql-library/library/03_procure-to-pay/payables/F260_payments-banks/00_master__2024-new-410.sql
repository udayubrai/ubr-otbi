-- ============================================================
-- REPORT  : Payments Banks (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_PAYMENT_SCHEDULES_ALL, AP_TERMS_TL, CE_BANK_ACCOUNTS, CE_BANK_ACCT_USES_ALL, CE_BANK_BRANCHES_V, FUN_ALL_BUSINESS_UNITS_V, GL_DAILY_RATES, HZ_PARTIES, IBY_EXT_BANK_ACCOUNTS, IBY_PAYMENTS_ALL, POZ_SUPPLIERS_V
-- PARAMS  : :P_BUSINESS_UNIT, :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 410.sql (last saved 2025-07-28)
-- FAMILY  : F260 (master)
-- TAGS    : payments, banks
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/***************************************************************************
REPORTNAME/DATAMODELNAME : AP INVOICE AVERAGE PAYMENTS REPORT
MODULE : ACCOUNT PAYABLE
PURPOSE: AP INVOICE AVERAGE PAYMENTS REPORT
************************************************************************
CHANGE HISTORY:
************************************************************************
** VER   DATE           AUTHOR
DESCRIPTION
** --   --------       -------
-------------------------------
** 1   10 /12/23       SHIVANI KURLAPALLY            INITIAL VERSION 1.0
***************************************************************************/
WITH Conversion_Rate AS
  (
    SELECT
      NVL(to_number(round(gdr.conversion_rate, 5)),1) rate
      , gdr.from_currency
      , conversion_date
    FROM
      gl_daily_rates gdr
    WHERE
      1 = 1
      -- AND gdr.from_currency   = 'SAR'
    AND gdr.to_currency     = 'SAR'
    AND gdr.conversion_type = 'Corporate' )
SELECT
  BU.BU_NAME BUSINESS_UNIT
  ,(ACA.CHECK_NUMBER) PAYMENT_NUMBER
  ,ACA.PAYMENT_METHOD_CODE PAYMENT_METHOD
  ,AIPA.AMOUNT PAYMENT_AMOUNT
  -- ,round(AIPA.AMOUNT*NVL(CR1.rate,1),2) NEW_PAYMENT_AMOUNT
  ,AIA.INVOICE_NUM INVOICE_NUMBER
  ,AIA.INVOICE_AMOUNT INVOICE_AMOUNT
  -- ,round(AIA.INVOICE_AMOUNT*NVL(CR2.rate,1),2) NEW_INVOICE_AMOUNT
  ,AIA.AMOUNT_PAID INV_PAYMENT_AMOUNT
  ,IPA.PAYMENT_DATE PAYMENT_DATE
  ,AIA.INVOICE_DATE INVOICE_DATE
  ,IPA.PAYMENT_DUE_DATE DUE_DATE
  ,NVL(POZV.VENDOR_NAME, HP.PARTY_NAME) SUPPLIER_NAME
  ,POZV.SEGMENT1 SUPPLIER_NUMBER
  ,POZV.VENDOR_TYPE_LOOKUP_CODE SUPPLIER_TYPE
  ,APSA.AMOUNT_REMAINING REMAINING_AMOUNT
  ,CEIL(TRUNC(IPA.PAYMENT_DATE)-TRUNC(AIA.INVOICE_DATE))SUM_DAYS
  -- ,(TO_CHAR(IPA.PAYMENT_DATE,'DD', 'NLS_DATE_LANGUAGE=ENGLISH') -TO_CHAR(AIA.INVOICE_DATE, 'DD', 'NLS_DATE_LANGUAGE=ENGLISH'))SUM_DAYS
  ,AIA.INVOICE_ID
  ,AIA.INVOICE_CURRENCY_CODE
  ,AIA.PAYMENT_CURRENCY_CODE
  ,AIA.GL_DATE
  ,NVL(AIA.EXCHANGE_RATE, 1) EXCHANGE_RATE
  ,ACA.STATUS_LOOKUP_CODE PAYMENT_STATUS
  ,APT.NAME AS PAYMENT_TERMS
  ,IBEB.BANK_ACCOUNT_NUM
  ,CBA.BANK_ACCOUNT_NAME
  ,IBEB.IBAN
  ,EBB.BANK_NAME
  -- , CR1.from_currency
  -- , CR1.rate
  , round(AIPA.AMOUNT*NVL
  (
    (select
      rate
    from
      Conversion_Rate CR2
    where 1=1
    AND CR2.conversion_date = AIA.INVOICE_DATE
    AND CR2.FROM_CURRENCY   = AIA.PAYMENT_CURRENCY_CODE)
      ,1),2) NEW_PAYMENT_AMOUNT
  , ROUND(AIA.INVOICE_AMOUNT * NVL
  (
    (select
      rate
    from
      Conversion_Rate CR2
    where 1=1
    AND CR2.conversion_date = AIA.INVOICE_DATE
    AND CR2.FROM_CURRENCY   = AIA.INVOICE_CURRENCY_CODE)
      ,1),2) NEW_INVOICE_AMOUNT
	  
	  ,NVL
  (
    (select
      rate
    from
      Conversion_Rate CR2
    where 1=1
    AND CR2.conversion_date = AIA.INVOICE_DATE
    AND CR2.FROM_CURRENCY   = AIA.PAYMENT_CURRENCY_CODE) 
      ,1)payment_rate
	  
	  ,NVL
  (
    (select
      rate
    from
      Conversion_Rate CR2
    where 1=1
    AND CR2.conversion_date = AIA.INVOICE_DATE
    AND CR2.FROM_CURRENCY   = AIA.INVOICE_CURRENCY_CODE)
      ,1)invoice_rate
FROM
  AP_CHECKS_ALL ACA
  ,AP_INVOICE_PAYMENTS_ALL AIPA
  ,AP_INVOICES_ALL AIA
  ,FUN_ALL_BUSINESS_UNITS_V BU
  ,IBY_PAYMENTS_ALL IPA
  ,HZ_PARTIES HP
  ,POZ_SUPPLIERS_V POZV
  ,AP_PAYMENT_SCHEDULES_ALL APSA
  ,AP_TERMS_TL APT
  ,IBY_EXT_BANK_ACCOUNTS IBEB
  ,CE_BANK_BRANCHES_V EBB
  ,CE_BANK_ACCT_USES_ALL CBUA
  ,CE_BANK_ACCOUNTS CBA
  -- , Conversion_Rate CR1
  -- , Conversion_Rate CR2
WHERE
  1                              =1
-- AND ACA.CHECK_NUMBER              = 'Test_PO-AFIA-100013_3'
AND ACA.CHECK_ID                 = AIPA.CHECK_ID
AND AIPA.INVOICE_ID              = AIA.INVOICE_ID
AND AIA.ORG_ID                   = BU.BU_ID
AND IPA.PAYMENT_ID               = ACA.PAYMENT_ID
AND HP.PARTY_ID                  = AIA.PARTY_ID
AND AIA.VENDOR_ID                = POZV.VENDOR_ID( +)
AND APSA.INVOICE_ID              = AIA.INVOICE_ID
AND APT.TERM_ID                  = AIA.TERMS_ID
AND APT.LANGUAGE                 ='US'
AND IBEB.EXT_BANK_ACCOUNT_ID(                                +) = ACA.EXTERNAL_BANK_ACCOUNT_ID
AND CBA.BANK_BRANCH_ID           = EBB.BRANCH_PARTY_ID(      +)
AND ACA.CE_BANK_ACCT_USE_ID      = CBUA.BANK_ACCT_USE_ID(    +)
AND CBUA.BANK_ACCOUNT_ID         = CBA.BANK_ACCOUNT_ID(      +)
-- AND CR1.conversion_date          = AIA.INVOICE_DATE(         +)
-- AND CR1.FROM_CURRENCY            = AIA.PAYMENT_CURRENCY_CODE(+)
AND (
    (
      BU.BU_NAME ) IN (:P_BUSINESS_UNIT)
  OR COALESCE (:P_BUSINESS_UNIT,NULL) IS NULL )
AND (
    (
      TRUNC(IPA.PAYMENT_DATE) ) BETWEEN NVL(:P_FROM_DATE, TRUNC(IPA.PAYMENT_DATE))
  AND NVL(:P_TO_DATE, TRUNC(IPA.PAYMENT_DATE)) )