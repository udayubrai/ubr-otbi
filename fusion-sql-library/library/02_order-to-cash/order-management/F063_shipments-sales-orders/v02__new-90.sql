-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGP_SYSTEM_ITEMS_V, EGP_SYSTEM_ITEMS_VL, HR_LOCATIONS, HR_OPERATING_UNITS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_MATERIAL_TXNS, INV_ORG_PARAMETERS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 90.sql (last saved 2025-07-28)
-- FAMILY  : F063 (variant)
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
                             , (party.party_name       ||
                                      wnd.service_level||
                                      wnd.mode_of_transport) SHIP_VIA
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
               , ORDER_TYPE_DFF AS
                 (
                        SELECT
                               ATTRIBUTE_CHAR1 Order_Type_For_Pass_Thru
                             , ATTRIBUTE_CHAR2 Shipment_Number
                             , ATTRIBUTE_CHAR4 RESIDENTIAL_INDICATOR
                             , ATTRIBUTE_CHAR5 Shipment_Collect_Account_Number
                             , ATTRIBUTE_CHAR6 Collect_Account_Number
							  , ATTRIBUTE_CHAR7 Floor_Loading_Required
                             , ATTRIBUTE_CHAR8 Max_Pallet_Height
                             , HEADER_ID
                        FROM
                               DOO_HEADERS_EFF_B
                        WHERE
                               CONTEXT_CODE = 'ORDER_TYPE_FOR_PASS_THRU'
                 )
               , CUSTOMER_DETAILS AS
                 (
                        SELECT
                               ATTRIBUTE_CHAR1 EDI_Store_ID
                             , HEADER_ID
                        FROM
                               DOO_HEADERS_EFF_B
                        WHERE
                               CONTEXT_CODE = 'CUSTOMER_DETAILS'
                 )
               , DROPSHIP_ADDRESS AS
                 (
                        SELECT
                               ATTRIBUTE_CHAR1   Ship_To_Name
                             , ATTRIBUTE_CHAR2   Address_Line_1
                             , ATTRIBUTE_CHAR3   Address_Line_2
                             , ATTRIBUTE_CHAR4   County
                             , ATTRIBUTE_CHAR8   District
                             , ATTRIBUTE_CHAR5   City
                             , ATTRIBUTE_CHAR6   State
                             , ATTRIBUTE_CHAR7   Postal_Code
                             , ATTRIBUTE_CHAR9   Country
                             , ATTRIBUTE_NUMBER1 Phone_Number
                             , HEADER_ID
                        FROM
                               DOO_HEADERS_EFF_B
                        WHERE
                               CONTEXT_CODE = 'DROPSHIP_ADDRESS'
                 )
               , ORDER_SHIPMENTS AS
                 (
                        SELECT
                               wdd.source_shipment_id
                             , wdd.sales_order_number
                             , wdd.sales_order_line_number
                             , (party.party_name       ||
                                      wnd.service_level||
                                      wnd.mode_of_transport) SHIP_VIA
                        FROM
                               wsh_delivery_details     wdd
                             , wsh_delivery_assignments wda
                             , wsh_new_deliveries       wnd
                             , hz_parties               party
                        WHERE
                               1                          =1
                               AND wdd.delivery_detail_id = wda.delivery_detail_id
                               AND wda.delivery_id        = wnd.delivery_id
                               AND wdd.released_status IN ('S')
                               AND wnd.carrier_id = party.party_id(+)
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
                               ATTRIBUTE_CATEGORY='TradeShow'
                 )
            SELECT distinct
                   prt.party_name                                              AS BillToName
                 , bill_loc.address1                                           AS BILLTOADDRESS_ADDRESS1
                 , bill_loc.address2                                           AS BILLTOADDRESS_ADDRESS2
                 , bill_loc.address3                                           AS BILLTOADDRESS_ADDRESS3
                 , bill_loc.city                                               AS BILLTOADDRESS_CITY
                 , bill_loc.COUNTRY                                            AS BILLTOADDRESS_COUNTRY
                 , bill_loc.county                                             AS BILLTOADDRESS_COUNTY
                 , prt.EMAIL_ADDRESS                                           AS BILLTOADDRESS_EMAIL
                 , prt.PERSON_TITLE                                            AS BillToTitle
                 , NVL(Shipment_Collect_Account_Number,Collect_Account_Number) AS BillingAccountNumber
                 , prt.PERSON_FIRST_NAME                                       AS BILLTOADDRESS_FIRSTNAME
                 , prt.PERSON_LAST_NAME                                        AS BILLTOADDRESS_LASTNAME
                 , prt.PRIMARY_PHONE_NUMBER                                    AS BILLTOADDRESS_PHONE
                 , prt.POSTAL_CODE                                             AS BILLTOADDRESS_POSTALCODE
                 , prt.STATE                                                   AS BILLTOADDRESS_STATE
                 , DFLA.FREIGHT_TERMS_CODE                                     AS BILLINGMETHODID
                 , NULL                                                        AS CANCELLED
                 , Prt.PARTY_NUMBER                                            AS CUSTOMERID
                 , NULL                                                        AS DESIGNATEDCARRIERID
                 , OS.SHIP_VIA                                                 AS DESIGNATEDSHIPVIAID
                 , NULL                                                        AS DESIGNATEDSERVICELEVELID
                 , OTD.Shipment_Number                                         AS DESIGNATEDSHIPMENTID
                 , NVL(DA.Address_Line_1,ship_loc.address1)                    AS DESTINATIONADDRESS_ADDRESS1
                 , NVL(DA.Address_Line_1,ship_loc.address2)                    AS DESTINATIONADDRESS_ADDRESS2
                 , NUll                                                        AS DESTINATIONADDRESS_ADDRESS3
                 , NVL(DA.City,ship_loc.city)                                  AS DESTINATIONADDRESS_CITY
                 , NVL(DA.country,ship_loc.country)                            AS DESTINATIONADDRESS_COUNTRY
                 , NVL(DA.county,ship_loc.county)                              AS DESTINATIONADDRESS_COUNTY
                 , NULL                                                        AS DESTINATIONADDRESS_EMAIL
                 , NULL                                                        AS DESTINATIONADDRESS_FIRSTNAME
                 , NULL                                                        AS DESTINATIONADDRESS_LASTNAME
                 , NVL(DA.Phone_Number,hzp_ship_to.PRIMARY_PHONE_NUMBER)       AS DESTINATIONADDRESS_PHONE
                 , NVL(DA.POSTAL_CODE,hzp_ship_to.POSTAL_CODE)                 AS DESTINATIONADDRESS_POSTALCODE
                 , NVL(DA.state,ship_loc.state)                                AS DESTINATIONADDRESS_STATE
                 , IOP.organization_code                                       AS SHIPFROMORGANIZATIONCODE
                 , NULL                                                        AS SHIPTOORGANIZATIONCODE
                 , to_char(DHA.CREATION_DATE,'YYYY/MM/DD')                     AS ORDERPLACEDDATETIME
                 , OTD.Order_Type_For_Pass_Thru                                AS ORDERTYPE
                 , DFLA.SHIPMENT_PRIORITY_CODE                                 AS PRIORITY
                 , OTD.RESIDENTIAL_INDICATOR                                   AS RESIDENTIALDESTINATION
                 , DHA.PARTIAL_SHIP_ALLOWED_FLAG                               AS MEDGFillAll
                 , DHA.ORDER_NUMBER                                            AS SALEORDERNUMBER
                 , 'SALES ORDERS'                                              AS MainOrderType
                 , NULL                                                        AS MEDGSALESORDERNUMBER
                 , NULL                                                        AS MEDGSALEORDERLINENUMBER
                 , null                                                        AS MEDGORACLESHIPMENTNUMBER
                 , DHA.ORDER_NUMBER
				  , OTD.Floor_Loading_Required
				 , OTD.Max_Pallet_Height
                   --  , DLA.LINE_NUMBER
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
                 , hr_operating_units     hou
                 , inv_org_parameters     iop
                 , egp_system_items_v     esib
                 , ORDER_SHIPMENTS        OS
                 , ORDER_TYPE_DFF         OTD
                 , VAS_DETAILS            VD
                 , DROPSHIP_ADDRESS       DA
            WHERE
                   1                      =1
                   AND dha.header_id      = dla.header_id
                   AND dla.line_id        = dfla.line_id
                   AND dha.submitted_flag = 'Y'
                   AND prt.party_id       = dha.sold_to_party_id
                   AND dha.header_id      = ship_doa.header_id (+)
                   AND
                   (
                          ship_doa.address_use_type          = 'SHIP_TO'
                          OR ship_doa.address_use_type IS NULL
                   )
                   AND hzp_ship_to.party_id(+)    = ship_doa.party_id
                   AND ship_cas.party_site_id (+) = ship_doa.party_site_id
                   AND ship_su.cust_acct_site_id  = ship_cas.cust_acct_site_id (+)
                   AND ship_su.site_use_code      = 'SHIP_TO'
                   AND ship_su.STATUS            <>'I'
                   AND hza.party_id               = hzp_ship_to.party_id
                   AND ship_cas.party_site_id (+) = ship_ps.party_site_id
                   AND ship_ps.party_id           = hzp_ship_to.party_id (+)
                   AND ship_cas.cust_account_id   = hza.cust_account_id (+)
                   AND ship_ps.location_id        = ship_loc.location_id (+)
                   AND dha.header_id              = bill_doa.header_id (+)
                   AND
                   (
                          bill_doa.address_use_type          = 'BILL_TO'
                          OR bill_doa.address_use_type IS NULL
                   )
                   AND bill_doa.cust_acct_id          = hza.cust_account_id (+)
                   AND bill_doa.cust_acct_site_use_id = bill_su.site_use_id(+)
                   AND bill_su.cust_acct_site_id      = bill_cas.cust_acct_site_id (+)
                   AND bill_cas.STATUS               <>'I'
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
                   AND dfla.fulfill_line_id           = OS.source_shipment_id
                   AND dfla.FULFILL_LINE_ID           = VD.fulfill_line_id(+)
                   AND dha.header_id                  = OTD.header_id(+)
                   AND dha.header_id                  = DA.header_id(+)
                   AND IOP.ATTRIBUTE3                 = 'Y'
                   AND iop.attribute1                 = 'DC'
                   -- AND dha.header_id                  = CD.header_id(+)
                   AND dha.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE
            --AND DHA.order_number='359'
            UNION ALL
            SELECT
                   NULL                                    AS BillToName
                 , TOE.Bill_To_Address1                    AS BILLTOADDRESS_ADDRESS1
                 , TOE.Bill_To_Address2                    AS BILLTOADDRESS_ADDRESS2
                 , NULL                                    AS BILLTOADDRESS_ADDRESS3
                 , TOE.Bill_To_City                        AS BILLTOADDRESS_CITY
                 , TOE.Bill_To_COUNTRY                     AS BILLTOADDRESS_COUNTRY
                 , NULL                                    AS BILLTOADDRESS_COUNTY
                 , NULL                                    AS BILLTOADDRESS_EMAIL
                 , NULL                                    AS BillToTitle
                 , NULL                                    AS BillingAccountNumber
                 , NULL                                    AS BILLTOADDRESS_FIRSTNAME
                 , NULL                                    AS BILLTOADDRESS_LASTNAME
                 , NULL                                    AS BILLTOADDRESS_PHONE
                 , NULL                                    AS BILLTOADDRESS_POSTALCODE
                 , NULL                                    AS BILLTOADDRESS_STATE
                 , NULL                                    AS BILLINGMETHODID
                 , NULL                                    AS CANCELLED
                 , NULL                                    AS CUSTOMERID
                 , NULL                                    AS DESIGNATEDCARRIERID
                 , NULL                                    AS DESIGNATEDSHIPVIAID
                 , NULL                                    AS DESIGNATEDSERVICELEVELID
                 , NULL                                    AS DESIGNATEDSHIPMENTID
                 , DEST_LOC.ADDRESS_LINE_1                 AS DESTINATIONADDRESS_ADDRESS1
                 , DEST_LOC.ADDRESS_LINE_2                 AS DESTINATIONADDRESS_ADDRESS2
                 , DEST_LOC.ADDRESS_LINE_3                 AS DESTINATIONADDRESS_ADDRESS3
                 , DEST_LOC.TOWN_OR_CITY                   AS DESTINATIONADDRESS_CITY
                 , DEST_LOC.COUNTRY                        AS DESTINATIONADDRESS_COUNTRY
                 , NULL                                    AS DESTINATIONADDRESS_COUNTY
                 , DEST_LOC.EMAIL_ADDRESS                  AS DESTINATIONADDRESS_EMAIL
                 , NULL                                    AS DESTINATIONADDRESS_FIRSTNAME
                 , NULL                                    AS DESTINATIONADDRESS_LASTNAME
                 , NULL                                    AS DESTINATIONADDRESS_PHONE
                 , DEST_LOC.postal_code                    AS DESTINATIONADDRESS_POSTALCODE
                 , NULL                                    AS DESTINATIONADDRESS_STATE
                 , IOP.ORGANIZATION_CODE                   AS SHIPFROMORGANIZATIONCODE
                 , IOP_TR_ORG.ORGANIZATION_CODE            AS SHIPTOORGANIZATIONCODE
                 , to_char(ITH.CREATION_DATE,'YYYY/MM/DD') AS ORDERPLACEDDATETIME
                 , TOE.Order_Type                          AS ORDERTYPE
                 , NULL                                    AS PRIORITY
                 , NULL                                    AS RESIDENTIALDESTINATION
                 , NULL                                    AS MEDGFillAll
                 , ITH.HEADER_NUMBER                       AS OriginalOrderId
                 , 'TRANSFER ORDERS'                       AS MAINORDERTYPE
                 , NULL                                    AS MEDGSALESORDERNUMBER
                 , NULL                                    AS MEDGSALEORDERLINENUMBER
                 , TOE.Century_Shipment_Number             AS MEDGORACLESHIPMENTNUMBER
                 , ITH.HEADER_NUMBER                       AS ORDER_NUMBER
				  ,NULL AS Floor_Loading_Required
				 ,NULL AS Max_Pallet_Height
                   --  , ITL.LINE_NUMBER                         AS LINE_NUMBER
            FROM
                   INV_TRANSFER_ORDER_HEADERS ITH
                 , INV_TRANSFER_ORDER_LINES   ITL
                 , EGP_SYSTEM_ITEMS_VL        ESIB
                 , inv_org_parameters         IOP
                 , inv_org_parameters         IOP_TR_ORG
                 , HR_OPERATING_UNITS         HOU
                 , HR_LOCATIONS               DEST_LOC
                 , ORDER_SHIPMENTS            OS
                 , TRANSFER_ORDER_EFF         TOE
            WHERE
                   1                                   =1
                   AND ITH.HEADER_ID                   = ITL.HEADER_ID
                   AND ITL.INVENTORY_ITEM_ID           = ESIB.INVENTORY_ITEM_ID
                   AND ESIB.ORGANIZATION_ID            = ITL.SOURCE_ORGANIZATION_ID
                   AND ITL.SOURCE_ORGANIZATION_ID      = IOP.ORGANIZATION_ID
                   AND ITL.DESTINATION_ORGANIZATION_ID = IOP_TR_ORG.ORGANIZATION_ID
                   AND HOU.ORGANIZATION_ID             = ITH.REQ_BU_ID
                   AND ITL.DESTINATION_LOCATION_ID     = DEST_LOC.LOCATION_ID (+)
                   AND ith.header_number               = OS.sales_order_number
                   AND ITL.line_number                 = OS.sales_order_line_number
                   AND ITH.HEADER_ID                   = TOE.HEADER_ID
                   AND IOP.ATTRIBUTE3                  ='Y'
                   AND iop.attribute1                  = 'DC'
				   and ITl.SOURCE_SUBINVENTORY_CODE <>'TradeShow'
                   AND ITH.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
       )