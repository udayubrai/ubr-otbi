-- ============================================================
-- REPORT  : Payments Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_SUPPLIER_SITES_ALL, AP_SUPPLIERS, MTL_SYSTEM_ITEMS_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 388.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  AIA.*
FROM
  AP_SUPPLIERS APSUP
  ,AP_SUPPLIER_SITES_ALL ASSA
  ,MTL_SYSTEM_ITEMS_B MSI
  ,(
    SELECT
      *
    FROM
      AP_INVOICE_DISTRIBUTIONS_ALL
    WHERE
      LINE_TYPE_LOOKUP_CODE IN('ITEM'
                               ,'ACCRUAL')) AID
                               ,AP_INVOICES_ALL AIA
                               ,AP_INVOICE_PAYMENTS_ALL AIP
                               ,AP_PAYMENT_SCHEDULES_ALL APS
                               ,AP_CHECKS_ALL ACA
WHERE
  AID.INVENTORY_ITEM_ID=MSI.INVENTORY_ITEM_ID
AND AIA.VENDOR_ID      =APSUP.VENDOR_ID
AND AIA.VENDOR_SITE_ID =ASSA.VENDOR_SITE_ID
AND AID.INVOICE_ID     =AIA.INVOICE_ID
AND AID.INVOICE_ID     =AIP.INVOICE_ID( +)
AND AIP.INVOICE_ID     =APS.INVOICE_ID( +)
AND AIP.PAYMENT_NUM    =APS.PAYMENT_NUM(+)
AND AIP.CHECK_ID       =ACA.CHECK_ID(   +)