-- ============================================================
-- REPORT  : Shipments Receipts (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_ITEM_RELATIONSHIPS_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, HR_LOCATIONS, HZ_PARTIES, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, INV_UNITS_OF_MEASURE_VL, MSC_PLANNERS, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :CONTAINER_NUMBER, :P_DORG, :P_FROM_DATE, :P_ITEM, :P_LINE_STATUS, :P_SORG, :P_TO_DATE, :P_TO_NUM, :P_TO_STATUS, :PO_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 198.sql (last saved 2025-07-28)
-- FAMILY  : F116 (variant)
-- TAGS    : shipments, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- All keywords will be in caps
WITH Style_Item AS
     (
            SELECT
                   e.inventory_item_id
                 , e.organization_id
                 , e.style_item_id
                 , e1.item_number style_item_number
                 , e.item_number  original_item_number
            FROM
                   egp_system_items_vl e
                 , egp_system_items_vl e1
            WHERE
                   1                     =1
                   AND e.STYLE_ITEM_ID   = e1.inventory_item_id
                   AND e.organization_id = e1.organization_id
                   AND e.organization_id = e.master_org_id
     )
   , Sourcing_item AS
     (
            select *
            from
                   (
                                select
                                             eb.related_item_id related_item_id
                                           , flv.meaning        related_item_type
                                           , er.item_number     related_items
                                           , er.description     related_item_description
                                           , eb.organization_id
                                           , eb.inventory_item_id
                                           , ROW_NUMBER() OVER(PARTITION BY eb.organization_id,eb.inventory_item_id,eb.ITEM_RELATIONSHIP_TYPE,eb.sub_type ORDER BY
                                                               eb.creation_date DESC ) AS row_num
                                from
                                             EGP_ITEM_RELATIONSHIPS_B eb
                                           , egp_system_items_vl      er
                                           , fnd_lookup_values_vl     flv
                                where
                                             1                             = 1
                                             and eb.ITEM_RELATIONSHIP_TYPE = 'RELATED_ITEM'
                                             AND er.inventory_item_id      = eb.related_item_id
                                             AND er.organization_id        = er.master_org_id
                                             and eb.acd_type               = 'PROD'
                                             AND flv.LOOKUP_CODE           = eb.sub_type
                                             AND flv.lookup_type           = 'EGP_RELATIONSHIP_TYPES'
                                             AND flv.meaning               = 'SourcingID'
                   )
            where
                   row_num = 1
     )
   , MasterProduct_item AS
     (
            select *
            from
                   (
                                select
                                             eb.related_item_id related_item_id
                                           , flv.meaning        related_item_type
                                           , er.item_number     related_items
                                           , er.description     related_item_description
                                           , eb.organization_id
                                           , eb.inventory_item_id
                                           , ROW_NUMBER() OVER(PARTITION BY eb.organization_id,eb.inventory_item_id,eb.ITEM_RELATIONSHIP_TYPE,eb.sub_type ORDER BY
                                                               eb.creation_date DESC ) AS row_num
                                from
                                             EGP_ITEM_RELATIONSHIPS_B eb
                                           , egp_system_items_vl      er
                                           , fnd_lookup_values_vl     flv
                                where
                                             1                             = 1
                                             and eb.ITEM_RELATIONSHIP_TYPE = 'RELATED_ITEM'
                                             AND er.inventory_item_id      = eb.related_item_id
                                             AND er.organization_id        = er.master_org_id
                                             and eb.acd_type               = 'PROD'
                                             AND flv.LOOKUP_CODE           = eb.sub_type
                                             AND flv.lookup_type           = 'EGP_RELATIONSHIP_TYPES'
                                             AND flv.meaning               = 'MasterProductID'
                   )
            where
                   row_num = 1
     )
   , Category AS
     (
            SELECT        *
            FROM
                   (
                                SELECT
                                             e.inventory_item_id
                                           , e.organization_id
                                           , e.attribute_char1 MD_Master_Category
                                           , e.attribute_char2 MD_Sub_Category
                                           , e.attribute_char3 MD_Sub_Sub_Category
                                           , e.attribute_char4 MD_ABC_Framework
                                           , e.attribute_char5 Licensor
                                           , e.attribute_char6 Brand
                                           , e.category_code
                                           , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                                                               version_start_date DESC ) AS row_num
                                FROM
                                             EGO_ITEM_EFF_B e
                                WHERE
                                             UPPER(e.context_code) IN ( 'MD_GTIN_DIMENSIONS' )
                                             AND implementation_date IS NOT NULL
                                             -- AND organization_id               = :p_morg
                                             AND acd_type = 'PROD'
                                             AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
                   )
            WHERE
                   row_num = 1
     )
   , Packaging_Attributes AS
     (
            SELECT        *
            FROM
                   (
                                SELECT
                                             e.inventory_item_id
                                           , e.organization_id
                                           , e.attribute_char1 FSC_Indicator
                                           , e.category_code
                                           , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                                                               version_start_date DESC ) AS row_num
                                FROM
                                             EGO_ITEM_EFF_B e
                                WHERE
                                             UPPER(e.context_code) IN ( 'MD_PACKAGING_ATTRIBUTES' )
                                             AND implementation_date IS NOT NULL
                                             AND acd_type                      = 'PROD'
                                             AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
                                             -- AND organization_id               = :p_morg
                   )
            WHERE
                   row_num = 1
     )
   , Item_Sourcing_Category AS
     (
            SELECT *
            FROM
                   (
                                SELECT
                                             e.inventory_item_id
                                           , e.organization_id
                                           , e.ATTRIBUTE_CHAR1 Sourcing_Primary_Category
                                           , e.ATTRIBUTE_CHAR2 Sourcing_Sub_Category
                                           , e.category_code
                                           , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                                                               version_start_date DESC ) AS row_num
                                FROM
                                             EGO_ITEM_EFF_B e
                                WHERE
                                             UPPER(e.context_code) IN ( 'MD_ITEM_SOURCING_CATEGORY' )
                                             AND implementation_date IS NOT NULL
                                             AND acd_type                      = 'PROD'
                                             AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
                                             -- AND organization_id = :p_morg
                   )
            WHERE
                   row_num = 1
     )
   , GTIN_Details AS
     (
            SELECT        *
            FROM
                   (
                                SELECT
                                             e.inventory_item_id
                                           , e.organization_id
                                           , e.attribute_number1 sl_no
                                           , e.attribute_char1   GTIN_No
                                           , e.attribute_char2   pack_type
                                           , e.attribute_char3   base_item
                                           , e.attribute_number2 packaging_level
                                           , e.attribute_char4   cd_logic
                                           , e.attribute_number3 check_digit
                                           , e.attribute_number4 quantity
                                           , e.attribute_number5 height
                                           , e.attribute_number6 width
                                           , e.attribute_number7 LENGTH
                                           , e.attribute_char5   uom_for_dimension
                                           , e.attribute_number8 Unit_Volume
                                           , e.attribute_number9 Unit_Weight
                                           , e.category_code
                                           , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                                                               version_start_date DESC ) AS row_num
                                FROM
                                             EGO_ITEM_EFF_B e
                                WHERE
                                             UPPER(e.context_code) IN ( 'MD_GTIN_DIMENSIONS' )
                                             AND implementation_date IS NOT NULL
                                             AND acd_type                      = 'PROD'
                                             AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
                                             -- AND organization_id               = :p_morg
                   )
     )
   , todetails AS
     (
            SELECT
                   /*+ MATERIALIZE FULL PARALLEL(35) */
                   toh.header_id                                                       toh_header_id
                 , toh.header_number                                                   toh_header_number
                 , toh.creation_date                                                   toh_creation_date
                 , tol.Line_Number                                                     tol_Line_Number
                 , tol.line_id                                                         tol_line_id
                 , tol.currency_code                                                   tol_currency_code
                 , REGEXP_REPLACE (tol.comments , '[^0-9A-Za-z ]+' , ' ')              tol_comments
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
                 ,(tol.attribute_char1
                          || '.'
                          || tol.attribute_char2
                          || '.'
                          || tol.attribute_char3) Unique_ID
                 , tol.attribute_char4            supplier_name -- SxD
                 , tol.attribute_char5            supplier_site -- SxD
                 , tol.attribute_char6            PDC           -- SxD
                 , hrl.location_name              destination_location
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
                   AND
                   (
                          :P_TO_NUM IS NULL
                          OR
                          (
                                 UPPER(toh.header_number) LIKE UPPER('%'
                                        || :P_TO_NUM
                                        || '%')
                          )
                   )
                   AND UPPER(item_src.item_number) LIKE UPPER(:P_ITEM)
                          || '%'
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
     )
   , sub_rct AS
     (
              SELECT
                       /*+ MATERIALIZE FULL PARALLEL(35) */
                       rsh.RECEIPT_NUM                                           RECEIPT_NUM
                     , rsh.shipment_num                                          shipment_num
                     , rsh.EXPECTED_RECEIPT_DATE                                 EXPECTED_RECEIPT_DATE
                     , rsh.COMMENTS                                              COMMENTS
                     , rsh.SPECIAL_HANDLING_CODE                                 SPECIAL_HANDLING_CODE
                     , MIN(rt.transaction_date)                                  receipt_date
                     , rsh.SHIPMENT_HEADER_ID                                    SHIPMENT_HEADER_ID
                     , rt.TRANSFER_ORDER_LINE_ID                                 TRANSFER_ORDER_LINE_ID
                     , SUM(rt.quantity)                                          quantity
                     , SUM(DECODE(transaction_type ,'RECEIVE', rt.quantity , 0)) receive_qty
                     , SUM(DECODE(transaction_type ,'ACCEPT', rt.quantity , 0))  Accept_qty
                     , SUM(DECODE(transaction_type ,'DELIVER', rt.quantity , 0)) deliver_qty
                     , COUNT(DISTINCT rsh.RECEIPT_NUM)                           CountReceipts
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
              GROUP BY
                       rsh.RECEIPT_NUM
                     , rsh.shipment_num
                     , rsh.EXPECTED_RECEIPT_DATE
                     , rsh.SHIPMENT_HEADER_ID
                     , rsh.COMMENTS
                     , rsh.SPECIAL_HANDLING_CODE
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
                   UPPER( hzp.party_name
                          || '-'
                          || wnd.mode_of_transport
                          || '-'
                          || wnd.service_level ) AS shipping_method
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
       , toDet.tol_status_lookup    line_status
       , toDet.toh_creation_date    creation_date
       , sorg.organization_code     sorg_code
       , dorg.organization_code     dorg_code
       , toDet.tol_Line_Number      Line_Number
       , toDet.tol_line_id          line_id
       , toDet.item_src_item_number item_number
       , TRANSLATE(toDet.item_src_description, CHR(10)
                  || CHR(13),' ')                                         description
       , toDet.item_src_planner_code                                      src_pcode
       , toDet.item_src_minimum_order_quantity                            src_moq
       , DECODE (item_src_planning_make_buy_code , 1, 'Make' , 2, 'Buy' ) part_type
       , toDet.fulfillment_status                                         fulfillment_status
       , toDet.TOTAL_TRANSFER_PRICE                                       TOTAL_TRANSFER_PRICE
       , toDet.tol_currency_code                                          currency_code
       , toDet.tol_need_by_date                                           requested_delivery_date
       , toDet.tol_qty_uom_code                                           qty_uom_code
       , toDet.tol_RECEIVED_QTY                                           RECEIVED_QTY
       , toDet.tol_REQUESTED_QTY                                          REQUESTED_QTY
       , toDet.tol_SHIPPED_QTY                                            SHIPPED_QTY
       , toDet.tol_DELIVERED_QTY                                          DELIVERED_QTY
       , toDet.tol_REQUESTED_QTY - COALESCE(toDet.tol_SHIPPED_QTY, 0)     balance_qty
       , toDet.tol_supply_request_reference                               supply_request_reference_no
       , toDet.tol_scheduled_ship_date                                    scheduled_ship_date
       , toDet.destination_location                                       destination_location
       , COALESCE(wnd.delivery_name,'To be Shipped')                      delivery_name
       , wnd.actual_ship_date                                             actual_ship_date
       , wnd.mode_of_transport                                            Transport_Type
       , wnd.service_level                                                Transport_Name
       , wnd.initial_pickup_date                                          initial_pickup_date
       , wnd.packing_slip_number                                          packing_slip_number
         --, NVL(wnd.waybill,wnd.attribute1)             waybill
       , wnd.waybill                                    waybill
       , TO_CHAR(NULL)                                  sorg_commit_date
       , wdd.volume                                     Volume
       , rct.receipt_num                                receipt_num
       , rct.receipt_date                               receipt_date
       , rct.receive_qty                                receive_qty
       , rct.deliver_qty                                deliver_qty
       , rct.EXPECTED_RECEIPT_DATE                      EXPECTED_RECEIPT_DATE
       , rct.COMMENTS                                   COMMENTS
       , rct.SPECIAL_HANDLING_CODE                      SPECIAL_HANDLING_CODE
       , ohq.onhand_qty                                 onhand_qty
       , toDet.tol_SHIPPED_QTY - toDet.tol_RECEIVED_QTY Intransit_Quantity
       , mt.shipping_method                             Ship_Method
       , toDet.container_number                         Container_Number
       , toDet.port_of_shipment                         Port_of_Shipment
       , toDet.port_of_arrival                          Port_of_arrival
       , toDet.freight_forwarder                        Freight_Forwarder
       , toDet.Booking_Number                           Booking_Number
       , toDet.Rate_Shipment_Type                       Rate_Shipment_Type
       , toDet.Container_Size                           Container_Size
       , toDet.Vessel_n_Voyage_Information              Vessel_n_Voyage_Information
       , toDet.po_number                                PO_Number
       , toDet.po_line_number                           PO_Line_Number
       , toDet.po_schedule_number                       PO_Schedule_Number
       , toDet.supplier_name                            Supplier_Name
       , toDet.supplier_site                            Supplier_Site
       , toDet.PDC                                      PDC
       , toDet.Unique_ID                                Unique_ID
         ---------------
       , isc.Sourcing_Primary_Category
       , isc.Sourcing_Sub_Category
       , pa.FSC_Indicator
       , ct.MD_Master_Category Master_Category
       , ct.Licensor           Licensor
       , gd.quantity           Units_per_case
         --sourcing and master product id
       , SI.style_item_number style_item
         --SourcingID
       , soi.related_item_description sourcing_description
       , soi.related_items            sourcing_items
         --MasterProductID
       , mpi.related_item_description MasterProduct_description
       , mpi.related_items            MasterProduct_items
FROM
         todetails                toDet
       , sub_rct                  rct
       , sub_ohq                  ohq
       , inv_org_parameters       sorg
       , inv_org_parameters       dorg
       , wsh_new_deliveries       wnd
       , wsh_delivery_details     wdd
       , wsh_delivery_assignments wda
       , method_tab               mt
       , egp_system_items_vl      mi
       , egp_item_classes_vl      micv
       , GTIN_Details             gd
       , Category                 ct
       , Packaging_Attributes     pa
       , Style_Item               si
       , Sourcing_item            soi
       , MasterProduct_item       mpi
       , Item_Sourcing_Category   isc
WHERE
         1                                         = 1
         AND toDet.tol_source_organization_id      = sorg.organization_id
         AND toDet.tol_destination_organization_id = dorg.organization_id
         AND toDet.toh_header_number               = wdd.sales_order_number (+)
         AND toDet.tol_Line_Number                 = wdd.sales_order_line_number (+)
         AND wdd.delivery_detail_id                = wda.delivery_detail_id(+)
         AND wda.delivery_id                       = wnd.delivery_id (+)
         AND wnd.delivery_id                       = mt.delivery_id(+)
         AND wdd.source_line_type (+)           LIKE 'TRANSFER_ORDER%'
         AND wnd.delivery_name                     = rct.shipment_num (+)
         AND toDet.tol_line_id                     = rct.transfer_order_line_id(+)
         AND toDet.tol_inventory_item_id           = ohq.inventory_item_id(+)
         AND toDet.tol_source_organization_id      = ohq.organization_id (+)
         --item joins
         AND sorg.organization_id             = mi.organization_id
         AND mi.item_catalog_group_id         = micv.item_class_id
         AND toDet.tol_inventory_item_id      = mi.inventory_item_id (+)
         AND toDet.tol_source_organization_id = mi.organization_id (+)
         --GTIN
         AND mi.inventory_item_id = gd.inventory_item_id(+)
         AND mi.master_org_id     = gd.organization_id(+)
         AND micv.item_class_code = gd.category_code (+)
         AND gd.pack_type(+)      = 'Case'
         --md_category
         AND mi.inventory_item_id = ct.inventory_item_id(+)
         AND mi.master_org_id     = ct.organization_id(+)
         AND micv.item_class_code = ct.category_code (+)
         --md_package_attributes
         AND mi.inventory_item_id = PA.inventory_item_id(+)
         AND mi.master_org_id     = PA.organization_id(+)
         AND micv.item_class_code = PA.category_code (+)
         --style_item
         AND mi.inventory_item_id = si.inventory_item_id(+)
         AND mi.master_org_id     = si.organization_id(+)
         -- Sourcing item
         AND mi.inventory_item_id = soi.inventory_item_id(+)
         AND mi.master_org_id = soi.organization_id(+)
         --Master Product ID
         AND mi.inventory_item_id = mpi.inventory_item_id(+)
         AND mi.master_org_id = mpi.organization_id(+)
         --item_sourcing_join
         AND mi.inventory_item_id = isc.inventory_item_id(+)
         AND mi.master_org_id     = isc.organization_id(+)
         AND micv.item_class_code = isc.category_code (+)
         AND
         (
                  :PO_NUMBER IS NULL
                  OR
                  (
                           UPPER(PO_NUMBER) LIKE UPPER('%'
                                    || :PO_NUMBER
                                    || '%')
                  )
         )
         AND
         (
                  :CONTAINER_NUMBER IS NULL
                  OR
                  (
                           UPPER(CONTAINER_NUMBER) LIKE UPPER('%'
                                    || :CONTAINER_NUMBER
                                    || '%')
                  )
         )
         AND
         (
                  (
                           INITCAP(toDet.to_status)
                  )
                  IN (:p_to_Status)
                  OR COALESCE (:p_to_Status,NULL) IS NULL
         )
ORDER BY
         toDet.toh_header_number
       , toDet.tol_line_id
       , wnd.actual_ship_date
       , wnd.delivery_name