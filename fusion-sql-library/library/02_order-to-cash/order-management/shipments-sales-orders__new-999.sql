-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, EGP_SYSTEM_ITEMS_V, EGP_SYSTEM_ITEMS_VL, HR_LOCATIONS, HR_OPERATING_UNITS, HZ_PARTIES, INV_MATERIAL_TXNS, INV_ORGANIZATION_DEFINITIONS_V, INV_PICK_SLIP_LINES_V, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 999.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select *
from
       (
            WITH VAS_DETAILS AS
                 (
                        SELECT
                               ATTRIBUTE_CHAR1 VAS_DETAILS
                             , FULFILL_LINE_ID
                        FROM
                               DOO_FULFILL_LINES_EFF_B
                        WHERE
                               CONTEXT_CODE = 'VAS_DETAILS'
                 )
               , PASS_THRU AS
                 (
                        SELECT
                               ATTRIBUTE_NUMBER2 RETAIL_PRICE
                             , ATTRIBUTE_CHAR1   Generic1_PrepackCode
                             , FULFILL_LINE_ID
                        FROM
                               DOO_FULFILL_LINES_EFF_B
                        WHERE
                               CONTEXT_CODE = 'PASS_THRU'
                 )
               , ORDER_SHIPMENTS AS
                 (
                        SELECT DISTINCT
                               WDD.SOURCE_SHIPMENT_ID
                             , WDD.SALES_ORDER_NUMBER
                             , WDD.SALES_ORDER_LINE_NUMBER
                               -- , MMT.PICK_SLIP_NUMBER
                               -- , MMT.PICK_SLIP_LINE_NUMBER
                             , WDD.SOURCE_LINE_TYPE
                             , WDD.RELEASED_STATUS
                             , wnd.actual_ship_date
                             , wnd.delivery_id
                             , wdd.DATE_SCHEDULED
                             , Wdd.DELIVERY_DETAIL_ID
                             , (
                                      SELECT
                                             pick.pick_slip_number
                                      FROM
                                             inv_pick_slip_lines_v pick
                                      WHERE
                                             1                           = 1
                                             AND pick.move_order_line_id = wdd.move_order_line_id
                                             AND ROWNUM                  = 1
                               )
                               pick_slip_number
                             , (
                                      SELECT
                                             pick.PICK_SLIP_LINE
                                      FROM
                                             inv_pick_slip_lines_v pick
                                      WHERE
                                             1                           = 1
                                             AND pick.move_order_line_id = wdd.move_order_line_id
                                             AND ROWNUM                  = 1
                               )
                               pick_slip_LINE_number
							   ,   (party.party_name           ||
                               ' '                         ||
                                      wdd.mode_of_transport||
                               ' '                         ||
                                      wdd.service_level) SHIP_VIA
                             , wdd.service_level
                             , party.party_name
                        FROM
                               WSH_DELIVERY_DETAILS     WDD
                             , WSH_DELIVERY_ASSIGNMENTS WDA
                             , WSH_NEW_DELIVERIES       WND
                               , HZ_PARTIES               PARTY
                        WHERE
                               1                          =1
                               AND WDD.DELIVERY_DETAIL_ID = WDA.DELIVERY_DETAIL_ID
                               AND WDA.DELIVERY_ID        = WND.DELIVERY_ID
                               AND WDD.RELEASED_STATUS IN ('S')
							   AND WdD.CARRIER_ID = PARTY.PARTY_ID(+)
                               -- AND WDD.MOVE_ORDER_LINE_ID = MMT.MOVE_ORDER_LINE_ID
                               -- AND WDD.SOURCE_LINE_TYPE !='TRANSFER_ORDER'
                 )
               , TRANSFER_ORDER_EFF AS
                 (
                        SELECT
                               ATTRIBUTE_CHAR1  MD_Contact_Name
                             , ATTRIBUTE_CHAR2  Address1
                             , ATTRIBUTE_CHAR3  Address2
                             , ATTRIBUTE_CHAR4  City
                             , ATTRIBUTE_CHAR6  state
                             , ATTRIBUTE_CHAR7  Country
                             , ATTRIBUTE_CHAR8  Bill_To_Address1
                             , ATTRIBUTE_CHAR9  Bill_To_Address2
                             , ATTRIBUTE_CHAR10 Bill_To_City
                             , ATTRIBUTE_CHAR11 Bill_To_state
                             , ATTRIBUTE_CHAR12 Bill_To_ZIP_Code
                             , ATTRIBUTE_CHAR13 Bill_To_Country
                             , ATTRIBUTE_CHAR14 Century_Shipment_Number
                             , ATTRIBUTE_CHAR15 Order_Type
                             , HEADER_ID
                        FROM
                               INV_TRANSFER_ORDER_HEADERS
                        WHERE
                               ATTRIBUTE_CATEGORY='TRADESHOW'
                 )
               , ORDER_TYPE_DFF AS
                 (
                        SELECT
                               ATTRIBUTE_CHAR1 Order_Type_For_Pass_Thru
                             , ATTRIBUTE_CHAR2 Shipment_Number
                             , ATTRIBUTE_CHAR3 EDI_STORE_ID
                             , ATTRIBUTE_CHAR4 RESIDENTIAL_INDICATOR
                             , HEADER_ID
                        FROM
                               DOO_HEADERS_EFF_B
                        WHERE
                               CONTEXT_CODE = 'ORDER_TYPE_FOR_PASS_THRU'
                 )
               , pick_slip_tab AS
                 (
                          SELECT
                                   LISTAGG(mmt.pick_slip_number,',') WITHIN GROUP( ORDER BY mmt.pick_slip_number) pick_slip_number
                                 , wdd.source_header_number
                                 ,
                                    -- mmt.pick_slip_number,
                                    wdd.delivery_detail_id
                                 , mmt.pick_slip_line_number
                                 , msik.item_number
                                 , mmt.transaction_quantity
                                 , mmt.transaction_uom requested_pick_qty_uom_code
                          FROM
                                   wsh_delivery_details wdd
                                 , inv_material_txns    mmt
                                 , egp_system_items_vl  msik
                          WHERE
                                   1                                   =1
                                   AND wdd.move_order_line_id          = mmt.move_order_line_id
                                   AND wdd.inventory_item_id           = msik.inventory_item_id(+)
                                   AND wdd.organization_id             = msik.organization_id(+)
                                   AND NVL(mmt.transaction_quantity,-1)<0
                          GROUP BY
                                   wdd.source_header_number
                                 , wdd.delivery_detail_id
                                 , mmt.pick_slip_line_number
                                 , msik.item_number
                                 , mmt.transaction_quantity
                                 , mmt.transaction_uom
                 )
               , ORDER_TYPE_FOR_PASS_THRU AS
                 (
                        SELECT
                               ATTRIBUTE_CHAR3 EDI_Store_ID
                             , HEADER_ID
                        FROM
                               DOO_HEADERS_EFF_B
                        WHERE
                               CONTEXT_CODE = 'ORDER_TYPE_FOR_PASS_THRU'
                 )
               , TRANSFER_ORDER_EFF_TRADE AS
                 (
                        SELECT
                               ATTRIBUTE_CHAR1  Bill_To_Address1
                             , ATTRIBUTE_CHAR2  Bill_To_Address2
                             , ATTRIBUTE_CHAR3  Bill_To_City
                             , ATTRIBUTE_CHAR4  Bill_To_state
                             , ATTRIBUTE_CHAR5  Bill_To_Country
                             , ATTRIBUTE_CHAR6  Bill_To_ZIP_Code
                             , ATTRIBUTE_CHAR7  Century_Shipment_Number
                             , ATTRIBUTE_CHAR8  Order_Type
                             , ATTRIBUTE_CHAR9  Shipping_Instructions
                             , ATTRIBUTE_CHAR10 Packing_Instructions
                             , ATTRIBUTE_CHAR11 EDI_Store_ID
                             , ATTRIBUTE_CHAR12 Floor_Loading_Required
                             , ATTRIBUTE_CHAR13 Max_Pallet_Height
                             , ATTRIBUTE_CHAR14 Shipping_Label_Placement
                             , ATTRIBUTE_CHAR15 Compliance_Label_Placement
                             , ATTRIBUTE_CHAR16 MD_Contact_Name
                             , HEADER_ID
                        FROM
                               INV_TRANSFER_ORDER_HEADERS
                        WHERE
                               ATTRIBUTE_CATEGORY IN ('TRADESHOW'
                                                    , 'TRADESHOW_CRP')
                 )
               , TRANSFER_ORDER_EFF_IO AS
                 (
                        SELECT
                               ATTRIBUTE_CHAR1  Bill_To_Address1
                             , ATTRIBUTE_CHAR2  Bill_To_Address2
                             , ATTRIBUTE_CHAR3  Bill_To_City
                             , ATTRIBUTE_CHAR4  Bill_To_state
                             , ATTRIBUTE_CHAR5  Bill_To_Country
                             , ATTRIBUTE_CHAR6  Bill_To_ZIP_Code
                             , ATTRIBUTE_CHAR7  Century_Shipment_Number
                             , ATTRIBUTE_CHAR8  Order_Type
                             , ATTRIBUTE_CHAR9  Shipping_Instructions
                             , ATTRIBUTE_CHAR10 Packing_Instructions
                             , ATTRIBUTE_CHAR11 EDI_Store_ID
                             , ATTRIBUTE_CHAR12 Floor_Loading_Required
                             , ATTRIBUTE_CHAR13 Max_Pallet_Height
                             , ATTRIBUTE_CHAR14 Shipping_Label_Placement
                             , ATTRIBUTE_CHAR15 Compliance_Label_Placement
                             , HEADER_ID
                        FROM
                               INV_TRANSFER_ORDER_HEADERS
                        WHERE
                               ATTRIBUTE_CATEGORY='INTER_ORG_TRANSFER'
                 )
               , CUSTOMER_DETAILS AS
                 (
                        SELECT
                               ATTRIBUTE_CHAR1 STORE_ID
                             , FULFILL_LINE_ID
                        FROM
                               DOO_FULFILL_LINES_EFF_B
                        WHERE
                               CONTEXT_CODE = 'CUSTOMER_DETAILS'
                 )
            SELECT
                   ESIB1.ITEM_NUMBER                              AS CUSTOMERITEMNUMBER
                 , OS.party_name                                          AS DESIGNATEDCARRIERID
                 , NULL                                          AS DESIGNATEDPARCELRATESHOPGROUPID
                 , OS.SHIP_VIA                                          AS DESIGNATEDSHIPVIAID
                 , OS.service_level                                          AS DESIGNATEDSERVICELINEID
                 , OTD.Shipment_Number                           AS DESIGNATEDSHIPMENTID
                 , ESIB.ITEM_NUMBER                        AS ITEMID
                 , DFLA.ORDERED_QTY                              AS ORDEREDQUANTITY
                 , DLA.LINE_NUMBER                               AS OriginalOrderLineId
                 , DFLA.ORDERED_UOM                              AS QUANTITYUOMID
                 , Dha.CUSTOMER_PO_NUMBER                        AS REFERENCEORDER
                 , NULL                                          AS REFERENCEORDERLINE
                 , DFLA.UNIT_SELLING_PRICE                       AS UNITPRICE
                 , OS.PICK_SLIP_NUMBER                           AS MEDGORACLEPICKSLIPNUMBER
                 , OS.pick_slip_LINE_number                      AS MEDGORACLEPICKSLIPLINENUMBER
                 , OS.delivery_id                                AS MEDGORACLESHIPMENTNUMBER
                 , OS.DELIVERY_DETAIL_ID                         AS MEDGORACLESHIPMENTLINENUMBER
                 , VD.VAS_DETAILS                                AS VASDETAILS
                 , TO_CHAR(DFLA.SCHEDULE_SHIP_DATE,'YYYY/MM/DD') AS SCHEDULESHIPDATE
                   -- , PT.RETAIL_PRICE
                 , DHA.ORDER_NUMBER
                 , DLA.LINE_NUMBER
                   -- , OTPT.EDI_Store_ID AS EDISTOREID
                 , PT.Generic1_PrepackCode
                 , CD.STORE_ID
            FROM
                   DOO_HEADERS_ALL       DHA
                 , DOO_LINES_ALL         DLA
                 , DOO_FULFILL_LINES_ALL DFLA
                 , EGP_SYSTEM_ITEMS_V    ESIB
                 , EGP_SYSTEM_ITEMS_V    ESIB1
                 , VAS_DETAILS           VD
                 , ORDER_SHIPMENTS       OS
                 , ORDER_TYPE_DFF        OTD
                 , PASS_THRU             PT
                   -- , pick_slip_tab            PST
                 , ORDER_TYPE_FOR_PASS_THRU OTPT
                 , CUSTOMER_DETAILS         CD
            WHERE
                   1                                  =1
                   AND DHA.HEADER_ID                  = DLA.HEADER_ID
                   AND DLA.LINE_ID                    = DFLA.LINE_ID
                   AND DHA.SUBMITTED_FLAG             = 'Y'
                   AND DFLA.INVENTORY_ITEM_ID          = ESIB.INVENTORY_ITEM_ID(+)
                   AND DFLA.INVENTORY_ORGANIZATION_ID = ESIB.INVENTORY_ORGANIZATION_ID(+)              
				   AND DFLA.customer_ITEM_ID          = ESIB1.INVENTORY_ITEM_ID(+)
                   AND DFLA.INVENTORY_ORGANIZATION_ID = ESIB1.INVENTORY_ORGANIZATION_ID(+)
                   AND dfla.fulfill_line_id           = OS.source_shipment_id
                   AND dfla.fulfill_line_id           = PT.fulfill_line_id(+)
                   AND DFLA.FULFILL_LINE_ID           = VD.fulfill_line_id(+)
                   AND DFLA.FULFILL_LINE_ID           = CD.fulfill_line_id(+)
                   AND dha.header_id                  = OTD.header_id(+)
                   -- AND DHA.ORDER_NUMBER               =PST.source_header_number(+)
                   AND dha.header_id = OTPT.header_id(+)
            UNION ALL
            SELECT
                   NULL                                                AS CUSTOMERITEMNUMBER
                 , NULL                                                            AS DESIGNATEDCARRIERID
                 , NULL                                                            AS DESIGNATEDPARCELRATESHOPGROUPID
                 , NULL                                                            AS DESIGNATEDSHIPVIAID
                 , NULL                                                            AS DESIGNATEDSERVICELINEID
                 , NVL(TOET.Century_Shipment_Number, TOEI.Century_Shipment_Number) AS DESIGNATEDSHIPMENTID
                 , ESIB.item_number                                         AS ITEMID
                 , ITL.REQUESTED_QTY                                               AS ORDEREDQUANTITY
                 , ITL.LINE_NUMBER                                                 AS OriginalOrderLineId
                 , ITL.QTY_UOM_CODE                                                AS QUANTITYUOMID
                 , NULL                                                            AS REFERENCEORDER
                 , NULL                                                            AS REFERENCEORDERLINE
                 , ITL.UNIT_PRICE                                                  AS UNITPRICE
                 , OS.PICK_SLIP_NUMBER                                             AS MEDGORACLEPICKSLIPNUMBER
                 , OS.PICK_SLIP_LINE_NUMBER                                        AS MEDGORACLEPICKSLIPLINENUMBER
                 , NULL                                                            AS MEDGORACLESHIPMENTNUMBER
                 , NULL                                                            AS MEDGORACLESHIPMENTLINENUMBER
                 , NULL                                                            AS VASDETAILS
                 , to_char(os.DATE_SCHEDULED,'YYYY/MM/DD')                         AS SCHEDULESHIPDATE
                   -- , NULL                        AS RETAIL_PRICE
                 , ITH.HEADER_NUMBER AS ORDER_NUMBER
                 , ITL.LINE_NUMBER   AS LINE_NUMBER
                   -- , NVL(TOET.EDI_Store_ID, TOEI.EDI_Store_ID) AS EDISTOREID
                 , NULL AS Generic1_PrepackCode
                 , NULL AS STORE_ID
            FROM
                   INV_TRANSFER_ORDER_HEADERS     ITH
                 , INV_TRANSFER_ORDER_LINES       ITL
                 , EGP_SYSTEM_ITEMS_VL            ESIB
                 , INV_ORGANIZATION_DEFINITIONS_V IOP
                 , INV_ORGANIZATION_DEFINITIONS_V IOP_TR_ORG
                 , HR_OPERATING_UNITS             HOU
                 , HR_LOCATIONS                   DEST_LOC
                 , ORDER_SHIPMENTS                OS
                   -- , TRANSFER_ORDER_EFF             TOE
                 , TRANSFER_ORDER_EFF_TRADE TOET
                 , TRANSFER_ORDER_EFF_IO    TOEI
                   -- , pick_slip_tab            PST
            WHERE
                   1                                   =1
                   AND ITH.HEADER_ID                   = ITL.HEADER_ID
                   AND ITL.INVENTORY_ITEM_ID           = ESIB.INVENTORY_ITEM_ID
                   AND ESIB.ORGANIZATION_ID            = ITL.SOURCE_ORGANIZATION_ID
                   AND ITL.SOURCE_ORGANIZATION_ID      = IOP.ORGANIZATION_ID
                   AND ITL.DESTINATION_ORGANIZATION_ID = IOP_TR_ORG.ORGANIZATION_ID
                   AND HOU.ORGANIZATION_ID             = ITH.REQ_BU_ID
                   AND ITL.DESTINATION_LOCATION_ID     = DEST_LOC.LOCATION_ID (+)
                   AND ITH.HEADER_ID                   = TOET.HEADER_ID(+)
                   AND ITH.HEADER_ID                   = TOEI.HEADER_ID(+)
                   AND ith.header_number               = OS.sales_order_number
                   AND ITL.line_number                 = OS.sales_order_line_number
                   -- AND ITH.HEADER_NUMBER               =PST.source_header_number
       )