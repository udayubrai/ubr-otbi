-- ============================================================
-- REPORT  : Shipments Receiving (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 898.sql (last saved 2025-07-28)
-- FAMILY  : F311 (master)
-- TAGS    : shipments, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  rsl.po_header_id
  , rsl.po_line_id
  , rsl.po_line_location_id
  , Sum(rsl.quantity_delivered) delivered_qty
From
  rcv_transactions rt
  , rcv_shipment_lines rsl
  , rcv_shipment_headers rsh
Where
  1                        =1
AND rt.transaction_type    = 'RECEIVE'
AND rsh.shipment_header_id = rsl.shipment_header_id
AND rt.shipment_header_id  =rsl.shipment_header_id
AND rt.shipment_line_id    =rsl.shipment_line_id
and rsl.po_header_id       =300000048614241
and rsl.po_line_id         =300000048614245
and rsl.po_line_location_id=300000048614246
Group by
  rsl.po_header_id
  , rsl.po_line_id
  , rsl.
  