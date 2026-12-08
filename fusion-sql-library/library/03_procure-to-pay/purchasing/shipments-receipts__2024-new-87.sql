-- ============================================================
-- REPORT  : Shipments Receipts (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGO_ITEM_EFF_B, EGP_CATEGORIES_B, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, FUN_FIN_BUSINESS_UNITS_V, HR_LOCATIONS, HZ_PARTIES, INV_ORG_PARAMETERS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, INV_UNITS_OF_MEASURE_VL, PO_ACTION_HISTORY, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINE_LOCATIONS_ARCHIVE_ALL, PO_LINES_ALL, PO_LOOKUP_CODES, PO_ORIG_LINE_LOCATIONS, PO_ORIG_LINE_LOCATIONS_ALL_V, PO_VERSIONS, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_ACTUAL_CARGO_READY_FROM_DATE, :P_ACTUAL_CARGO_READY_TO_DATE, :P_ACTUAL_SHIP_FROM_DATE, :P_ACTUAL_SHIP_TO_DATE, :P_AGREEMENT_NUMBER, :P_COMMITTED_SHIP_FROM_DATE, :P_COMMITTED_SHIP_TO_DATE, :P_CONTAINER_NUMBER, :P_EXPECTED_RECEIPT_FROM_DATE, :P_EXPECTED_RECEIPT_TO_DATE, :P_FULFILLMENT_STATUS, :P_HEADER_STATUS, :P_ITEM, :P_PO_CREATION_FROM_DATE, :P_PO_CREATION_TO_DATE, :P_PO_NUMBER, :P_SHIPMENT_NUMBER, :P_SSTATUS, :P_SUPPLIER, :P_SUPPLIER_SITE, :P_TO_NUMBER, :P_TO_STATUS
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 87.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--  Change Log
--  **********************************************************************
--  Date       Author             Issue#/Ticket                      Change
--  11May22   Uday               ERP-ITSM-0243            Oracle Full Cycle Report Error, Receipt line level join added
--  12May22   Uday                  NVL(OCSD)                  	
--  24-05-22  Varun                 ERP-ITSM-0371   added attribute14 from po_line_locations
-- 07-Jun-22  Uday    ERP-ITSM-0466, ERP-ITSM-0422    Purchase Order (Direct) Report ability to filter report by category
-- There are 13 lines are duplicated in PO direct details report, please help do analysis and fix it
-- **********************************************************************
--select Count(*) from (
-- Melissa and Doug PO Direct list
With Packaging_Attributes AS
        (
                SELECT
                        *
                FROM
                        (
                                SELECT
                                        e.inventory_item_id
                                      , e.organization_id
                                      , e.attribute_char1 FSC_Indicator
                                      , e.category_code
                                      , ROW_NUMBER() OVER
                                                          (
                                                                  PARTITION BY organization_id
                                                                        ,inventory_item_id
                                                                  ORDER BY version_start_date DESC
                                                          )
                                        AS row_num
                                FROM
                                        EGO_ITEM_EFF_B e
                                WHERE
                                        UPPER(e.context_code) IN ( 'MD_PACKAGING_ATTRIBUTES' )
                                AND     implementation_date IS NOT NULL
                                AND     acd_type = 'PROD'
                                AND     SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
                                -- AND organization_id               = :p_morg )
                WHERE
                        row_num = 1 )
      ,sub_rct_po AS
        (
                SELECT DISTINCT
                        MAX(listagg(DISTINCT(rt.transaction_date),',' ON OVERFLOW TRUNCATE '~~~') within GROUP (ORDER BY rt.PO_LINE_LOCATION_ID)) OVER
                                                                                                                                                       (
                                                                                                                                                               PARTITION BY rt.PO_LINE_LOCATION_ID
                                                                                                                                                       )
                        receipt_date
                      ,listagg(DISTINCT(rsh.PACKING_SLIP),', ' ON OVERFLOW TRUNCATE '~~~') within GROUP (ORDER BY rt.PO_LINE_LOCATION_ID) OVER
                                                                                                                                               (
                                                                                                                                                       PARTITION BY rt.PO_LINE_LOCATION_ID
                                                                                                                                               )
                        PACKING_SLIP
                      , rt.PO_LINE_LOCATION_ID
                FROM
                        RCV_SHIPMENT_HEADERS rsh
                      , RCV_SHIPMENT_LINES rsl
                      , RCV_TRANSACTIONS rt
                WHERE
                        1                      = 1
                AND     rsh.SHIPMENT_HEADER_ID = rsl.SHIPMENT_HEADER_ID
                AND     rsl.SHIPMENT_HEADER_ID = rt.SHIPMENT_HEADER_ID
                AND     rsl.SHIPMENT_LINE_ID   = rt.SHIPMENT_LINE_ID
                and     TRANSACTION_TYPE       = 'RECEIVE'
                        -- and rt.po_LINE_LOCATION_ID=3833
                        -- and rt.TRANSFER_ORDER_LINE_ID=88002
                GROUP BY
                        rt.PO_LINE_LOCATION_ID
                      ,rsh.PACKING_SLIP
                      ,rt.transaction_date )
                    , sub_rct AS
        (
                SELECT DISTINCT
                        -- /*+ MATERIALIZE FULL PARALLEL(35) */
                        listagg(DISTINCT(rsh.RECEIPT_NUM), ', ')within GROUP(ORDER BY rt.TRANSFER_ORDER_LINE_ID) RECEIPT_NUM
                      ,listagg(DISTINCT(rsh.EXPECTED_RECEIPT_DATE), chr(9))within GROUP(ORDER BY rt.TRANSFER_ORDER_LINE_ID) EXPECTED_RECEIPT_DATE
                      , Max(listagg(DISTINCT(rt.transaction_date),', ' ON OVERFLOW TRUNCATE '~~~') within GROUP (ORDER BY rt.TRANSFER_ORDER_LINE_ID)) OVER
                                                                                                                                                           (
                                                                                                                                                                   PARTITION BY rt.TRANSFER_ORDER_LINE_ID
                                                                                                                                                           )
                        receipt_date
                      , rt.TRANSFER_ORDER_LINE_ID TRANSFER_ORDER_LINE_ID
                      ,rsh.shipment_num
                FROM
                        RCV_SHIPMENT_HEADERS rsh
                      , RCV_SHIPMENT_LINES rsl
                      , RCV_TRANSACTIONS rt
                WHERE
                        1                      = 1
                AND     rsh.SHIPMENT_HEADER_ID = rsl.SHIPMENT_HEADER_ID
                AND     rsl.SHIPMENT_HEADER_ID = rt.SHIPMENT_HEADER_ID(+)
                AND     rsl.SHIPMENT_LINE_ID   = rt.SHIPMENT_LINE_ID(  +)
                        -- AND rt.TRANSFER_ORDER_LINE_ID=88002
                GROUP BY
                        rsh.RECEIPT_NUM
                      , rt.TRANSFER_ORDER_LINE_ID
                      ,rsh.shipment_num
                      ,rt.transaction_date )
                    , todetails AS
        (
                SELECT
                        /*+ MATERIALIZE FULL PARALLEL(35) */
                        toh.header_id toh_header_id
                      , toh.header_number toh_header_number
                      , toh.creation_date toh_creation_date
                      , tol.creation_date tol_creation_date
                      , tol.Line_Number tol_Line_Number
                      , tol.line_id tol_line_id
                      , tol.currency_code tol_currency_code
                      , REGEXP_REPLACE
                        (tol.comments , '[^0-9A-Za-z ]+' , ' ') tol_comments
                      , tol.need_by_date tol_need_by_date
                      , tol.attribute_char1 tol_attribute_char1
                      , tol.attribute_date2 tol_attribute_date2
                      , tol.attribute_date1 tol_attribute_date1
                      , iuom.unit_of_measure tol_qty_uom_code
                      , tol.RECEIVED_QTY tol_RECEIVED_QTY
                      , tol.REQUESTED_QTY tol_REQUESTED_QTY
                      , tol.SHIPPED_QTY tol_SHIPPED_QTY
                      , tol.DELIVERED_QTY tol_DELIVERED_QTY
                      , tol.source_organization_id tol_source_organization_id
                      , tol.destination_organization_id tol_destination_organization_id
                      , tol.status_lookup tol_status_lookup
                      , tol.inventory_item_id tol_inventory_item_id
                      , tol.supply_order_reference_number tol_supply_request_reference
                      , tol.scheduled_ship_date tol_scheduled_ship_date
                      , item_src.item_number item_src_item_number
                      , item_src.inventory_item_id item_src_inventory_item_id
                      , item_src.organization_id item_src_organization_id
                      , item_src.description item_src_description
                      , item_src.planner_code item_src_planner_code
                      , item_src.planning_make_buy_code item_src_planning_make_buy_code
                      , item_src.minimum_order_quantity item_src_minimum_order_quantity
                      ,(inv_transaction_inquiry_pub.get_to_header_status(toh.Header_id)) to_status
                      ,(inv_transaction_inquiry_pub.get_to_fulfillment_status(tol.Line_id)) fulfillment_status
                      ,(inv_transaction_inquiry_pub.get_to_line_total_price(tol.Line_id)) TOTAL_TRANSFER_PRICE
                      , toh.attribute_char1 TO_container_number -- SxD
                      , toh.attribute_char2 port_of_shipment    -- SxD
                      , toh.attribute_char3 port_of_arrival     -- SxD
                      , toh.attribute_char4 freight_forwarder   -- SxD
                      , toh.attribute_char5 Booking_Number
                      , toh.attribute_char6 Rate_Shipment_Type
                      , toh.attribute_char7 Container_Size
                      , toh.attribute_char8 Vessel_n_Voyage_Information
                      , tol.attribute_char1 po_number         -- SxD
                      , tol.attribute_char2 po_line_number    -- SxD
                      , tol.attribute_char3 po_schedule_number-- SxD
                      ,(tol.attribute_char1
                        ||      '.'
                        ||      tol.attribute_char2
                        ||      '.'
                        ||      tol.attribute_char3) Unique_ID
                      , tol.attribute_char4 supplier_name    -- SxD
                      , tol.attribute_char5 TO_supplier_site -- SxD
                      , tol.attribute_char6 TO_PDC           -- SxD
                      , hrl.location_name destination_location
                        --, toh.attribute_char1                                           toh_attribute_char1
                        --, toh.attribute_char2                                           toh_attribute_char2
                        --, REGEXP_REPLACE (toh.attribute_char3 , '[^0-9A-Za-z ]+' , ' ') spl_inst
                FROM
                        inv_transfer_order_headers toh
                      , inv_transfer_order_lines tol
                      , egp_system_items_vl item_src
                      , hr_locations hrl
                      , inv_units_of_measure_vl iuom
                WHERE
                        1                           =1
                AND     tol.header_id               = toh.header_id
                AND     tol.inventory_item_id       = item_src.inventory_item_id
                AND     tol.source_organization_id  = item_src.organization_id
                AND     tol.destination_location_id = hrl.location_id
                AND     tol.qty_uom_code            = iuom.uom_code(+)
                and     TOL.STATUS_LOOKUP           != 'CANCELED' )
      , string AS
        (
                SELECT
                        rsh.shipment_num
                      , rsh.EXPECTED_RECEIPT_DATE
                      , rsh.comments orig_comments
                      , lvl lvl
                      , REGEXP_SUBSTR(rsh.comments, '[^'
                        ||      CHR(10)
                        ||      ']+' , 1, lvl) AS sstrings
                FROM
                        rcv_shipment_headers rsh
                      , (
                                SELECT
                                        level lvl
                                FROM
                                        dual
                                CONNECT BY level < = 8 ) WHERE 1 =1
                        AND rsh.comments IS NOT NULL
                        AND REGEXP_SUBSTR(rsh.comments, '[^'
                        ||      CHR(10)
                        ||      ']+' , 1, lvl) IS NOT NULL ) , clense AS
        (
                SELECT
                        shipment_num
                      , EXPECTED_RECEIPT_DATE
                      , sstrings
                      ,
                        CASE
                        WHEN
                                instr(sstrings,'[') <> 0
                        THEN
                                SUBSTR(sstrings,instr(sstrings,'[')+1,instr(sstrings,']')-instr(sstrings,'[')-1)
                        ELSE
                                NULL
                        END content
                FROM
                        string ) , cont_notes AS
        (
                SELECT
                        shipment_num
                      , EXPECTED_RECEIPT_DATE
                      , MAX (
                                CASE
                                WHEN
                                        instr(UPPER(sstrings),'CPAD') > 0
                                THEN
                                        content
                                ELSE
                                        NULL
                                END ) str_CPAD
                      , MAX (
                                CASE
                                WHEN
                                        instr(UPPER(sstrings),'APAD') > 0
                                THEN
                                        content
                                ELSE
                                        NULL
                                END ) str_apad
                      , MAX (
                                CASE
                                WHEN
                                        ( instr(UPPER(sstrings),'CONTAINER #') > 0
                                        OR instr(UPPER(sstrings),'CONTAINER#') > 0 )
                                THEN
                                        content
                                ELSE
                                        NULL
                                END ) str_container
                      , MAX (
                                CASE
                                WHEN
                                        instr(UPPER(sstrings),'VOYAGE') > 0
                                THEN
                                        content
                                ELSE
                                        NULL
                                END ) str_voyage
                      , MAX (
                                CASE
                                WHEN
                                        instr(UPPER(sstrings),'NOTES') > 0
                                THEN
                                        content
                                ELSE
                                        NULL
                                END ) str_notes
                      , MAX (
                                CASE
                                WHEN
                                        instr(UPPER(sstrings),'TRUCKER') > 0
                                THEN
                                        content
                                ELSE
                                        NULL
                                END ) str_trucker
                      , MAX (
                                CASE
                                WHEN
                                        instr(UPPER(sstrings),'PRIORITY') > 0
                                THEN
                                        content
                                ELSE
                                        NULL
                                END ) str_priority
                FROM
                        clense
                WHERE
                        1 =1
                AND     content IS NOT NULL
                GROUP BY
                        shipment_num
                      , EXPECTED_RECEIPT_DATE ) , transfer_order AS
        (
                select
                        *
                from
                        (
                                SELECT
                                        /*+ FULL PARALLEL(35) */
                                        toDet.toh_header_id header_id
                                      , toDet.toh_header_number header_number
                                      , toDet.to_status to_status
                                      , toDet.tol_status_lookup line_status
                                      , toDet.toh_creation_date TO_creation_date
                                      , sorg.organization_code sorg_code
                                      , dorg.organization_code dorg_code
                                      , toDet.tol_Line_Number Line_Number
                                      , toDet.tol_line_id line_id
                                      , toDet.item_src_item_number item_number
                                      , TRANSLATE(toDet.item_src_description, CHR(10)
                                        ||      CHR(13),' ') description
                                                       , toDet.item_src_planner_code src_pcode
                                                       , toDet.item_src_minimum_order_quantity src_moq
                                                       , DECODE (item_src_planning_make_buy_code
                                                       , 1, 'Make'
                                                      , 2, 'Buy' ) part_type
                                      , toDet.fulfillment_status fulfillment_status
                                      , toDet.TOTAL_TRANSFER_PRICE TOTAL_TRANSFER_PRICE
                                      , toDet.tol_currency_code currency_code
                                      , toDet.tol_need_by_date requested_delivery_date
                                      , toDet.tol_qty_uom_code qty_uom_code
                                      , toDet.tol_RECEIVED_QTY RECEIVED_QTY
                                      , toDet.tol_REQUESTED_QTY REQUESTED_QTY
                                      , toDet.tol_SHIPPED_QTY SHIPPED_QTY
                                      , toDet.tol_DELIVERED_QTY DELIVERED_QTY
                                      , toDet.tol_REQUESTED_QTY - COALESCE(toDet.tol_SHIPPED_QTY, 0) balance_qty
                                      , toDet.tol_supply_request_reference supply_request_reference_no
                                      , toDet.tol_scheduled_ship_date scheduled_ship_date
                                      , toDet.destination_location destination_location
                                      , COALESCE(wnd.delivery_name,'To be Shipped') delivery_name
                                      , wnd.actual_ship_date actual_ship_date
                                      , wnd.mode_of_transport Transport_Type
                                      , wnd.service_level Transport_Name
                                      , wnd.initial_pickup_date initial_pickup_date
                                      , wnd.packing_slip_number packing_slip_number
                                        --, NVL(wnd.waybill,wnd.attribute1)             waybill
                                      , wnd.waybill waybill
                                      , TO_CHAR(NULL) sorg_commit_date
                                      , wdd.volume Volume
                                      , toDet.tol_SHIPPED_QTY - toDet.tol_RECEIVED_QTY Intransit_Quantity
                                      , toDet.TO_container_number TO_Container_Number
                                      , toDet.port_of_shipment Port_of_Shipment
                                      , toDet.port_of_arrival Port_of_arrival
                                      , toDet.freight_forwarder Freight_Forwarder
                                      , toDet.Booking_Number Booking_Number
                                      , toDet.Rate_Shipment_Type Rate_Shipment_Type
                                      , toDet.Container_Size Container_Size
                                      , toDet.Vessel_n_Voyage_Information Vessel_n_Voyage_Information
                                      , toDet.po_number PO_Number
                                      , toDet.po_line_number PO_Line_Number
                                      , toDet.po_schedule_number PO_Schedule_Number
                                      , toDet.supplier_name Supplier_Name
                                      , toDet.TO_supplier_site TO_Supplier_Site
                                      , toDet.TO_PDC TO_PDC
                                      , toDet.Unique_ID Unique_ID
                                      , cn.str_CPAD
                                      , cn.str_apad
                                      , nvl(cn.str_container,toDet.TO_container_number) str_container
                                      , nvl(cn.str_voyage,toDet.Vessel_n_Voyage_Information) str_voyage
                                      , cn.str_notes
                                      , cn.str_trucker
                                      , cn.str_priority
                                        -- , cn.EXPECTED_RECEIPT_DATE
                                      , pa.FSC_Indicator
                                      , rct.receipt_num receipt_num
                                        -- , rct.receipt_date receipt_date
                                        -- , rct.receive_qty  receive_qty
                                        -- , rct.deliver_qty                                deliver_qty
                                        -- , rct.EXPECTED_RECEIPT_DATE EXPECTED_RECEIPT_DATE
                                      ,(substr((to_char(to_date(rct.receipt_date,'YYYY-MM-DD'),'DD-MM-YYYY')), 1, 3)
                                        ||      decode(substr((to_char(to_date(rct.receipt_date,'YYYY-MM-DD'),'DD-MM-YYYY')), 4, 2)
                                                                                                                                       , 1,'Jan'
                                                      ,2                                                                                 ,'Feb'
                                                              ,3                                                                         ,'Mar'
                                                                      ,4                                                                 ,'Apr'
                                                                              ,5                                                         ,'May'
                                                                                      ,6                                                 ,'Jun'
                                                                                              ,7                                         ,'Jul'
                                                                                                      ,8                                 ,'Aug'
                                                                                                              ,9                         ,'Sep'
                                                                                                                      ,10                ,'Oct'
                                                                                                                              ,11        ,'Nov'
                                                                                                                                      ,12,'Dec')
                                        ||      substr((to_char(to_date(rct.receipt_date,'YYYY-MM-DD'),'DD-MM-YYYY')), 6, 5)) receipt_date
                                      ,(substr((to_char(to_date(rct.EXPECTED_RECEIPT_DATE,'YYYY-MM-DD'),'DD-MM-YYYY')), 1, 3)
                                        ||      decode(substr((to_char(to_date(rct.EXPECTED_RECEIPT_DATE,'YYYY-MM-DD'),'DD-MM-YYYY')), 4, 2)
                                                                                                                                       , 1,'Jan'
                                                      ,2                                                                                 ,'Feb'
                                                              ,3                                                                         ,'Mar'
                                                                      ,4                                                                 ,'Apr'
                                                                              ,5                                                         ,'May'
                                                                                      ,6                                                 ,'Jun'
                                                                                              ,7                                         ,'Jul'
                                                                                                      ,8                                 ,'Aug'
                                                                                                              ,9                         ,'Sep'
                                                                                                                      ,10                ,'Oct'
                                                                                                                              ,11        ,'Nov'
                                                                                                                                      ,12,'Dec')
                                        ||      substr((to_char(to_date(rct.EXPECTED_RECEIPT_DATE,'YYYY-MM-DD'),'DD-MM-YYYY')), 6, 5)) EXPECTED_RECEIPT_DATE
                                      , todet.tol_creation_date STO_line_creation_date
                                FROM
                                        todetails toDet
                                      , sub_rct rct
                                        -- , sub_ohq                  ohq
                                      , inv_org_parameters sorg
                                      , inv_org_parameters dorg
                                      , wsh_new_deliveries wnd
                                      , wsh_delivery_details wdd
                                      , wsh_delivery_assignments wda
                                        -- , method_tab               mt
                                      , egp_system_items_vl mi
                                      , egp_item_classes_vl micv
                                        -- , GTIN_Details             gd
                                        -- , Category                 ct
                                      , Packaging_Attributes pa
                                        -- , Style_Item               si
                                        -- , Sourcing_item            soi
                                        -- , MasterProduct_item       mpi
                                        -- , Item_Sourcing_Category   isc
                                      , cont_notes cn -- Split strings of shipment header comments
                                WHERE
                                        1                                     = 1
                                AND     toDet.tol_source_organization_id      = sorg.organization_id
                                AND     toDet.tol_destination_organization_id = dorg.organization_id
                                AND     toDet.toh_header_number               = wdd.sales_order_number (     +)
                                AND     toDet.tol_Line_Number                 = wdd.sales_order_line_number (+)
                                AND     wdd.delivery_detail_id                = wda.delivery_detail_id(      +)
                                AND     wda.delivery_id                       = wnd.delivery_id (            +)
                                        -- AND wnd.delivery_id                       = mt.delivery_id(+)
                                AND     toDet.tol_line_id                                 = rct.transfer_order_line_id(                       +)
                                AND     wdd.source_line_type (                                                +) LIKE 'TRANSFER_ORDER%'
                                AND     wnd.delivery_name                                 = rct.shipment_num (+)
                                AND     wnd.delivery_name                                 = cn.shipment_num ( +)
                                        --item joins
                                AND     sorg.organization_id             = mi.organization_id
                                AND     mi.item_catalog_group_id         = micv.item_class_id
                                AND     toDet.tol_inventory_item_id      = mi.inventory_item_id (+)
                                AND     toDet.tol_source_organization_id = mi.organization_id (  +)
                                AND     mi.inventory_item_id             = PA.inventory_item_id( +)
                                AND     mi.master_org_id                 = PA.organization_id(   +)
                                AND     micv.item_class_code             = PA.category_code (    +) )
                WHERE
                        1=1
                -- row_num = 1
        ) , Supplier_Details AS
        (
                SELECT
                        hp.party_name
                      , ss.vendor_site_code
                      , s.vendor_id
                      , ss.vendor_site_id
                FROM
                        poz_suppliers s
                      , hz_parties hp
                      , poz_supplier_sites_all_m ss
                WHERE
                        1                         =1
                AND     s.party_id                = hp.party_id
                AND     ss.vendor_id              = s.vendor_id
                AND     s.vendor_type_lookup_code != 'INDIRECT' ) , PO_ORIG_LINE_LOCATIONS AS
        (
                SELECT
                        PO_HEADER_ID
                      , LINE_LOCATION_ID
                      , (
                                SELECT
                                        MIN(PROMISED_DATE)
                                FROM
                                        PO_LINE_LOCATIONS_ARCHIVE_ALL pllaa
                                WHERE
                                        pllaa.ENTITY_CO_DISPOSITION = 'ACCEPTED'
                                AND     POLLV.LINE_LOCATION_ID      = pllaa.LINE_LOCATION_ID
                                AND     pllaa.FROM_CO_SEQ           =
                                        (
                                                SELECT
                                                        MIN(FROM_CO_SEQ)
                                                FROM
                                                        PO_LINE_LOCATIONS_ARCHIVE_ALL plla
                                                WHERE
                                                        plla.LINE_LOCATION_ID      = pllaa.LINE_LOCATION_ID
                                                AND     plla.ENTITY_CO_DISPOSITION = 'ACCEPTED'
                                                AND     plla.PROMISED_DATE IS NOT NULL ) ) PROMISED_DATE
                      , POLLV.promised_date xx_promised_date
                FROM
                        PO_ORIG_LINE_LOCATIONS_ALL_V POLLV ) , Reject_notes AS
        (
                SELECT
                        note
                      , ACTION_CODE
                      , ACTION_DATE
                      , OBJECT_ID     -- pha.po_header_id
                      , po_version_id -- pha.CURRENT_VERSION_ID
                FROM
                        po_action_history pah_final
                WHERE
                        1            =1
                AND     sequence_num =
                        (
                                SELECT
                                        CASE
                                        WHEN
                                                pah1.action_code IN ('REJECT')
                                        THEN
                                                sequence_num
                                        ELSE
                                                sequence_num+1
                                        END new_sequence_num
                                FROM
                                        po_action_history pah1
                                WHERE
                                        pah1.sequence_num =
                                        (
                                                SELECT
                                                        MAX(sequence_num)
                                                FROM
                                                        po_action_history pah2
                                                WHERE
                                                        pah1.object_id   = pah2.object_id
                                                AND     action_code      = 'REJECT'
                                                AND     object_type_code = 'PO' )
                                AND     pah1.action_code IN ('REJECT')
                                AND     pah1.object_type_code = 'PO'
                                AND     pah1.object_id        = pah_final.object_id )
                        -- and pah_final.object_id        = 300000009334801 -- PO_HEADER_ID
                        -- and pah_final.po_version_id    = 300000009334856-- CURRENT_VERSION_ID
                AND     pah_final.object_type_code = 'PO' )
        SELECT
                *
        FROM
                (
                        SELECT
                                bu.bu_name PROC_BU
                              , bu.bu_id org_id
                              , ph.creation_date
                              , (
                                        SELECT
                                                sl.display_name
                                        FROM
                                                po_doc_style_lines_tl sl
                                        WHERE
                                                ph.style_id         = sl.style_id
                                        AND     sl.document_subtype = 'STANDARD'
                                        AND     sl.LANGUAGE         = 'US' ) PO_DOC_STYLE
                              , sd.party_name SUPPLIER
                              , sd.vendor_site_code SUPPLIER_SITE
                              , ph.segment1 PO
                              , pl.line_num PO_LINE_NUM
                              , (
                                        SELECT
                                                plc.DISPLAYED_FIELD
                                        FROM
                                                PO_LOOKUP_CODES PLC
                                        WHERE
                                                PLC.LOOKUP_TYPE    = 'ORDER_STATUS'
                                        AND     PH.document_STATUS = PLC.LOOKUP_CODE(+) ) PO_STATUS
                              , (
                                        SELECT
                                                plc.DISPLAYED_FIELD
                                        FROM
                                                PO_LOOKUP_CODES PLC
                                        WHERE
                                                PLC.LOOKUP_TYPE = 'ORDER_LINE_STATUS'
                                        AND     PL.LINE_STATUS  = PLC.LOOKUP_CODE(+) ) PO_LINE_STATUS
                              , (
                                        SELECT
                                                item_number
                                        FROM
                                                egp_system_items_b esi
                                        WHERE
                                                esi.inventory_item_id = pl.item_id
                                        AND     esi.organization_id   = pll.ship_to_organization_id ) ITEM
                              , TRANSLATE(pl.item_description,CHR(10)
                                ||      CHR(11)
                                ||      CHR(13),' ') ITEM_DESC
                              , TO_NUMBER(Pll.quantity) QTY
                              , (
                                        SELECT
                                                SHIPPING_UOM.UNIT_OF_MEASURE
                                        FROM
                                                INV_UNITS_OF_MEASURE_VL SHIPPING_UOM
                                        WHERE
                                                1            =1
                                        AND     pll.uom_code = SHIPPING_UOM.UOM_CODE ) UOM
                              , (
                                        SELECT
                                                c.category_code
                                        FROM
                                                egp_categories_b c
                                        WHERE
                                                c.category_id = pl.category_id ) CATEGORY
                              , NVL(pll.quantity_shipped,0) QTY_SHIPPED
                              , NVL(pll.quantity_received,0) QTY_RCVD
                              , NVL(pll.quantity_accepted,0) QTY_ACCEPTED
                              , NVL(pll.quantity_rejected,0) QTY_REJECT
                              , NVL(pll.quantity_billed,0) QTY_BILLED
                              , NVL(pll.quantity_cancelled,0) QTY_CANCELLED
                              , pll.Need_By_Date Planned_Ship_Date
                              , pll.Promised_Date
                              , nvl(pll.attribute_date6, (
                                        SELECT
                                                pll.promised_date
                                        FROM
                                                po_orig_line_locations_all_v pollav
                                        WHERE
                                                pollav.line_location_id = pll.line_location_id ) ) Original_Committed_Ship_Date
                              , sorg.organization_code SHIP_TO_ORG
                              , sorg.organization_id SHIP_TO_ORG_ID
                              , pll.ship_to_location_id
                              , to_number(pl.unit_price) UNIT_PRICE
                              , ph.currency_code CURR_CODE
                              , pll.shipment_num SHIP_NUM
                              , ( ph.segment1
                                ||      '.'
                                ||      pl.line_num
                                ||      '.'
                                ||      pll.shipment_num ) schedule_line_number
                              , (
                                        SELECT
                                                pha.segment1
                                        FROM
                                                po_headers_all pha
                                        WHERE
                                                pha.po_header_id = pl.from_header_id ) AGREEMENT
                              , (
                                        SELECT
                                                pla.line_num
                                        FROM
                                                po_lines_all pla
                                        WHERE
                                                1              =1
                                        AND     pla.po_line_id = pl.FROM_LINE_ID ) AGREEMENT_LINE_NUM
                                    , DECODE(PLL.MATCHING_BASIS
                                      , 'QUANTITY', NVL(Pll.quantity ,0)*NVL(pl.unit_price,0)
                                              , PLL.AMOUNT) value
                                --, pll.amount amount
                              , (
                                        SELECT
                                                plc.DISPLAYED_FIELD
                                        FROM
                                                PO_LOOKUP_CODES PLC
                                        WHERE
                                                PLC.LOOKUP_TYPE     = 'ORDER_SCHEDULE_STATUS'
                                        AND     PLL.SCHEDULE_STATUS = PLC.LOOKUP_CODE(+) ) SCHEDULE_STATUS
                                --, pll.schedule_status
                              , (
                                        SELECT
                                                plc.displayed_field
                                        FROM
                                                po_lookup_codes plc
                                        WHERE
                                                lookup_type               = 'DESTINATION TYPE'
                                        AND     enabled_flag              = 'Y'
                                        AND     PLL.destination_type_code = plc.lookup_code(+) ) destination_type
                              , pll.last_update_date
                              , pll.last_updated_by      ----------------------------------------------------------
                              , PLL.LINE_LOCATION_ID
                              , ph.attribute1 "Legacy System PO Number"
                              , ph.attribute2 "Legacy user PO Number"
                              , ph.attribute3 "Legacy Customer Number"
                              , ph.attribute4 "Legacy Customer Name"
                              , ph.attribute5 "Legacy Customer PO"
                              , ph.attribute6 "Import Source"
                              , ph.attribute7 "Legacy Warehouse ID"
                              , ph.attribute_date1 Ship_window_start_date
                              , ph.attribute_date2 Ship_window_end_date
                              , ph.attribute_date3 BlueRidge_Order_Date
                              , pl.attribute_date1 Planned_Arrival_Date
                              , pll.attribute_date1 Material_ready_Date_at_Supplier
                              , pll.attribute_date2 Production_Start_Date
                              , pll.attribute_date3 Production_End_Date
                              , pll.attribute_date4 Actual_Cargo_Ready_Date
                                -- , pll.attribute_date4-7 Signed_Actual_Cargo_Ready_Date
                              , pll.attribute_date5 QAP_Date
                              , pll.attribute1 "QAP Status Flag"
                              , pll.attribute2 "Freight Forwarder"
                              , pll.attribute3 PO_Container_Number
                              , pll.attribute4 "Port Of Arrival"
                              , pll.attribute5 "Port Of Shipment"
                              , pll.attribute6 "PDC"
                              , pll.attribute7 "Booking Number"
                              , pll.attribute8 "Rate Shipment Type"
                              , pll.attribute9 "Vessel & Voyage Information"
                              , pll.attribute_date6 QAP_Accept_Date
                              , pll.attribute_date7 QAP_Reject_or_Hold_Date
                              , nvl(pll.attribute_date6-7,ORIG.PROMISED_DATE-7) Signed_Actual_Cargo_Ready_Date
                              , (
                                        select
                                                max(pah.ACTION_DATE)
                                        from
                                                po_action_history pah
                                        WHERE
                                                1 =1
                                                -- and PH.CURRENT_VERSION_ID    = pah.PO_VERSION_ID
                                        and     pah.object_id            = ph.po_header_id
                                        and     pah.object_type_code     = 'PO'
                                        and     pah.OBJECT_SUB_TYPE_CODE = 'STANDARD'
                                        and     pah.ACTION_CODE          ='COMMUNICATION' ) communication_date
                              , (
                                        SELECT
                                                Version.CHANGE_ORDER_DESC
                                        FROM
                                                PO_VERSIONS Version
                                        WHERE
                                                PH.CURRENT_VERSION_ID = Version.VERSION_ID
                                        AND     PH.PO_HEADER_ID       = Version.PO_HEADER_ID
                                        AND     rownum                = 1
                                        AND     Version.CHANGE_ORDER_DESC IS NOT NULL ) edit_comments
                              , RN.note reject_comments
                              , PH.NOTE_TO_VENDOR notes_to_supplier
                              , PLL.attribute14 delay_reason
                              , rct_po.Packing_slip
                                -- , rct_po.receipt_date reporting_Actual_ship_date
                              ,(substr((to_char(to_date(rct_po.receipt_date,'YYYY-MM-DD'),'DD-MM-YYYY')), 1, 3)
                                ||      decode(substr((to_char(to_date(rct_po.receipt_date,'YYYY-MM-DD'),'DD-MM-YYYY')), 4, 2)
                                                                                                                               , 1,'Jan'
                                              ,2                                                                                 ,'Feb'
                                                      ,3                                                                         ,'Mar'
                                                              ,4                                                                 ,'Apr'
                                                                      ,5                                                         ,'May'
                                                                              ,6                                                 ,'Jun'
                                                                                      ,7                                         ,'Jul'
                                                                                              ,8                                 ,'Aug'
                                                                                                      ,9                         ,'Sep'
                                                                                                              ,10                ,'Oct'
                                                                                                                      ,11        ,'Nov'
                                                                                                                              ,12,'Dec')
                                ||      substr((to_char(to_date(rct_po.receipt_date,'YYYY-MM-DD'),'DD-MM-YYYY')), 6, 5)) reporting_Actual_ship_date
                        FROM
                                po_headers_all PH
                              , po_lines_all PL
                              , po_line_locations_all PLL
                              , fun_fin_business_units_v bu
                              , inv_org_parameters sorg
                              , egp_system_items_vl mi
                              , Supplier_Details sd
                              , PO_ORIG_LINE_LOCATIONS ORIG
                              , Reject_notes RN
                              , sub_rct_po rct_po
                        WHERE
                                1                           =1      ------------------------
                        AND     PH.po_header_id             = PL.po_header_id
                        AND     pl.po_line_id               = pll.po_line_id
                        AND     pll.po_header_id            = ph.po_header_id
                        AND     bu.bu_id                    = pll.prc_bu_id
                        AND     ph.type_lookup_code         <> 'BLANKET'
                        AND     pll.ship_to_organization_id = sorg.organization_id(+)
                                -----------item joins
                        AND     sorg.organization_id(+)  = mi.organization_id
                        AND     mi.inventory_item_id(+)  = pl.item_id
                        AND     mi.organization_id(  +)  = pll.ship_to_organization_id
                        AND     ph.vendor_site_id        = sd.vendor_site_id
                        AND     ph.vendor_id             = sd.vendor_id
                        AND     ORIG.LINE_LOCATION_ID(                                +) = pll.LINE_LOCATION_ID
                        AND     ph.po_header_id          = RN.OBJECT_id(              +)
                        AND     ph.CURRENT_VERSION_ID    = RN.po_version_id(          +)
                        AND     pll.line_location_id     = rct_po.PO_LINE_LOCATION_ID(+)
                                -- AND pll.PO_line_id           = rct_po.PO_line_id(+)
                                -- AND pll.PO_Header_id         = rct_po.PO_Header_id(+)
                                -- AND RN.note        is not null
                                -- AND rct.receipt_date IS NOT NULL
                                -- AND PH.NOTE_TO_VENDOR is not null
                        AND     (
                                        (
                                                INITCAP(pll.schedule_status) ) IN (:P_SStatus)
                                OR COALESCE (:P_SStatus,NULL) IS NULL )
                        and     (
                                        (
                                                TRUNC(ph.creation_date) ) BETWEEN NVL(:P_PO_CREATION_FROM_DATE, TRUNC(ph.creation_date))
                                AND NVL(:P_PO_CREATION_TO_DATE, TRUNC(ph.creation_date))
                                OR (
                                                :P_PO_CREATION_FROM_DATE is NULL
                                        AND :P_PO_CREATION_TO_DATE is NULL
                                        AND ph.creation_date is NULL ) ) ) t
              , transfer_order
        WHERE
                1                           =1
        AND     category                    ='Purchasing'
        and     transfer_order.unique_id(+) = t.schedule_line_number
        AND     (
                        (
                                INITCAP(t.PO_STATUS) ) IN (:P_Header_Status)
                OR COALESCE (:P_Header_Status,NULL) IS NULL )
        AND     (
                        (
                                TRUNC(t.promised_date) ) BETWEEN NVL(:P_COMMITTED_SHIP_FROM_DATE, TRUNC(t.promised_date))
                AND NVL(:P_COMMITTED_SHIP_TO_DATE, TRUNC(t.promised_date))
                OR (
                                :P_COMMITTED_SHIP_FROM_DATE IS NULL
                        AND :P_COMMITTED_SHIP_TO_DATE IS NULL
                        AND t.promised_date IS NULL ) )
        AND     (
                        (
                                TRUNC( t.Actual_Cargo_Ready_Date) ) BETWEEN NVL(:P_Actual_Cargo_Ready_from_date, TRUNC( Actual_Cargo_Ready_Date))
                AND NVL(:P_Actual_Cargo_Ready_to_Date, TRUNC( Actual_Cargo_Ready_Date))
                OR (
                                :P_Actual_Cargo_Ready_from_date IS NULL
                        AND :P_Actual_Cargo_Ready_to_Date IS NULL
                        AND t.Actual_Cargo_Ready_Date IS NULL ) )
        AND     (
                        (
                                t.SUPPLIER ) IN (:P_SUPPLIER)
                OR COALESCE (:P_SUPPLIER,NULL) IS NULL )
        AND     (
                        (
                                t.SUPPLIER_SITE ) IN (:P_SUPPLIER_SITE)
                OR COALESCE (:P_SUPPLIER_SITE,NULL) IS NULL )
        AND     (
                        :P_PO_NUMBER IS NULL
                OR (
                                UPPER(t.PO) LIKE UPPER('%'
                                ||      :P_PO_NUMBER
                                ||      '%') ) )
        AND     (
                        :P_CONTAINER_NUMBER IS NULL
                OR (
                                UPPER(t.PO_CONTAINER_NUMBER) LIKE UPPER('%'
                                ||      :P_CONTAINER_NUMBER
                                ||      '%') ) )
        AND     (
                        :P_ITEM IS NULL
                OR (
                                UPPER(ITEM) LIKE UPPER('%'
                                ||      :P_ITEM
                                ||      '%') ) )
        AND     (
                        :P_AGREEMENT_NUMBER IS NULL
                OR (
                                UPPER(AGREEMENT) LIKE UPPER('%'
                                ||      :P_AGREEMENT_NUMBER
                                ||      '%') ) )
                ----------------------------TO Parameters------------
        AND     (
                        (
                                (
                                        TRUNC( transfer_order.actual_ship_date ) ) BETWEEN NVL(:P_ACTUAL_SHIP_FROM_DATE, TRUNC( transfer_order.actual_ship_date ))
                        AND NVL(:P_ACTUAL_SHIP_TO_DATE, TRUNC( transfer_order.actual_ship_date )) )
                OR (
                                :P_ACTUAL_SHIP_FROM_DATE IS NULL
                        AND :P_ACTUAL_SHIP_TO_DATE IS NULL
                        AND transfer_order.actual_ship_date IS NULL ) )
        AND     (
                        (
                                INITCAP(transfer_order.fulfillment_status) ) IN (:p_fulfillment_status)
                OR COALESCE (:p_fulfillment_status,NULL) IS NULL )
        AND     (
                        (
                                INITCAP(transfer_order.to_status) ) IN (:p_to_Status)
                OR COALESCE (:p_to_Status,NULL) IS NULL )
        AND     (
                        :P_SHIPMENT_NUMBER IS NULL
                OR (
                                UPPER(transfer_order.delivery_name) LIKE UPPER('%'
                                ||      :P_SHIPMENT_NUMBER
                                ||      '%') ) )
        AND     (
                        :P_TO_NUMBER IS NULL
                OR (
                                transfer_order.header_number LIKE ('%'
                                ||      :P_TO_NUMBER
                                ||      '%') ) )
        AND     (
                        (
                                (
                                        transfer_order.EXPECTED_RECEIPT_DATE ) ) BETWEEN NVL(:P_EXPECTED_RECEIPT_FROM_DATE, ( transfer_order.EXPECTED_RECEIPT_DATE ))
                AND NVL(:P_EXPECTED_RECEIPT_TO_DATE, ( transfer_order.EXPECTED_RECEIPT_DATE ))
                OR (
                                :P_EXPECTED_RECEIPT_FROM_DATE IS NULL
                        AND :P_EXPECTED_RECEIPT_TO_DATE IS NULL
                        AND transfer_order.EXPECTED_RECEIPT_DATE IS NULL ) )