-- ============================================================
-- REPORT  : Shipments Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, HR_LOCATIONS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, INV_UNITS_OF_MEASURE_VL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL
-- PARAMS  : :P_DORG, :P_FROM_DATE, :P_ITEM, :P_LINE_STATUS, :P_SORG, :P_TO_DATE, :P_TO_NUM
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 266.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
    SELECT
      /*+ MATERIALIZE FULL PARALLEL(35) */
      toh.header_id     toh_header_id
    , toh.header_number toh_header_number
    , toh.creation_date toh_creation_date
    , tol.Line_Number   tol_Line_Number
    , tol.line_id       tol_line_id
    , tol.currency_code tol_currency_code
    , REGEXP_REPLACE
      (tol.comments
      , '[^0-9A-Za-z ]+'
      , ' ')                                                              tol_comments
    , tol.need_by_date                                                    tol_need_by_date
    , tol.attribute_char1                                                 tol_attribute_char1
    , tol.attribute_date2                                                 tol_attribute_date2
    , tol.attribute_date1                                                 tol_attribute_date1
    , iuom.unit_of_measure                                                tol_qty_uom_code
    , tol.RECEIVED_QTY                                                    tol_RECEIVED_QTY
    , tol.REQUESTED_QTY                                                   tol_REQUESTED_QTY
    , tol.SHIPPED_QTY                                                     tol_SHIPPED_QTY
    , tol.DELIVERED_QTY                                                   tol_DELIVERED_QTY
    , tol.source_organization_id                                          tol_source_organization_id
    , tol.destination_organization_id                                     tol_destination_organization_id
    , tol.status_lookup                                                   tol_status_lookup
    , tol.inventory_item_id                                               tol_inventory_item_id
    , tol.supply_order_reference_number                                   tol_supply_request_reference
    , tol.scheduled_ship_date                                             tol_scheduled_ship_date
    , item_src.item_number                                                item_src_item_number
    , item_src.inventory_item_id                                          item_src_inventory_item_id
    , item_src.organization_id                                            item_src_organization_id
    , item_src.description                                                item_src_description
    , item_src.planner_code                                               item_src_planner_code
    , item_src.planning_make_buy_code                                     item_src_planning_make_buy_code
    , item_src.minimum_order_quantity                                     item_src_minimum_order_quantity
    ,(inv_transaction_inquiry_pub.get_to_header_status(toh.Header_id))    to_status
    ,(inv_transaction_inquiry_pub.get_to_fulfillment_status(tol.Line_id)) fulfillment_status
    ,(inv_transaction_inquiry_pub.get_to_line_total_price(tol.Line_id))   TOTAL_TRANSFER_PRICE
    , toh.attribute_char1                                                 container_number  -- SxD
    , toh.attribute_char2                                                 port_of_shipment  -- SxD
    , toh.attribute_char3                                                 port_of_arrival   -- SxD
    , toh.attribute_char4                                                 freight_forwarder -- SxD
    , toh.attribute_char5                                                 Booking_Number
    , toh.attribute_char6                                                 Rate_Shipment_Type
    , toh.attribute_char7                                                 Container_Size
    , toh.attribute_char8                                                 Vessel_n_Voyage_Information
    , tol.attribute_char1                                                 po_number         -- SxD
    , tol.attribute_char2                                                 po_line_number    -- SxD
    , tol.attribute_char3                                                 po_schedule_number-- SxD
      -- , tol.attribute_char13                                                Ocean_Carrier-- SxD
    , (
        select
          pll.attribute13
        from
          po_line_locations_all pll
        , po_headers_all        pha
        , po_lines_all          pla
        where
          pha.po_header_id    = pla.po_header_id
          and pla.po_line_id  = pll.po_line_id
          and pha.segment1    = tol.attribute_char1
          and pla.line_num    = tol.attribute_char2
          and pll.shipment_num=tol.attribute_char3
        FETCH FIRST 1 rows only
      )
      Ocean_Carrier
    ,(tol.attribute_char1   ||
      '.'                   ||
        tol.attribute_char2 ||
      '.'                   ||
        tol.attribute_char3) Unique_ID
    , tol.attribute_char4    supplier_name -- SxD
    , tol.attribute_char5    supplier_site -- SxD
    , tol.attribute_char6    PDC           -- SxD
    , hrl.location_name      destination_location
      --, toh.attribute_char1                                           toh_attribute_char1
      --, toh.attribute_char2                                           toh_attribute_char2
      --, REGEXP_REPLACE (toh.attribute_char3 , '[^0-9A-Za-z ]+' , ' ') spl_inst
    FROM
      inv_transfer_order_headers toh
    , inv_transfer_order_lines   tol
    , egp_system_items_vl        item_src
    , hr_locations               hrl
    , inv_units_of_measure_vl    iuom
    WHERE
      1                               =1
      AND tol.header_id               = toh.header_id
      AND tol.inventory_item_id       = item_src.inventory_item_id
      AND tol.source_organization_id  = item_src.organization_id
      AND tol.destination_location_id = hrl.location_id(+)
      AND tol.qty_uom_code            = iuom.uom_code(+)
	  and tol.attribute_char1 = 'JY-1466-T'
      AND
      (
        :P_TO_NUM IS NULL
        OR
        (
          UPPER(toh.header_number) LIKE UPPER('%' ||
            :P_TO_NUM                             ||
          '%')
        )
      )
      AND UPPER(item_src.item_number) LIKE UPPER(:P_ITEM) ||
      '%'
      AND
      (
        (
          tol.status_lookup
        )
        IN (:P_LINE_STATUS)
        OR COALESCE (:P_LINE_STATUS,NULL) IS NULL
      )
      AND
      (
        (
          tol.source_organization_id
        )
        IN (:P_SORG)
        OR COALESCE (:P_SORG,NULL) IS NULL
      )
      AND
      (
        (
          tol.destination_organization_id
        )
        IN (:P_DORG)
        OR COALESCE (:P_DORG,NULL) IS NULL
      )
      AND
      (
        (
          TRUNC(toh.creation_date)
        )
        BETWEEN NVL(:P_FROM_DATE, TRUNC(toh.creation_date)) AND NVL(:P_TO_DATE, TRUNC(toh.creation_date))
      )
    