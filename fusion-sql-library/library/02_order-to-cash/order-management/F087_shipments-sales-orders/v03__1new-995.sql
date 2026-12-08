-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_V, HR_LOCATIONS, HZ_CUST_ACCOUNTS, HZ_LOCATIONS, HZ_PARTIES, INV_ORG_PARAMETERS, INV_TRANSFER_ORDER_HEADERS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_PICK_TICKET, :P_WAREHOUSE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 1new 995.sql (last saved 2025-07-28)
-- FAMILY  : F087 (variant)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  *
from
  (
    With Bill_To_CUST AS
      (
        SELECT
          OrderAddressBillTo.ADDRESS_ID
          , OrderAddressBillTo.CUST_ACCT_ID
          , OrderAddressBillTo.HEADER_ID
          , hca.ACCOUNT_NUMBER
          , hca.party_id
          , hp.party_name
        FROM
          DOO_ORDER_ADDRESSES OrderAddressBillTo
          , HZ_CUST_ACCOUNTS HCA
          , hz_parties HP
        WHERE
          OrderAddressBillTo.ADDRESS_USE_TYPE = 'BILL_TO'
        and hca.cust_account_id               =OrderAddressBillTo.CUST_ACCT_ID
        and hca.party_id                      = hp.party_id )
      , SN_NA_ADD_HDR_INFO as
      (
        SELECT
          dheb.ATTRIBUTE_CHAR12 DEPARTMENT_NUMBER
          ,dheb.header_id
        FROM
          doo_headers_eff_b dheb
        WHERE
          1                   =1
        AND dheb.context_code = 'SN_NA_ADD_HDR_INFO')
      , SN_NA_ADD_LN_INFO as
      (
        SELECT
          case
          when
            ATTRIBUTE_CHAR10 = 'STORE'
          then
            dfleb.ATTRIBUTE_CHAR1
          else
            null
          end STORE_CODE
          , dfleb.ATTRIBUTE_CHAR10 ORDER_FOR_STORE_OR_DC
          , dfleb.fulfill_line_id
        FROM
          doo_fulfill_lines_eff_b dfleb
        WHERE
          1                    =1
        AND dfleb.context_code = 'SN_NA_ADD_LN_INFO')
      , PRODUCT_DEVELOPMENT as
      (
        SELECT
          e.ATTRIBUTE_NUMBER9 Quantity_per_Master_Carton
          ,
          case
          when
            e.ATTRIBUTE_NUMBER4_UOM ='CM3'
          then
            round((e.ATTRIBUTE_NUMBER4*35.31),2)
          else
            e.ATTRIBUTE_NUMBER4
          end Master_Box_Volume
          , e.ATTRIBUTE_NUMBER4_UOM Master_Box_Volume_UOM
          , e.inventory_item_id
          , e.organization_id
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          1                       =1
        AND UPPER(e.context_code) = ('PRODUCT DEVELOPMENT')
        AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
        AND acd_type = 'PROD'
        AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1))
      , Compliance as
      (
        SELECT
          e.ATTRIBUTE_NUMBER3 Master_Box_Weight
          , e.inventory_item_id
          , e.organization_id
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          1                       =1
        AND UPPER(e.context_code) = ('COMPLIANCE')
        AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
        AND acd_type = 'PROD'
        AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1))
      , Load_Management as
      (
        SELECT
          e.ATTRIBUTE_NUMBER7 Cartons_per_Pallet
          ,e.ATTRIBUTE_NUMBER4 Pallet_Weight
          ,e.ATTRIBUTE_NUMBER1 Party_id
          , e.inventory_item_id
          , e.organization_id
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          1                       =1
        AND UPPER(e.context_code) = ('LOAD MANAGEMENT')
        AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
        AND acd_type = 'PROD'
        AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1))
      ,Transfer_order_Load_Management as
      (
        SELECT
          e.ATTRIBUTE_NUMBER6 Cartons_per_Pallet
          ,e.ATTRIBUTE_CHAR1 Warehouse_inventory_organization
          ,e.ATTRIBUTE_NUMBER3 Pallet_Weight
          , e.inventory_item_id
          , e.organization_id
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          1                       =1
        AND UPPER(e.context_code) = ('TRANSFER ORDER LOAD MANAGEMENT')
        AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
        AND acd_type = 'PROD'
        AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1))
    SELECT
      MAIN.*
      , SUM(MAIN.total_weight_mctns) OVER
                                          (
                                            PARTITION BY MAIN.inventory_item_id
                                              , MAIN.organization_id
                                            ORDER BY MAIN.inventory_item_id
                                          )
      + MAIN.Pallet_weight AS total_weight
	  
	  ,SUM(MAIN.total_Pallets) OVER
                                          (
                                            PARTITION BY MAIN.inventory_item_id
                                              , MAIN.organization_id
                                            ORDER BY MAIN.inventory_item_id
                                          )
      AS Sum_of_total_pallets
    FROM
      (
        select
          wdd.Attribute1                                                                                               AS PICK_TICKET
          , wdd.Attribute5                                                                                             AS BILL_OF_LADING
          , BTC.ACCOUNT_NUMBER                                                                                         AS CUSTOMER_NUMBER
          , dha.order_number                                                                                           AS ORDER_NUMBER
          , wdd.ATTRIBUTE_TIMESTAMP1                                                                                   AS SHIP_DATE
          , wdd.Attribute4                                                                                             AS SHIP_VIA
          , wdd.Attribute6                                                                                             AS PPD_COL
          , dha.CUSTOMER_PO_NUMBER                                                                                     AS CUSTOMER_ORDER_NUMBER
          , SNAHI.DEPARTMENT_NUMBER                                                                                    AS DEPARTMENT
          , NULL                                                                                                       AS STORE_name
          , item.item_number                                                                                           AS STYLE
          , item.description                                                                                           AS Description
          , wdd.REQUESTED_QUANTITY                                                                                     AS Units_on_order
          , PD.Quantity_per_Master_Carton                                                                              AS Quantity_per_carton
          , Round(nvl(wdd.REQUESTED_QUANTITY,1) /nvl(PD.Quantity_per_Master_Carton,1),2)                               AS Total_MASTER_cartons
          ,Round((nvl(wdd.REQUESTED_QUANTITY,1) /nvl(PD.Quantity_per_Master_Carton,1)) * NVL(Master_Box_Weight,1) ,2)  AS total_weight_mctns
          ,Round((nvl(wdd.REQUESTED_QUANTITY,1) /nvl(PD.Quantity_per_Master_Carton,1))/NVL(LM.Cartons_per_Pallet,1),2) AS total_Pallets
          , Round(NVL(LM.Pallet_Weight,0) ,2) *(Round((nvl(wdd.REQUESTED_QUANTITY,1) /nvl(PD.Quantity_per_Master_Carton,1))/NVL(LM.Cartons_per_Pallet,1),2))                                                                          AS Pallet_weight
          -- , NULL                                                                                              AS total_weight
          , nvl(wdd.REQUESTED_QUANTITY,1) /nvl(PD.Quantity_per_Master_Carton,1)*NVL(PD.Master_Box_Volume,1) AS total_cubic_feet
          , iop.organization_code
          , (ship_from_loc.ADDRESS_LINE_1||CHR(32)||ship_from_loc.ADDRESS_LINE_2||CHR(32)||ship_from_loc.TOWN_OR_CITY||CHR(32)||ship_from_loc.REGION_2||CHR(32)||ship_from_loc.POSTAL_CODE ||Chr(32) ||ship_from_loc.COUNTRY ) AS SHIP_FROM_address
          , (ship_loc.ADDRESS1||CHR(32) ||ship_loc.ADDRESS2||CHR(32)||ship_loc.CITY||CHR(32)||ship_loc.STATE||CHR(32)||ship_loc.POSTAL_CODE ||Chr(32) ||ship_loc.COUNTRY )                                                     AS SHIP_TO_Address
          , btc.party_name
          , btc.party_id
          , item.organization_id
          , item.inventory_item_id
          , wdd.source_line_type
          , wnd.delivery_id
          , wdd.SHIP_FROM_LOCATION_ID
          , wdd.ship_to_location_id
		  , WDD.DELIVERY_DETAIL_ID
        FROM
          wsh_new_deliveries wnd
          , wsh_delivery_details wdd
          , wsh_delivery_assignments wda
          , hr_locations ship_from_loc
          , hz_locations ship_loc
          , egp_system_items_v item
          , inv_org_parameters iop
          , doo_headers_all dha
          , doo_lines_all dla
          , doo_fulfill_lines_all dfla
          , Bill_To_CUST BTC
          , SN_NA_ADD_HDR_INFO SNAHI
          , PRODUCT_DEVELOPMENT PD
          , Compliance CM
          , Load_Management LM
        WHERE
          1                           = 1
        AND wnd.delivery_id           = wda.delivery_id
        AND wdd.delivery_detail_id    = wda.delivery_detail_id
        AND wdd.SHIP_FROM_LOCATION_ID = ship_from_loc.location_id
        AND wdd.ship_to_location_id   = ship_loc.location_id(+)
        AND item.inventory_item_id    = wdd.Inventory_item_id
        AND item.organization_id      = wdd.organization_id
        AND item.inventory_item_id    = PD.Inventory_item_id(+)
          -- AND item.organization_id      = PD.organization_id(  +)
        AND item.inventory_item_id = CM.Inventory_item_id(+)
          -- AND item.organization_id      = CM.organization_id(  +)
        AND item.inventory_item_id = LM.Inventory_item_id(+)
          -- AND item.organization_id      = LM.organization_id(  +)
        AND btc.party_id           = LM.Party_id( +)
        AND iop.organization_id    = WND.organization_id
        AND dfla.LINE_ID           = dla.LINE_ID
        AND dla.HEADER_ID          = dha.HEADER_ID
        AND dha.HEADER_ID          = SNAHI.HEADER_ID(+)
        AND wdd.source_shipment_id = dfla.fulfill_line_id
        and dha.status_code        <> 'DOO_REFERENCE'
        AND dha.HEADER_ID          = BTC.HEADER_ID (+)
        and wdd.source_line_type   = 'SALES_ORDER'
        AND wdd.Attribute1 is not null
        AND (
            wdd.Attribute1 IN (:P_PICK_TICKET )
          OR COALESCE(:P_PICK_TICKET, NULL) IS NULL )
        AND (
            iop.organization_code IN (:P_WAREHOUSE )
          OR COALESCE(:P_WAREHOUSE, NULL) IS NULL ) ) MAIN
    ------Transfer Order-------
    
    UNION ALL
    
    SELECT
      Transfer.*
      , SUM(Transfer.total_weight_mctns) OVER
                                              (
                                                PARTITION BY Transfer.inventory_item_id
                                                  , Transfer.organization_id
                                                ORDER BY Transfer.inventory_item_id
                                              )
      + Transfer.Pallet_weight AS total_weight
	  	  ,SUM(MAIN.total_Pallets) OVER
                                          (
                                            PARTITION BY MAIN.inventory_item_id
                                              , MAIN.organization_id
                                            ORDER BY MAIN.inventory_item_id
                                          )
      AS Sum_of_total_pallets
    FROM
      (
        SELECT
          wdd.attribute1                                                                                         AS PICK_TICKET
          , wdd.attribute5                                                                                       AS BILL_OF_LADING
          , NULL                                                                                                 AS CUSTOMER_NUMBER
          , toh.header_number                                                                                    AS ORDER_NUMBER
          , wdd.ATTRIBUTE_TIMESTAMP1                                                                             AS SHIP_DATE
          , wdd.attribute4                                                                                       AS SHIP_VIA
          , wdd.attribute6                                                                                       AS PPD_COL
          , NULL                                                                                                 AS CUSTOMER_ORDER_NUMBER
          , Null                                                                                                 AS DEPARTMENT
          , NULL                                                                                                 AS STORE_Name
          ,item.item_number                                                                                      AS STYLE
          ,item.description                                                                                      AS Description
          ,wdd.requested_quantity                                                                                AS Units_on_order
          ,PD.quantity_per_master_carton                                                                         AS Quantity_per_carton
          ,Nvl(wdd.requested_quantity, 1)           / Nvl(PD.quantity_per_master_carton, 1)                                AS Total_Master_cartons
          ,(nvl(wdd.REQUESTED_QUANTITY,1)           /nvl(PD.Quantity_per_Master_Carton,1)) * NVL(Master_Box_Weight,1)      AS total_weight_mctns
          ,TO_NUMBER((nvl(wdd.REQUESTED_QUANTITY,1) /nvl(PD.Quantity_per_Master_Carton,1))/NVL(TLM.Cartons_per_Pallet,1) ) AS total_Pallets
          ,TO_NUMBER( NVL(TLM.Pallet_Weight,0)) * TO_NUMBER((nvl(wdd.REQUESTED_QUANTITY,1) /nvl(PD.Quantity_per_Master_Carton,1))/NVL(TLM.Cartons_per_Pallet,1))                                                                           AS Pallet_weight
          , nvl(wdd.REQUESTED_QUANTITY,1) /nvl(PD.Quantity_per_Master_Carton,1)*NVL(PD.Master_Box_Volume,1)                AS total_cubic_feet
          , iop.organization_code
          , ship_from_loc.address_line_1 ||Chr(32) ||ship_from_loc.address_line_2 ||Chr(32) ||ship_from_loc.town_or_city||CHR(32)||ship_from_loc.REGION_2 ||Chr(32) ||ship_from_loc.postal_code ||Chr(32) ||ship_from_loc.COUNTRY AS SHIP_FROM_address
          , ship_loc.address_line_1 ||Chr(32) ||ship_loc.address_line_2 ||Chr(32) ||ship_loc.town_or_city||CHR(32)||ship_from_loc.REGION_2 ||Chr(32) ||ship_loc.postal_code ||Chr(32) ||ship_from_loc.COUNTRY                     AS SHIP_TO_Address
          , NULL party_name
          , TO_NUMBER(NULL) party_id
          , item.organization_id
          , item.inventory_item_id
          , wdd.source_line_type
          , wnd.delivery_id
          , wdd.SHIP_FROM_LOCATION_ID
          , wdd.ship_to_location_id
		  , WDD.DELIVERY_DETAIL_ID
        FROM
          wsh_new_deliveries wnd
          ,wsh_delivery_details wdd
          ,wsh_delivery_assignments wda
          ,hr_locations ship_from_loc
          ,hr_locations ship_loc
          ,inv_transfer_order_headers toh
          -- ,inv_transfer_order_lines tol
          ,egp_system_items_v item
          ,inv_org_parameters iop
          ,product_development pd
          ,compliance cm
          ,Transfer_order_Load_Management TLM
        WHERE
          1                           = 1
        AND wnd.delivery_id           = wda.delivery_id
        AND wdd.delivery_detail_id    = wda.delivery_detail_id
        AND wdd.ship_from_location_id = ship_from_loc.location_id
        AND wdd.ship_to_location_id   = ship_loc.location_id(+)
        -- AND tol.header_id             = toh.header_id
        AND wdd.inventory_item_id     = item.inventory_item_id
        AND wdd.organization_id       = item.organization_id
        AND wdd.inventory_item_id     = pd.inventory_item_id( +)
          -- AND wdd.organization_id       = pd.organization_id(                  +)
        AND wdd.inventory_item_id = cm.inventory_item_id( +)
          -- AND wdd.organization_id       = cm.organization_id(                  +)
        AND wdd.inventory_item_id = TLM.inventory_item_id( +)
          -- AND wdd.organization_id       = TLM.organization_id(                 +)
        and iop.organization_code    = tlm.warehouse_inventory_organization(+)
        AND wnd.organization_id      = iop.organization_id
        AND wdd.SOURCE_HEADER_NUMBER = toh.HEADER_NUMBER(         +)
        -- AND wdd.INVENTORY_ITEM_ID    = tol.INVENTORY_ITEM_ID(     +)
        -- AND wdd.ORGANIZATION_ID      = tol.SOURCE_ORGANIZATION_ID(+)
        AND wdd.source_line_type     = 'TRANSFER_ORDER'
        AND wdd.Attribute1 is not null
        AND (
            wdd.Attribute1 IN (:P_PICK_TICKET )
          OR COALESCE(:P_PICK_TICKET, NULL) IS NULL )
        AND (
            iop.organization_code IN (:P_WAREHOUSE )
          OR COALESCE(:P_WAREHOUSE, NULL) IS NULL )) Transfer )