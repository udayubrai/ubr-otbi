-- ============================================================
-- REPORT  : Purchase Orders Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, PO_HEADERS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 369.sql (last saved 2025-07-28)
-- FAMILY  : F259 (master)
-- TAGS    : purchase-orders, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  aia.*
FROM
  AP_INVOICE_LINES_ALL aila
  , AP_INVOICES_ALL aia
  , PO_HEADERS_ALL po
WHERE
  aila.INVOICE_ID    = aia.INVOICE_ID
AND aia.PO_HEADER_ID = po.PO_HEADER_ID( +)
and po.SEGMENT1      ='PO-AFIA-100204'
-- and LINE_TYPE_LOOKUP_CODE='ITEM'