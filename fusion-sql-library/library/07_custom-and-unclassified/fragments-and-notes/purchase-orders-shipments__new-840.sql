-- ============================================================
-- REPORT  : Purchase Orders Shipments (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 840.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  cto.trade_operation_number
, cto.name
, ctoc.charge_line_number
, csph.po_number
, cspl.line_number
, csps.shipment_number
, NULL        AS new_qty
, NULL        AS new_price
, csps.amount AS new_amount
, 'SERVICES'  AS purchase_basis
, csps.event_date
FROM
  cml_trade_operations        cto
, cml_trade_operation_charges ctoc
, cml_trop_charge_estimates   ctce
, cml_service_po_schedules_v  csps
, cml_service_po_lines_v      cspl
, cml_service_po_headers_v    csph
WHERE
  cto.trade_operation_id             = ctoc.trade_operation_id
  AND ctoc.trade_operation_charge_id = ctce.trade_operation_charge_id (+)
  AND nvl(ctce.active_flag, 'Y')     = 'Y'
  AND ctoc.line_status_code         <> 'CANCELED'
  AND ctoc.cmr_po_line_location_id   = csps.cmr_po_line_location_id
  AND ctoc.event_date               <> csps.event_date
  AND
  (
    ctce.entered_amount        <> csps.amount
    OR ctce.nonrecoverable_tax <> csps.nonrecoverable_tax
    OR csph.currency_code      <> ctce.currency_code
  )
  AND nvl(ctoc.reject_event_date, to_timestamp('31-12-4712 12.29.35', 'DD-MM-RR HH.MI.SS.FF AM')) <> csps.event_date
  AND csps.po_line_id                                                                              = cspl.po_line_id
  AND cspl.po_header_id                                                                            = csph.po_header_id
UNION
SELECT DISTINCT
  cto.trade_operation_number
, cto.name
, ctoc.charge_line_number
, cmps.po_number
, cmps.line_number
, cmps.shipment_number
, cmps.qty_in_primary_uom              AS new_qty
, cmps.price                           AS new_price
, cmps.qty_in_primary_uom * cmps.price AS new_amount
, 'GOODS'                              AS purchase_basis
, cmps.event_date
FROM
  cml_trade_operations         cto
, cml_trop_charge_po_schedules ctcps
, cml_trade_operation_charges  ctoc
, cml_poschedules_v            cmps
WHERE
  cto.trade_operation_id              = ctoc.trade_operation_id
  AND ctcps.trade_operation_charge_id = ctoc.trade_operation_charge_id
  AND ctoc.line_status_code          <> 'CANCELED'
  AND ctcps.cmr_po_line_location_id   = cmps.cmr_po_line_location_id
  AND ctcps.deleted_flag        IS NULL
  AND ctcps.event_date               <> cmps.event_date
  AND
  (
    ctcps.po_qty_in_primary_uom  <> cmps.qty_in_primary_uom
    OR ctcps.price               <> cmps.price
    OR ctcps.po_primary_uom_code <> cmps.uom_code
    OR ctcps.currency_code       <> cmps.currency_code
  )
  AND nvl(ctcps.reject_event_date, to_timestamp('31-12-4712 12.29.35', 'DD-MM-RR HH.MI.SS.FF AM')) <> cmps.event_date
;