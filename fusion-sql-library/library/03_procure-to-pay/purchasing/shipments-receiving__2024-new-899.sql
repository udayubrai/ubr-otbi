-- ============================================================
-- REPORT  : Shipments Receiving (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 899.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  rsl.po_header_id
  , rsl.po_line_id
  , rsl.po_line_location_id
  -- , Sum(rsl.quantity_delivered) delivered_qty
  , rsl.quantity_delivered
  -- , LEAD(rsl.quantity_delivered, 1, 0) OVER (ORDER BY rsl.po_line_location_id) AS next_qty
  , sum(rsl.quantity_delivered) OVER (PARTITION by rsl.po_line_location_id order BY rsl.po_line_location_id )- ( sum(rsl.quantity_delivered) OVER ( order BY rsl.shipment_line_id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) ) final
  , ( sum(rsl.quantity_delivered) OVER ( order BY rsl.shipment_line_id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) ) individual
  , sum(rsl.quantity_delivered) OVER (PARTITION by rsl.po_line_location_id order BY rsl.po_line_location_id ) overall_sum
From
  -- rcv_transactions rt
  rcv_shipment_lines rsl
  , rcv_shipment_headers rsh
Where
  1 =1
  -- AND rt.transaction_type    = 'RECEIVE'
AND rsh.shipment_header_id = rsl.shipment_header_id
  -- AND rt.shipment_header_id  =rsl.shipment_header_id
  -- AND rt.shipment_line_id    =rsl.shipment_line_id
  -- and rsl.po_header_id =300000048614241
  -- and rsl.po_line_id         =300000048614245
and rsl.po_line_location_id=300000048614246
  -- Group by
  -- rsl.po_header_id
  -- , rsl.po_line_id
  -- , rsl.po_line_location_id