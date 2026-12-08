-- ============================================================
-- REPORT  : Shipments Receipts (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, AP_TERMS_TL, EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES, GL_CODE_COMBINATIONS, HR_LOCATIONS_ALL, HZ_PARTIES, INV_ORG_PARAMETERS, INV_STATUS, INV_TRANSFER_ORDER_DISTRIBS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, PO_DETAILS, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINE_LOCATIONS_ARCHIVE_ALL, PO_LINE_NUM, PO_LINES_ALL, PO_NUMBER, PO_ORIG_LINE_LOCATIONS, PO_ORIG_LINE_LOCATIONS_ALL_V, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_BOOKING_NUMBER, :P_CONTAINER_NUMBER, :P_DOCUMENT_TYPE, :P_INVOICE_NUMBER, :P_LEGACY_CUSTOMER, :P_ORGANIZATION, :P_PO_CREATION_DATE_FROM, :P_PO_CREATION_DATE_TO, :P_PO_NUMBER, :P_RECEIPT_CREATION_DATE_FROM, :P_RECEIPT_CREATION_DATE_TO, :P_RECEIPT_NUMBER, :P_RECEIPT_STATUS, :P_SHIPMENT_NUMBER, :P_SUPPLIER, :P_TO_CREATION_DATE_FROM, :P_TO_CREATION_DATE_TO, :P_TO_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 527.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--  Change History
--  **********************************************************************
--  Date                        Author             Issue#/Ticket                      Change
--  12JUN22                     T. Ramesh          Initial Creation                   Initial Creation
--  07JUL22                     Sudhakar           UAT feedback                      Added shipment header creation date
--  08JUL22      T. Ramesh     UAT feedback        Added Receipt line number
-- **********************************************************************
--
-- Melissa and Doug specific Item EFF attributes
WITH receipt_details AS
  (
    SELECT
      rt.transaction_type
    , rt.transaction_date receipt_date
    , rt.currency_code
    , rt.po_unit_price       unit_price
    , rt.subinventory        sub_inventory
    , rt.invoice_status_code invoice_status
    , rt.quantity_billed     billed_qty
    , rt.amount_billed       billed_amount
    , rt.pricing_quantity
    , rsh.receipt_num receipt_number
    , rsl.line_num    receipt_line_num
      -- rsh.receipt_source_code       receiptsource_code,
     , flv3.meaning    receiptsource_code
    , rsh.shipment_num shipment_number
    ,
       -- rsl.shipment_line_status_code receipt_status,
       flv2.meaning receipt_status
    ,
       --17Jun2022 requested actual_departure_dt column to add in the report--
      rsl.creation_date actual_departure_dt
    ,
       -- decode(rsl.source_document_code,'PO','Purchase order','TRANSFER ORDER','Transfer order')      document_type,
       rsl.source_document_code document_type
    ,
       --flv.meaning          document_type,
       rsl.quantity_shipped  shipped_qty
    , rsl.quantity_delivered delivered_qty
    , rsl.quantity_returned  returned_qty
    , rsl.quantity_received  net_received_qty
    , rsl.quantity_rejected  rejected_qty
    , rsl.uom_code
    , rsh.shipment_header_id shipment_header_id
    , rsh.creation_date      rsh_cr_date --  Added 07JUL22 / UAT feedback request / Sudhakar
    ,
       --17Jun2022 requested packing_slip_num column to add in the report--
      rsh.packing_slip          packing_slip_num
    , rt.transfer_order_line_id transfer_order_line_id
    , ( rt.quantity )           quantity
    , rt.vendor_id
    , rt.vendor_site_id
    , rsl.po_header_id
    , rsl.po_line_id
    , rsl.po_line_location_id
    , rsl.po_distribution_id
    , rsl.shipment_line_id
    FROM
      rcv_shipment_headers rsh
    , rcv_shipment_lines   rsl
    , rcv_transactions     rt
      -- ,fnd_lookup_values flv
    , fnd_lookup_values flv2
    , fnd_lookup_values flv3
    WHERE
      1                       = 1
      AND rt.transaction_type = 'RECEIVE'
      -- AND rsl.source_document_code IS NOT NULL
      AND rsh.shipment_header_id = rsl.shipment_header_id
      AND rsl.shipment_header_id = rt.shipment_header_id(+)
      AND rsl.shipment_line_id   = rt.shipment_line_id(+)
      -- AND rsl.source_document_code = flv.lookup_code(+)
      -- AND flv.lookup_type(+) ='RCV_SOURCE_DOCUMENT_TYPE'
      AND rsl.shipment_line_status_code = flv2.lookup_code(+)
      AND flv2.lookup_type(+)           ='RCV_SHIPMENT_LINE_STATUS'
      AND rsh.receipt_source_code       = flv3.lookup_code(+)
      AND flv3.lookup_type(+)           ='RCV_SHIPMENT_SOURCE_TYPE'
      AND
      (
        rsl.source_document_code IN ( :P_Document_Type )
        OR Coalesce(:P_Document_Type, NULL)IS NULL
      )
      AND
      (
        rsl.shipment_line_status_code IN ( :P_Receipt_Status )
        OR Coalesce(:P_Receipt_Status, NULL)IS NULL
      )
  )
, carton AS
  (
    SELECT -- Union for Finished Goods  item class
      e.inventory_item_id
    , e.organization_id
    , e.attribute_number1 sl_no
    , e.attribute_char1   GTIN_No
    , e.attribute_char2   pack_type
    , e.attribute_char3   base_item
    , e.attribute_number4 quantity_CRT
    , e.category_code
    FROM
      EGO_ITEM_EFF_B     e
    , inv_org_parameters iop
    WHERE
      1                      =1
      AND e.organization_id  = iop.organization_id
      and iop.organization_id=iop.master_organization_id
      AND e.category_code    = 'MD_Finished_Goods'
      AND UPPER(e.context_code) IN ( 'MD_GTIN_DIMENSIONS')
      AND implementation_date IS NOT NULL
      -- AND organization_id               = :p_morg
      AND acd_type = 'PROD'
      AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
    UNION
    SELECT -- Union for other than Finished Goods  item class
      e.inventory_item_id
    , e.organization_id
    , e.attribute_number1 sl_no
    , TO_CHAR(NULL)       GTIN_No
    , e.attribute_char1   pack_type
    , TO_CHAR(NULL)       base_item
    , e.attribute_number2 quantity_CRT
    , e.category_code
    FROM
      EGO_ITEM_EFF_B     e
    , inv_org_parameters iop
    WHERE
      1                      =1
      AND e.organization_id  = iop.organization_id
      and iop.organization_id=iop.master_organization_id
      AND e.category_code   != 'MD_Finished_Goods'
      AND UPPER(e.context_code) IN ( 'MD_DIMENSIONS' )
      AND implementation_date IS NOT NULL
      -- AND organization_id               = :p_morg
      AND acd_type = 'PROD'
      AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
  )
, transfer_order_details AS
  (
    SELECT
      toh.header_id toh_header_id
    , tol.line_id
    , toh.header_number
    , tol.line_number
    , toh.creation_date                                                      to_creation_date
    , inv_transaction_inquiry_pub.Get_to_header_status(toh.header_id)        to_status
    , ( inv_transaction_inquiry_pub.Get_to_fulfillment_status(tol.line_id) ) fullfillment_status
    , toh.ordered_date
    , sorg.organization_code source_org
    , dorg.organization_code dest_org
    , hl.location_name       destination_loc
    , itm.item_number
    , itm.description           item_description
    , tol.need_by_date          need_by_date
    , tol.scheduled_ship_date   schedule_ship_date
    , tol.proposed_need_by_date promised_need_by_date
    , tol.requested_qty
    , tol.shipped_qty
    , tol.received_qty
    , tol.delivered_qty
    , tol.proposed_requested_qty promised_requested_qty
    , ( gcc.segment1 ||
      '.'            ||
        gcc.segment2 ||
      '.'            ||
        gcc.segment3 ||
      '.'            ||
        gcc.segment4 ||
      '.'            ||
        gcc.segment5 ||
      '.'            ||
        gcc.segment6 ||
      '.'            ||
        gcc.segment7 ) to_code_combination
    , tod.distribution_qty
    , tod.status
    , toh.attribute_char1 to_container_number
    , toh.attribute_char2 to_port_of_shipment
    , toh.attribute_char3 to_port_of_arrival
    , toh.attribute_char4 to_freight_forwarder
    , toh.attribute_char5 to_booking_num
    ,
       --17Jun2022 requested container_size column to add in the report--
      toh.attribute_char7 container_size
    , toh.attribute_char8 to_vessel_voyage_info
    , tol.attribute_char1 to_po_num
    , tol.attribute_char2 to_po_line_num
    , tol.attribute_char3 to_po_schedule_num
    ,
       --17Jun2022 requested to_order_unique_id column to add in the report--
      ( tol.attribute_char1 ||
      '.'                   ||
        tol.attribute_char2 ||
      '.'                   ||
        tol.attribute_char3 ) to_order_unique_id
    , itm.item_catalog_group_id
    , itm.master_org_id
    , itm.inventory_item_id
    FROM
      inv_transfer_order_headers  toh
    , inv_transfer_order_lines    tol
    , inv_transfer_order_distribs tod
    , egp_system_items_vl         itm
    , inv_org_parameters          sorg
    , inv_org_parameters          dorg
    , hr_locations_all            hl
    , gl_code_combinations        gcc
    WHERE
      1                                   = 1
      AND toh.header_id                   = tol.header_id
      AND tol.line_id                     = tod.line_id(+)
      AND tol.inventory_item_id           = itm.inventory_item_id
      AND tol.source_organization_id      = itm.organization_id
      AND tol.source_organization_id      = sorg.organization_id(+)
      AND tol.destination_organization_id = dorg.organization_id(+)
      AND tol.destination_location_id     = hl.location_id(+)
      AND tod.code_combination_id         = gcc.code_combination_id(+)
  )
, supplier_details AS
  (
    SELECT
      hp.party_name       supplier_name
    , ss.vendor_site_code supplier_site
    , s.vendor_id
    , ss.vendor_site_id
    , s.segment1 supplier_num
    FROM
      poz_suppliers            s
    , hz_parties               hp
    , poz_supplier_sites_all_m ss
    WHERE
      1                = 1
      AND s.party_id   = hp.party_id
      AND ss.vendor_id = s.vendor_id
  )
, PO_ORIG_LINE_LOCATIONS AS
  (
    select
      po_header_id
    , line_location_id
    , (
        select
          min(promised_date)
        from
          po_line_locations_archive_all pllaa
        where
          pllaa.entity_co_disposition = 'ACCEPTED'
          and pollv.line_location_id  = pllaa.line_location_id
          and pllaa.from_co_seq       =
          (
            select
              min(from_co_seq)
            from
              po_line_locations_archive_all plla
            where
              plla.line_location_id            = pllaa.line_location_id
              and plla.entity_co_disposition   = 'ACCEPTED'
              and plla.promised_date is not null
          )
      )
                          promised_date
    , pollv.promised_date xx_promised_date
    from
      po_orig_line_locations_all_v pollv
  )
, po_details AS
  (
    SELECT
      pl.item_description
    , ph.po_header_id
    , pl.po_line_id
    , pll.line_location_id
    ,
       -- pda.po_distribution_id,
       ph.ship_to_location_id
    , pll.ship_to_organization_id
    , pl.item_id
    , ph.vendor_id
    , ph.vendor_site_id
    , pll.quantity                                 ordered_qty
    , To_char(ph.segment1)                         po_number
    , To_char(pl.line_num)                         po_line_num
    , To_char(pll.shipment_num)                    shipment_line_num
    , ph.attribute6                                import_source
    , pl.attribute_date1                           planned_arrival_date
    , pll.attribute_date4                          actual_cargo_ready_date
    , pll.attribute1                               qap_status_flag
    , pll.attribute_date5                          qap_date
    , pll.attribute2                               freight_forwarder
    , pll.attribute3                               container_number
    , pll.attribute4                               port_of_arrival
    , pll.attribute5                               port_of_shipment
    , pll.attribute7                               booking_number
    , pll.attribute10                              vessel_voyage_info
    , pll.attribute13                              ocean_carrier
    , NVL(pll.attribute_date6, orig.promised_date) orig_committed_ship_date
	, pll.promised_date
    , pll.attribute14                              delay_reason
    , ph.attribute4
    , ph.creation_date
    , iop.organization_code
    ,
       --17Jun2022 requested rate_shipment_type column to add in the report--
      pll.attribute8 rate_shipment_type
    , ( To_char(ph.segment1) ||
      '.'                    ||
        To_char(pl.line_num) ||
      '.'                    ||
        To_char(pll.shipment_num) ) to_order_unique_id
      --28Jun2022-newly requested columns
    , ph.attribute5                                   Legacy_Customer_PO
    , ph.attribute_date1                              ship_window_start_dt
    , ph.attribute_date1                              ship_window_end_dt
    , ph.note_to_vendor                               note_to_supplier
    , pll.attribute6                                  pdc
    , NVL(pll.attribute_date6-7,ORIG.PROMISED_DATE-7) signed_actual_cargo_ready_date
    , orig.promised_date                              committed_ship_date
    FROM
      po_headers_all        ph
    , po_lines_all          pl
    , po_line_locations_all pll
    ,
       -- po_distributions_all pda,
       inv_org_parameters    iop
    , po_orig_line_locations orig
    WHERE
      1                   = 1
      AND ph.po_header_id = pl.po_header_id
      AND pl.po_line_id   = pll.po_line_id
      -- AND pll.line_location_id = pda.line_location_id
      AND pll.ship_to_organization_id = iop.organization_id
      AND pll.line_location_id        = orig.line_location_id(+)
  )
, invoice_details AS
  (
    SELECT
      inv.invoice_num
    , inv.invoice_date
    , inv.invoice_amount
    , terms.name                payment_terms
    , inv.invoice_currency_code invoice_currency
    , inv_line.line_number
    , inv_line.line_type_lookup_code                                                                                                    line_type
    , inv_line.amount                                                                                                                   line_amount
    , ap_invoices_pkg.get_approval_status ( inv.invoice_id ,inv.invoice_amount ,inv.payment_status_flag ,inv.invoice_type_lookup_code ) inv_status
    , inv_line.rcv_shipment_line_id
    , inv.invoice_id
    , inv.vendor_id
    , inv_line.po_line_id
    , inv_line.po_line_location_id
    , inv_line.po_header_id
    , inv.vendor_site_id
    FROM
      ap_invoices_all      inv
    , ap_invoice_lines_all inv_line
    , ap_terms_tl          terms
    WHERE
      1                                  = 1
      AND inv.invoice_id                 = inv_line.invoice_id
      AND inv.terms_id                   = terms.term_id
      AND terms.LANGUAGE                 = 'US'
      AND inv_line.line_type_lookup_code = 'ITEM'
  )
SELECT
  receipt_status
, receipt_date
,
   --to_char(receipt_date, 'DD-MON-YYYY','NLS_DATE_LANGUAGE=AMERICAN') receipt_date    ,
   currency_code
, unit_price
, receiving_warehouse
, sub_inventory
, billed_qty
, billed_amount
, pricing_quantity
, receipt_number
, receiptsource_code
, shipment_number
, supplier_name
, supplier_num
, supplier_site
, item
, item_description
, document_type
, shipped_qty
, delivered_qty
, ordered_qty
, returned_qty
, net_received_qty
, rejected_qty
, uom_code
, po_number
, po_line_num
, shipment_line_num
, import_source
, planned_arrival_date
, actual_cargo_ready_date
,
   -- to_char(planned_arrival_date, 'DD-MON-YYYY','NLS_DATE_LANGUAGE=AMERICAN') planned_arrival_date,
   -- to_char(actual_cargo_ready_date, 'DD-MON-YYYY','NLS_DATE_LANGUAGE=AMERICAN') actual_cargo_ready_date,
   qap_status_flag
,
   -- to_char(qap_date, 'DD-MON-YYYY','NLS_DATE_LANGUAGE=AMERICAN')qap_date,
   qap_date
, freight_forwarder
, container_number
, port_of_arrival
, port_of_shipment
, booking_number
, vessel_voyage_info
, ocean_carrier
, orig_committed_ship_date
,
   -- to_char(orig_committed_ship_date, 'DD-MON-YYYY','NLS_DATE_LANGUAGE=AMERICAN')orig_committed_ship_date,
   delay_reason
, decode(invoice_status
         , 'INVOICED','Y'
         ,'N') invoice_status
, invoice_num
, invoice_date
,
   -- to_char(invoice_date, 'DD-MON-YYYY','NLS_DATE_LANGUAGE=AMERICAN')invoice_date,
   invoice_amount
, payment_terms
, invoice_currency
, inv_line_num
, inv_line_amt
,
   --Transfer Order--
  transfer_order_num
, to_creation_date
,
   -- to_char(to_creation_date, 'DD-MON-YYYY','NLS_DATE_LANGUAGE=AMERICAN') to_creation_date,
   to_status
, fullfillment_status
, ordered_date
,
   -- to_char(ordered_date, 'DD-MON-YYYY','NLS_DATE_LANGUAGE=AMERICAN') ordered_date,
   source_org
, dest_org
, destination_loc
, need_by_date
, schedule_ship_date
, promised_need_by_date
,
   -- to_char(need_by_date, 'DD-MON-YYYY','NLS_DATE_LANGUAGE=AMERICAN') need_by_date,
   -- to_char(schedule_ship_date, 'DD-MON-YYYY','NLS_DATE_LANGUAGE=AMERICAN') schedule_ship_date,
   -- to_char(promised_need_by_date, 'DD-MON-YYYY','NLS_DATE_LANGUAGE=AMERICAN') promised_need_by_date,
   requested_qty
, received_qty
, promised_requested_qty
, to_code_combination
, distribution_qty
, dist_status
, packing_slip_num
, legacy_customer
, to_order_unique_id
, rate_shipment_type
, container_size
, actual_departure_dt
, legacy_customer_po
, ship_window_start_dt
, ship_window_end_dt
, note_to_supplier
, total_carton
, decode(inv_status
         ,'APPROVED','Approved'
         ,'CANCELLED','Cancelled'
         ,'NEEDS REAPPROVAL','Needs Approval'
         ,'NEVER APPROVED','Never Approved') inv_status
, pdc
, signed_actual_cargo_ready_date
, committed_ship_date
, rsh_cr_date
, round(( cast (rsh_cr_date as date) - cast (receipt_date as date)),2) lag_days
, receipt_line_num
FROM
  (
    SELECT
      rec.receipt_status
    , rec.receipt_date
    , rec.currency_code
    , rec.unit_price
    , po.organization_code receiving_warehouse
    , rec.sub_inventory
    , rec.billed_qty
    , rec.billed_amount
    , rec.pricing_quantity
    , rec.receipt_number
    , rec.receiptsource_code
    , rec.shipment_number
    , vend.supplier_name
    , vend.supplier_num
    , vend.supplier_site
    , itm.item_number item
    , po.item_description
    , rec.document_type
    , rec.shipped_qty
    , rec.delivered_qty
    , po.ordered_qty
    , rec.returned_qty
    , rec.net_received_qty
    , rec.rejected_qty
    , rec.uom_code
    , po.po_number
    , po.po_line_num
    , po.shipment_line_num
    , po.import_source
    , po.planned_arrival_date
    , po.actual_cargo_ready_date
    , po.qap_status_flag
    , po.qap_date
    , po.freight_forwarder
    , po.container_number
    , po.port_of_arrival
    , po.port_of_shipment
    , po.booking_number
    , po.vessel_voyage_info
    , po.ocean_carrier
    , po.orig_committed_ship_date
    , po.delay_reason
    , rec.invoice_status
    , inv.invoice_num
    , inv.invoice_date
    , inv.invoice_amount
    , inv.payment_terms
    , inv.invoice_currency
    , inv.line_number inv_line_num
    , inv.line_amount inv_line_amt
    ,
       -- --Transfer Order--
      NULL transfer_order_num
    , NULL to_creation_date
    , NULL to_status
    , NULL fullfillment_status
    , NULL ordered_date
    , NULL source_org
    , NULL dest_org
    , NULL destination_loc
    , NULL need_by_date
    , NULL schedule_ship_date
    , NULL promised_need_by_date
    , NULL requested_qty
    , NULL received_qty
    , NULL promised_requested_qty
    , NULL to_code_combination
    , NULL distribution_qty
    , NULL dist_status
    , rec.packing_slip_num
    , po.attribute4 legacy_customer
    , po.to_order_unique_id
    , po.rate_shipment_type
    , NULL             container_size
    , po.creation_date po_creation_date
    , rec.actual_departure_dt
    , legacy_customer_po
    , ship_window_start_dt
    , ship_window_end_dt
    , note_to_supplier
    , crt.quantity_CRT total_carton
    , inv.inv_status
    , po.pdc
    , po.signed_actual_cargo_ready_date
    , po.committed_ship_date
    , rec.rsh_cr_date
    , rec.receipt_line_num
    FROM
      receipt_details     rec
    , po_details          po
    , hr_locations_all    hl
    , egp_system_items_vl itm
    , supplier_details    vend
    , invoice_details     inv
    , carton              crt
    , egp_item_classes_vl icv
    WHERE
      1                              = 1
      AND rec.po_line_location_id    = po.line_location_id (+)
      AND rec.po_line_id             = po.po_line_id (+)
      AND rec.po_header_id           = po.po_header_id (+)
      AND po.ship_to_location_id     = hl.location_id (+)
      AND po.item_id                 = itm.inventory_item_id(+)
      AND po.ship_to_organization_id = itm.organization_id (+)
      AND po.vendor_id               = vend.vendor_id (+)
      AND po.vendor_site_id          = vend.vendor_site_id (+)
      AND po.line_location_id        = inv.po_line_location_id (+)
      AND rec.shipment_line_id       = inv.rcv_shipment_line_id (+)
      AND rec.document_type          = 'PO'
      AND itm.inventory_item_id      = crt.inventory_item_id(+)
      AND itm.master_org_id          = crt.organization_id (+)
      AND icv.item_class_code        = crt.category_code (+)
      AND icv.item_class_id(+)       = itm.item_catalog_group_id
      AND crt.pack_type(+)           = 'Case'
    -- AND rec.receipt_number = '29'
    -- AND rec.packing_slip_num = 'ZZ-10734'
    -- AND po.po_number='ZZ-3326-T'
    UNION ALL
    SELECT
      rec.receipt_status
    , rec.receipt_date
    , rec.currency_code
    , rec.unit_price
    , tod.dest_org receiving_warehouse
    , rec.sub_inventory
    , rec.billed_qty
    , rec.billed_amount
    , rec.pricing_quantity
    , rec.receipt_number
    , rec.receiptsource_code
    , rec.shipment_number
    , NULL            supplier_name
    , NULL            supplier_num
    , NULL            supplier_site
    , tod.item_number item
    , tod.item_description
    , rec.document_type
    , tod.shipped_qty
    , tod.delivered_qty
    , NULL ordered_qty
    , rec.returned_qty
    , rec.net_received_qty
    , rec.rejected_qty
    , rec.uom_code
    , tod.to_po_num             po_number
    , tod.to_po_line_num        po_line_num
    , tod.to_po_schedule_num    shipment_line_num
    , NULL                      import_source
    , NULL                      planned_arrival_date
    , NULL                      actual_cargo_ready_date
    , NULL                      qap_status_flag
    , NULL                      qap_date
    , tod.to_freight_forwarder  freight_forwarder
    , tod.to_container_number   container_number
    , tod.to_port_of_arrival    port_of_arrival
    , tod.to_port_of_shipment   port_of_shipment
    , tod.to_booking_num        booking_number
    , tod.to_vessel_voyage_info vessel_voyage_info
    , NULL                      ocean_carrier
    , NULL                      orig_committed_ship_date
    , NULL                      delay_reason
    , rec.invoice_status
    , NULL invoice_num
    , NULL invoice_date
    , NULL invoice_amount
    , NULL payment_terms
    , NULL invoice_currency
    , NULL inv_line_num
    , NULL inv_line_amt
    ,
       -- --Transfer Order--
      tod.header_number    transfer_order_num
    , tod.to_creation_date to_creation_date
    , tod.to_status
    , tod.fullfillment_status
    , tod.ordered_date
    , tod.source_org
    , tod.dest_org
    , tod.destination_loc
    , tod.need_by_date
    , tod.schedule_ship_date
    , tod.promised_need_by_date
    , tod.requested_qty
    , tod.received_qty
    , tod.promised_requested_qty
    , tod.to_code_combination
    , tod.distribution_qty
    , tod.status                                         dist_status
    , Nvl(rec.packing_slip_num, wnd.packing_slip_number) packing_slip_num
    , NULL                                               legacy_customer
    , tod.to_order_unique_id
    , NULL rate_shipment_type
    , tod.container_size
    , NULL po_creation_date
    , rec.actual_departure_dt
    , NULL             Legacy_Customer_PO
    , NULL             ship_window_start_dt
    , NULL             ship_window_end_dt
    , NULL             note_to_supplier
    , crt.quantity_CRT total_carton
    , NULL             inv_status
    , NULL             pdc
    , NULL             signed_actual_cargo_ready_date
    , NULL             committed_ship_date
    , rec.rsh_cr_date
    , rec.receipt_line_num
    FROM
      receipt_details          rec
    , transfer_order_details   tod
    , wsh_delivery_details     wdd
    , wsh_delivery_assignments wda
    , wsh_new_deliveries       wnd
    , carton                   crt
    , egp_item_classes_vl      icv
    WHERE
      1                              = 1
      AND rec.document_type          = 'TRANSFER ORDER'
      AND rec.transfer_order_line_id = tod.line_id(+)
      AND tod.header_number          = wdd.sales_order_number (+)
      AND tod.line_number            = wdd.sales_order_line_number (+)
      AND wdd.delivery_detail_id     = wda.delivery_detail_id(+)
      AND wda.delivery_id            = wnd.delivery_id (+)
      AND wnd.delivery_name          = rec.shipment_number
      AND tod.inventory_item_id      = crt.inventory_item_id(+)
      AND tod.master_org_id          = crt.organization_id (+)
      AND icv.item_class_code        = crt.category_code (+)
      AND icv.item_class_id          = tod.item_catalog_group_id(+)
      AND crt.pack_type(+)           = 'Case'
      -- AND rec.receipt_number = '29'
      -- AND tod.to_po_num = 'ZZ-3326-T'
  )
WHERE
  1 = 1
  AND
  (
    :P_RECEIPT_NUMBER IS NULL
    OR
    (
      Upper(receipt_number) LIKE Upper('%' ||
        :P_RECEIPT_NUMBER                  ||
      '%')
    )
  )
  AND
  (
    :P_INVOICE_NUMBER IS NULL
    OR
    (
      Upper(invoice_num) LIKE Upper('%' ||
        :P_INVOICE_NUMBER               ||
      '%')
    )
  )
  AND
  (
    :P_SHIPMENT_NUMBER IS NULL
    OR
    (
      Upper(shipment_number) LIKE Upper('%' ||
        :P_SHIPMENT_NUMBER                  ||
      '%')
    )
  )
  AND
  (
    :P_TO_NUMBER IS NULL
    OR
    (
      Upper(transfer_order_num) LIKE Upper('%' ||
        :P_TO_NUMBER                           ||
      '%')
    )
  )
  AND
  (
    :P_PO_NUMBER IS NULL
    OR
    (
      Upper(po_number) LIKE Upper('%' ||
        :P_PO_Number                  ||
      '%')
    )
  )
  AND
  (
    supplier_name IN ( :p_supplier )
    OR Coalesce(:p_supplier, NULL)IS NULL
  )
  AND
  (
    :P_CONTAINER_NUMBER IS NULL
    OR
    (
      Upper(container_number) LIKE Upper('%' ||
        :P_CONTAINER_NUMBER                  ||
      '%')
    )
  )
  AND
  (
    :P_BOOKING_NUMBER IS NULL
    OR
    (
      Upper(booking_number) LIKE Upper('%' ||
        :P_BOOKING_NUMBER                  ||
      '%')
    )
  )
  AND
  (
    legacy_customer IN ( :P_Legacy_Customer )
    OR Coalesce(:P_Legacy_Customer, NULL)IS NULL
  )
  AND
  (
    (
      Trunc(ordered_date)
    )
    BETWEEN Nvl(:P_TO_Creation_Date_From, Trunc(ordered_date)) AND Nvl( :P_TO_Creation_Date_To, Trunc(ordered_date))
    OR
    (
      :P_TO_Creation_Date_From   IS NULL
      AND :P_TO_Creation_Date_To IS NULL
      AND ordered_date           IS NULL
    )
  )
  AND
  (
    (
      Trunc(receipt_date)
    )
    BETWEEN Nvl(:P_Receipt_Creation_Date_From, Trunc( receipt_date)) AND Nvl( :P_Receipt_Creation_Date_To, Trunc ( receipt_date))
    OR
    (
      :P_Receipt_Creation_Date_From   IS NULL
      AND :P_Receipt_Creation_Date_To IS NULL
      AND receipt_date                IS NULL
    )
  )
  AND
  (
    receiving_warehouse IN ( :P_Organization )
    OR Coalesce(:P_Organization, NULL)IS NULL
  )
  AND
  (
    (
      Trunc(po_creation_date)
    )
    BETWEEN Nvl(:P_PO_Creation_Date_From, Trunc(po_creation_date)) AND Nvl( :P_PO_Creation_Date_To, Trunc(po_creation_date))
    OR
    (
      :P_PO_Creation_Date_From   IS NULL
      AND :P_PO_Creation_Date_To IS NULL
      AND po_creation_date       IS NULL
    )
  )
ORDER BY
  receipt_number
, receipt_line_num
, receiving_warehouse