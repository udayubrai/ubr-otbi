-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGP_SYSTEM_ITEMS_V, EGP_SYSTEM_ITEMS_VL, HR_LOCATIONS, HR_OPERATING_UNITS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_MATERIAL_TXNS, INV_ORGANIZATION_DEFINITIONS_V, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, INV_TRANSFER_ORDER_SHIPMENTS_V, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 30.sql (last saved 2025-07-28)
-- FAMILY  : F111 (variant)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT *
FROM
       (
            WITH ship_car_tab AS
                 (
                        SELECT
                               party.party_name
                             , wnd.service_level
                             , wnd.mode_of_transport
                             , wnd.delivery_id
                        FROM
                               wsh_new_deliveries wnd
                             , hz_parties         party
                        WHERE
                               1                  = 1
                               AND wnd.carrier_id = party.party_id
                 )
               , carrier_tab AS
                 (
                        SELECT
                               party.party_name
                             , wnd.service_level
                             , wnd.mode_of_transport
                             , wnd.delivery_id
                        FROM
                               wsh_new_deliveries wnd
                             , hz_parties         party
                        WHERE
                               1                  = 1
                               AND wnd.carrier_id = party.party_id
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
               , WAREHOUSE_PACKING_CODES AS
                 (
                        SELECT
                               ATTRIBUTE_CHAR1 STORE_PACKING_CODE_EACH
                             , ATTRIBUTE_CHAR2 STORE_PACKING_CODE_CASE
                             , HEADER_ID
                        FROM
                               DOO_HEADERS_EFF_B
                        WHERE
                               CONTEXT_CODE = 'WAREHOUSE_PACKING_CODES'
                 )
               , ORDER_LINE_NOTES AS
                 (
                        SELECT
                               ATTRIBUTE_CHAR5 Gift_Registry_Message
                             , ATTRIBUTE_CHAR6 Gift_Message1
                             , ATTRIBUTE_CHAR7 Gift_Message2
                             , ATTRIBUTE_CHAR8 Gift_Message3
                             , FULFILL_LINE_ID
                        FROM
                               DOO_FULFILL_LINES_EFF_B
                        WHERE
                               CONTEXT_CODE = 'ORDER_LINE_NOTES'
                 )
               , VAS_DETAILS AS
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
                   prt.party_name                   AS BillToName
                 , bill_loc.address1                AS BILLTOADDRESS_ADDRESS1
                 , bill_loc.address2                AS BILLTOADDRESS_ADDRESS2
                 , bill_loc.address3                AS BILLTOADDRESS_ADDRESS3
                 , bill_loc.city                    AS BILLTOADDRESS_CITY
                 , bill_loc.COUNTRY                 AS BILLTOADDRESS_COUNTRY
                 , bill_loc.county                  AS BILLTOADDRESS_COUNTY
                 , prt.EMAIL_ADDRESS                AS BILLTOADDRESS_EMAIL
                 , prt.PERSON_TITLE                 AS BillToTitle
                 , hza.account_number               AS BillingAccountNumber
                 , prt.PERSON_FIRST_NAME            AS BILLTOADDRESS_FIRSTNAME
                 , prt.PERSON_LAST_NAME             AS BILLTOADDRESS_LASTNAME
                 , prt.PRIMARY_PHONE_NUMBER         AS BILLTOADDRESS_PHONE
                 , prt.POSTAL_CODE                  AS BILLTOADDRESS_POSTALCODE
                 , prt.STATE                        AS BILLTOADDRESS_STATE
                 , NULL                             AS BILLINGAACOUNTNUMBER
                 , NULL                             AS BILLINGMETHODID
                 , NULL                             AS CANCELLED
                 , NULL                             AS CUSTOMERID
                 , NULL                             AS DESIGNATEDCARRIERID
                 , NULL                             AS DESIGNATEDPARCELRATESHOPGROUPID
				 
                 , NULL                             AS DESIGNATEDSHIPVIAID
                 , NULL                             AS DESIGNATEDSERVICELEVELID
                 , NULL                             AS DESIGNATEDSHIPMENTID
                 , ship_loc.address1                AS DESTINATIONADDRESS_ADDRESS1
                 , ship_loc.address2                AS DESTINATIONADDRESS_ADDRESS2
                 , ship_loc.address3                AS DESTINATIONADDRESS_ADDRESS3
                 , ship_loc.city                    AS DESTINATIONADDRESS_CITY
                 , ship_loc.country                 AS DESTINATIONADDRESS_COUNTRY
                 , ship_loc.county                  AS DESTINATIONADDRESS_COUNTY
                 , hzp_ship_to.EMAIL_ADDRESS        AS DESTINATIONADDRESS_EMAIL
                 , hzp_ship_to.PERSON_FIRST_NAME    AS DESTINATIONADDRESS_FIRSTNAME
                 , hzp_ship_to.PERSON_LAST_NAME     AS DESTINATIONADDRESS_LASTNAME
                 , hzp_ship_to.PRIMARY_PHONE_NUMBER AS DESTINATIONADDRESS_PHONE
                 , hzp_ship_to.POSTAL_CODE          AS DESTINATIONADDRESS_POSTALCODE
                 , ship_loc.state                   AS DESTINATIONADDRESS_STATE
                 , NULL                             AS SHIPFROMORGANIZATIONCODE
                 , NULL                             AS SHIPTOORGANIZATIONCODE
                 , DHA.CREATION_DATE                AS ORDERPLACEDDATETIME
                 , DHA.ORDER_TYPE_CODE              AS ORDERTYPE
                 , NULL                             AS PRIORITY
                 , NULL                             AS RESIDENTIALDESTINATION
                 , DHA.PARTIAL_SHIP_ALLOWED_FLAG    AS MEDGFillAll
                 , 'SALES ORDERS'                   AS MainOrderType
                 , DHA.ORDER_NUMBER                 AS MEDGSALESORDERNUMBER
                 , DLA.line_number                  AS MEDGSALEORDERLINENUMBER
                 , wnd.delivery_id                  AS MEDGORACLESHIPMENTNUMBER
                   -- , WPC.STORE_PACKING_CODE_EACH
                   -- , WPC.STORE_PACKING_CODE_CASE
                   -- , OLN.Gift_Registry_Message
                   -- , OLN.Gift_Message1
                   -- , OLN.Gift_Message2
                   -- , OLN.Gift_Message3
                   -- , VD.VAS_DETAILS
            FROM
                   doo_headers_all        dha
                 , doo_lines_all          dla
                 , doo_fulfill_lines_all  dfla
                 , hz_cust_accounts       hza
                 , hz_parties             hzp_ship_to
                 , doo_order_addresses    ship_doa
                 , hz_cust_site_uses_all  ship_su
                 , hz_party_sites         ship_ps
                 , hz_locations           ship_loc
                 , hz_cust_acct_sites_all ship_cas
                 , doo_order_addresses    bill_doa
                 , hz_cust_site_uses_all  bill_su
                 , hz_party_sites         bill_ps
                 , hz_locations           bill_loc
                 , hz_parties             prt
                 , hz_cust_acct_sites_all bill_cas
                   -- , hz_cust_accounts               bill_ca
                 , hr_operating_units             hou
                 , inv_organization_definitions_v iop
                 , egp_system_items_v             esib
                 , wsh_delivery_details           wdd
                 , wsh_delivery_assignments       wda
                 , wsh_new_deliveries             wnd
                   -- , WAREHOUSE_PACKING_CODES WPC
                   -- , ORDER_LINE_NOTES        OLN
                 , VAS_DETAILS VD
                   -- , ship_car_tab
                   -- , pick_slip_tab
            WHERE
                   1                 =1
                   AND dha.header_id = dla.header_id
                   AND dla.line_id   = dfla.line_id
                   -- AND dha.status_code   !='DOO_REFERENCE'
                   AND dha.submitted_flag = 'Y'
                   AND prt.party_id       = dha.sold_to_party_id
                   AND dha.header_id      = ship_doa.header_id (+)
                   AND
                   (
                          ship_doa.address_use_type          = 'SHIP_TO'
                          OR ship_doa.address_use_type IS NULL
                   )
                   -- AND ship_doa.party_site_id        = ship_ps.party_site_id (+)
                   AND hzp_ship_to.party_id(+)    = ship_doa.party_id
                   AND ship_cas.party_site_id (+) = ship_doa.party_site_id
                   AND ship_su.cust_acct_site_id  = ship_cas.cust_acct_site_id (+)
                   AND ship_su.site_use_code      = 'SHIP_TO'
                   AND hza.party_id               = hzp_ship_to.party_id
                   AND ship_cas.party_site_id (+) = ship_ps.party_site_id
                   AND ship_ps.party_id           = hzp_ship_to.party_id (+)
                   AND ship_cas.cust_account_id   = hza.cust_account_id (+)
                   AND ship_ps.location_id        = ship_loc.location_id (+)
                   --AND prt.party_id      = dha.sold_to_party_id
                   AND dha.header_id = bill_doa.header_id (+)
                   AND
                   (
                          bill_doa.address_use_type          = 'BILL_TO'
                          OR bill_doa.address_use_type IS NULL
                   )
                   AND bill_doa.cust_acct_id          = hza.cust_account_id (+)
                   AND bill_doa.cust_acct_site_use_id = bill_su.site_use_id(+)
                   AND bill_su.cust_acct_site_id      = bill_cas.cust_acct_site_id (+)
                   AND bill_cas.party_site_id         = bill_ps.party_site_id(+)
                   AND bill_ps.location_id            = bill_loc.location_id (+)
                   AND dha.change_version_number      =
                   (
                          SELECT
                                 MAX(doo.change_version_number)
                          FROM
                                 doo_headers_all doo
                          WHERE
                                 doo.order_number=dha.order_number
                   )
                   AND hou.organization_id            = dha.org_id
                   AND dfla.fulfill_org_id            = iop.organization_id
                   AND dfla.inventory_item_id         = esib.inventory_item_id
                   AND dfla.inventory_organization_id = esib.inventory_organization_id
                   AND dfla.fulfill_line_id           = wdd.source_shipment_id(+)
                   AND wdd.delivery_detail_id         = wda.delivery_detail_id(+)
                   AND wda.delivery_id                = wnd.delivery_id(+)
                   -- AND wnd.delivery_id                = ship_car_tab.delivery_id(+)
                   -- AND wdd.delivery_detail_id         = pick_slip_tab.delivery_detail_id(+)
                   -- AND dha.HEADER_ID                  = WPC.HEADER_ID (+)
                   -- AND dfla.FULFILL_LINE_ID           = oln.fulfill_line_id(+)
                   AND dfla.FULFILL_LINE_ID = VD.fulfill_line_id(+)
                   AND dha.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE
                   AND wdd.released_status IN ('B'
                                             ,'R')
            --AND dha.order_number = '290'        	
            -- ORDER BY
            -- dha.order_number
            -- , line_number
            -- , dfla.fulfill_line_number
            UNION ALL
            SELECT
                   NULL                    AS BillToName
                 , DEST_LOC.ADDRESS_LINE_1 AS BILLTOADDRESS_ADDRESS1
                 , DEST_LOC.ADDRESS_LINE_2 AS BILLTOADDRESS_ADDRESS2
                 , DEST_LOC.ADDRESS_LINE_3 AS BILLTOADDRESS_ADDRESS3
                 , DEST_LOC.TOWN_OR_CITY   AS BILLTOADDRESS_CITY
                 , DEST_LOC.COUNTRY        AS BILLTOADDRESS_COUNTRY
                 , NULL                    AS BILLTOADDRESS_COUNTY
                 , DEST_LOC.EMAIL_ADDRESS  AS BILLTOADDRESS_EMAIL
                 , NULL                    AS BillToTitle
                 , NULL                    AS BillingAccountNumber
                 , NULL                    AS BILLTOADDRESS_FIRSTNAME
                 , NULL                    AS BILLTOADDRESS_LASTNAME
                 , NULL                    AS BILLTOADDRESS_PHONE
                 , NULL                    AS BILLTOADDRESS_POSTALCODE
                 , NULL                    AS BILLTOADDRESS_STATE
                 , NULL                    AS BILLINGAACOUNTNUMBER
                 , NULL                    AS BILLINGMETHODID
                 , NULL                    AS CANCELLED
                 , NULL                    AS CUSTOMERID
                 , NULL                    AS DESIGNATEDCARRIERID
                 , NULL                    AS DESIGNATEDPARCELRATESHOPGROUPID
                 , NULL                    AS DESIGNATEDSHIPVIAID
                 , NULL                    AS DESIGNATEDSERVICELEVELID
                 , NULL                    AS DESIGNATEDSHIPMENTID
                 , DEST_LOC.ADDRESS_LINE_1 AS DESTINATIONADDRESS_ADDRESS1
                 , DEST_LOC.ADDRESS_LINE_2 AS DESTINATIONADDRESS_ADDRESS2
                 , DEST_LOC.ADDRESS_LINE_3 AS DESTINATIONADDRESS_ADDRESS3
                 , DEST_LOC.TOWN_OR_CITY   AS DESTINATIONADDRESS_CITY
                 , DEST_LOC.COUNTRY        AS DESTINATIONADDRESS_COUNTRY
                 , NULL                    AS DESTINATIONADDRESS_COUNTY
                 , DEST_LOC.EMAIL_ADDRESS  AS DESTINATIONADDRESS_EMAIL
                 , NULL                    AS DESTINATIONADDRESS_FIRSTNAME
                 , NULL                    AS DESTINATIONADDRESS_LASTNAME
                 , NULL                    AS DESTINATIONADDRESS_PHONE
                 , DEST_LOC.postal_code    AS DESTINATIONADDRESS_POSTALCODE
                 , NULL                    AS DESTINATIONADDRESS_STATE
                 , NULL                    AS SHIPFROMORGANIZATIONCODE
                 , NULL                    AS SHIPTOORGANIZATIONCODE
                 , ITH.CREATION_DATE       AS ORDERPLACEDDATETIME
                 , NULL                    AS ORDERTYPE
                 , NULL                    AS PRIORITY
                 , NULL                    AS RESIDENTIALDESTINATION
                 , NULL                    AS MEDGFillAll
                 , 'TRANSFER ORDERS'       AS MainOrderType
                 , ith.header_number       AS MEDGSALESORDERNUMBER
                 , itl.line_number         AS MEDGSALEORDERLINENUMBER
                 , NULL                    AS MEDGORACLESHIPMENTNUMBER
                   -- , NULL                    AS STORE_PACKING_CODE_EACH
                   -- , NULL                    AS STORE_PACKING_CODE_CASE
            FROM
                   INV_TRANSFER_ORDER_HEADERS     ITH
                 , INV_TRANSFER_ORDER_LINES       ITL
                 , EGP_SYSTEM_ITEMS_VL            ESIB
                 , INV_ORGANIZATION_DEFINITIONS_V IOP
                 , INV_ORGANIZATION_DEFINITIONS_V IOP_TR_ORG
                 , HR_OPERATING_UNITS             HOU
                 , HR_LOCATIONS                   DEST_LOC
                 , INV_TRANSFER_ORDER_SHIPMENTS_V ITOSV
                 , CARRIER_TAB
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
                   AND ITOSV.DELIVERY_ID               = CARRIER_TAB.DELIVERY_ID(+)
                   --AND ITH.HEADER_NUMBER IN ('101062','80062')
                   AND ITH.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
       )