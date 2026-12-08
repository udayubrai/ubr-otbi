-- ============================================================
-- REPORT  : Payments Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_PAYMENT_SCHEDULES_ALL, POZ_SUPPLIERS_V
-- PARAMS  : :P_LASTRUNDATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 442.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH CHECKDATE As
  (
    SELECT
      CHECK_DATE
      ,CHECK_ID
      ,INVOICE_ID
    FROM
      (
        SELECT
          ACA.CHECK_DATE
          ,ACA.CHECK_ID
          ,AIPA.invoice_id
          ,ROW_NUMBER () over
                              (
                                partition by AIPA.INVOICE_ID
                                order by ACA.last_update_date desc
                              )
          rownumber
        FROM
          AP_CHECKS_ALL ACA
          ,AP_INVOICE_PAYMENTS_ALL AIPA
          ,AP_INVOICES_ALL AIA
        WHERE
          1                =1
        AND ACA.check_id   = AIPA.CHECK_ID(+)
        AND AIA.INVOICE_ID = AIPA.INVOICE_ID
        AND INVOICE_AMOUNt = AMOUNT_PAID
        -- AND     AMOUNT_PAID <> 0
      )
    WHERE
      rownumber = 1 )
  ,PREPAY AS
  (
    SELECT
      ACA.CHECK_DATE
      ,ACA.CHECK_ID
      ,AIPA.invoice_id
    FROM
      AP_CHECKS_ALL ACA
      ,AP_INVOICE_PAYMENTS_ALL AIPA
      ,AP_INVOICES_ALL AIA
    WHERE
      1                =1
    AND ACA.check_id   = AIPA.CHECK_ID(+)
    AND AIA.INVOICE_ID = AIPA.INVOICE_ID
      --AND     INVOICE_AMOUNt = AMOUNT_PAID
    AND AIA.INVOICE_TYPE_LOOKUP_CODE = 'PREPAYMENT' )
SELECT
  AIA.ATTRIBUTE2 Invoice_Source_DFF
  ,PZS.SEGMENT1 Supplier_Number
  ,AIA.INVOICE_NUM Invoice_Number
  ,APSA.PAYMENT_STATUS_FLAG Paid_Status,
  CD.CHECK_DATE Paid_in_Full_Date
  --to_char(CD.CHECK_DATE,'YYYY-MM-DD HH:MI:SS') Paid_in_Full_Date
  ,APCA.DESCRIPTION Payment_Description
  -- ,AIA.AMOUNT_PAID Paid_Amount
  ,AIPA.AMOUNT Paid_Amount
  ,APCA.CHECK_NUMBER Payment_Number
  ,
  CASE
  WHEN
    AIA.INVOICE_TYPE_LOOKUP_CODE = 'PREPAYMENT'
  THEN
    PPY.CHECK_DATE
	--to_char(PPY.CHECK_DATE,'YYYY-MM-DD HH:MI:SS')
  ELSE
    APCA.CHECK_DATE
	--to_char(APCA.CHECK_DATE,'YYYY-MM-DD HH:MI:SS')
  END CHECK_DATE,
  to_char(AIA.LAST_UPDATE_DATE,'YYYY-MM-DD HH:MI:SS')  LAST_UPDATE_DATE,
  --:P_lastrunDate parameter_date
 PZS.vendor_name Supplier_Name,
 APCA.check_id
FROM
  AP_INVOICES_ALL AIA
  -- ,AP_INVOICES_INTERFACE AII
  ,POZ_SUPPLIERS_V PZS
  ,AP_PAYMENT_SCHEDULES_ALL APSA
  ,AP_CHECKS_ALL APCA
  ,AP_INVOICE_PAYMENTS_ALL AIPA
  ,CHECKDATE CD
  ,PREPAY PPY
  -- , iby_payments_all IPA
WHERE
  1                      =1
-- AND AIA.INVOICE_ID       = AII.INVOICE_ID(+)
AND AIA.VENDOR_ID        =PZS.VENDOR_ID(+)
AND AIA.INVOICE_ID       =APSA.INVOICE_ID
AND AIA.INVOICE_ID       = AIPA.INVOICE_ID(+)
AND AIPA.CHECK_ID        = APCA.CHECK_ID(  +)
AND AIA.INVOICE_ID       = CD.INVOICE_ID(  +)
AND AIA.INVOICE_ID       = PPY.INVOICE_ID( +)
-- AND APCA.PAYMENT_ID = IPA.PAYMENT_ID
AND (APCA.ATTRIBUTE2 IS NULL OR STATUS_LOOKUP_CODE = 'VOIDED')
and AIPA.POSTED_FLAG='N'
-- AND IPA.PAYMENT_STATUS='VOID'
AND APCA.AMOUNT <> 0
--AND AIA.LAST_UPDATE_DATE >= NVL(:P_lastrunDate,SYSDATE)
AND (AIA.LAST_UPDATE_DATE >= NVL(:P_lastrunDate,SYSDATE)
OR AIPA.LAST_UPDATE_DATE >= NVL(:P_lastrunDate,SYSDATE)
OR APCA.LAST_UPDATE_DATE >= NVL(:P_lastrunDate,SYSDATE)
)
--AND trunc(AIA.LAST_UPDATE_DATE) >= '01-09-2024'
AND AIA.ATTRIBUTE2 = 'Coupa'
--AND AIA.invoice_num      = 'Test_122923_4'
--AND APCA.CHECK_NUMBER in (310019,310018)
--AND APCA.check_number=22892 
ORDER BY AIA.LAST_UPDATE_DATE  desc