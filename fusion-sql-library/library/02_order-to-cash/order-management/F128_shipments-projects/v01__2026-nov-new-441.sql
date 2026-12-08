-- ============================================================
-- REPORT  : Shipments Projects (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINE_DETAILS, DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, EGP_SYSTEM_ITEMS, INV_SERIAL_NUMBERS, INV_UNITS_OF_MEASURE_VL, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_SERIAL_NUMBERS
-- PARAMS  : :C_DEL_ORG_ID, :C_Q2_DELIVERY_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 441.sql (last saved 2026-11-25)
-- FAMILY  : F128 (variant)
-- TAGS    : shipments, projects
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         *
FROM     (
                  SELECT
                           WSH_PACKING_LIST_RPT.cf_item_numformula(NULL, det.inventory_item_id, :C_DEL_ORG_ID)               CS_ITEM_NUM
                         , WSH_PACKING_LIST_RPT.cf_item_descriptionformula(Null, det.inventory_item_id, det.organization_id) CS_Item_description
                         , WSH_PACKING_LIST_RPT.f_inv_projects_formula('PROJECT', det.project_id)                            CS_project_number
                         , det.cust_po_number                                                                                CS_po_number
                         , det.sales_order_number                                                                            CS_so_number
                         , det.sales_order_line_number                                                                       CS_so_line_number
                         , sum(nvl(det.requested_quantity,0))                                                                CS_req_qty
                         , sum(nvl(det.shipped_quantity,0) )                                                                 CS_ship_qty
                         , sum( nvl(det.requested_quantity,0)-nvl(det.shipped_quantity,0))                                   CS_back_qty
                         , piuom.unit_of_measure                                                                             CS_req_qty_uom
                         , det.delivery_detail_id                                                                            CS_src_line_id
                         , (
                                  SELECT
                                         LISTAGG(DISTINCT serials.serial_number, ', ') WITHIN GROUP( ORDER BY serials.serial_number ) serial_number
                                  FROM   (
                                                SELECT
                                                       msnt.fm_serial_number serial_number
                                                     , wdd.delivery_detail_id
                                                FROM   inv_serial_numbers_temp msnt
                                                     , wsh_delivery_details    wdd
                                                WHERE  wdd.transaction_temp_id = msnt.transaction_temp_id
                                                AND    wdd.transaction_temp_id IS NOT NULL
                                                AND    wdd.delivery_detail_id      = det.delivery_detail_id
                                                AND    wdd.source_document_type_id <> 30
                                                
                                                UNION ALL
                                                
                                                SELECT
                                                       wsn.fm_serial_number serial_number
                                                     , wsn.delivery_detail_id
                                                FROM   wsh_serial_numbers   wsn
                                                     , wsh_delivery_details wdd
                                                WHERE  wsn.delivery_detail_id      = det.delivery_detail_id
                                                AND    wdd.delivery_detail_id      = det.delivery_detail_id
                                                AND    wdd.source_document_type_id <> 30
                                                
                                                UNION ALL
                                                
                                                SELECT
                                                       isn.serial_number
                                                     , wdd.delivery_detail_id
                                                FROM   inv_serial_numbers   isn
                                                     , wsh_delivery_details wdd
                                                WHERE  wdd.transaction_temp_id IS NOT NULL
                                                AND    wdd.transaction_temp_id     = isn.group_mark_id
                                                AND    wdd.delivery_detail_id      = det.delivery_detail_id
                                                AND    wdd.source_document_type_id = 30
                                                
                                                UNION ALL
                                                
                                                SELECT
                                                       isn.serial_number
                                                     , wdd.delivery_detail_id
                                                FROM   inv_serial_numbers   isn
                                                     , wsh_delivery_details wdd
                                                     , wsh_serial_numbers   wsn
                                                WHERE  wdd.delivery_detail_id    = det.delivery_detail_id
                                                AND    wdd.delivery_detail_id    = wsn.delivery_detail_id
                                                AND    wdd.organization_id       = isn.current_organization_id
                                                AND    wdd.inventory_item_id     = isn.inventory_item_id
                                                AND    length(isn.serial_number) = length(wsn.fm_serial_number)
                                                AND    isn.serial_number BETWEEN wsn.fm_serial_number AND wsn.to_serial_number
                                                AND    wdd.source_document_type_id       = 30
                                                AND    nvl(wdd.inv_interfaced_flag, 'N') = 'Y' ) serials ) CS_serial_number
                           ----
                  FROM     wsh_delivery_details     det
                         , wsh_delivery_assignments das
                         , inv_units_of_measure_vl  piuom
                  WHERE    1                     =1
                  AND      det.delivery_detail_id=das.delivery_detail_id
                  AND      das.delivery_id=:c_q2_delivery_id
                  AND      det.requested_quantity_uom = piuom.uom_code
                  AND      das.delivery_id is not null
                  AND      det.ship_set_name is null
                  GROUP BY det.inventory_item_id
                         , det.project_id
                         , det.organization_id
                         , det.cust_po_number
                         , det.sales_order_number
                         , det.sales_order_line_number
                         , piuom.unit_of_measure
                         , det.delivery_detail_id
                  
                  UNION ALL
                  
                  SELECT
                         esi.item_number                   AS CS_ITEM_NUM
                       , esi.description                   AS CS_Item_description
                       , NULL                              AS CS_project_number
                       , NULL                              AS CS_po_number
                       , dha.order_number                  AS CS_so_number
                       , NULL                              AS CS_so_line_number
                       , dfla.ORDERED_QTY                  AS CS_req_qty
                       , dfla.SHIPPED_QTY                  AS CS_ship_qty
                       , dfla.ORDERED_QTY-dfla.SHIPPED_QTY AS CS_back_qty
                       , dfla.SHIPPED_UOM                  AS CS_req_qty_uom
                       , NULL                              AS CS_src_line_id
                       , NULL                              AS CS_serial_number
                  FROM   doo_headers_all                   dha
                       , doo_lines_all                     dla
                       , doo_fulfill_lines_all             dfla
                       , egp_system_items                  esi
                  WHERE  1                 =1
                  AND    dha.submitted_flag='Y'
                  AND    dha.request_cancel_date IS NULL
                  AND    dha.order_type_code NOT IN ( 'Sales_Return' )
                  AND    dla.inventory_organization_id = esi.organization_id
                  AND    dla.inventory_item_id         = esi.inventory_item_id
                  AND    dha.header_id                 = dla.header_id
                  AND    dha.header_id                 = dfla.header_id
                  AND    dla.line_id                   = dfla.line_id
                  AND    dfla.item_sub_type_code       = 'KIT-SMC'
                  AND    EXISTS
                         (
                                SELECT
                                       1
                                FROM   doo_fulfill_line_details dfld1
                                     , doo_fulfill_lines_all    dfla1
                                WHERE  1                                =1
                                AND    dfld1.TASK_TYPE                  = 'Shipment'
                                AND    dfld1.delivery_name              = :c_q2_delivery_id
                                AND    dfld1.fulfill_line_id            = dfla1.fulfill_line_id
                                AND    dfla1.ROOT_PARENT_FULFILL_LINE_ID= dfla.fulfill_line_id) )
order by CS_so_line_number