-- ============================================================
-- REPORT  : Payments Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_PAYMENT_SCHEDULES_ALL, FUN_ALL_BUSINESS_UNITS_V, HZ_PARTIES, IBY_PAYMENTS_ALL, POZ_SUPPLIERS_V
-- PARAMS  : :P_BUSINESS_UNIT, :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 403.sql (last saved 2025-07-28)
-- FAMILY  : F258 (variant)
-- TAGS    : payments, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/***************************************************************************
ReportName/DataModelName : AP Invoice Average Payments Report
Module : Account Payable
Purpose: AP Invoice Average Payments Report
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              		Description
** --   --------       -------           		-------------------------------
** 1   10 /12/23       Shivani Kurlapally            Initial Version 1.0
***************************************************************************/
SELECT
  bu.bu_name BUSINESS_UNIT
  ,(ACA.CHECK_NUMBER) PAYMENT_NUMBER
  ,ACA.PAYMENT_METHOD_CODE PAYMENT_METHOD
  ,AIPA.AMOUNT PAYMENT_AMOUNT
  ,AIA.INVOICE_NUM INVOICE_NUMBER
  ,AIA.INVOICE_AMOUNT INVOICE_AMOUNT
  ,AIA.AMOUNT_PAID INV_PAYMENT_AMOUNT
  ,IPA.PAYMENT_DATE PAYMENT_DATE
  ,aia.invoice_date invoice_date
  ,IPA.PAYMENT_DUE_DATE DUE_DATE
  ,NVL(POZV.VENDOR_NAME, HP.PARTY_NAME) SUPPLIER_NAME
  ,POZV.SEGMENT1 SUPPLIER_NUMBER
  ,POZV.VENDOR_TYPE_LOOKUP_CODE Supplier_Type
  ,apsa.AMOUNT_REMAINING remaining_amount
  ,(TO_CHAR(IPA.PAYMENT_DATE,'DD', 'nls_date_language=english') -TO_CHAR(aia.invoice_date, 'DD', 'nls_date_language=english'))sum_days
FROM
  AP_CHECKS_ALL ACA
  ,AP_INVOICE_PAYMENTS_ALL AIPA
  ,AP_INVOICES_ALL AIA
  ,fun_all_business_units_v bu
  ,IBY_PAYMENTS_ALL IPA
  ,HZ_PARTIES HP
  ,POZ_SUPPLIERS_V POZV
  ,AP_PAYMENT_SCHEDULES_ALL APSA
WHERE
  1                 =1
AND ACA.CHECK_ID    = AIPA.CHECK_ID
AND AIPA.INVOICE_ID = AIA.INVOICE_ID
and aia.org_id      = bu.bu_id
AND IPA.PAYMENT_ID  = ACA.PAYMENT_ID
AND HP.PARTY_ID     = AIA.PARTY_ID
AND AIA.VENDOR_ID   = POZV.VENDOR_ID( +)
AND APSA.INVOICE_ID = AIA.INVOICE_ID
AND (
    (
      bu.bu_name ) IN (:P_Business_Unit)
  OR COALESCE (:P_Business_Unit,NULL) IS NULL )
AND (
    (
      TRUNC(IPA.PAYMENT_DATE) ) BETWEEN NVL(:P_FROM_DATE, TRUNC(IPA.PAYMENT_DATE))
  AND NVL(:P_TO_DATE, TRUNC(IPA.PAYMENT_DATE)) )