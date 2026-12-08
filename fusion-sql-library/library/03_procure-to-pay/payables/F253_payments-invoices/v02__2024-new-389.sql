-- ============================================================
-- REPORT  : Payments Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_INVOICES_INTERFACE, AP_PAYMENT_SCHEDULES_ALL, POZ_SUPPLIERS
-- PARAMS  : :P_LASTRUNDATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 389.sql (last saved 2025-07-28)
-- FAMILY  : F253 (variant)
-- TAGS    : payments, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
 -- 'CT-Invc2311-2'
 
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
                         AP_CHECKS_ALL               ACA
                        ,AP_INVOICE_PAYMENTS_ALL     AIPA
						,AP_INVOICES_ALL             AIA
						
                WHERE
                        1=1
                AND     ACA.check_id = AIPA.CHECK_ID(+)
				AND     AIA.INVOICE_ID = AIPA.INVOICE_ID
				AND     INVOICE_AMOUNt = AMOUNT_PAID
                -- AND     AMOUNT_PAID <> 0
				)
WHERE
        rownumber = 1	
)

,PREPAY AS
(
SELECT
                         ACA.CHECK_DATE  
                        ,ACA.CHECK_ID    
                        ,AIPA.invoice_id 
                        
                FROM
				     
                         AP_CHECKS_ALL               ACA
                        ,AP_INVOICE_PAYMENTS_ALL     AIPA
						,AP_INVOICES_ALL             AIA
						
                WHERE
                        1=1
                AND     ACA.check_id = AIPA.CHECK_ID(+)
				AND     AIA.INVOICE_ID = AIPA.INVOICE_ID
				AND     AIA.INVOICE_TYPE_LOOKUP_CODE = 'PREPAYMENT'				
)


SELECT 
       AII.ATTRIBUTE2              Invoice_Source_DFF 
      ,PZS.SEGMENT1                Supplier_Number
	  ,AIA.INVOICE_NUM             Invoice_Number
	  ,APSA.PAYMENT_STATUS_FLAG    Paid_Status
	  -- ,CD.CHECK_DATE               Paid_in_Full_Date
	  ,APCA.DESCRIPTION            Payment_Description
	  ,APCA.AMOUNT                 Paid_Amount
	  ,APCA.CHECK_NUMBER           Payment_Number
	  -- ,APCA.CHECK_DATE             Check_Date
	  -- ,CASE 
	  -- WHEN  
	       -- AIA.INVOICE_TYPE_LOOKUP_CODE = 'PREPAYMENT'
	  -- THEN 
	       -- PPY.CHECK_DATE 
	  -- ELSE
	       -- APCA.CHECK_DATE
	  -- END CHECK_DATE
	 
	
FROM
       
	   AP_INVOICES_ALL             AIA
	  ,AP_INVOICES_INTERFACE       AII
	  ,POZ_SUPPLIERS               PZS
	  ,AP_PAYMENT_SCHEDULES_ALL    APSA
	  ,AP_CHECKS_ALL               APCA
	  -- ,AP_INVOICE_PAYMENTS_ALL     AIPA
	  -- ,CHECKDATE                   CD
	  -- ,PREPAY                      PPY
	  
WHERE 1=1
      AND AIA.INVOICE_ID = AII.INVOICE_ID(+)
	  AND AIA.VENDOR_ID =PZS.VENDOR_ID(+)
	  AND AIA.INVOICE_ID =APSA.INVOICE_ID
	  -- AND AIA.INVOICE_ID = AIPA.INVOICE_ID(+)
	  -- AND AIPA.CHECK_ID = APCA.CHECK_ID(+)
	  -- AND AIA.INVOICE_ID = CD.INVOICE_ID(+)
	  AND AIA.LAST_UPDATE_DATE <= :P_lastrunDate
	  -- AND AIA.INVOICE_ID = PPY.INVOICE_ID(+)
	  AND AIA.invoice_num = 'CT-Invc2311-2'