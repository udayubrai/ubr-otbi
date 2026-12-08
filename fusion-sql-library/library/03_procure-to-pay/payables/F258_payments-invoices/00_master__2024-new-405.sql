-- ============================================================
-- REPORT  : Payments Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_PAYMENT_SCHEDULES_ALL, FUN_ALL_BUSINESS_UNITS_V, HZ_PARTIES, IBY_PAYMENTS_ALL, POZ_SUPPLIERS_V
-- PARAMS  : :P_BUSINESS_UNIT, :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 405.sql (last saved 2025-07-28)
-- FAMILY  : F258 (master)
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
  BUSINESS_UNIT
  ,SUPPLIER_NUMBER
  ,SUPPLIER_NAME
  ,COUNT(c_INVOICE_NUMBER)c_INVOICE_NUMBER
  ,SUM(INVOICE_AMOUNT)INVOICE_AMOUNT
  ,SUM(PAYMENT_AMOUNT)PAYMENT_AMOUNT
  ,SUM(sum_days)sum_days
  ,ROUND((SUM(sum_days)/COUNT(c_INVOICE_NUMBER)),2)AVG_DAYS
FROM
  (
    SELECT
      bu.bu_name BUSINESS_UNIT
      , AIPA.AMOUNT PAYMENT_AMOUNT
      ,(AIA.INVOICE_NUM) c_INVOICE_NUMBER
      ,(AIA.INVOICE_AMOUNT) INVOICE_AMOUNT
      ,TO_CHAR(IPA.PAYMENT_DATE,'DD-MON-YYYY') PAYMENT_DATE
      ,TO_CHAR(aia.invoice_date, 'DD-Mon-YYYY', 'nls_date_language=english') invoice_date
      ,NVL(POZV.VENDOR_NAME, HP.PARTY_NAME) SUPPLIER_NAME
      ,POZV.SEGMENT1 SUPPLIER_NUMBER
      ,(TO_CHAR(IPA.PAYMENT_DATE,'DD','nls_date_language=english') -TO_CHAR(aia.invoice_date, 'DD', 'nls_date_language=english'))sum_days
      -- ,((sum(TO_CHAR(IPA.PAYMENT_DATE,'DD')-TO_CHAR(aia.invoice_date, 'DD','nls_date_language=english'))) / (count(AIA.INVOICE_NUM))) AVG_DAYS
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
      AND NVL(:P_TO_DATE, TRUNC(IPA.PAYMENT_DATE)) ) )
GROUP BY
  BUSINESS_UNIT
  ,SUPPLIER_NUMBER
  ,SUPPLIER_NAME