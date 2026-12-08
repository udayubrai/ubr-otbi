-- ============================================================
-- REPORT  : Purchase Orders Shipments (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 881.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT 
NULL AS ASNORIGINTYPEID
, NULL AS CANCELED
, NULL AS DESTINATIONFACILITYID
, NULL AS ESTIMATEDDELIVERYDATE
, NULL AS ORIGINFACILITYID
, NULL AS RRNID
, NULL AS SHIPPEDDATE
, NULL AS BATCHNUMBER
, NULL AS CANCELED_ASN_LINE
, NULL AS COUNTRYOFORIGIN
, NULL AS ITEMID
, NULL AS PURCHASEORDERID
, NULL AS PURCHASEORDERLINEID
, NULL AS QUANTITYUOMID
, NULL AS SHIPPEDQUANTITY
, NULL AS VENDOR_ID
, NULL AS VENDOR_SITE_ID
, NULL AS MEDGSHIPMENTNUMBER
, NULL AS MEDGSHIPMENTLINENUMBER
FROM PO_HEADERS_ALL

