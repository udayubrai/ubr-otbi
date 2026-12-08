-- ============================================================
-- REPORT  : Receipts Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPT_HISTORY_ALL, AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_PARTIES, RA_BATCH_SOURCES_ALL, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL
-- PARAMS  : :P_BU_NAME, :P_TRANSACTION_SOURCE, :P_TRX_FROM_DATE, :P_TRX_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 645.sql (last saved 2026-11-25)
-- FAMILY  : F235 (master)
-- TAGS    : receipts, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===================================================================================================*
|                   			Projects Conversion Transactions for Receipts Phase2                        			 		 |
|--------------------------------------------------------------------------------------------------- |
|                           		MODIFICATION LOG                                         		 |
|--------------------------------------------------------------------------------------------------- |
|   Date         		|   Author          |   Description                    						 |
|--------------------- |------------------ |-------------------------------------------------------- |
| 24 Mar 2026    		| Uday Bhasker      | Creation of the report as per the initial discussion	 |
*===================================================================================================*
*/
WITH Amount_Details AS
     (
              SELECT
                       SUM(RCTLD.ACCTD_AMOUNT) Accounted_Amount
                     , SUM(RCTLD.AMOUNT)       Entered_Amount
                     , RCTLD.CUSTOMER_TRX_ID
              FROM     RA_CUST_TRX_LINE_GL_DIST_ALL RCTLD
              WHERE    1                  =1
              AND      RCTLD.ACCOUNT_CLASS='REC'
              GROUP BY RCTLD.CUSTOMER_TRX_ID )
   , Receipt_Amount AS
     (
              SELECT
                       SUM(ACRH.AMOUNT)       Entered_Receipt_Amount
                     , SUM(ACRH.ACCTD_AMOUNT) Accounted_Receipt_Amount
                     , ACRH.CASH_RECEIPT_ID
              FROM     AR_CASH_RECEIPT_HISTORY_ALL ACRH
              WHERE    1=1
              GROUP BY ACRH.CASH_RECEIPT_ID )
SELECT
         FUB.BU_NAME                        AS Business_Unit_Name
       , ACR.RECEIPT_NUMBER                 AS Receipt_Number
       , Batch.Name                         AS Transaction_Source
       , HP.Party_Name                      AS Bill_To_Customer_Name
       , B_Bill.ACCOUNT_NUMBER              AS Bill_To_Customer_Account_Number
       , RCT.TRX_NUMBER                     AS Transaction_Number
       , RCT.Trx_Date                       AS Transaction_Date
       , RCT.Invoice_Currency_Code          AS Document_Currency
       , NVL(AD.Entered_Amount,0)           AS Transaction_Entered_Amount
       , NVL(AD.Accounted_Amount,0)         AS Transaction_Accounted_Amount
       , NVL(Aps.Amount_Due_Remaining,0)    AS Accounted_Amount_Due_Remaining
       , NVL(Aps.Amount_Applied,0)          AS Applied_Entered_Amount
       , NVL(RA.Accounted_Receipt_Amount,0) AS Receipt_Accounted_Amount
       , NVL(RA.Entered_Receipt_Amount,0)   AS Receipt_Entered_Amount
       , RcttA.Name                         AS Transaction_Type
       , NVL(APS.AMOUNT_DUE_ORIGINAL,0)     AS AMOUNT_DUE_ORIGINAL
	   ,  (
              select
                     NVL(sum (AMOUNT_APPLIED),0)
              from   ar_receivable_applications_all aaa
              where  aaa.STATUS          ='UNAPP'
              AND    aaa.cash_receipt_id = acr.cash_receipt_id) UNAPPLIED_AMOUNT
         ---
FROM     RA_CUSTOMER_TRX_ALL            RCT
       , AR_CASH_RECEIPTS_ALL           ACR
       , AR_PAYMENT_SCHEDULES_ALL       APS
       , Ar_Receivable_Applications_All ARA
       , HZ_CUST_ACCOUNTS               B_Bill
       , HZ_PARTIES                     HP
       , Ra_Cust_Trx_Types_All          RCTTA
       , Ra_Batch_Sources_All           Batch
       , FUN_ALL_BUSINESS_UNITS_V       FUB
       , Amount_Details                 AD
       , Receipt_Amount                 RA
WHERE    1                        = 1
AND      ARA.CASH_RECEIPT_ID      = ACR.CASH_RECEIPT_ID(+)
AND      RCT.BILL_TO_CUSTOMER_ID  = B_BILL.CUST_ACCOUNT_ID
AND      RCT.CUSTOMER_TRX_ID      = APS.CUSTOMER_TRX_ID
AND      RCT.CUSTOMER_TRX_ID      = ARA.APPLIED_CUSTOMER_TRX_ID(+)
AND      HP.PARTY_ID              = B_Bill.PARTY_ID
AND      APS.CUST_TRX_TYPE_SEQ_ID = RCTTA.CUST_TRX_TYPE_SEQ_ID
AND      RCT.Batch_Source_Seq_Id  = Batch.Batch_Source_Seq_Id
AND      FUB.BU_ID                = RCT.ORG_ID
AND      RCT.CUSTOMER_TRX_ID      = AD.CUSTOMER_TRX_ID
AND      ACR.CASH_RECEIPT_ID      = RA.CASH_RECEIPT_ID(+)
AND      Batch.Name               = 'CONTRACT INVOICES'
         -- AND      FUB.BU_NAME IN ('CA Parking Solutions'
         -- , 'US Parking Solutions')
AND      (
           (
             FUB.bu_name ) IN (:P_bu_name)
           OR COALESCE (:P_bu_name,NULL) IS NULL )
AND      (
           (
             Batch.Name ) IN (:P_Transaction_Source)
           OR COALESCE (:P_Transaction_Source,NULL) IS NULL )
			AND (
    (
      trunc(RCT.Trx_Date)) BETWEEN nvl(:P_TRX_FROM_DATE, trunc(RCT.Trx_Date)) AND nvl(:P_TRX_TO_DATE, trunc(RCT.Trx_Date))
    OR RCT.Trx_Date IS NULL )

         -- AND      RCT.TRX_NUMBER              = '3000145'
order by rct.trx_number