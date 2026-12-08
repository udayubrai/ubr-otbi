-- ============================================================
-- REPORT  : Shipments Receipts (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, HR_LOCATIONS, HZ_PARTIES, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, MSC_PLANNERS, MSC_SOURCING_RULES, MSC_SR_ASSIGNMENTS, MSC_SR_RECEIPT_ORG, MSC_SR_SOURCE_ORG, MSC_SYSTEM_ITEMS, MSC_TRADING_PARTNER_SITES, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :CONTAINER_NUMBER, :PO_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 92.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH suppliers AS
     (
              SELECT 
                       /*+ MATERIALIZE FULL PARALLEL(35) */
                       -- Pang Add
                       DISTINCT msi.organization_code
                     ,
                        --'Item-Organization' assignment_type,
                        --'Buy' source_type,
                        msi.item_name
                     ,
                        --msi.description,
                        --msr.sourcing_rule_name,
                        --NULL source_organization,
                        --mtp.partner_name supplier_name -- Pang Add
                       LISTAGG(mtp.partner_name, ', ') within GROUP (ORDER BY mtp.partner_name) AS supplier_name -- Pang Add
                       --tp_site_code supplier_site
              FROM
                       msc_sr_assignments        msa
                     , msc_system_items          msi
                     , msc_sourcing_rules        msr
                     , msc_sr_source_org         mso
                     , msc_sr_receipt_org        msro
                     , msc_trading_partner_sites mtp
              WHERE
                       1                         =1
                       AND msa.inventory_item_id = msi.inventory_item_id
                       AND msa.organization_id   = msi.organization_id
                       --AND msi.organization_code IN (:p_org)
                       --AND msi.organization_code = sorg.organization_code
                       AND msi.plan_id = -1
                       --AND msi.item_name = '0200031'
                       --AND msi.item_name = toDet.item_src_item_number
                       AND msr.sourcing_rule_id       = msa.sourcing_rule_id
                       AND msr.sourcing_rule_id       = msro.sourcing_rule_id
                       AND mso.sr_receipt_id          = msro.sr_receipt_id
                       AND mso.source_type            = 3
                       AND mso.source_partner_id      = mtp.partner_id
                       AND mso.source_partner_site_id = mtp.partner_site_id
                       AND mtp.partner_type           = 1
              GROUP BY
                       msi.organization_code
                     , msi.item_name -- Pang Add
     )
   , todetails AS
     (
            SELECT
                   /*+ MATERIALIZE FULL PARALLEL(35) */
                   toh.header_id     toh_header_id
                 , toh.header_number toh_header_number
                 , toh.creation_date toh_creation_date
                   --, toh.attribute_char1                                           toh_attribute_char1
                   --, toh.attribute_char2                                           toh_attribute_char2
                   --, REGEXP_REPLACE (toh.attribute_char3 , '[^0-9A-Za-z ]+' , ' ') spl_inst
                 , tol.Line_Number   tol_Line_Number
                 , tol.line_id       tol_line_id
                 , tol.currency_code tol_currency_code
                 , REGEXP_REPLACE
                   (tol.comments
                        , '[^0-9A-Za-z ]+'
                        , ' ')      tol_comments
                 , tol.need_by_date tol_need_by_date
                   --, tol.attribute_char1                                           tol_attribute_char1
                 , tol.attribute_date2               tol_attribute_date2
                 , tol.attribute_date1               tol_attribute_date1
                 , tol.qty_uom_code                  tol_qty_uom_code
                 , tol.RECEIVED_QTY                  tol_RECEIVED_QTY
                 , tol.REQUESTED_QTY                 tol_REQUESTED_QTY
                 , tol.SHIPPED_QTY                   tol_SHIPPED_QTY
                 , tol.DELIVERED_QTY                 tol_DELIVERED_QTY
                 , tol.source_organization_id        tol_source_organization_id
                 , tol.destination_organization_id   tol_destination_organization_id
                 , tol.status_lookup                 tol_status_lookup
                 , tol.inventory_item_id             tol_inventory_item_id
                 , tol.supply_order_reference_number tol_supply_request_reference
                 , tol.scheduled_ship_date           tol_scheduled_ship_date
                 , item_src.item_number              item_src_item_number
                 , item_src.inventory_item_id        item_src_inventory_item_id
                 , item_src.organization_id          item_src_organization_id
                 , item_src.description              item_src_description
                 , item_src.planner_code             item_src_planner_code
                   -- , plan_src.employee_name                                              item_src_planner
                 , item_src.planning_make_buy_code                                     item_src_planning_make_buy_code
                 , item_src.minimum_order_quantity                                     item_src_minimum_order_quantity
                 ,(inv_transaction_inquiry_pub.get_to_header_status(toh.Header_id))    to_status
                 ,(inv_transaction_inquiry_pub.get_to_fulfillment_status(tol.Line_id)) fulfillment_status
                 ,(inv_transaction_inquiry_pub.get_to_line_total_price(tol.Line_id))   TOTAL_TRANSFER_PRICE
                 , toh.attribute_char1                                                 container_number  -- SxD
                 , toh.attribute_char2                                                 port_of_shipment  -- SxD
                 , toh.attribute_char3                                                 port_of_arrival   -- SxD
                 , toh.attribute_char4                                                 freight_forwarder -- SxD
                 , tol.attribute_char1                                                 po_number         -- SxD
                 , tol.attribute_char2                                                 po_line_number    -- SxD
                 , tol.attribute_char3                                                 po_schedule_number-- SxD
                 , tol.attribute_char4                                                 supplier_name     -- SxD
                 , tol.attribute_char5                                                 supplier_site     -- SxD
                 , tol.attribute_char6                                                 PDC               -- SxD
                 , hrl.location_name                                                   destination_location
            FROM
                   inv_transfer_order_headers toh
                 , inv_transfer_order_lines   tol
                 , egp_system_items_vl        item_src
                 , hr_locations               hrl
                   -- , msc_planners               plan_src
            WHERE
                   1                               =1
                   AND tol.header_id               = toh.header_id
                   AND tol.inventory_item_id       = item_src.inventory_item_id
                   AND tol.source_organization_id  = item_src.organization_id
                   AND tol.destination_location_id = hrl.location_id(+)
                   -- AND UPPER(item_src.item_number) LIKE UPPER(:P_ITEM)||   '%'
                   -- AND toh.header_number LIKE (:P_TO_NUM)||   '%'
                   -- AND tol.status_lookup               IN (:P_LINE_STATUS)
                   -- AND tol.source_organization_id      IN (:P_SORG)
                   -- AND tol.destination_organization_id IN (:P_DORG)
                   -- AND TRUNC(toh.creation_date) >= NVL(:P_FROM_DATE,TRUNC(toh.creation_date))
                   -- AND TRUNC(toh.creation_date) <= NVL(:P_TO_DATE,TRUNC(toh.creation_date))
                   -- AND item_src.planner_code     = plan_src.planner_code(+)
     )
   , sub_rct AS
     (
              SELECT
                       /*+ MATERIALIZE FULL PARALLEL(35) */
                       rsh.RECEIPT_NUM           RECEIPT_NUM
                     , rsh.shipment_num          shipment_num
                     , MIN(rt.transaction_date)  receipt_date
                     , rsh.SHIPMENT_HEADER_ID    SHIPMENT_HEADER_ID
                     , rt.TRANSFER_ORDER_LINE_ID TRANSFER_ORDER_LINE_ID
                     , SUM(rt.quantity)          quantity
                     , SUM(DECODE(transaction_type
                                         ,'RECEIVE', rt.quantity
                                         , 0)) receive_qty
                     , SUM(DECODE(transaction_type
                                         ,'ACCEPT', rt.quantity
                                         , 0)) Accept_qty
                     , SUM(DECODE(transaction_type
                                         ,'DELIVER', rt.quantity
                                         , 0))         deliver_qty
                     , COUNT(DISTINCT rsh.RECEIPT_NUM) CountReceipts
              FROM
                       RCV_SHIPMENT_HEADERS rsh
                     , RCV_SHIPMENT_LINES   rsl
                     , RCV_TRANSACTIONS     rt
              WHERE
                       1                                       = 1
                       AND rsh.SHIPMENT_HEADER_ID              = rsl.SHIPMENT_HEADER_ID
                       AND rsl.SHIPMENT_HEADER_ID              = rt.SHIPMENT_HEADER_ID
                       AND rsl.SHIPMENT_LINE_ID                = rt.SHIPMENT_LINE_ID
                       AND rt.TRANSFER_ORDER_LINE_ID IS NOT NULL
                       -- and rt.Transfer_order_line_id in (select distinct todet.tol_line_id from todetails todet)
              GROUP BY
                       rsh.RECEIPT_NUM
                     , rsh.shipment_num
                     , rsh.SHIPMENT_HEADER_ID
                     , rt.TRANSFER_ORDER_LINE_ID
     )
   , sub_inv AS
     (
              SELECT
                       /*+ MATERIALIZE FULL PARALLEL(35) */
                       rcta.trx_number                 trx_number
                     , rcta.trx_date                   trx_date
                     , rctla.sales_order               sales_order
                     , rctla.sales_order_line          sales_order_line
                     , rctla.interface_line_attribute7 inv_del_id
                     , rctla.inventory_item_id         inventory_item_id
                     , SUM(rctla.quantity_invoiced)    inv_qty
              FROM
                       ra_customer_trx_all       rcta
                     , ra_customer_trx_lines_all rctla
              WHERE
                       rcta.customer_trx_id             = rctla.customer_trx_id
                       AND rctla.interface_line_context = 'FOS'
              GROUP BY
                       rcta.trx_number
                     , rcta.trx_date
                     , rctla.sales_order
                     , rctla.sales_order_line
                     , rctla.interface_line_attribute7
                     , rctla.inventory_item_id
     )
   , sub_ohq AS
     (
              SELECT
                       /*+ MATERIALIZE FULL PARALLEL(35) */
                       iohc.inventory_item_id                 inventory_item_id
                     , iohc.organization_id                   organization_id
                     , SUM(iohc.primary_transaction_quantity) onhand_qty
              FROM
                       inv_onhand_quantities_detail iohc
                       -- ,todetails       toDet
              WHERE
                       1 = 1
              GROUP BY
                       iohc.inventory_item_id
                     , iohc.organization_id
     )
   , sub_destItem AS
     (
            SELECT
                   /*+ MATERIALIZE FULL PARALLEL(35) */
                   esib.inventory_item_id inventory_item_id
                 , esib.organization_id   organization_id
                 , esib.planner_code      dest_pcode
                 , msc.employee_name      dest_planner
            FROM
                   egp_system_items_b esib
                 , todetails          toDet
                 , msc_planners       msc
            WHERE
                   1                                         = 1
                   AND toDet.tol_inventory_item_id           = esib.inventory_item_id
                   AND toDet.tol_destination_organization_id = esib.organization_id
                   AND esib.planner_code                     = msc.planner_code(+)
     )
   , method_tab AS
     (
            SELECT
                   UPPER( hzp.party_name        ||
                   '-'                          ||
                          wnd.mode_of_transport ||
                   '-'                          ||
                          wnd.service_level ) AS shipping_method
                 , wnd.delivery_id
            FROM
                   hz_parties         hzp
                 , wsh_new_deliveries wnd
            WHERE
                   1                  = 1
                   AND wnd.carrier_id = hzp.party_id
     )
SELECT
         /*+ FULL PARALLEL(35) */
         toDet.toh_header_id        header_id
       , toDet.toh_header_number    header_number
       , toDet.to_status            to_status
       , toDet.toh_creation_date    creation_date
       , sorg.organization_code     sorg_code
       , dorg.organization_code     dorg_code
       , toDet.tol_Line_Number      Line_Number
       , toDet.tol_line_id          line_id
       , toDet.item_src_item_number item_number
       , TRANSLATE(toDet.item_src_description, CHR(10) ||
                  CHR(13),' ')                 description
       , toDet.item_src_planner_code           src_pcode
       , toDet.item_src_minimum_order_quantity src_moq
       , DECODE (item_src_planning_make_buy_code
                        , 1, 'Make'
                        , 2, 'Buy' )                                  part_type
       , toDet.fulfillment_status                                     fulfillment_status
       , toDet.TOTAL_TRANSFER_PRICE                                   TOTAL_TRANSFER_PRICE
       , toDet.tol_currency_code                                      currency_code
       , toDet.tol_comments                                           comments
       , toDet.tol_need_by_date                                       sorg_commit_date
       , toDet.tol_qty_uom_code                                       qty_uom_code
       , toDet.tol_RECEIVED_QTY                                       RECEIVED_QTY
       , toDet.tol_REQUESTED_QTY                                      REQUESTED_QTY
       , toDet.tol_SHIPPED_QTY                                        SHIPPED_QTY
       , toDet.tol_DELIVERED_QTY                                      DELIVERED_QTY
       , toDet.tol_REQUESTED_QTY - COALESCE(toDet.tol_SHIPPED_QTY, 0) balance_qty
       , toDet.tol_supply_request_reference                           supply_request_reference_no
       , toDet.tol_scheduled_ship_date                                scheduled_ship_date
       , toDet.destination_location                                   destination_location
       , COALESCE(wnd.delivery_name,'To be Shipped')                  delivery_name
       , wnd.actual_ship_date                                         actual_ship_date
       , wnd.initial_pickup_date                                      initial_pickup_date
       , wnd.packing_slip_number                                      packing_slip_number
         --, NVL(wnd.waybill,wnd.attribute1)             waybill
       , wnd.waybill                                    waybill
       , wnd.delivered_date                             requested_delivery_date --need verification
       , rct.receipt_num                                receipt_num
       , rct.receipt_date                               receipt_date
       , rct.receive_qty                                receive_qty
       , rct.deliver_qty                                deliver_qty
       , ohq.onhand_qty                                 onhand_qty
       , toDet.tol_SHIPPED_QTY - toDet.tol_RECEIVED_QTY Intransit_Quantity
       , mt.shipping_method                             Ship_Method
       , toDet.container_number                         Container_Number
       , toDet.port_of_shipment                         Port_of_Shipment
       , toDet.port_of_arrival                          Port_of_arrival
       , toDet.freight_forwarder                        Freight_Forwarder
       , toDet.po_number                                PO_Number
       , toDet.po_line_number                           PO_Line_Number
       , toDet.po_schedule_number                       PO_Schedule_Number
       , toDet.supplier_name                            Supplier_Name
       , toDet.supplier_site                            Supplier_Site
       , toDet.PDC                                      PDC
FROM
         todetails toDet
       , sub_rct   rct
         -- , sub_inv                  inv
       , sub_ohq            ohq
       , inv_org_parameters sorg
       , inv_org_parameters dorg
         -- , fnd_lookup_values_vl     flv
         --, sub_destItem             item_dest
       , wsh_new_deliveries       wnd
       , wsh_delivery_details     wdd
       , wsh_delivery_assignments wda
       , method_tab               mt
WHERE
         1                                         = 1
         AND toDet.tol_source_organization_id      = sorg.organization_id
         AND toDet.tol_destination_organization_id = dorg.organization_id
         -- AND toDet.tol_inventory_item_id           = gimBOMAtt.inventory_item_id
         -- AND toDet.tol_status_lookup               = flv.lookup_code
         -- AND flv.lookup_type                       = 'INV_TO_LINE_STATUS'
         --AND toDet.item_src_inventory_item_id      = item_dest.inventory_item_id
         --AND toDet.tol_destination_organization_id = item_dest.organization_id
         AND toDet.toh_header_number     = wdd.sales_order_number (+)
         AND toDet.tol_Line_Number       = wdd.sales_order_line_number (+)
         AND wdd.delivery_detail_id      = wda.delivery_detail_id(+)
         AND wda.delivery_id             = wnd.delivery_id (+)
         AND wnd.delivery_id             = mt.delivery_id(+)
         AND wdd.source_line_type (+) LIKE 'TRANSFER_ORDER%'
         AND wnd.delivery_name           = rct.shipment_num (+)
         AND toDet.tol_line_id           = rct.transfer_order_line_id(+)
         -- AND toDet.toh_header_number               = inv.sales_order(+)
         -- AND toDet.tol_Line_Number                 = inv.sales_order_line(+)
         -- AND wnd.delivery_name                     = inv.inv_del_id(+)
         -- AND toDet.tol_inventory_item_id           = inv.inventory_item_id(+)
         AND toDet.tol_inventory_item_id      = ohq.inventory_item_id(+)
         AND toDet.tol_source_organization_id = ohq.organization_id (+)
         AND
         (
                  :PO_NUMBER IS NULL
                  OR
                  (
                           UPPER(PO_NUMBER) LIKE UPPER('%' ||
                                    :PO_NUMBER             ||
                           '%')
                  )
         )
         AND
         (
                  :CONTAINER_NUMBER IS NULL
                  OR
                  (
                           UPPER(CONTAINER_NUMBER) LIKE UPPER('%' ||
                                    :CONTAINER_NUMBER             ||
                           '%')
                  )
         )
         -- AND
         -- (
         -- toDet.tol_status_lookup IN ('OPEN'
         -- ,'CANCELED')
         -- OR wnd.delivery_name IS NOT NULL
         -- )
         /* GROUP BY
         -- gimBOMAtt.EngOwn
         -- , gimBOMAtt.ProdLin
         toDet.toh_header_id
         , toDet.toh_header_number
         , toDet.toh_creation_date
         , toDet.toh_attribute_char1
         , toDet.toh_attribute_char2
         , toDet.spl_inst
         -- , sorg.organization_code
         -- , dorg.organization_code
         , toDet.tol_Line_Number
         , toDet.tol_line_id
         -- , flv.meaning
         , toDet.item_src_item_number
         , toDet.item_src_description
         , toDet.item_src_planner_code
         , toDet.item_src_minimum_order_quantity
         , item_src_planning_make_buy_code
         , item_dest.dest_pcode
         , toDet.item_src_planner
         , item_dest.dest_planner
         , toDet.to_status
         , toDet.fulfillment_status
         , toDet.TOTAL_TRANSFER_PRICE
         , toDet.tol_currency_code
         , toDet.tol_comments
         , toDet.tol_need_by_date
         , toDet.tol_attribute_char1
         , toDet.tol_attribute_date2
         , toDet.tol_attribute_date1
         , toDet.tol_qty_uom_code
         , toDet.tol_RECEIVED_QTY
         , toDet.tol_REQUESTED_QTY
         , toDet.tol_SHIPPED_QTY
         , toDet.tol_DELIVERED_QTY
         , wnd.delivery_name
         , wnd.actual_ship_date
         , wnd.initial_pickup_date
         , wnd.packing_slip_number
         , NVL(wnd.waybill,wnd.attribute1)
         , rct.receipt_num
         , rct.receipt_date
         , rct.receive_qty
         , rct.deliver_qty
         , inv.trx_number
         , inv.trx_date
         , inv.inv_qty
         , ohq.onhand_qty */
         -- , srcBOMAtt.TCod
         -- , srcBOMAtt.TCheck
         -- , srcBOMAtt.GDesc
         -- , srcBOMAtt.GDescCheck
         -- , desBOMAtt.TCod
         -- , desBOMAtt.TCheck
         -- , desBOMAtt.GDesc
         -- , desBOMAtt.GDescCheck
         -- , sup.supplier_name
ORDER BY
         toDet.toh_header_number
       , toDet.tol_Line_Number
       , wnd.actual_ship_date
       , wnd.delivery_name