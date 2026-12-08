-- ============================================================
-- REPORT  : Shipments Projects (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : EGP_CUSTOMER_ITEMS, EGP_SYSTEM_ITEMS, EGP_SYSTEM_ITEMS_VL, FND_TERRITORIES_TL, HZ_LOCATIONS, INV_SERIAL_NUMBERS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, INV_UNITS_OF_MEASURE_VL, RCV_SUPPLIER_RETURN_HEADERS, RCV_SUPPLIER_RETURN_LINES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_SERIAL_NUMBERS
-- PARAMS  : :C_DEL_ORG_ID, :C_Q2_DELIVERY_ID, :P_REPORT_CONTEXT
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 419.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : shipments, projects
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         det.inventory_item_id c_inv_item_id
       , msi.description c_item_description
       , det.customer_item_id c_customer_item_id
       , det.sales_order_number c_so_number
       , det.sales_order_line_number c_so_line_number
       , det.cust_po_number c_po_number
       , sum(nvl(det.requested_quantity,0)) c_req_qty
       , sum(nvl(det.requested_quantity2,0)) c_req_qty2
       , det.requested_quantity_uom c_req_qty_uom_code
       , det.requested_quantity_uom2 c_req_qty_uom2_code
       , piuom.unit_of_measure c_req_qty_uom
       , siuom.unit_of_measure c_req_qty_uom2
       , det.src_requested_quantity_uom c_src_req_uom_code
       , det.src_requested_quantity_uom2 c_src_req_uom2_code
       , sruom.unit_of_measure c_src_req_uom
       , sruom2.unit_of_measure c_src_req_uom2
       , siuom.unit_of_measure c_secondary_qty_shipped_uom
       , siuom.unit_of_measure c_secondary_qty_unshipped_uom
       , avg( nvl(det.src_requested_quantity,0) )c_src_req_qty
       , avg( nvl(det.src_requested_quantity2,0) ) c_src_req_qty2
       , sum(nvl(det.shipped_quantity,0) ) c_ship_qty
       , sum( nvl(det.shipped_quantity2,0)) c_ship_qty2
       , sum( nvl(det.delivered_quantity,0) ) c_del_qty
         --,sum( nvl(det.src_requested_quantity,0)-nvl(det.shipped_quantity,0)-nvl(det.requested_quantity,0) )c_back_qty
       , sum( nvl(det.requested_quantity,0)-nvl(det.shipped_quantity,0))c_back_qty
       , sum(nvl(det.src_requested_quantity2,0)-nvl(det.shipped_quantity2,0)-nvl(det.requested_quantity2,0) )c_back_qty2
       , det.sold_to_party_id c_customer_id
       , det.sales_order_number c_src_hdr_id
       , to_char(det.sales_order_number) c_src_hdr_chr
       , det.delivery_detail_id c_src_line_id
       , det.lot_number c_lot_number
       , det.preferred_grade c_preferred_grade
       , det.shipping_instructions c_ship_instructions
       , det.packing_instructions c_pack_instructions
       , det.organization_id c_organization_id
       , det.sales_order_number attach_order_id
       , WSH_PACKING_LIST_RPT.cf_item_descriptionformula(msi.description, det.inventory_item_id, det.organization_id) CF_Item_description
       , WSH_PACKING_LIST_RPT.cf_item_numformula(NULL, det.inventory_item_id, :C_DEL_ORG_ID) CF_ITEM_NUM
       ,
         CASE
         WHEN
           det.source_document_type_id in (8,10
                                         , 18)
         THEN
           WSH_PACKING_LIST_RPT.CF_REQUESTOR_NAMEFORMULA(det.sales_order_number,det.sales_order_line_number)
         ELSE
           ''
         END AS cf_requestor_name
       , WSH_PACKING_LIST_RPT.cf_unshipped_qtyformula(det.delivery_detail_id) CF_UNSHIPPED_QTY
       ,
         CASE
         WHEN
           det.source_document_type_id in (8,10
                                         , 18)
         THEN
           det.sales_order_number
         ELSE
           ''
         END AS cp_internal_sales_order
       , WSH_PACKING_LIST_RPT.cf_cust_item_numformula(det.customer_item_id) CF_CUST_ITEM_NUM
       , det.source_line_type c_order_type
       , det.source_header_number c_order_number
       , WSH_PACKING_LIST_RPT.cf_tp_status_formula(det.tp_status_code) TRANSPORTATION_PLANNING_STATUS
       , DET.TP_SHIPMENT_NUMBER
       , DET.TP_SHIPMENT_LINE
       , LOC.ADDRESS1 C_INITIAL_DEST_ADDRESS_1
       , LOC.ADDRESS2 C_INITIAL_DEST_ADDRESS_2
       , LOC.ADDRESS3 C_INITIAL_DEST_ADDRESS_3
       , loc.address4 C_INITIAL_DEST_address_4
       , loc.city C_INITIAL_DEST_to_city
       , NVL(NVL(LOC.PROVINCE,LOC.STATE),LOC.COUNTY) C_INITIAL_DEST_REGION
       , LOC.POSTAL_CODE C_INITIAL_DEST_POSTAL_CODE
       , ter.territory_short_name C_INITIAL_DEST_country
       , DET.TP_RECEIVED_DATE
       , WSH_PACKING_LIST_RPT.cf_trade_screen_method_formula(DET.TRADE_COMPLIANCE_METHOD) TRADE_COMPLIANCE_METHOD
       , WSH_PACKING_LIST_RPT.cf_trade_compl_status_formula(det.trade_compliance_status) TRADE_COMPLIANCE_STATUS
       , DET.TRADE_COMPLIANCE_REASON
       , det.TRADE_COMPLIANCE_DATE
       , det.pjc_project_id
       , det.pjc_task_id
       , det.project_id
       , det.task_id
       , det.country_of_origin_code
       , urtvl.vendor_item_num supplier_item_number
       , urtvl.supplier_lot_num supplier_lot_number
       , WSH_PACKING_LIST_RPT.f_inv_projects_formula('PROJECT', det.project_id) project_number
       , WSH_PACKING_LIST_RPT.f_inv_projects_formula('TASK', det.task_id) task_number
       , WSH_PACKING_LIST_RPT.f_inv_projects_formula('PROJECT', det.pjc_project_id) pjc_project_number
       , WSH_PACKING_LIST_RPT.f_inv_projects_formula('TASK', det.pjc_task_id) pjc_task_number
       , WSH_PACKING_LIST_RPT.f_projectstasksname_formula('PROJECT', det.project_id) project_name
       , WSH_PACKING_LIST_RPT.f_projectstasksname_formula('TASK', det.task_id) task_name
       , WSH_PACKING_LIST_RPT.f_projectstasksname_formula('PROJECT', det.pjc_project_id) pjc_project_name
       , WSH_PACKING_LIST_RPT.f_projectstasksname_formula('TASK', det.pjc_task_id) pjc_task_name
       , WSH_PACKING_LIST_RPT.f_inv_coo_formula(det.country_of_origin_code) country_of_origin
       ,
         CASE
         WHEN
           det.source_document_type_id in (8,10
                                         , 18)
         THEN
           WSH_PACKING_LIST_RPT.CF_ENTEREDBY_FORMULA(det.sales_order_number,det.sales_order_line_number)
         ELSE
           ''
         END AS cf_entered_by
       , det.original_item_id c_original_item_id
       , (
                select
                       item_number
                from   egp_system_items_vl egp
                where  det.original_item_id is not null
                and    egp.organization_id = det.organization_id
                and    egp.inventory_item_id = det.original_item_id) c_original_item_number
       , det.allow_item_substitution_flag c_allow_item_substitution
       , det.original_delivery_detail_id c_original_delivery_detail_id
       , (
           CASE
           WHEN
             det.source_document_type_id in (8,10
                                           , 18)
           THEN
             (
                    SELECT
                           kanban_card_number
                    FROM   inv_transfer_order_headers itoh
                         , inv_transfer_order_lines itol
                         , wis_kanban_cards wkc
                    WHERE  itoh.header_number=det.sales_order_number
                           AND itol.line_number=det.sales_order_line_number
                           AND itoh.header_id=itol.header_id
                           AND wkc.kanban_card_id=itol.kanban_card_id)
           ELSE
             NULL
           END ) KANBAN_CARD_NUMBER
       , (
                SELECT
                       LISTAGG(DISTINCT serials.serial_number, ', ') WITHIN GROUP( ORDER BY serials.serial_number ) serial_number
                FROM   (
                              SELECT
                                     msnt.fm_serial_number serial_number
                                   , wdd.delivery_detail_id
                              FROM   inv_serial_numbers_temp msnt
                                   , wsh_delivery_details wdd
                              WHERE  wdd.transaction_temp_id = msnt.transaction_temp_id
                              AND    wdd.transaction_temp_id IS NOT NULL
                              AND    wdd.delivery_detail_id = det.delivery_detail_id
                              AND    wdd.source_document_type_id <> 30
                              
                              UNION ALL
                              
                              SELECT
                                     wsn.fm_serial_number serial_number
                                   , wsn.delivery_detail_id
                              FROM   wsh_serial_numbers wsn
                                   , wsh_delivery_details wdd
                              WHERE  wsn.delivery_detail_id = det.delivery_detail_id
                              AND    wdd.delivery_detail_id = det.delivery_detail_id
                              AND    wdd.source_document_type_id <> 30
                              
                              UNION ALL
                              
                              SELECT
                                     isn.serial_number
                                   , wdd.delivery_detail_id
                              FROM   inv_serial_numbers isn
                                   , wsh_delivery_details wdd
                              WHERE  wdd.transaction_temp_id IS NOT NULL
                              AND    wdd.transaction_temp_id = isn.group_mark_id
                              AND    wdd.delivery_detail_id = det.delivery_detail_id
                              AND    wdd.source_document_type_id = 30
                              
                              UNION ALL
                              
                              SELECT
                                     isn.serial_number
                                   , wdd.delivery_detail_id
                              FROM   inv_serial_numbers isn
                                   , wsh_delivery_details wdd
                                   , wsh_serial_numbers wsn
                              WHERE  wdd.delivery_detail_id = det.delivery_detail_id
                              AND    wdd.delivery_detail_id = wsn.delivery_detail_id
                              AND    wdd.organization_id = isn.current_organization_id
                              AND    wdd.inventory_item_id = isn.inventory_item_id
                              AND    length(isn.serial_number) = length(wsn.fm_serial_number)
                              AND    isn.serial_number BETWEEN wsn.fm_serial_number AND wsn.to_serial_number
                              AND    wdd.source_document_type_id = 30
                              AND    nvl(wdd.inv_interfaced_flag, 'N') = 'Y' ) serials ) serial_number
FROM     wsh_delivery_details det
       , wsh_delivery_assignments das
       , egp_system_items msi
       , egp_customer_items mci
       , inv_units_of_measure_vl piuom
       , inv_units_of_measure_vl siuom
       , inv_units_of_measure_vl sruom
       , inv_units_of_measure_vl sruom2
       , FND_TERRITORIES_TL TER
       , hz_locations loc
       , RCV_SUPPLIER_RETURN_HEADERS urtv
       , RCV_SUPPLIER_RETURN_LINES urtvl
WHERE    det.delivery_detail_id=das.delivery_detail_id
AND      das.delivery_id is not null
AND      das.delivery_id=:c_q2_delivery_id
AND      det.inventory_item_id is not null
AND      msi.organization_id=det.organization_id
AND      msi.inventory_item_id (+) =det.inventory_item_id
AND      (
           (
             msi.item_number not like 'PT_CHG%'
             AND :P_REPORT_CONTEXT = 'PT' )
           OR (
             :P_REPORT_CONTEXT IS NULL))
AND      mci.customer_item_id (+)= det.customer_item_id
AND      det.requested_quantity_uom = piuom.uom_code
AND      det.requested_quantity_uom2 = siuom.uom_code(+)
AND      det.src_requested_quantity_uom = sruom.uom_code (+)
AND      det.src_requested_quantity_uom2 = sruom2.uom_code (+)
AND      LOC.LOCATION_ID(+) = DET.TP_INITIAL_LEG_DEST_LOC_ID
AND      TER.territory_code(+) = loc.country
AND      det.sales_order_number = urtv.supplier_return_number (+)
AND      urtv.supplier_return_header_id = urtvl.supplier_return_header_id (+)
AND      det.source_line_number = urtvl.supplier_return_line_number (+)
group by det.inventory_item_id
       , msi.description
       , det.customer_item_id
       , det.source_line_type
       , det.source_header_number
       , det.sales_order_number
       , det.sales_order_line_number
       , det.cust_po_number
       , det.requested_quantity_uom
       , det.requested_quantity_uom2
       , piuom.unit_of_measure
       , siuom.unit_of_measure
       , det.src_requested_quantity_uom
       , det.src_requested_quantity_uom2
       , sruom.unit_of_measure
       , sruom2.unit_of_measure
       , det.sold_to_party_id
       , det.sales_order_number
       , det.delivery_detail_id
       , det.lot_number
       , det.preferred_grade
       , det.shipping_instructions
       , det.packing_instructions
       , det.organization_id
       , det.requisition_line_id
       , det.tp_status_code
       , DET.TP_SHIPMENT_NUMBER
       , DET.TP_SHIPMENT_LINE
       , DET.TP_INITIAL_LEG_DEST_LOC_ID
       , DET.TP_RECEIVED_DATE
       , DET.TRADE_COMPLIANCE_METHOD
       , DET.TRADE_COMPLIANCE_STATUS
       , DET.TRADE_COMPLIANCE_REASON
       , DET.TRADE_COMPLIANCE_DATE
       , LOC.ADDRESS1
       , LOC.ADDRESS2
       , LOC.ADDRESS3
       , loc.address4
       , loc.city
       , NVL(NVL(LOC.PROVINCE,LOC.STATE),LOC.COUNTY)
       , LOC.POSTAL_CODE
       , ter.territory_short_name
       , det.pjc_project_id
       , det.pjc_task_id
       , det.project_id
       , det.task_id
       , det.country_of_origin_code
       , urtvl.vendor_item_num
       , urtvl.supplier_lot_num
       , det.source_document_type_id
       , det.original_item_id
       , det.allow_item_substitution_flag
       , det.original_delivery_detail_id
       , det.delivery_detail_id

UNION

SELECT
         det.inventory_item_id c_inv_item_id
       , det.item_description c_item_description
       , det.customer_item_id c_customer_item_id
       , det.sales_order_number c_so_number
       , det.sales_order_line_number c_so_line_number
       , det.cust_po_number c_po_number
       , sum (nvl(det.requested_quantity,0)) c_req_qty
       , sum (nvl(det.requested_quantity2,0)) c_req_qty2
       , det.requested_quantity_uom c_req_qty_uom_code
       , det.requested_quantity_uom2 c_req_qty_uom2_code
       , piuom.unit_of_measure c_req_qty_uom
       , siuom.unit_of_measure c_req_qty_uom2
       , det.src_requested_quantity_uom c_src_req_uom_code
       , det.src_requested_quantity_uom2 c_src_req_uom2_code
       , sruom.unit_of_measure c_src_req_uom
       , sruom2.unit_of_measure c_src_req_uom2
       , siuom.unit_of_measure c_secondary_qty_shipped_uom
       , siuom.unit_of_measure c_secondary_qty_unshipped_uom
       , avg( nvl(det.src_requested_quantity,0) )c_src_req_qty
       , avg( nvl(det.src_requested_quantity2,0) ) c_src_req_qty2
       , sum(nvl(det.shipped_quantity,0) ) c_ship_qty
       , sum( nvl(det.shipped_quantity2,0)) c_ship_qty2
       , sum( nvl(det.delivered_quantity,0) ) c_del_qty
         --,sum( nvl(det.src_requested_quantity,0)-nvl(det.shipped_quantity,0)-nvl(det.requested_quantity,0) )c_back_qty
       , sum( nvl(det.requested_quantity,0)-nvl(det.shipped_quantity,0))c_back_qty
       , sum(nvl(det.src_requested_quantity2,0)-nvl(det.shipped_quantity2,0)-nvl(det.requested_quantity2,0) )c_back_qty2
       , det.sold_to_party_id c_customer_id
       , det.sales_order_number c_src_hdr_id
       , to_char(det.sales_order_line_number) c_src_hdr_chr
       , det.delivery_detail_id c_src_line_id
       , det.lot_number c_lot_number
       , det.preferred_grade c_preferred_grade
       , det.shipping_instructions c_ship_instructions
       , det.packing_instructions c_pack_instructions
       , det.organization_id c_organization_id
       , det.sales_order_number attach_order_id
       , WSH_PACKING_LIST_RPT.cf_item_descriptionformula(NULL, det.inventory_item_id, det.organization_id) CF_Item_description
       , WSH_PACKING_LIST_RPT.cf_item_numformula(NULL, det.inventory_item_id, :C_DEL_ORG_ID) CF_ITEM_NUM
       ,
         CASE
         WHEN
           det.source_document_type_id in (8,10
                                         , 18)
         THEN
           WSH_PACKING_LIST_RPT.CF_REQUESTOR_NAMEFORMULA(det.sales_order_number,det.sales_order_line_number)
         ELSE
           ''
         END AS cf_requestor_name
       , WSH_PACKING_LIST_RPT.cf_unshipped_qtyformula(det.delivery_detail_id) CF_UNSHIPPED_QTY
       ,
         CASE
         WHEN
           det.source_document_type_id in (8,10
                                         , 18)
         THEN
           det.sales_order_number
         ELSE
           ''
         END AS cp_internal_sales_order
       , WSH_PACKING_LIST_RPT.cf_cust_item_numformula(det.customer_item_id) CF_CUST_ITEM_NUM
       , det.source_line_type c_order_type
       , det.source_header_number c_order_number
       , WSH_PACKING_LIST_RPT.cf_tp_status_formula(det.tp_status_code) TRANSPORTATION_PLANNING_STATUS
       , DET.TP_SHIPMENT_NUMBER
       , DET.TP_SHIPMENT_LINE
       , LOC.ADDRESS1 C_INITIAL_DEST_ADDRESS_1
       , loc.address2 C_INITIAL_DEST_address_2
       , loc.address3 C_INITIAL_DEST_address_3
       , loc.address4 C_INITIAL_DEST_address_4
       , loc.city C_INITIAL_DEST_to_city
       , NVL(NVL(loc.province,loc.state),loc.county) C_INITIAL_DEST_region
       , LOC.POSTAL_CODE C_INITIAL_DEST_POSTAL_CODE
       , ter.territory_short_name C_INITIAL_DEST_country
       , DET.TP_RECEIVED_DATE
       , WSH_PACKING_LIST_RPT.cf_trade_screen_method_formula(DET.TRADE_COMPLIANCE_METHOD) TRADE_COMPLIANCE_METHOD
       , WSH_PACKING_LIST_RPT.cf_trade_compl_status_formula(DET.TRADE_COMPLIANCE_STATUS) TRADE_COMPLIANCE_STATUS
       , DET.TRADE_COMPLIANCE_REASON
       , det.TRADE_COMPLIANCE_DATE
       , det.pjc_project_id
       , det.pjc_task_id
       , det.project_id
       , det.task_id
       , det.country_of_origin_code
       , urtvl.vendor_item_num supplier_item_number
       , urtvl.supplier_lot_num supplier_lot_number
       , WSH_PACKING_LIST_RPT.f_inv_projects_formula('PROJECT', det.project_id) project_number
       , WSH_PACKING_LIST_RPT.f_inv_projects_formula('TASK', det.task_id) task_number
       , WSH_PACKING_LIST_RPT.f_inv_projects_formula('PROJECT', det.pjc_project_id) pjc_project_number
       , WSH_PACKING_LIST_RPT.f_inv_projects_formula('TASK', det.pjc_task_id) pjc_task_number
       , WSH_PACKING_LIST_RPT.f_projectstasksname_formula('PROJECT', det.project_id) project_name
       , WSH_PACKING_LIST_RPT.f_projectstasksname_formula('TASK', det.task_id) task_name
       , WSH_PACKING_LIST_RPT.f_projectstasksname_formula('PROJECT', det.pjc_project_id) pjc_project_name
       , WSH_PACKING_LIST_RPT.f_projectstasksname_formula('TASK', det.pjc_task_id) pjc_task_name
       , WSH_PACKING_LIST_RPT.f_inv_coo_formula(det.country_of_origin_code) country_of_origin
       ,
         CASE
         WHEN
           det.source_document_type_id in (8,10
                                         , 18)
         THEN
           WSH_PACKING_LIST_RPT.CF_ENTEREDBY_FORMULA(det.sales_order_number,det.sales_order_line_number)
         ELSE
           ''
         END AS cf_entered_by
       , det.original_item_id c_original_item_id
       , (
                select
                       item_number
                from   egp_system_items_vl egp
                where  det.original_item_id is not null
                and    egp.organization_id = det.organization_id
                and    egp.inventory_item_id = det.original_item_id) c_original_item_number
       , det.allow_item_substitution_flag c_allow_item_substitution
       , det.original_delivery_detail_id c_original_delivery_detail_id
       , NULL
       , (
                SELECT
                       LISTAGG(DISTINCT serials.serial_number, ', ') WITHIN GROUP( ORDER BY serials.serial_number ) serial_number
                FROM   (
                              SELECT
                                     msnt.fm_serial_number serial_number
                                   , wdd.delivery_detail_id
                              FROM   inv_serial_numbers_temp msnt
                                   , wsh_delivery_details wdd
                              WHERE  wdd.transaction_temp_id = msnt.transaction_temp_id
                              AND    wdd.transaction_temp_id IS NOT NULL
                              AND    wdd.delivery_detail_id = det.delivery_detail_id
                              AND    wdd.source_document_type_id <> 30
                              
                              UNION ALL
                              
                              SELECT
                                     wsn.fm_serial_number serial_number
                                   , wsn.delivery_detail_id
                              FROM   wsh_serial_numbers wsn
                                   , wsh_delivery_details wdd
                              WHERE  wsn.delivery_detail_id = det.delivery_detail_id
                              AND    wdd.delivery_detail_id = det.delivery_detail_id
                              AND    wdd.source_document_type_id <> 30
                              
                              UNION ALL
                              
                              SELECT
                                     isn.serial_number
                                   , wdd.delivery_detail_id
                              FROM   inv_serial_numbers isn
                                   , wsh_delivery_details wdd
                              WHERE  wdd.transaction_temp_id IS NOT NULL
                              AND    wdd.transaction_temp_id = isn.group_mark_id
                              AND    wdd.delivery_detail_id = det.delivery_detail_id
                              AND    wdd.source_document_type_id = 30
                              
                              UNION ALL
                              
                              SELECT
                                     isn.serial_number
                                   , wdd.delivery_detail_id
                              FROM   inv_serial_numbers isn
                                   , wsh_delivery_details wdd
                                   , wsh_serial_numbers wsn
                              WHERE  wdd.delivery_detail_id = det.delivery_detail_id
                              AND    wdd.delivery_detail_id = wsn.delivery_detail_id
                              AND    wdd.organization_id = isn.current_organization_id
                              AND    wdd.inventory_item_id = isn.inventory_item_id
                              AND    length(isn.serial_number) = length(wsn.fm_serial_number)
                              AND    isn.serial_number BETWEEN wsn.fm_serial_number AND wsn.to_serial_number
                              AND    wdd.source_document_type_id = 30
                              AND    nvl(wdd.inv_interfaced_flag, 'N') = 'Y' ) serials ) serial_number
FROM     wsh_delivery_details det
       , wsh_delivery_assignments das
       , inv_units_of_measure_vl piuom
       , inv_units_of_measure_vl siuom
       , inv_units_of_measure_vl sruom
       , inv_units_of_measure_vl sruom2
       , FND_TERRITORIES_TL ter
       , hz_locations loc
       , RCV_SUPPLIER_RETURN_HEADERS urtv
       , RCV_SUPPLIER_RETURN_LINES urtvl
WHERE    det.delivery_detail_id=das.delivery_detail_id
AND      das.delivery_id is not null
AND      das.delivery_id=:c_q2_delivery_id
AND      det.inventory_item_id is null
AND      det.requested_quantity_uom = piuom.uom_code
AND      det.requested_quantity_uom2 = siuom.uom_code(+)
AND      det.src_requested_quantity_uom = sruom.uom_code (+)
AND      det.src_requested_quantity_uom2 = sruom2.uom_code (+)
AND      LOC.LOCATION_ID(+) = DET.TP_INITIAL_LEG_DEST_LOC_ID
AND      TER.territory_code(+) = loc.country
AND      det.sales_order_number = urtv.supplier_return_number (+)
AND      urtv.supplier_return_header_id = urtvl.supplier_return_header_id (+)
AND      det.source_line_number = urtvl.supplier_return_line_number (+)
group by det.inventory_item_id
       , det.item_description
       , det.customer_item_id
       , det.source_line_type
       , det.source_header_number
       , det.sales_order_number
       , det.sales_order_line_number
       , det.cust_po_number
       , det.requested_quantity_uom
       , det.requested_quantity_uom2
       , piuom.unit_of_measure
       , siuom.unit_of_measure
       , det.src_requested_quantity_uom
       , det.src_requested_quantity_uom2
       , sruom.unit_of_measure
       , sruom2.unit_of_measure
       , det.sold_to_party_id
       , det.sales_order_number
       , det.delivery_detail_id
       , det.lot_number
       , det.preferred_grade
       , det.shipping_instructions
       , det.packing_instructions
       , det.organization_id
       , det.requisition_line_id
       , det.tp_status_code
       , DET.TP_SHIPMENT_NUMBER
       , DET.TP_SHIPMENT_LINE
       , DET.TP_INITIAL_LEG_DEST_LOC_ID
       , DET.TP_RECEIVED_DATE
       , DET.TRADE_COMPLIANCE_METHOD
       , DET.TRADE_COMPLIANCE_STATUS
       , DET.TRADE_COMPLIANCE_REASON
       , det.TRADE_COMPLIANCE_DATE
       , LOC.ADDRESS1
       , LOC.ADDRESS2
       , LOC.ADDRESS3
       , loc.address4
       , loc.city
       , NVL(NVL(LOC.PROVINCE,LOC.STATE),LOC.COUNTY)
       , LOC.POSTAL_CODE
       , ter.territory_short_name
       , det.pjc_project_id
       , det.pjc_task_id
       , det.project_id
       , det.task_id
       , det.country_of_origin_code
       , urtvl.vendor_item_num
       , urtvl.supplier_lot_num
       , det.source_document_type_id
       , det.original_item_id
       , det.allow_item_substitution_flag
       , det.original_delivery_detail_id
       , det.delivery_detail_id
 &LP_ORDER_BY_CLAUSE