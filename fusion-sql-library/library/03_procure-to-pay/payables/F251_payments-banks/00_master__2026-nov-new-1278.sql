-- ============================================================
-- REPORT  : Payments Banks (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_PAYMENT_SCHEDULES_ALL, CE_BANK_ACCOUNTS, CE_PAYMENT_DOCUMENTS, FND_LOOKUP_VALUES, FUN_FIN_BUSINESS_UNITS_V, GL_PERIODS, IBY_PAY_INSTRUCTIONS_ALL, IBY_PAYMENTS_ALL, POZ_SUPPLIERS_V
-- PARAMS  : :P_AMOUNT_FROM, :P_AMOUNT_TO, :P_BANK_ACCOUNT_NAME, :P_BU_NAME, :P_PAYMENT_METHOD, :P_PERIOD_NAME, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1278.sql (last saved 2026-11-25)
-- FAMILY  : F251 (master)
-- TAGS    : payments, banks
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
******************************************************************************************
ReportName/DataModelName:Escrow Payments - NS Report/Escrow Payments - NS DM
DataSetName: Main
Purpose: This Report tracks all the Payments paid by the Disbursement Bank Accounts
******************************************************************************************
Change History:
******************************************************************************************
** Ver   Date            Author                Description
** --    --------        -------               -------------------------------------------
** 1     03/10/26        FAIS Accelerate        Initial Version 1.0
** 1     03/10/26        Anil                	Added Multiselect for Parameter
-- ***************************************************************************************
*/
SELECT
         FUN_FIN_BUSINESS_UNITS_V.BU_NAME AS BU_NAME
       , CE_PAYMENT_DOCUMENTS.PAYMENT_DOCUMENT_NAME AS PAYMENT_DOCUMENT_NAME
       , FLVPM.MEANING AS PAYMENT_METHOD
       , IBY_PAYMENTS_ALL.PAYMENT_DATE AS PAYMENT_DATE
       , AP_INVOICE_PAYMENTS_ALL.PERIOD_NAME AS PERIOD_NAME
       , FLVPT.MEANING AS TYPE
       , IBY_PAYMENTS_ALL.PAYEE_NAME AS PAYEE_NAME
       , AP_CHECKS_ALL.BANK_ACCOUNT_NAME AS BANK_ACCOUNT_NAME
       , AP_CHECKS_ALL.DESCRIPTION AS DESCRIPTION
       , AP_CHECKS_ALL.AMOUNT AS AMOUNT
	   , POZ_SUPPLIERS_V.SEGMENT1 AS SUPPLIER_NUMBER
	   , POZ_SUPPLIERS_V.VENDOR_NAME AS SUPPLIER_NAME
FROM     AP_CHECKS_ALL
       , AP_INVOICE_PAYMENTS_ALL
       , AP_INVOICES_ALL
       , AP_PAYMENT_SCHEDULES_ALL
       , IBY_PAYMENTS_ALL
       , IBY_PAY_INSTRUCTIONS_ALL
       , CE_PAYMENT_DOCUMENTS
       , CE_BANK_ACCOUNTS
       , FUN_FIN_BUSINESS_UNITS_V
       , POZ_SUPPLIERS_V
       , GL_PERIODS
       , FND_LOOKUP_VALUES FLVPT
       , FND_LOOKUP_VALUES FLVPM
WHERE    AP_INVOICE_PAYMENTS_ALL.CHECK_ID = AP_CHECKS_ALL.CHECK_ID (+)
AND      AP_INVOICES_ALL.INVOICE_ID = AP_INVOICE_PAYMENTS_ALL.INVOICE_ID (+)
AND      AP_PAYMENT_SCHEDULES_ALL.INVOICE_ID = AP_INVOICES_ALL.INVOICE_ID (+)
AND      IBY_PAYMENTS_ALL.PAYMENT_ID = AP_CHECKS_ALL.PAYMENT_ID (+)
AND      IBY_PAY_INSTRUCTIONS_ALL.PAYMENT_INSTRUCTION_ID = AP_CHECKS_ALL.PAYMENT_INSTRUCTION_ID (+)
AND      CE_PAYMENT_DOCUMENTS.PAYMENT_DOCUMENT_ID = AP_CHECKS_ALL.PAYMENT_DOCUMENT_ID (+)
AND      CE_BANK_ACCOUNTS.BANK_ACCOUNT_ID = CE_PAYMENT_DOCUMENTS.INTERNAL_BANK_ACCOUNT_ID (+)
AND      FUN_FIN_BUSINESS_UNITS_V.BU_ID = AP_INVOICES_ALL.ORG_ID (+)
AND      POZ_SUPPLIERS_V.VENDOR_ID = AP_CHECKS_ALL.VENDOR_ID (+)
AND      GL_PERIODS.PERIOD_NAME = AP_INVOICE_PAYMENTS_ALL.PERIOD_NAME (+)
AND      AP_CHECKS_ALL.PAYMENT_TYPE_FLAG = FLVPT.LOOKUP_CODE (+)
AND      FLVPT.LOOKUP_TYPE (+) = 'PAYMENT TYPE'
AND      FLVPT.ENABLED_FLAG (+) = 'Y'
AND      NVL(FLVPT.END_DATE_ACTIVE (+), SYSDATE + 1) > SYSDATE
AND      AP_PAYMENT_SCHEDULES_ALL.PAYMENT_METHOD_CODE = FLVPM.LOOKUP_CODE (+)
AND      FLVPM.LOOKUP_TYPE (+) = 'PAYMENT METHOD'
AND      FLVPM.ENABLED_FLAG (+) = 'Y'
AND      NVL(FLVPM.END_DATE_ACTIVE (+), SYSDATE + 1) > SYSDATE
AND      AP_CHECKS_ALL.STATUS_LOOKUP_CODE = 'NEGOTIABLE'
AND      AP_CHECKS_ALL.VOID_DATE IS NULL
AND      (
           FUN_FIN_BUSINESS_UNITS_V.BU_ID IN :P_BU_NAME
           OR :P_BU_NAME IS NULL)
AND      (
           POZ_SUPPLIERS_V.VENDOR_ID IN :P_SUPPLIER_NAME
           OR :P_SUPPLIER_NAME IS NULL)
AND      (
           POZ_SUPPLIERS_V.VENDOR_ID IN :P_SUPPLIER_NUMBER
           OR :P_SUPPLIER_NUMBER IS NULL)
AND      (
           AP_INVOICE_PAYMENTS_ALL.PERIOD_NAME IN :P_PERIOD_NAME
           OR :P_PERIOD_NAME IS NULL)
AND      (
           CE_BANK_ACCOUNTS.BANK_ACCOUNT_NAME IN :P_BANK_ACCOUNT_NAME
           OR :P_BANK_ACCOUNT_NAME IS NULL)
AND      (
           FLVPM.MEANING IN :P_PAYMENT_METHOD
           OR :P_PAYMENT_METHOD IS NULL)
AND      (
           AP_CHECKS_ALL.AMOUNT BETWEEN :P_AMOUNT_FROM AND :P_AMOUNT_TO
           OR (
             :P_AMOUNT_FROM IS NULL
             AND :P_AMOUNT_TO IS NULL))
ORDER BY IBY_PAYMENTS_ALL.PAYMENT_DATE