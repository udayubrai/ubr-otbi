-- ============================================================
-- REPORT  : Receipts Banks (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPT_HISTORY_ALL, AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIPT_METHODS, CE_BANK_ACCOUNTS, CE_BANK_ACCT_USES_ALL, FUN_ALL_BUSINESS_UNITS_V, GL_DATE, HZ_CUST_ACCOUNTS, HZ_PARTIES
-- PARAMS  : :P_BU_NAME, :P_RECEIPT_DATE_FROM, :P_RECEIPT_DATE_TO, :P_RECEIPT_METHODS, :P_REVERSED_RECEIPT
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 220@2024-10-29_214513 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts, banks
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT *
FROM 
(
SELECT DISTINCT
  ACRA.RECEIPT_NUMBER                      AS RECEIPT_NUMBER
  ,hc.attribute2                           AS CUSTOMER_CATEGORY
  ,hc.ACCOUNT_NUMBER                       AS CUSTOMER_NUMBER
  ,hp.PARTY_NUMBER                         AS BILL_TO_CUST_NUMBER
  ,hp.PARTY_NAME                           AS CUSTOMER_NAME
  ,ARM.NAME                                AS RECEIPT_METHOD_NAME
  --,AR_REC.gl_date                          AS RECEIPT_GL_DATE
  ,APSA.GL_DATE                             AS RECEIPT_GL_DATE
  ,ACRA.RECEIPT_DATE                       AS RECEIPT_DATE
 -- ,ACRA.AMOUNT * NVL(ACRA.EXCHANGE_RATE,1) AS RECEIPT_AMOUNT          ----Commented on 06OCT24 to fecth Applied amount
  --,SUM(AR_REC.AMOUNT_APPLIED)* NVL(ACRA.EXCHANGE_RATE,1) AS RECEIPT_AMOUNT 
  ,ABS(APSA.AMOUNT_DUE_ORIGINAL)*NVL(ACRA.EXCHANGE_RATE,1)           AS RECEIPT_AMOUNT
  ,ABS(APSA.AMOUNT_DUE_ORIGINAL-AMOUNT_DUE_REMAINING)*NVL(ACRA.EXCHANGE_RATE,1) AS RECEIPT_AMOUNT_APPLIED
  ,ACRA.CREATED_BY                         AS CREATED_BY
  ,ACRA.COMMENTS                           AS COMMENTS
  ,ACRA.STRUCTURED_PAYMENT_REFERENCE       AS Bank_reference
  , CBA.BANK_ACCOUNT_NAME                  as BANK_ACCOUNT_NAME
  , CBA.CURRENCY_CODE                      as CURRENCY_CODE
  --, acr_hist.status                        as Receipt_status
  ,(Select acr_hist.status
    From ar_cash_receipt_history_all acr_hist
	Where acr_hist.CASH_RECEIPT_ID= acra.CASH_RECEIPT_ID
	and acr_hist.creation_date =(Select max(acr_hist1.creation_date)
                                       From ar_cash_receipt_history_all acr_hist1
									   Where 1=1
									   and acr_hist1.CASH_RECEIPT_ID=acra.CASH_RECEIPT_ID)) as Receipt_status
  ,ACRA.STATUS          as application_status
  ,ACRA.CASH_RECEIPT_ID
FROM
  AR_CASH_RECEIPTS_ALL ACRA
  ,AR_RECEIPT_METHODS ARM
  --,AR_RECEIVABLE_APPLICATIONS_ALL AR_REC
  , hz_cust_accounts hc
  , hz_parties hp
  , Fun_all_business_units_v BU
  , CE_BANK_ACCT_USES_ALL CEBAC
  ,CE_BANK_ACCOUNTS CBA
  --,ar_cash_receipt_history_all acr_hist
  ,AR_PAYMENT_SCHEDULES_ALL APSA                 ----Added on 06OCT24 to fecth GL Date
WHERE
  1                                  =1
AND ACRA.RECEIPT_METHOD_ID           = ARM.RECEIPT_METHOD_ID(+)
--AND AR_REC.CASH_RECEIPT_ID           = ACRA.CASH_RECEIPT_ID
AND ACRA.pay_from_customer           = hc.cust_account_id
AND hc.status                        = 'A'
/* AND ((AR_REC.DISPLAY                   ='Y' AND AR_REC.APPLIED_CUSTOMER_TRX_ID IS NOT NULL) 
      OR (AR_REC.DISPLAY               ='N' AND AR_REC.APPLIED_CUSTOMER_TRX_ID IS NULL)) */
AND hp.party_id                      = hc.party_id
AND ACRA.org_id                      = BU.bu_id(              +)
AND ACRA.REMIT_BANK_ACCT_USE_ID      = CEBAC.BANK_ACCT_USE_ID(+)
AND ACRA.ORG_ID                      = CEBAC.ORG_ID(          +)
AND CEBAC.BANK_ACCOUNT_ID            = CBA.BANK_ACCOUNT_ID(   +)
/* and acr_hist.CASH_RECEIPT_ID         = acra.CASH_RECEIPT_ID
and acr_hist.CASH_RECEIPT_HISTORY_ID = AR_REC.CASH_RECEIPT_HISTORY_ID(+)
and acr_hist.CASH_RECEIPT_ID         = AR_REC.CASH_RECEIPT_ID(        +)
and acr_hist.creation_date =(Select max(acr_hist1.creation_date)
                                       From ar_cash_receipt_history_all acr_hist1
									   Where 1=1
									   and acr_hist1.CASH_RECEIPT_ID=acra.CASH_RECEIPT_ID) */
and ACRA.CASH_RECEIPT_ID          =APSA.CASH_RECEIPT_ID                           ----Added on 06OCT24 to fecth GL Date
  -- AND ACRA.RECEIPT_NUMBER              ='046291'
AND (
    BU.bu_name IN (:P_BU_NAME )
  OR COALESCE(:P_BU_NAME, NULL) IS NULL )
AND (
    ARM.name IN (:P_RECEIPT_METHODS )
  OR COALESCE(:P_RECEIPT_METHODS, NULL) IS NULL )
AND (
    (
      trunc(ACRA.RECEIPT_DATE)) BETWEEN nvl(:P_RECEIPT_DATE_FROM, trunc(ACRA.RECEIPT_DATE))
  AND nvl(:P_RECEIPT_DATE_TO, trunc(ACRA.RECEIPT_DATE))
  OR ACRA.RECEIPT_DATE IS NULL )
 /*  AND (
    (:P_REVERSED_RECEIPT = 'Yes')
    OR (:P_REVERSED_RECEIPT = 'No' AND acr_hist.status != 'REVERSED')
     ) */
/* GROUP BY ACRA.RECEIPT_NUMBER             
	  ,hc.attribute2                          
	  ,hc.ACCOUNT_NUMBER                      
	  ,hp.PARTY_NUMBER                        
	  ,hp.PARTY_NAME                          
	  ,ARM.NAME                               
	  ,APSA.GL_DATE                        
	  ,ACRA.RECEIPT_DATE  
	  ,ACRA.CREATED_BY                        
	  ,ACRA.COMMENTS                          
	  ,ACRA.STRUCTURED_PAYMENT_REFERENCE      
	  ,CBA.BANK_ACCOUNT_NAME                 
	  ,CBA.CURRENCY_CODE                     
	  --,acr_hist.status                       
	  ,ACRA.STATUS                            
	  ,ACRA.CASH_RECEIPT_ID
	  ,ACRA.EXCHANGE_RATE */
)
WHERE 1=1
AND (
    (:P_REVERSED_RECEIPT = 'Yes')
    OR (:P_REVERSED_RECEIPT = 'No' AND Receipt_status != 'REVERSED')
     )	  
ORDER BY
  RECEIPT_NUMBER