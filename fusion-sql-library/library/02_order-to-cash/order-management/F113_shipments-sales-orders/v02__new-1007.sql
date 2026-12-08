-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGP_SYSTEM_ITEMS_V, EGP_SYSTEM_ITEMS_VL, HR_LOCATIONS, HR_OPERATING_UNITS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_MATERIAL_TXNS, INV_ORG_PARAMETERS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES, WSH_ORG_CARRIER_SERVICES
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 1007.sql (last saved 2025-07-28)
-- FAMILY  : F113 (variant)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT *
FROM
       (
            WITH ship_car_tab AS
                 (
                        SELECT
                               party.ATTRIBUTE1
                             , wdd.service_level
                             , wdd.mode_of_transport
                             , wdd.DELIVERY_DETAIL_ID
                             , (party.ATTRIBUTE1       ||
                                      wdd.service_level||
                                      wdd.mode_of_transport) SHIP_VIA
                        FROM
                               WSH_DELIVERY_DETAILS wdd
                             , WSH_ORG_CARRIER_SERVICES           party
                        WHERE
                               1                  = 1
                               AND wdd.carrier_id = party.CARRIER_ID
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
                               ATTRIBUTE_CHAR1  Order_Type_For_Pass_Thru
                             , ATTRIBUTE_CHAR2  Shipment_Number
                             , ATTRIBUTE_CHAR3  EDI_Store_ID
                             , ATTRIBUTE_CHAR4  RESIDENTIAL_INDICATOR
                             , ATTRIBUTE_CHAR5  Shipment_Collect_Account_Number
                             , ATTRIBUTE_CHAR6  Collect_Account_Number
                             , ATTRIBUTE_CHAR7  Floor_Loading_Required
                             , ATTRIBUTE_CHAR8  Max_Pallet_Height
                             , ATTRIBUTE_CHAR9  Ship_To_Store_Number
                             , ATTRIBUTE_CHAR10 Ship_To_Store_Name
                             , ATTRIBUTE_CHAR11 Ship_To_Dept_Number
                             , ATTRIBUTE_CHAR12 Shipment_ShipmentRoutingRef_or_Non_Shipment
                             , HEADER_ID
                        FROM
                               DOO_HEADERS_EFF_B
                        WHERE
                               CONTEXT_CODE = 'ORDER_TYPE_FOR_PASS_THRU'
                 )
               , CUSTOMER_DETAILS AS
                 (
                        SELECT
                               -- ATTRIBUTE_CHAR1 EDI_Store_ID
                               ATTRIBUTE_CHAR2 SHIPPING_LABEL_COUNT
                             , ATTRIBUTE_CHAR3 SHIPPING_LABEL_PLACEMENT
                             , ATTRIBUTE_CHAR4 COMPLIANCE_LABEL_COUNT
                             , ATTRIBUTE_CHAR5 COMPLIANCE_LABEL_PLACEMENT
                             , HEADER_ID
                        FROM
                               DOO_HEADERS_EFF_B
                        WHERE
                               CONTEXT_CODE = 'CUSTOMER_DETAILS'
                 )
               , DROPSHIP_ADDRESS AS
                 (
                        SELECT
                               ATTRIBUTE_CHAR1  SHIP_TO_NAME
                             , ATTRIBUTE_CHAR2  ADDRESS_LINE_1
                             , ATTRIBUTE_CHAR3  ADDRESS_LINE_2
                             , ATTRIBUTE_CHAR4  COUNTY
                             , ATTRIBUTE_CHAR8  DISTRICT
                             , ATTRIBUTE_CHAR5  CITY
                             , ATTRIBUTE_CHAR6  STATE
                             , ATTRIBUTE_CHAR7  POSTAL_CODE
                             , ATTRIBUTE_CHAR9  COUNTRY
                             , ATTRIBUTE_CHAR10 PHONE_NUMBER
                             , HEADER_ID
                        FROM
                               DOO_HEADERS_EFF_B
                        WHERE
                               CONTEXT_CODE = 'DROPSHIP_ADDRESS'
                 )
               , ORDER_SHIPMENTS AS
                 (
                        SELECT
                               WDD.SOURCE_SHIPMENT_ID
                             , WDD.SALES_ORDER_NUMBER
                             , WDD.SALES_ORDER_LINE_NUMBER
                             , (party.ATTRIBUTE1           ||
                               ' '                         ||
                                      wdd.mode_of_transport||
                               ' '                         ||
                                      wdd.service_level) SHIP_VIA
                             , wdd.service_level
                             , party.ATTRIBUTE1
                        FROM
                               WSH_DELIVERY_DETAILS     WDD
                             , WSH_DELIVERY_ASSIGNMENTS WDA
                             , WSH_NEW_DELIVERIES       WND
                             , WSH_ORG_CARRIER_SERVICES               PARTY
                        WHERE
                               1                          =1
                               AND WDD.DELIVERY_DETAIL_ID = WDA.DELIVERY_DETAIL_ID
                               AND WDA.DELIVERY_ID        = WND.DELIVERY_ID
                               AND WDD.RELEASED_STATUS IN ('S')
                              
							    AND WdD.CARRIER_ID = PARTY.CARRIER_ID(+)
							   and WDD.MODE_OF_TRANSPORT = PARTY.MODE_OF_TRANSPORT(+)
							   AND WDD.SERVICE_LEVEL=PARTY.SERVICE_LEVEL(+)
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
            SELECT DISTINCT
                   PRT.PARTY_NAME                                              AS BILLTONAME
                 , BILL_LOC.ADDRESS1                                           AS BILLTOADDRESS_ADDRESS1
                 , BILL_LOC.ADDRESS2                                           AS BILLTOADDRESS_ADDRESS2
                 , BILL_LOC.ADDRESS3                                           AS BILLTOADDRESS_ADDRESS3
                 , BILL_LOC.CITY                                               AS BILLTOADDRESS_CITY
                 , BILL_LOC.COUNTRY                                            AS BILLTOADDRESS_COUNTRY
                 , BILL_LOC.COUNTY                                             AS BILLTOADDRESS_COUNTY
                 , PRT.EMAIL_ADDRESS                                           AS BILLTOADDRESS_EMAIL
                 , PRT.PERSON_TITLE                                            AS BILLTOTITLE
                 , NVL(SHIPMENT_COLLECT_ACCOUNT_NUMBER,COLLECT_ACCOUNT_NUMBER) AS BILLINGACCOUNTNUMBER
                 , PRT.PERSON_FIRST_NAME                                       AS BILLTOADDRESS_FIRSTNAME
                 , PRT.PERSON_LAST_NAME                                        AS BILLTOADDRESS_LASTNAME
                 , PRT.PRIMARY_PHONE_NUMBER                                    AS BILLTOADDRESS_PHONE
                 , PRT.POSTAL_CODE                                             AS BILLTOADDRESS_POSTALCODE
                 , PRT.STATE                                                   AS BILLTOADDRESS_STATE
                 , DFLA.FREIGHT_TERMS_CODE                                     AS BILLINGMETHODID
                 , NULL                                                        AS CANCELLED
                 , PRT.PARTY_NUMBER                                            AS CUSTOMERID
                 -- , OS.ATTRIBUTE1                                               AS DESIGNATEDCARRIERID
                 , 'FGND'                                                 AS DESIGNATEDSHIPVIAID
                 -- , OS.service_level                                            AS DESIGNATEDSERVICELEVELID
                 , OTD.SHIPMENT_NUMBER                                         AS DESIGNATEDSHIPMENTID
                 , Decode(DA.ADDRESS_LINE_1
                               , null, SHIP_LOC.ADDRESS1
                               , DA.ADDRESS_LINE_1) AS DESTINATIONADDRESS_ADDRESS1
                 , Decode(DA.ADDRESS_LINE_1
                               , null , SHIP_LOC.ADDRESS2
                               , DA.ADDRESS_LINE_2) AS DESTINATIONADDRESS_ADDRESS2
                 , NULL                             AS DESTINATIONADDRESS_ADDRESS3
                 , Decode(DA.ADDRESS_LINE_1
                               , null, SHIP_LOC.CITY
                               , DA.CITY) AS DESTINATIONADDRESS_CITY
                 , Decode(DA.ADDRESS_LINE_1
                               , null, SHIP_LOC.COUNTRY
                               , DA.COUNTRY) AS DESTINATIONADDRESS_COUNTRY
                 , Decode(DA.ADDRESS_LINE_1
                               , null, SHIP_LOC.COUNTY
                               , DA.COUNTY)                              AS DESTINATIONADDRESS_COUNTY
                 , NULL                                                  AS DESTINATIONADDRESS_EMAIL
                 , NULL                                                  AS DESTINATIONADDRESS_FIRSTNAME
                 , NULL                                                  AS DESTINATIONADDRESS_LASTNAME
                 , NVL(DA.PHONE_NUMBER,HZP_SHIP_TO.PRIMARY_PHONE_NUMBER) AS DESTINATIONADDRESS_PHONE
                 , NVL(DA.POSTAL_CODE,HZP_SHIP_TO.POSTAL_CODE)           AS DESTINATIONADDRESS_POSTALCODE
                 , NVL(DA.STATE,SHIP_LOC.STATE)                          AS DESTINATIONADDRESS_STATE
                 , IOP.ORGANIZATION_CODE                                 AS SHIPFROMORGANIZATIONCODE
                 , NULL                                                  AS SHIPTOORGANIZATIONCODE
                 , TO_CHAR(DHA.CREATION_DATE,'YYYY/MM/DD')               AS ORDERPLACEDDATETIME
                 , OTD.ORDER_TYPE_FOR_PASS_THRU                          AS ORDERTYPE
                 , DFLA.SHIPMENT_PRIORITY_CODE                           AS PRIORITY
                 , OTD.RESIDENTIAL_INDICATOR                             AS RESIDENTIALDESTINATION
                 , DECODE(DHA.PARTIAL_SHIP_ALLOWED_FLAG
                               ,'N','false'
                               ,'Y','true') AS MEDGFILLALL
                 , DHA.ORDER_NUMBER         AS SALEORDERNUMBER
                 , 'SALES ORDERS'           AS MAINORDERTYPE
                   -- , NULL                                                  AS MEDGSALESORDERNUMBER
                   -- , NULL                                                  AS MEDGSALEORDERLINENUMBER
                   -- , NULL                                                  AS MEDGORACLESHIPMENTNUMBER
                 , DHA.ORDER_NUMBER
                 , OTD.FLOOR_LOADING_REQUIRED
                 , OTD.MAX_PALLET_HEIGHT
                   -- , CD.SHIPPING_LABEL_COUNT
                   -- , CD.SHIPPING_LABEL_PLACEMENT
                   -- , CD.COMPLIANCE_LABEL_COUNT
                   -- , CD.COMPLIANCE_LABEL_PLACEMENT
                   -- , OTD.Generic1_PrepackCode
                 , OTD.Ship_To_Store_Number
                 , OTD.Ship_To_Store_Name
                 , OTD.Ship_To_Dept_Number
                 , OTD.Shipment_ShipmentRoutingRef_or_Non_Shipment
                 , OTD.EDI_Store_ID
                 , DA.CITY CITY
            FROM
                   DOO_HEADERS_ALL        DHA
                 , DOO_LINES_ALL          DLA
                 , DOO_FULFILL_LINES_ALL  DFLA
                 , HZ_CUST_ACCOUNTS       HZA
                 , HZ_PARTIES             HZP_SHIP_TO
                 , DOO_ORDER_ADDRESSES    SHIP_DOA
                 , HZ_CUST_SITE_USES_ALL  SHIP_SU
                 , HZ_PARTY_SITES         SHIP_PS
                 , HZ_LOCATIONS           SHIP_LOC
                 , HZ_CUST_ACCT_SITES_ALL SHIP_CAS
                 , DOO_ORDER_ADDRESSES    BILL_DOA
                 , HZ_CUST_SITE_USES_ALL  BILL_SU
                 , HZ_PARTY_SITES         BILL_PS
                 , HZ_LOCATIONS           BILL_LOC
                 , HZ_PARTIES             PRT
                 , HZ_CUST_ACCT_SITES_ALL BILL_CAS
                 , HR_OPERATING_UNITS     HOU
                 , INV_ORG_PARAMETERS     IOP
                 , EGP_SYSTEM_ITEMS_V     ESIB
                 , ORDER_SHIPMENTS        OS
                 , ORDER_TYPE_DFF         OTD
                 , VAS_DETAILS            VD
                 , DROPSHIP_ADDRESS       DA
                 , CUSTOMER_DETAILS       CD
                 , ship_car_tab           SCT
            WHERE
                   1                      =1
                   AND DHA.HEADER_ID      = DLA.HEADER_ID
                   AND DLA.LINE_ID        = DFLA.LINE_ID
                   AND DHA.SUBMITTED_FLAG = 'Y'
                   AND PRT.PARTY_ID       = DHA.SOLD_TO_PARTY_ID
                   AND DHA.HEADER_ID      = SHIP_DOA.HEADER_ID (+)
                   AND
                   (
                          SHIP_DOA.ADDRESS_USE_TYPE          = 'SHIP_TO'
                          OR SHIP_DOA.ADDRESS_USE_TYPE IS NULL
                   )
                   AND HZP_SHIP_TO.PARTY_ID(+)    = SHIP_DOA.PARTY_ID
                   AND SHIP_CAS.PARTY_SITE_ID (+) = SHIP_DOA.PARTY_SITE_ID
                   AND SHIP_SU.CUST_ACCT_SITE_ID  = SHIP_CAS.CUST_ACCT_SITE_ID (+)
                   AND SHIP_SU.SITE_USE_CODE      = 'SHIP_TO'
                   AND SHIP_SU.STATUS            <>'I'
                   AND HZA.PARTY_ID               = HZP_SHIP_TO.PARTY_ID
                   AND SHIP_CAS.PARTY_SITE_ID (+) = SHIP_PS.PARTY_SITE_ID
                   AND SHIP_PS.PARTY_ID           = HZP_SHIP_TO.PARTY_ID (+)
                   AND SHIP_CAS.CUST_ACCOUNT_ID   = HZA.CUST_ACCOUNT_ID (+)
                   AND SHIP_PS.LOCATION_ID        = SHIP_LOC.LOCATION_ID (+)
                   AND DHA.HEADER_ID              = BILL_DOA.HEADER_ID (+)
                   AND
                   (
                          BILL_DOA.ADDRESS_USE_TYPE          = 'BILL_TO'
                          OR BILL_DOA.ADDRESS_USE_TYPE IS NULL
                   )
                   AND BILL_DOA.CUST_ACCT_ID          = HZA.CUST_ACCOUNT_ID (+)
                   AND BILL_DOA.CUST_ACCT_SITE_USE_ID = BILL_SU.SITE_USE_ID(+)
                   AND BILL_SU.CUST_ACCT_SITE_ID      = BILL_CAS.CUST_ACCT_SITE_ID (+)
                   AND BILL_CAS.STATUS               <>'I'
                   AND BILL_CAS.PARTY_SITE_ID         = BILL_PS.PARTY_SITE_ID(+)
                   AND BILL_PS.LOCATION_ID            = BILL_LOC.LOCATION_ID (+)
                   AND DHA.CHANGE_VERSION_NUMBER      =
                   (
                          SELECT
                                 MAX(DOO.CHANGE_VERSION_NUMBER)
                          FROM
                                 DOO_HEADERS_ALL DOO
                          WHERE
                                 DOO.ORDER_NUMBER=DHA.ORDER_NUMBER
                   )
                   AND HOU.ORGANIZATION_ID            = DHA.ORG_ID
                   AND DFLA.FULFILL_ORG_ID            = IOP.ORGANIZATION_ID
                   AND DFLA.INVENTORY_ITEM_ID         = ESIB.INVENTORY_ITEM_ID
                   AND DFLA.INVENTORY_ORGANIZATION_ID = ESIB.INVENTORY_ORGANIZATION_ID
                   AND DFLA.FULFILL_LINE_ID           = OS.SOURCE_SHIPMENT_ID
                   AND DFLA.FULFILL_LINE_ID           = VD.FULFILL_LINE_ID(+)
                   AND DHA.HEADER_ID                  = OTD.HEADER_ID(+)
                   AND DHA.HEADER_ID                  = DA.HEADER_ID(+)
                   AND DHA.HEADER_ID                  = CD.HEADER_ID(+)
                   AND IOP.ATTRIBUTE3                 = 'Y'
                   AND IOP.ATTRIBUTE1                 = 'DC'
                   -- AND DHA.HEADER_ID                  = CD.HEADER_ID(+)
                   AND DHA.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
            --AND DHA.order_number='359'
            UNION ALL
            SELECT
                   NULL                                              AS BillToName
                 , NVL(TOET.Bill_To_Address1, TOEI.Bill_To_Address1) AS BILLTOADDRESS_ADDRESS1
                 , NVL(TOET.Bill_To_Address2, TOEI.Bill_To_Address2) AS BILLTOADDRESS_ADDRESS2
                 , NULL                                              AS BILLTOADDRESS_ADDRESS3
                 , NVL(TOET.Bill_To_City, TOEI.Bill_To_City )        AS BILLTOADDRESS_CITY
                 , NVL(TOET.Bill_To_COUNTRY, TOEI.Bill_To_COUNTRY)   AS BILLTOADDRESS_COUNTRY
                 , NULL                                              AS BILLTOADDRESS_COUNTY
                 , NULL                                              AS BILLTOADDRESS_EMAIL
                 , NULL                                              AS BillToTitle
                 , NULL                                              AS BillingAccountNumber
                 , NULL                                              AS BILLTOADDRESS_FIRSTNAME
                 , NULL                                              AS BILLTOADDRESS_LASTNAME
                 , NULL                                              AS BILLTOADDRESS_PHONE
                 , NULL                                              AS BILLTOADDRESS_POSTALCODE
                 , NULL                                              AS BILLTOADDRESS_STATE
                 , NULL                                              AS BILLINGMETHODID
                 , NULL                                              AS CANCELLED
                 , NULL                                              AS CUSTOMERID
                 -- , NULL                                              AS DESIGNATEDCARRIERID
                 , NULL                                              AS DESIGNATEDSHIPVIAID
                 -- , NULL                                              AS DESIGNATEDSERVICELEVELID
                 , NULL                                              AS DESIGNATEDSHIPMENTID
                 , DEST_LOC.ADDRESS_LINE_1                           AS DESTINATIONADDRESS_ADDRESS1
                 , DEST_LOC.ADDRESS_LINE_2                           AS DESTINATIONADDRESS_ADDRESS2
                 , DEST_LOC.ADDRESS_LINE_3                           AS DESTINATIONADDRESS_ADDRESS3
                 , DEST_LOC.TOWN_OR_CITY                             AS DESTINATIONADDRESS_CITY
                 , DEST_LOC.COUNTRY                                  AS DESTINATIONADDRESS_COUNTRY
                 , NULL                                              AS DESTINATIONADDRESS_COUNTY
                 , DEST_LOC.EMAIL_ADDRESS                            AS DESTINATIONADDRESS_EMAIL
                 , NULL                                              AS DESTINATIONADDRESS_FIRSTNAME
                 , NULL                                              AS DESTINATIONADDRESS_LASTNAME
                 , NULL                                              AS DESTINATIONADDRESS_PHONE
                 , DEST_LOC.postal_code                              AS DESTINATIONADDRESS_POSTALCODE
                 , NULL                                              AS DESTINATIONADDRESS_STATE
                 , IOP.ORGANIZATION_CODE                             AS SHIPFROMORGANIZATIONCODE
                 , IOP_TR_ORG.ORGANIZATION_CODE                      AS SHIPTOORGANIZATIONCODE
                 , TO_CHAR(ITH.CREATION_DATE,'YYYY/MM/DD')           AS ORDERPLACEDDATETIME
                 , NVL(TOET.Order_Type,TOEI.Order_Type)              AS ORDERTYPE
                 , NULL                                              AS PRIORITY
                 , NULL                                              AS RESIDENTIALDESTINATION
                 , NULL                                              AS MEDGFillAll
                 , ITH.HEADER_NUMBER                                 AS OriginalOrderId
                 , 'TRANSFER ORDERS'                                 AS MAINORDERTYPE
                   -- , NULL                                                                  AS MEDGSALESORDERNUMBER
                   -- , NULL                                                                  AS MEDGSALEORDERLINENUMBER
                   -- , NVL(TOET.Century_Shipment_Number,TOEI.Century_Shipment_Number)        AS MEDGORACLESHIPMENTNUMBER
                 , ITH.HEADER_NUMBER                                             AS ORDER_NUMBER
                 , NVL(TOET.Floor_Loading_Required, TOEI.Floor_Loading_Required) AS Floor_Loading_Required
                 , NVL( TOET.Max_Pallet_Height,TOEI.Max_Pallet_Height)           AS Max_Pallet_Height
                   -- , NVL(TOET.Shipping_Label_Placement,TOEI.SHIPPING_LABEL_PLACEMENT)      AS SHIPPING_LABEL_PLACEMENT
                   -- , NVL(TOET.COMPLIANCE_LABEL_PLACEMENT, TOEI.COMPLIANCE_LABEL_PLACEMENT) AS COMPLIANCE_LABEL_PLACEMENT
                 , NULL AS Ship_To_Store_Number
                 , NULL AS Ship_To_Store_Name
                 , NULL AS Ship_To_Dept_Number
                 , NULL AS Shipment_ShipmentRoutingRef_or_Non_Shipment
                 , TOET.EDI_Store_ID
                 , NULL CITY
            FROM
                   INV_TRANSFER_ORDER_HEADERS ITH
                 , INV_TRANSFER_ORDER_LINES   ITL
                 , EGP_SYSTEM_ITEMS_VL        ESIB
                 , inv_org_parameters         IOP
                 , inv_org_parameters         IOP_TR_ORG
                 , HR_OPERATING_UNITS         HOU
                 , HR_LOCATIONS               DEST_LOC
                 , ORDER_SHIPMENTS            OS
                 , TRANSFER_ORDER_EFF_TRADE   TOET
                 , TRANSFER_ORDER_EFF_IO      TOEI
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
                   AND ITH.HEADER_ID                   = TOET.HEADER_ID(+)
                   AND ITH.HEADER_ID                   = TOEI.HEADER_ID(+)
                   AND IOP.ATTRIBUTE3                  ='Y'
                   AND iop.attribute1                  = 'DC'
                   AND ITl.SOURCE_SUBINVENTORY_CODE   <>'TRADESHOW'
                   AND ITH.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
       )