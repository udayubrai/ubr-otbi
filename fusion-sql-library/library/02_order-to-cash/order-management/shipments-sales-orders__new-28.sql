-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, EGP_SYSTEM_ITEMS_V, EGP_SYSTEM_ITEMS_VL, HR_LOCATIONS, HR_OPERATING_UNITS, INV_ORGANIZATION_DEFINITIONS_V, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, INV_TRANSFER_ORDER_SHIPMENTS_V, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 28.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select * from (WITH VAS_DETAILS AS
     (
            SELECT
                   ATTRIBUTE_CHAR1 VAS_DETAILS
                 , FULFILL_LINE_ID
            FROM
                   DOO_FULFILL_LINES_EFF_B
            WHERE
                   CONTEXT_CODE = 'VAS_DETAILS'
     )
SELECT
       ESIB.ITEM_NUMBER       AS CUSTOMERITEMNUMBER
     , NULL                   AS DESIGNATEDCARRIERID
     , NULL                   AS DESIGNATEDPARCELRATESHOPGROUPID
     , NULL                   AS DESIGNATEDSHIPVIAID
     , NULL                   AS DESIGNATEDSERVICELINEID
     , NULL                   AS DESIGNATEDSHIPMENTID
     , ESIB.INVENTORY_ITEM_ID AS ITEMID
     , DFLA.ORDERED_QTY       AS ORDEREDQUANTITY
     , DFLA.ORDERED_UOM       AS QUANTITYUOMID
     , NULL                   AS REFERENCEORDER
     , NULL                   AS REFERENCEORDERLINE
     , DFLA.UNIT_LIST_PRICE   AS UNITPRICE
     , DHA.ORDER_NUMBER       AS MEDGSALEORDERNUMBER
     , DLA.LINE_NUMBER        AS MEDGSALEORDERLINENUMBER
     , WND.DELIVERY_ID        AS MEDGORACLESHIPMENTNUMBER
     , NULL                   AS MEDGORACLESHIPMENTLINENUMBER
     , VD.VAS_DETAILS         AS VASDETAILS
     , DFLA.ACTUAL_SHIP_DATE  AS ACTUALSHIPDATE
FROM
       DOO_HEADERS_ALL          DHA
     , DOO_LINES_ALL            DLA
     , DOO_FULFILL_LINES_ALL    DFLA
     , EGP_SYSTEM_ITEMS_V       ESIB
     , WSH_DELIVERY_DETAILS     WDD
     , WSH_DELIVERY_ASSIGNMENTS WDA
     , WSH_NEW_DELIVERIES       WND
     , VAS_DETAILS              VD
WHERE
       1                                  =1
       AND DHA.HEADER_ID                  = DLA.HEADER_ID
       AND DLA.LINE_ID                    = DFLA.LINE_ID
       AND DHA.SUBMITTED_FLAG             = 'Y'
       AND DFLA.INVENTORY_ITEM_ID         = ESIB.INVENTORY_ITEM_ID
       AND DFLA.INVENTORY_ORGANIZATION_ID = ESIB.INVENTORY_ORGANIZATION_ID
       AND DFLA.FULFILL_LINE_ID           = WDD.SOURCE_SHIPMENT_ID(+)
       AND WDD.DELIVERY_DETAIL_ID         = WDA.DELIVERY_DETAIL_ID(+)
       AND WDA.DELIVERY_ID                = WND.DELIVERY_ID(+)
       AND DFLA.FULFILL_LINE_ID           = VD.fulfill_line_id(+)
       AND wdd.released_status IN ('B'
                                 ,'R')
UNION ALL
SELECT
       ESIB.item_number       AS CUSTOMERITEMNUMBER
     , NULL                   AS DESIGNATEDCARRIERID
     , NULL                   AS DESIGNATEDPARCELRATESHOPGROUPID
     , NULL                   AS DESIGNATEDSHIPVIAID
     , NULL                   AS DESIGNATEDSERVICELINEID
     , NULL                   AS DESIGNATEDSHIPMENTID
     , ESIB.INVENTORY_ITEM_ID AS ITEMID
     , ITL.REQUESTED_QTY      AS ORDEREDQUANTITY
     , ITL.QTY_UOM_CODE       AS QUANTITYUOMID
     , NULL                   AS REFERENCEORDER
     , NULL                   AS REFERENCEORDERLINE
     , ITL.UNIT_PRICE         AS UNITPRICE
     , ITH.HEADER_NUMBER      AS MEDGSALEORDERNUMBER
     , ITL.LINE_NUMBER        AS MEDGSALEORDERLINENUMBER
     , ITOSV.delivery_id      AS MEDGORACLESHIPMENTNUMBER
     , NULL                   AS MEDGORACLESHIPMENTLINENUMBER
     , NULL                   AS VASDETAILS
     , ITOSV.ACTUAL_SHIP_DATE AS ACTUALSHIPDATE
FROM
       INV_TRANSFER_ORDER_HEADERS     ITH
     , INV_TRANSFER_ORDER_LINES       ITL
     , EGP_SYSTEM_ITEMS_VL            ESIB
     , INV_ORGANIZATION_DEFINITIONS_V IOP
     , INV_ORGANIZATION_DEFINITIONS_V IOP_TR_ORG
     , HR_OPERATING_UNITS             HOU
     , HR_LOCATIONS                   DEST_LOC
     , INV_TRANSFER_ORDER_SHIPMENTS_V ITOSV
       -- , CARRIER_TAB
WHERE
       1                                   =1
       AND ITH.HEADER_ID                   = ITL.HEADER_ID
       AND ITL.INVENTORY_ITEM_ID           = ESIB.INVENTORY_ITEM_ID
       AND ESIB.ORGANIZATION_ID            = ITL.SOURCE_ORGANIZATION_ID
       AND ITL.SOURCE_ORGANIZATION_ID      = IOP.ORGANIZATION_ID
       AND ITL.DESTINATION_ORGANIZATION_ID = IOP_TR_ORG.ORGANIZATION_ID
       AND HOU.ORGANIZATION_ID             = ITH.REQ_BU_ID
       AND ITL.DESTINATION_LOCATION_ID     = DEST_LOC.LOCATION_ID (+)
       AND ITH.HEADER_ID                   = ITOSV.HEADER_ID(+)
       AND ITL.LINE_ID                     = ITOSV.LINE_ID(+)
	   )