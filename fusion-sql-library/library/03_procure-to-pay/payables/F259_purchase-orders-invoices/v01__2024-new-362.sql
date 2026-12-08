-- ============================================================
-- REPORT  : Invoices Purchase Orders (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, PO_HEADERS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 362.sql (last saved 2025-07-28)
-- FAMILY  : F259 (variant)
-- TAGS    : invoices, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
          aia.invoice_amount-sum(ap_prepay_utils_pkg.get_line_prepay_amt_remaining(aila.invoice_id, aila.line_number))prepay_amt_remaining
		 -- sum(( select sum(aila1.amount) 
		 -- from 
		 -- ap_invoice_lines_all aila1
		 -- where 1=1
		 -- and AiLA1.PREPAY_INVOICE_ID IS not NULL
		 -- and aila1.INVOICE_ID=aia.INVOICE_ID))prepay_amt_remaining
		  , aia.invoice_amount
          , aia.INVOICE_ID
		  , aia.INVOICE_TYPE_LOOKUP_CODE
		  , aia.invoice_num
        FROM
          AP_INVOICE_LINES_ALL aila
          , AP_INVOICES_ALL aia
          , PO_HEADERS_ALL po
        WHERE
          aila.INVOICE_ID    = aia.INVOICE_ID
        AND aia.PO_HEADER_ID = po.PO_HEADER_ID( +)
        and po.SEGMENT1      ='PO-AFIA-100204'
          -- and po.SEGMENT1                        ='PO-AFIA-100198'
        and AILA.LINE_TYPE_LOOKUP_CODE ='ITEM'
        group by
          aia.invoice_amount
          , aia.INVOICE_ID
, aia.INVOICE_TYPE_LOOKUP_CODE
, aia.invoice_num