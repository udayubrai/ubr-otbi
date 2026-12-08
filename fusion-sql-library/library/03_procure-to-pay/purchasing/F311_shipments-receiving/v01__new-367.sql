-- ============================================================
-- REPORT  : Shipments Receiving (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 367.sql (last saved 2025-07-28)
-- FAMILY  : F311 (variant)
-- TAGS    : shipments, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  /*+ MATERIALIZE FULL PARALLEL(35) */
  rsh.RECEIPT_NUM           RECEIPT_NUM
, rsh.shipment_num          shipment_num
, rsh.EXPECTED_RECEIPT_DATE EXPECTED_RECEIPT_DATE
, rsh.PACKING_SLIP
, rt.TRANSACTION_DATE
, rt.PO_HEADER_ID
, rt.PO_LINE_ID
, rt.PO_LINE_LOCATION_ID
FROM
  RCV_SHIPMENT_HEADERS rsh
, RCV_SHIPMENT_LINES   rsl
, RCV_TRANSACTIONS     rt
WHERE
  1                          = 1
  AND rsh.SHIPMENT_HEADER_ID = rsl.SHIPMENT_HEADER_ID
  AND rsl.SHIPMENT_HEADER_ID = rt.SHIPMENT_HEADER_ID(+)
  AND rsl.SHIPMENT_LINE_ID   = rt.SHIPMENT_LINE_ID(+)
  AND rt.TRANSACTION_TYPE    = 'RECEIVE'