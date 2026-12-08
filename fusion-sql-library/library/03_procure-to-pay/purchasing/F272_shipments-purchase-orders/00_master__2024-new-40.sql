-- ============================================================
-- REPORT  : Shipments Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_B, FUN_ALL_BUSINESS_UNITS_V, HZ_LOCATIONS, HZ_PARTIES, INV_ORG_PARAMETERS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 40.sql (last saved 2025-07-28)
-- FAMILY  : F272 (master)
-- TAGS    : shipments, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select *
from
         (
              WITH Shipment AS
                   (
                          SELECT
                                 ship.*
                               , (
                                        SELECT
                                               ITRL.line_number
                                        FROM
                                               INV_TXN_REQUEST_LINES ITRL
                                        WHERE
                                               ITRL.line_id = ship.move_order_line_id
                                 )
                                 SHIPMENT_LINE_NUMBER
                          FROM
                                 (
                                          SELECT
                                                   WND.DELIVERY_NAME
                                                 , WDD.SOURCE_LINE_NUMBER
                                                 , wdd.SOURCE_LINE_ID
                                                 , wdd.SOURCE_HEADER_ID
                                                 , WND.STATUS_CODE
                                                 , WND.ACTUAL_SHIP_DATE
                                                 , WDD.INVENTORY_ITEM_ID
                                                 , WDD.SOURCE_HEADER_NUMBER
                                                 , wdd.LAST_UPDATE_DATE
                                                 , wnd.attribute6      PDC
                                                 , wnd.volume_uom_code Volume_UOM
                                                 , wnd.volume          Volume
                                                 , wnd.delivery_id
                                                 , WDD.COUNTRY_OF_ORIGIN_CODE
                                                 , wdd.move_order_line_id
                                                 , SUM(WDD.SHIPPED_QUANTITY) SHIPPED_QUANTITY
                                          FROM
                                                   wsh_new_deliveries       wnd
                                                 , wsh_delivery_assignments wda
                                                 , wsh_delivery_details     wdd
                                          WHERE
                                                   1                          =1
                                                   AND wnd.delivery_id        = wda.delivery_id
                                                   AND wda.delivery_detail_id = wdd.delivery_detail_id
                                                   AND wdd.source_line_type   = 'TRANSFER_ORDER'
                                                   AND wnd.STATUS_CODE        = 'CL' -- Shipment status As Closed
                                          GROUP BY
                                                   WND.DELIVERY_NAME
                                                 , WDD.SOURCE_LINE_NUMBER
                                                 , wdd.SOURCE_LINE_ID
                                                 , wdd.SOURCE_HEADER_ID
                                                 , WND.STATUS_CODE
                                                 , WND.ACTUAL_SHIP_DATE
                                                 , WDD.INVENTORY_ITEM_ID
                                                 , WDD.SOURCE_HEADER_NUMBER
                                                 , wdd.LAST_UPDATE_DATE
                                                 , wnd.attribute6
                                                 , wnd.volume_uom_code
                                                 , wnd.volume
                                                 , wnd.delivery_id
                                                 , WDD.COUNTRY_OF_ORIGIN_CODE
                                                 , wdd.move_order_line_id
                                                   -- and wnd.delivery_name ='2'
                                 )
                                 SHIP
                   )
              SELECT
                     'P'                                                AS AsnOriginTypeId
                   , 'false'                                            AS Canceled
                   , Null                                               AS DestinationFacilityId
                   , To_Char(PLL.Need_By_Date,'yyyy-mm-dd hh24:mi:ss')  AS EstimatedDeliveryDate
                   , IOP.ORGANIZATION_CODE                              AS OriginFacilityId
                   , null                                               AS RrnId
                   , null                                               AS AsnID
                   , To_Char(PLl.Promised_Date,'yyyy-mm-dd hh24:mi:ss') AS ShippedDate
                   , pll.attribute6                                     as BatchNumber
                   , 'false'                                            as Canceled_ASN_LINE
                   , Location.COUNTRY                                   as CountryOfOrigin
                   , (
                            SELECT
                                   Item.ITEM_NUMBER
                            FROM
                                   EGP_SYSTEM_ITEMS_B Item
                                   -- , inv_org_parameters inv_org
                            WHERE
                                   1 =1
                                   -- and inv_org.organization_code = 'GIM'
                                   and PLA.ITEM_ID                 = Item.INVENTORY_ITEM_ID
                                   and pll.ship_to_organization_id = Item.organization_id
                     )
                                                                   as ItemId
                   , to_char(PHA.SEGMENT1)                         as PurchaseOrderId
                   , NULL                                          as TOPurchaseOrderId
                   , to_char(PLA.LINE_NUM)                         AS PurchaseOrderLineId
                   , PLL.UOM_CODE                                  as QuantityUomId
                   , (PLL.QUANTITY - NVL(PLL.QUANTITY_RECEIVED,0)) as QUANTITY -- change
                   , PV.VENDOR_ID
                   , PSS.VENDOR_SITE_ID
                   , HP.PARTY_NAME             AS VENDOR_NAME
                   , PSS.vendor_site_code      as VENDOR_SITE_CODE
                   , NULL                      as MEDGSHIPMENTNUMBER
                   , NULL                      as MEDGSHIPMENTLINENUMBER
                   , null                      AS Transfer_Order_number
                   , null                      AS TRANSFER_ORDER_LINE
                   , to_char(PLL.shipment_num) AS PO_SCHEUDLE_NUMBER
                   , 'I84_CHILD'               AS Object_type
                   , NULL                      AS SOURCE_SUBINVENTORY_CODE
                   , NULL                      AS DESTINATION_SUBINVENTORY_CODE
				   , PLA.line_status
              FROM
                     PO_HEADERS_ALL           PHA
                   , PO_LINES_ALL             PLA
                   , PO_LINE_LOCATIONS_ALL    PLL
                   , POZ_SUPPLIERS            PV
                   , HZ_PARTIES               HP
                   , POZ_SUPPLIER_SITES_ALL_M PSS
                   , inv_org_parameters       iop
                   , HZ_LOCATIONS             Location
              WHERE
                     1                                 = 1
                     AND PHA.PO_HEADER_ID              = PLA.PO_HEADER_ID
                     AND plA.po_line_id                = pll.po_line_id
                     AND PSS.VENDOR_SITE_ID            = PHA.VENDOR_SITE_ID
                     AND PV.PARTY_ID                   = HP.PARTY_ID
                     AND PV.VENDOR_ID                  = PHA.VENDOR_ID
                     and PLL.SHIP_TO_ORGANIZATION_ID   = iop.organization_id
                     -- and iop.attribute1                = 'DC'
                     -- AND IOP.attribute3                ='Y'
                     -- AND PLA.line_status               ='OPEN'
                     and PSS.LOCATION_ID               = Location.LOCATION_ID(+)
                    /*  AND
                     (
                            (
                                   PHA.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE
                            )
                            OR
                            (
                                   :P_FROM_DATE   IS NULL
                                   AND :P_TO_DATE IS NULL
                            )
                     ) */
              UNION ALL
              SELECT DISTINCT
                     'S'                                                as AsnOriginTypeId
                   , 'false'                                            as Canceled
                   , iop.organization_code                              as DestinationFacilityId
                   , To_Char(ITOL.Need_By_Date,'yyyy-mm-dd hh24:mi:ss') as EstimatedDeliveryDate
                   , iop2.organization_code                             as OriginFacilityId
                   , NULL                                               as RrnId
                   , itoh.HEADER_NUMBER ||
                            (
                            SELECT
                                   '-'||
                                          PV.vendor_id
                            FROM
                                   POZ_SUPPLIERS PV
                                 , HZ_PARTIES    HP
                            WHERE
                                   1                           =1
                                   AND PV.PARTY_ID             = HP.PARTY_ID
                                   AND HP.PARTY_NAME           = ITOL.attribute_char4
                                   AND ITOL.ATTRIBUTE_CATEGORY ='XFER ORDER MANAGEMENT'
                                   AND ROWNUM                  =1
                     )
                                                                          as AsnID
                   , To_Char(SH.ACTUAL_SHIP_DATE,'yyyy-mm-dd hh24:mi:ss') as ShippedDate
                   , DECODE(ITOL.ATTRIBUTE_CATEGORY
                                 ,'XFER ORDER MANAGEMENT', to_char(ITOL.attribute_char6)) as BatchNumber
                   , 'false'                                                              as Canceled_ASN_LINE
                   , (
                            select
                                   Location.COUNTRY
                            from
                                   HZ_LOCATIONS             Location
                                 , POZ_SUPPLIER_SITES_ALL_M PSS
                            where
                                   ITOL.attribute_char5        = PSS.vendor_site_code
                                   and ITOL.ATTRIBUTE_CATEGORY = 'XFER ORDER MANAGEMENT'
                                   and PSS.LOCATION_ID         = Location.LOCATION_ID
                                   and rownum                  =1
                     )
                     as CountryOfOrigin
                   , (
                            SELECT
                                   Item.ITEM_NUMBER
                            FROM
                                   EGP_SYSTEM_ITEMS_B Item
                                 , inv_org_parameters inv_org
                            WHERE
                                   1                           =1
                                   and ITOL.INVENTORY_ITEM_ID  = Item.INVENTORY_ITEM_ID
                                   and inv_org.organization_id = Item.organization_id
                                   and rownum                  =1
                     )
                                   AS ItemId
                   , to_char(NULL) as PurchaseOrderId
                   , DECODE(ITOL.ATTRIBUTE_CATEGORY
                                 ,'XFER ORDER MANAGEMENT', to_char(ITOL.attribute_char1)) AS TOPurchaseOrderId
                   , DECODE(ITOL.ATTRIBUTE_CATEGORY
                                 ,'XFER ORDER MANAGEMENT', to_char(ITOL.attribute_char2)) AS PurchaseOrderLineId
                   , ITOL.QTY_UOM_CODE                                                    AS QuantityUomId
                   , (SH.SHIPPED_QUANTITY - NVL(ITOL.RECEIVED_QTY,0))                     AS QUANTITY
                   , (
                            select
                                   PV.vendor_id
                            from
                                   POZ_SUPPLIERS PV
                                 , HZ_PARTIES    HP
                            where
                                   1                           =1
                                   AND PV.PARTY_ID             = HP.PARTY_ID
                                   AND HP.PARTY_NAME           = ITOL.attribute_char4
                                   AND ITOL.ATTRIBUTE_CATEGORY ='XFER ORDER MANAGEMENT'
                                   AND ROWNUM                  =1
                     )
                     Vendor_Id
                   , (
                            select
                                   PSS.VENDOR_SITE_ID
                            from
                                   POZ_SUPPLIER_SITES_ALL_M PSS
                            where
                                   1                           =1
                                   AND PSS.vendor_site_code    = ITOL.attribute_char5
                                   AND ITOL.ATTRIBUTE_CATEGORY ='XFER ORDER MANAGEMENT'
                                   AND ROWNUM                  =1
                     )
                     Vendor_SITE_Id
                   , DECODE(ITOL.ATTRIBUTE_CATEGORY
                                 ,'XFER ORDER MANAGEMENT', to_char(ITOL.attribute_char4)) AS VENDOR_NAME
                   , DECODE(ITOL.ATTRIBUTE_CATEGORY
                                 ,'XFER ORDER MANAGEMENT', to_char(ITOL.attribute_char5)) AS VENDOR_SITE_CODE
                   , TO_CHAR(SH.DELIVERY_NAME)                                            AS MEDGSHIPMENTNUMBER
                     --, SH.SHIPMENT_LINE_NUMBER            AS MEDGSHIPMENTLINENUMBER --Commented on 18Apr23
                   , rsl.LINE_NUM       AS MEDGSHIPMENTLINENUMBER --Added on 18Apr23
                   , itoh.HEADER_NUMBER AS Transfer_Order_number
                   , itol.line_number   AS TRANSFER_ORDER_LINE
                   , DECODE(ITOL.ATTRIBUTE_CATEGORY
                                 ,'XFER ORDER MANAGEMENT', to_char(ITOL.attribute_char3)) AS PO_SCHEUDLE_NUMBER
                   , 'I90_CHILD'                                                          AS Object_type
                   , itol.SOURCE_SUBINVENTORY_CODE                                        AS SOURCE_SUBINVENTORY_CODE
                   , itol.DESTINATION_SUBINVENTORY_CODE                                   AS DESTINATION_SUBINVENTORY_CODE
				   , null as line_status
              FROM
                     INV_TRANSFER_ORDER_HEADERS ITOH
                   , INV_TRANSFER_ORDER_LINES   ITOL
                   , FUN_ALL_BUSINESS_UNITS_V   BUS
                   , INV_ORG_PARAMETERS         IOP
                   , INV_ORG_PARAMETERS         IOP2
                   , SHIPMENT                   SH
                   , RCV_SHIPMENT_HEADERS       RSH
                   , RCV_SHIPMENT_LINES         RSL
              where
                     1                                    =1
                     and itol.destination_organization_id = iop.organization_id(+)
                     and IOP.attribute3                   ='Y'
                     and itol.SOURCE_ORGANIZATION_ID      = iop2.organization_id(+)
                     AND
                     (
                            iop2.attribute1 IN ('VIRTUAL'
                                              ,'DC')
                            OR UPPER(ITOL.SOURCE_SUBINVENTORY_CODE) = 'TRADESHOW'
                     )
                     and
                     (
                            UPPER(ITOL.DESTINATION_SUBINVENTORY_CODE)  !='TRADESHOW'
                            OR ITOL.DESTINATION_SUBINVENTORY_CODE IS NULL
                     )
                     AND ITOH.REQ_BU_ID         = BUS.BU_ID
                     AND ITOH.HEADER_ID         =ITOL.HEADER_ID
                     AND itol.line_number       = sh.source_line_number
                     AND itoh.header_number     = sh.source_header_number
                     AND itol.inventory_item_id = sh.inventory_item_id
                     --AND RSH.RECEIPT_NUM  IS NULL
                     AND RSH.SHIPMENT_HEADER_ID = RSL.SHIPMENT_HEADER_ID
                     AND ITOH.HEADER_ID         = RSL.TRANSFER_ORDER_HEADER_ID
                     AND ITOL.LINE_ID           = RSL.TRANSFER_ORDER_LINE_ID
                     AND RSH.shipment_num       = SH.DELIVERY_NAME
                     --  and rownum <10
                     AND UPPER(inv_transaction_inquiry_pub.get_to_header_status(itoh.Header_id)) = 'OPEN' --Transfer Header status as OPEN
                     AND UPPER(inv_transaction_inquiry_pub.get_to_fulfillment_status(itol.Line_id)) = 'SHIPPED'
					 --IN ('SHIPPED','PARTIALLY SHIPPED','SHIPPED AND PARTIALLY RECEIVED') --Partial shiped to be added
                     AND UPPER(itol.status_lookup) = 'OPEN'
                     /* AND
                     (
                            (
                                   ITOH.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE
                            )
                            OR
                            (
                                   sh.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE
                            )
                            OR
                            (
                                   :P_FROM_DATE   IS NULL
                                   AND :P_TO_DATE IS NULL
                            )
                     ) */
         )
		 where PurchaseOrderId='PO11010002772'
order by
         PurchaseOrderId
       , AsnID
       , TOPURCHASEORDERID