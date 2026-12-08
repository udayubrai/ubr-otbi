-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGP_ITEM_RELATIONSHIPS_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, EGP_TRADING_PARTNER_ITEMS, HR_LOCATIONS, HR_OPERATING_UNITS, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_ORG_PARAMETERS, INV_PICK_SLIP_LINES_V, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, MSC_SR_LOOKUP_VALUES_B, MSC_SR_LOOKUP_VALUES_TL, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES, WSH_ORG_CARRIER, WSH_ORG_CARRIER_SERVICES
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 68.sql (last saved 2025-07-28)
-- FAMILY  : F096 (variant)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--G1
SELECT
        *
FROM
        (
                WITH     ORDER_TYPE_DFF AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR1 Order_Type_For_Pass_Thru
                                            , ATTRIBUTE_CHAR2 Shipment_Number
                                            , ATTRIBUTE_CHAR3 EDI_Store_ID
                                            , DECODE(ATTRIBUTE_CHAR4
                                              ,'Y','true'
                                                      ,'false') RESIDENTIAL_INDICATOR
                                      , ATTRIBUTE_CHAR5 Shipment_Collect_Account_Number
                                      , ATTRIBUTE_CHAR6 Collect_Account_Number
                                      , ATTRIBUTE_CHAR7 Floor_Loading_Required
                                      , ATTRIBUTE_CHAR8 Max_Pallet_Height
                                      , ATTRIBUTE_CHAR9 Ship_To_Store_Number
                                      , ATTRIBUTE_CHAR10 Ship_To_Store_Name
                                      , ATTRIBUTE_CHAR11 Ship_To_Dept_Number
                                      , ATTRIBUTE_CHAR12 Shipment_ShipmentRoutingRef_or_Non_Shipment
                                      , HEADER_ID
                                      ,
                                        CASE
                                        WHEN
                                                ATTRIBUTE_CHAR13 LIKE '%2C'
                                        THEN
                                                'true'
                                        ELSE
                                                'false'
                                        END AS MEDGIsDropShip
                                      , ATTRIBUTE_CHAR14 RESERVATION_NUMBER
                                      , ATTRIBUTE_CHAR15 CONSUMER_ORDER_NUMBER
                                      , ATTRIBUTE_CHAR16 MERCHTYPECODE
									  , ATTRIBUTE_CHAR17 ALLOW_SATURDAY_DELIVERY_IND
                                FROM
                                        DOO_HEADERS_EFF_B
                                WHERE
                                        CONTEXT_CODE = 'ORDER_TYPE_FOR_PASS_THRU' )
                      , DROPSHIP_ADDRESS AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR1 SHIP_TO_NAME
                                      , ATTRIBUTE_CHAR2 ADDRESS_LINE_1
                                      , ATTRIBUTE_CHAR3 ADDRESS_LINE_2
                                      , ATTRIBUTE_CHAR4 COUNTY
                                      , ATTRIBUTE_CHAR8 DISTRICT
                                      , ATTRIBUTE_CHAR5 CITY
                                      , ATTRIBUTE_CHAR6 STATE
                                      , ATTRIBUTE_CHAR7 POSTAL_CODE
                                      , ATTRIBUTE_CHAR9 COUNTRY
                                      , ATTRIBUTE_CHAR10 PHONE_NUMBER
                                      , HEADER_ID
                                FROM
                                        DOO_HEADERS_EFF_B
                                WHERE
                                        CONTEXT_CODE = 'DROPSHIP_ADDRESS' )
                      , ORDER_SHIPMENTS AS
                        (
                                SELECT
                                        WDD.SOURCE_SHIPMENT_ID
                                      , WDD.SALES_ORDER_NUMBER
                                      , WDD.SALES_ORDER_LINE_NUMBER
                                      , WDD.SOURCE_LINE_TYPE
                                      , WDD.RELEASED_STATUS
                                      , wnd.actual_ship_date
                                      , wnd.delivery_id
                                      , wdd.DATE_SCHEDULED
                                      , Wdd.DELIVERY_DETAIL_ID
                                      , wdd.MODE_OF_TRANSPORT
                                      , wdd.last_update_date wdd_last_update_date
									  , wnd.last_update_date wnd_last_update_date
                                      , party.ATTRIBUTE1
									  ,(SELECT 1 
									      FROM HZ_PARTIES HP
										 WHERE hp.party_id = party.CARRIER_ID
										   AND hp.party_name = 'RATE_SHOP'
										   AND ROWNUM=1
									   ) RATE_SHOP_EXISTS
                                      , (
                                                select
                                                        pick_slip_number
                                                from
                                                        (
                                                                SELECT
                                                                        ROW_NUMBER () over
                                                                                           (
                                                                                                   PARTITION BY pick.WND_DELIVERY_ID
                                                                                                   order by pick.WND_DELIVERY_ID
                                                                                           )
                                                                        rownumber
                                                                      ,pick.pick_slip_number
                                                                        -- pick.*
                                                                FROM
                                                                        inv_pick_slip_lines_v pick
                                                                WHERE
                                                                        1                       = 1
                                                                AND     pick.move_order_line_id = wdd.move_order_line_id
                                                                and     pick.DELIVERY_DETAIL_ID = wdd.DELIVERY_DETAIL_ID )
                                                where
                                                        rownumber=1 ) pick_slip_number
                                      , (
                                                select
                                                        PICK_SLIP_LINE
                                                from
                                                        (
                                                                SELECT
                                                                        pick.PICK_SLIP_LINE
                                                                      , ROW_NUMBER () over
                                                                                           (
                                                                                                   PARTITION BY pick.WND_DELIVERY_ID
                                                                                                   order by pick.WND_DELIVERY_ID
                                                                                           )
                                                                        rownumber
                                                                FROM
                                                                        inv_pick_slip_lines_v pick
                                                                WHERE
                                                                        1                       = 1
                                                                AND     pick.move_order_line_id = wdd.move_order_line_id
                                                                and     pick.DELIVERY_DETAIL_ID = wdd.DELIVERY_DETAIL_ID )
                                                where
                                                        rownumber=1 )pick_slip_LINE_number
                                FROM
                                        WSH_DELIVERY_DETAILS WDD
                                      , WSH_DELIVERY_ASSIGNMENTS WDA
                                      , WSH_NEW_DELIVERIES WND
                                      , WSH_ORG_CARRIER_SERVICES PARTY
                                WHERE
                                        1                      =1
                                AND     WDD.DELIVERY_DETAIL_ID = WDA.DELIVERY_DETAIL_ID
                                AND     WDA.DELIVERY_ID        = WND.DELIVERY_ID
                                AND     WDD.RELEASED_STATUS    = 'S'
                                        -- AND WDD.RELEASED_STATUS IN ('Y')--- Added only for debug revert it to "AND WDD.RELEASED_STATUS IN ('S')"
                                AND     WdD.CARRIER_ID        = PARTY.CARRIER_ID(       +)
                                and     WDD.MODE_OF_TRANSPORT = PARTY.MODE_OF_TRANSPORT(+)
                                AND     WDD.SERVICE_LEVEL     =PARTY.SERVICE_LEVEL(     +)
                                and     PARTY.ORGANIZATION_ID is null
                                and     WDD.SOURCE_LINE_TYPE ='SALES_ORDER'
                                --AND     wdd.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE )
								AND     wnd.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE 
								AND NOT EXISTS (SELECT 1 
								                  FROM WSH_DELIVERY_DETAILS WDDN
												 WHERE WDDN.SOURCE_HEADER_ID = WDD.SOURCE_HEADER_ID
												   AND WDDN.RELEASED_STATUS    <> 'S'
								               )
								)
                      , ORDER_SHIPMENTS1 AS
                        (
                                SELECT
                                        WDD.SOURCE_SHIPMENT_ID
                                      , WDD.SALES_ORDER_NUMBER
                                      , WDD.SALES_ORDER_LINE_NUMBER
                                      , WDD.SOURCE_LINE_TYPE
                                      , WDD.RELEASED_STATUS
                                      , wnd.actual_ship_date
                                      , wnd.delivery_id
                                      , wdd.DATE_SCHEDULED
                                      , Wdd.DELIVERY_DETAIL_ID
                                      , wdd.MODE_OF_TRANSPORT
                                      , wdd.last_update_date wdd_last_update_date
									  , wnd.last_update_date wnd_last_update_date
                                      , party.ATTRIBUTE1
                                      , (
                                                select
                                                        pick_slip_number
                                                from
                                                        (
                                                                SELECT
                                                                        ROW_NUMBER () over
                                                                                           (
                                                                                                   PARTITION BY pick.WND_DELIVERY_ID
                                                                                                   order by pick.WND_DELIVERY_ID
                                                                                           )
                                                                        rownumber
                                                                      ,pick.pick_slip_number
                                                                        -- pick.*
                                                                FROM
                                                                        inv_pick_slip_lines_v pick
                                                                WHERE
                                                                        1                       = 1
                                                                AND     pick.move_order_line_id = wdd.move_order_line_id
                                                                and     pick.DELIVERY_DETAIL_ID = wdd.DELIVERY_DETAIL_ID )
                                                where
                                                        rownumber=1 ) pick_slip_number
                                      , (
                                                select
                                                        PICK_SLIP_LINE
                                                from
                                                        (
                                                                SELECT
                                                                        pick.PICK_SLIP_LINE
                                                                      , ROW_NUMBER () over
                                                                                           (
                                                                                                   PARTITION BY pick.WND_DELIVERY_ID
                                                                                                   order by pick.WND_DELIVERY_ID
                                                                                           )
                                                                        rownumber
                                                                FROM
                                                                        inv_pick_slip_lines_v pick
                                                                WHERE
                                                                        1                       = 1
                                                                AND     pick.move_order_line_id = wdd.move_order_line_id
                                                                and     pick.DELIVERY_DETAIL_ID = wdd.DELIVERY_DETAIL_ID )
                                                where
                                                        rownumber=1 )pick_slip_LINE_number
                                FROM
                                        WSH_DELIVERY_DETAILS WDD
                                      , WSH_DELIVERY_ASSIGNMENTS WDA
                                      , WSH_NEW_DELIVERIES WND
                                      , WSH_ORG_CARRIER_SERVICES PARTY
                                WHERE
                                        1                      =1
                                AND     WDD.DELIVERY_DETAIL_ID = WDA.DELIVERY_DETAIL_ID
                                AND     WDA.DELIVERY_ID        = WND.DELIVERY_ID
                                AND     WDD.RELEASED_STATUS    = 'S'
                                        -- AND WDD.RELEASED_STATUS IN ('Y')--- Added only for debug revert it to "AND WDD.RELEASED_STATUS IN ('S')"
                                AND     WdD.CARRIER_ID        = PARTY.CARRIER_ID(       +)
                                and     WDD.MODE_OF_TRANSPORT = PARTY.MODE_OF_TRANSPORT(+)
                                AND     WDD.SERVICE_LEVEL     =PARTY.SERVICE_LEVEL(     +)
                                and     PARTY.ORGANIZATION_ID is null
                                and     wdd.SOURCE_LINE_TYPE ='TRANSFER_ORDER'
                                --AND     wdd.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE )
								AND     wnd.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE 
								AND NOT EXISTS (SELECT 1 
								                  FROM WSH_DELIVERY_DETAILS WDDN
												 WHERE WDDN.SOURCE_HEADER_ID = WDD.SOURCE_HEADER_ID
												   AND WDDN.RELEASED_STATUS    <> 'S'
								               ))
                      , WSH_ORG_CARRIER AS
                        (
                                SELECT
                                        HZ.PARTY_NAME CARRIER_NAME
                                      , PARTY.MODE_OF_TRANSPORT
                                      , PARTY.SERVICE_LEVEL
                                      , party.ATTRIBUTE1
                                      , (HZ.PARTY_NAME
                                        ||      '-'
                                        ||      PARTY.MODE_OF_TRANSPORT
                                        ||      '-'
                                        ||      PARTY.SERVICE_LEVEL) SHIPMENT_METHOD
                                FROM
                                        WSH_ORG_CARRIER_SERVICES PARTY
                                      , HZ_PARTIES HZ
                                WHERE
                                        PARTY.CARRIER_ID = HZ.PARTY_ID
                                AND     parent_id IS NULL )
                      , TRANSFER_ORDER_EFF_TRADE AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR1 Bill_To_Address1
                                      , ATTRIBUTE_CHAR2 Bill_To_Address2
                                      , ATTRIBUTE_CHAR3 Bill_To_City
                                      , ATTRIBUTE_CHAR4 Bill_To_state
                                      , ATTRIBUTE_CHAR5 Bill_To_Country
                                      , ATTRIBUTE_CHAR6 Bill_To_ZIP_Code
                                      , ATTRIBUTE_CHAR7 Century_Shipment_Number
                                      , ATTRIBUTE_CHAR8 Order_Type
                                      , ATTRIBUTE_CHAR9 Shipping_Instructions
                                      , ATTRIBUTE_CHAR10 Packing_Instructions
                                      , ATTRIBUTE_CHAR11 EDI_Store_ID
                                      , ATTRIBUTE_CHAR12 Floor_Loading_Required
                                      , ATTRIBUTE_CHAR13 Max_Pallet_Height
                                      , ATTRIBUTE_CHAR14 Shipping_Label_Placement
                                      , ATTRIBUTE_CHAR15 Compliance_Label_Placement
                                      , ATTRIBUTE_CHAR16 shipToPhone --MD_Contact_Name
                                      , HEADER_ID
                                      , ATTRIBUTE_CHAR19 shipToCompanyName
                                      , ATTRIBUTE_CHAR20 shipToAttention
                                FROM
                                        INV_TRANSFER_ORDER_HEADERS
                                WHERE
                                        ATTRIBUTE_CATEGORY IN ('TradeShow'
                                                            , 'TRADESHOW_CRP') )
                                                          , TRANSFER_ORDER_EFF_IO AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR1 Bill_To_Address1
                                      , ATTRIBUTE_CHAR2 Bill_To_Address2
                                      , ATTRIBUTE_CHAR3 Bill_To_City
                                      , ATTRIBUTE_CHAR4 Bill_To_state
                                      , ATTRIBUTE_CHAR5 Bill_To_Country
                                      , ATTRIBUTE_CHAR6 Bill_To_ZIP_Code
                                      , ATTRIBUTE_CHAR7 Century_Shipment_Number
                                      , ATTRIBUTE_CHAR8 Order_Type
                                      , ATTRIBUTE_CHAR9 Shipping_Instructions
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
                                        ATTRIBUTE_CATEGORY='INTER_ORG_TRANSFER' )
                      , SHIPMENT_PRIORITY AS
                        (
                                SELECT
                                        ShipmentPriority.LOOKUP_CODE
                                      , ShipmentPriority.LOOKUP_TYPE
                                      , ShipmentPriorityTranslation.LANGUAGE
                                      , ShipmentPriorityTranslation.LOOKUP_CODE AS LOOKUP_CODE1
                                      , ShipmentPriorityTranslation.LOOKUP_TYPE AS LOOKUP_TYPE1
                                      , ShipmentPriorityTranslation.MEANING
                                FROM
                                        MSC_SR_LOOKUP_VALUES_B ShipmentPriority
                                      , MSC_SR_LOOKUP_VALUES_TL ShipmentPriorityTranslation
                                WHERE
                                        (
                                                ShipmentPriority.LOOKUP_TYPE = ShipmentPriorityTranslation.LOOKUP_TYPE
                                        AND ShipmentPriority.LOOKUP_CODE     = ShipmentPriorityTranslation.LOOKUP_CODE
                                        AND (
                                                        USERENV('LANG') ) = ShipmentPriorityTranslation.LANGUAGE )
                                AND     ShipmentPriority.LOOKUP_TYPE      = 'SHIPMENT_PRIORITY' )
                      , PASSTHRU2 AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR1  AS STCompanyName
                                      , ATTRIBUTE_CHAR2  AS STShipToAttn
                                      , ATTRIBUTE_CHAR13 AS STPhoneNumber
                                      , ATTRIBUTE_CHAR3  AS STSendShipNotification
                                      , ATTRIBUTE_CHAR14 AS STEmailAddress
                                      , ATTRIBUTE_CHAR4  AS STStreetLine1
                                      , ATTRIBUTE_CHAR5  AS STStreetLine2
                                      , ATTRIBUTE_CHAR6  AS STStreetLine3
                                      , ATTRIBUTE_CHAR7  AS STStreetLine4
                                      , ATTRIBUTE_CHAR8  AS STStreetLine5
                                      , ATTRIBUTE_CHAR9  AS STCity
                                      , ATTRIBUTE_CHAR10 AS STState
                                      , ATTRIBUTE_CHAR11 AS STZipcode
                                      , ATTRIBUTE_CHAR12 AS STCountry
                                      , ATTRIBUTE_CHAR16 AS STCountryISO3Code
                                      , ATTRIBUTE_CHAR15 AS STCountryISO2Code
									  , ATTRIBUTE_CHAR17 AS Ship_To_DC_Number  
									  , ATTRIBUTE_CHAR18 AS VendorNumber
                                      , HEADER_ID
                                FROM
                                        DOO_HEADERS_EFF_B
                                WHERE
                                        CONTEXT_CODE = 'PASS_THRU_2' )
                      , PASSTHRU3 AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR1  AS SBTAddressID
                                      , ATTRIBUTE_CHAR2  AS SBTOracleSiteID
                                      , ATTRIBUTE_CHAR3  AS SBTCompanyName
                                      , ATTRIBUTE_CHAR4  AS SBTShipToAttn
                                      , ATTRIBUTE_CHAR5  AS SBTSendShipNotification
                                      , ATTRIBUTE_CHAR6  AS SBTStreetLine1
                                      , ATTRIBUTE_CHAR7  AS SBTStreetLine2
                                      , ATTRIBUTE_CHAR8  AS SBTStreetLine3
                                      , ATTRIBUTE_CHAR9  AS SBTStreetLine4
                                      , ATTRIBUTE_CHAR10 AS SBTStreetLine5
                                      , ATTRIBUTE_CHAR11 AS SBTCity
                                      , ATTRIBUTE_CHAR12 AS SBTState
                                      , ATTRIBUTE_CHAR13 AS SBTZipcode
                                      , ATTRIBUTE_CHAR14 AS SBTCountry
                                      , ATTRIBUTE_CHAR15 AS SBTCountryISO2Code
                                      , ATTRIBUTE_CHAR16 AS SBTCountryISO3Code
                                      , ATTRIBUTE_CHAR17 AS SBTPhoneNumber
                                      , ATTRIBUTE_CHAR18 AS SBTEmailAddress
                                      , HEADER_ID
                                FROM
                                        DOO_HEADERS_EFF_B
                                WHERE
                                        CONTEXT_CODE = 'PASS_THRU_3' )
                      , ORDER_HEADER_NOTES AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR1 AS GIFT_HEADER_MESSAGE_1
                                      , ATTRIBUTE_CHAR2 AS GIFT_HEADER_MESSAGE_2
                                      , ATTRIBUTE_CHAR3 AS GIFT_HEADER_MESSAGE_3
                                      , header_id
                                FROM
                                        DOO_HEADERS_EFF_B
                                WHERE
                                        CONTEXT_CODE = 'ORDER_HEADER_NOTES' )
                      , VAS_DETAILS AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR1 VAS_DETAILS
                                      , FULFILL_LINE_ID
                                FROM
                                        DOO_FULFILL_LINES_EFF_B
                                WHERE
                                        CONTEXT_CODE = 'VAS_DETAILS' )
                      , PASS_THRU AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR4 RETAIL_PRICE
                                      , ATTRIBUTE_CHAR3 Generic1_PrepackCode
                                      , FULFILL_LINE_ID
                                      , ATTRIBUTE_CHAR5 Packing_List_Message
									  , TO_DATE(ATTRIBUTE_CHAR6,'YYYY/MM/DD')  REQUESTED_DELIVERY_END_DATE
                                FROM
                                        DOO_FULFILL_LINES_EFF_B
                                WHERE
                                        CONTEXT_CODE = 'PASS_THRU' )
                      , TRANSFER_ORDER_EFF AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR1 MD_Contact_Name
                                      , ATTRIBUTE_CHAR2 Address1
                                      , ATTRIBUTE_CHAR3 Address2
                                      , ATTRIBUTE_CHAR4 City
                                      , ATTRIBUTE_CHAR6 state
                                      , ATTRIBUTE_CHAR7 Country
                                      , ATTRIBUTE_CHAR8 Bill_To_Address1
                                      , ATTRIBUTE_CHAR9 Bill_To_Address2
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
                                        ATTRIBUTE_CATEGORY='TRADESHOW' )
                      , ORDER_TYPE_DFF1 AS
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
                                        CONTEXT_CODE = 'ORDER_TYPE_FOR_PASS_THRU' )
                      , ORDER_TYPE_FOR_PASS_THRU AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR3 EDI_Store_ID
                                      , HEADER_ID
                                FROM
                                        DOO_HEADERS_EFF_B
                                WHERE
                                        CONTEXT_CODE = 'ORDER_TYPE_FOR_PASS_THRU' )
                      , TRANSFER_ORDER_EFF_TRADE AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR1 Bill_To_Address1
                                      , ATTRIBUTE_CHAR2 Bill_To_Address2
                                      , ATTRIBUTE_CHAR3 Bill_To_City
                                      , ATTRIBUTE_CHAR4 Bill_To_state
                                      , ATTRIBUTE_CHAR5 Bill_To_Country
                                      , ATTRIBUTE_CHAR6 Bill_To_ZIP_Code
                                      , ATTRIBUTE_CHAR7 Century_Shipment_Number
                                      , ATTRIBUTE_CHAR8 Order_Type
                                      , ATTRIBUTE_CHAR9 Shipping_Instructions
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
                                                            , 'TRADESHOW_CRP') )
                                                          , TRANSFER_ORDER_EFF_IO AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR1 Bill_To_Address1
                                      , ATTRIBUTE_CHAR2 Bill_To_Address2
                                      , ATTRIBUTE_CHAR3 Bill_To_City
                                      , ATTRIBUTE_CHAR4 Bill_To_state
                                      , ATTRIBUTE_CHAR5 Bill_To_Country
                                      , ATTRIBUTE_CHAR6 Bill_To_ZIP_Code
                                      , ATTRIBUTE_CHAR7 Century_Shipment_Number
                                      , ATTRIBUTE_CHAR8 Order_Type
                                      , ATTRIBUTE_CHAR9 Shipping_Instructions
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
                                        ATTRIBUTE_CATEGORY='INTER_ORG_TRANSFER' )
                      , CUSTOMER_DETAILS AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR1 STORE_ID
                                      , FULFILL_LINE_ID
                                FROM
                                        DOO_FULFILL_LINES_EFF_B
                                WHERE
                                        CONTEXT_CODE = 'CUST_DETAILS' )
                      , OCD_DETAILS AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR1 AS OCD_ProductId
                                      , ATTRIBUTE_CHAR2 AS OCD_ITEM_DESCRIPTION
                                        -- , ATTRIBUTE_CHAR3    AS OCD_PACKING_LIST_MESSAGE
                                      , ATTRIBUTE_CHAR4 AS OCD_TOTAL_CREDIT
                                      , ATTRIBUTE_CHAR5 AS OCD_TOTAL_TAX
                                      , ATTRIBUTE_CHAR6 AS OCD_TOTAL_SHIPPING
                                      , ATTRIBUTE_CHAR7 AS OCD_ORDER_SUMMARY
                                      , ATTRIBUTE_CHAR8 AS OCD_ORDER_PAYMENT
                                      , ATTRIBUTE_CHAR9 AS OCD_SHIPPING_SURCHARGE
                                      , FULFILL_LINE_ID
									  , ATTRIBUTE_CHAR10 AS OCD_RECEIPT
                                FROM
                                        DOO_FULFILL_LINES_EFF_B
                                WHERE
                                        CONTEXT_CODE = 'OCD_DETAILS' )
                      , PRO_SHIP_DETAILS AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR1 AS SHIPPER_REFERENCE
                                      , ATTRIBUTE_CHAR2 AS CONSIGNEE_REFERENCE
                                      , ATTRIBUTE_CHAR3 AS Miscellaneous_Reference_One
                                      , ATTRIBUTE_CHAR4 AS Miscellaneous_Reference_Two
                                      , ATTRIBUTE_CHAR5 AS Miscellaneous_Reference_Three
                                      , ATTRIBUTE_CHAR6 AS Miscellaneous_Reference_Four
                                      , FULFILL_LINE_ID
                                FROM
                                        DOO_FULFILL_LINES_EFF_B
                                WHERE
                                        CONTEXT_CODE = 'PRO_SHIP_DETAILS' )
                      , PROSHIP_HEADER_DETAILS AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR1 AS PRO_SHIP_SHIPPER
                                      , ATTRIBUTE_CHAR2 AS PRO_SHIP_SERVICE
                                      , ATTRIBUTE_CHAR3 AS PRO_SHIP_FREIGHT_TERM
                                      , ATTRIBUTE_CHAR4 AS PRO_SHIP_DUTIES_TERM
                                      , HEADER_ID
                                FROM
                                        DOO_HEADERS_EFF_B
                                WHERE
                                        CONTEXT_CODE = 'PROSHIP_HEADER_DETAILS' )
                      , WSH_ORG_CARRIER AS
                        (
                                SELECT
                                        HZ.PARTY_NAME CARRIER_NAME
                                      , PARTY.MODE_OF_TRANSPORT
                                      , PARTY.SERVICE_LEVEL
                                      , party.ATTRIBUTE1
                                      , (HZ.PARTY_NAME
                                        ||      '-'
                                        ||      PARTY.MODE_OF_TRANSPORT
                                        ||      '-'
                                        ||      PARTY.SERVICE_LEVEL) SHIPMENT_METHOD
                                FROM
                                        WSH_ORG_CARRIER_SERVICES PARTY
                                      , HZ_PARTIES HZ
                                WHERE
                                        PARTY.CARRIER_ID = HZ.PARTY_ID
                                and     parent_id is null )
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
                                        CONTEXT_CODE = 'ORDER_LINE_NOTES' )
                      , ORDER_HEADER_NOTES AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR1 AS GIFT_HEADER_MESSAGE_1
                                      , ATTRIBUTE_CHAR2 AS GIFT_HEADER_MESSAGE_2
                                      , ATTRIBUTE_CHAR3 AS GIFT_HEADER_MESSAGE_3
                                      , header_id
                                FROM
                                        DOO_HEADERS_EFF_B
                                WHERE
                                        CONTEXT_CODE = 'ORDER_HEADER_NOTES' )
                      , notetype as
                        (
                                select
                                        *
                                from
                                        (
                                                SELECT
                                                        'Gift_Registry_Message'   AS NOTETYPEID
                                                      , OLN.Gift_Registry_Message AS NOTETEXT
                                                        -- , DHA.ORDER_NUMBER
                                                        -- , DLA.LINE_NUMBER
                                                      , DFLA.FULFILL_LINE_ID
                                                      , DFLA.HEADER_ID
                                                FROM
                                                        -- DOO_HEADERS_ALL DHA
                                                        -- , DOO_LINES_ALL DLA
                                                        DOO_FULFILL_LINES_ALL DFLA
                                                      , ORDER_LINE_NOTES OLN
                                                WHERE
                                                        1 =1
                                                        -- AND     DHA.HEADER_ID        = DLA.HEADER_ID
                                                        -- AND     DLA.LINE_ID          = DFLA.LINE_ID
                                                        -- AND     DHA.SUBMITTED_FLAG   = 'Y'
                                                AND     DFLA.FULFILL_LINE_ID = OLN.FULFILL_LINE_ID
                                                
                                                UNION ALL
                                                
                                                SELECT
                                                        'Gift_Message1'                                  AS NOTETYPEID
                                                      , NVL(OHN.GIFT_HEADER_MESSAGE_1,OLN.Gift_Message1) AS NOTETEXT
                                                        -- , DHA.ORDER_NUMBER
                                                        -- , DLA.LINE_NUMBER
                                                      , DFLA.FULFILL_LINE_ID
                                                      , DFLA.HEADER_ID
                                                FROM
                                                        -- DOO_HEADERS_ALL DHA
                                                        -- , DOO_LINES_ALL DLA
                                                        DOO_FULFILL_LINES_ALL DFLA
                                                      , ORDER_LINE_NOTES OLN
                                                      , ORDER_HEADER_NOTES OHN
                                                WHERE
                                                        1 =1
                                                        -- AND     DHA.HEADER_ID        = DFLA.HEADER_ID
                                                        -- AND     DLA.LINE_ID          = DFLA.LINE_ID
                                                        -- AND     DHA.SUBMITTED_FLAG   = 'Y'
                                                AND     DFLA.FULFILL_LINE_ID = OLN.FULFILL_LINE_ID(+)
                                                AND     DFLA.HEADER_ID       = OHN.HEADER_ID(      +)
                                                
                                                UNION ALL
                                                
                                                SELECT
                                                        'Gift_Message2'                                  AS NOTETYPEID
                                                      , NVL(OHN.GIFT_HEADER_MESSAGE_2,OLN.Gift_Message2) AS NOTETEXT
                                                        -- , DHA.ORDER_NUMBER
                                                        -- , DLA.LINE_NUMBER
                                                      , DFLA.FULFILL_LINE_ID
                                                      , DFLA.HEADER_ID
                                                FROM
                                                        -- DOO_HEADERS_ALL DHA
                                                        -- , DOO_LINES_ALL DLA
                                                        DOO_FULFILL_LINES_ALL DFLA
                                                      , ORDER_LINE_NOTES OLN
                                                      , ORDER_HEADER_NOTES OHN
                                                WHERE
                                                        1 =1
                                                        -- AND     DHA.HEADER_ID        = DFLA.HEADER_ID
                                                        -- AND     DLA.LINE_ID          = DFLA.LINE_ID
                                                        -- AND     DHA.SUBMITTED_FLAG   = 'Y'
                                                AND     DFLA.FULFILL_LINE_ID = OLN.FULFILL_LINE_ID(+)
                                                AND     DFLA.HEADER_ID       = OHN.HEADER_ID(      +)
                                                
                                                UNION ALL
                                                
                                                SELECT
                                                        'Gift_Message3'                                  AS NOTETYPEID
                                                      , NVL(OHN.GIFT_HEADER_MESSAGE_3,OLN.Gift_Message3) AS NOTETEXT
                                                        -- , DHA.ORDER_NUMBER
                                                        -- , DLA.LINE_NUMBER
                                                      , DFLA.FULFILL_LINE_ID
                                                      , DFLA.HEADER_ID
                                                FROM
                                                        -- DOO_HEADERS_ALL DHA
                                                        -- , DOO_LINES_ALL DLA
                                                        DOO_FULFILL_LINES_ALL DFLA
                                                      , ORDER_LINE_NOTES OLN
                                                      , ORDER_HEADER_NOTES OHN
                                                WHERE
                                                        1 =1
                                                        -- AND     DHA.HEADER_ID        = DFLA.HEADER_ID
                                                        -- AND     DLA.LINE_ID          = DFLA.LINE_ID
                                                        -- AND     DHA.SUBMITTED_FLAG   = 'Y'
                                                AND     DFLA.FULFILL_LINE_ID = OLN.FULFILL_LINE_ID(+)
                                                AND     DFLA.HEADER_ID       = OHN.HEADER_ID(      +) )
                                where
                                        NOTETEXT is not null )
                      , WAREHOUSE_PACKING_CODES AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR1 STORE_PACKING_CODE_EACH
                                      , ATTRIBUTE_CHAR2 STORE_PACKING_CODE_CASE
                                      , HEADER_ID
                                FROM
                                        DOO_HEADERS_EFF_B
                                WHERE
                                        CONTEXT_CODE = 'WAREHOUSE_PACKING_CODES' )
                      , CUSTOMER_DETAILS1 AS
                        (
                                SELECT
                                        ATTRIBUTE_CHAR1 EDI_Store_ID
                                      , ATTRIBUTE_CHAR2 SHIPPING_LABEL_COUNT
                                      , ATTRIBUTE_CHAR3 SHIPPING_LABEL_PLACEMENT
                                      , ATTRIBUTE_CHAR4 COMPLIANCE_LABEL_COUNT
                                      , ATTRIBUTE_CHAR5 COMPLIANCE_LABEL_PLACEMENT
                                      , HEADER_ID
                                FROM
                                        DOO_HEADERS_EFF_B
                                WHERE
                                        CONTEXT_CODE = 'CUSTOMER_DETAILS' )
                      , INSTRUCTIONID as
                        (
                                select
                                        *
                                from
                                        (
                                                select
                                                        NULL                        AS INSTRUCTIONID
                                                      , 'STORE_PACKING_CODE_EACH'   AS INSTRUCTIONTYPE
                                                      , WPC.STORE_PACKING_CODE_EACH AS INSTRUCTIONTEXT1
                                                      , DFLA.FULFILL_LINE_ID
                                                      , DFLA.HEADER_ID
                                                from
                                                        -- DOO_HEADERS_ALL         DHA
                                                        -- , DOO_LINES_ALL           DLA
                                                        DOO_FULFILL_LINES_ALL DFLA
                                                      , WAREHOUSE_PACKING_CODES WPC
                                                where
                                                        1 =1
                                                        -- AND DHA.HEADER_ID      = DLA.HEADER_ID
                                                        -- AND DLA.LINE_ID        = DFLA.LINE_ID
                                                        -- AND DHA.SUBMITTED_FLAG = 'Y'
                                                AND     DFLA.HEADER_ID = WPC.HEADER_ID(+)
                                                
                                                UNION ALL
                                                
                                                select
                                                        NULL                        AS INSTRUCTIONID
                                                      , 'STORE_PACKING_CODE_CASE'   AS INSTRUCTIONTYPE
                                                      , WPC.STORE_PACKING_CODE_CASE AS INSTRUCTIONTEXT1
                                                      , DFLA.FULFILL_LINE_ID
                                                      , DFLA.HEADER_ID
                                                from
                                                        -- DOO_HEADERS_ALL         DHA
                                                        -- , DOO_LINES_ALL           DLA
                                                        DOO_FULFILL_LINES_ALL DFLA
                                                      , WAREHOUSE_PACKING_CODES WPC
                                                where
                                                        1 =1
                                                        -- AND DHA.HEADER_ID      = DLA.HEADER_ID
                                                        -- AND DLA.LINE_ID        = DFLA.LINE_ID
                                                        -- AND DHA.SUBMITTED_FLAG = 'Y'
                                                AND     DFLA.HEADER_ID = WPC.HEADER_ID(+)
                                                
                                                UNION ALL
                                                
                                                select
                                                        NULL                      AS INSTRUCTIONID
                                                      , 'PACKING_INSTRUCTIONS'    AS INSTRUCTIONTYPE
                                                      , DFLA.PACKING_INSTRUCTIONS AS INSTRUCTIONTEXT1
                                                      , DFLA.FULFILL_LINE_ID
                                                      , DFLA.HEADER_ID
                                                from
                                                        -- DOO_HEADERS_ALL       DHA
                                                        -- , DOO_LINES_ALL         DLA
                                                        DOO_FULFILL_LINES_ALL DFLA
                                                where
                                                        1 =1
                                                -- AND DHA.HEADER_ID      = DLA.HEADER_ID
                                                -- AND DLA.LINE_ID        = DFLA.LINE_ID
                                                -- AND DHA.SUBMITTED_FLAG = 'Y'
                                                
                                                UNION ALL
                                                
                                                select
                                                        NULL                       AS INSTRUCTIONID
                                                      , 'SHIPPING_INSTRUCTIONS'    AS INSTRUCTIONTYPE
                                                      , DFLA.SHIPPING_INSTRUCTIONS AS INSTRUCTIONTEXT1
                                                      , DFLA.FULFILL_LINE_ID
                                                      , DFLA.HEADER_ID
                                                from
                                                        -- DOO_HEADERS_ALL       DHA
                                                        -- , DOO_LINES_ALL         DLA
                                                        DOO_FULFILL_LINES_ALL DFLA
                                                where
                                                        1 =1
                                                -- AND DHA.HEADER_ID      = DLA.HEADER_ID
                                                -- AND DLA.LINE_ID        = DFLA.LINE_ID
                                                -- AND DHA.SUBMITTED_FLAG = 'Y'
                                                
                                                UNION ALL
                                                
                                                select
                                                        NULL   AS INSTRUCTIONID
                                                      , 'PACK' AS INSTRUCTIONTYPE
                                                      , 'SHIPPING_LABEL_PLACEMENT:'
                                                        ||      CD.SHIPPING_LABEL_PLACEMENT
                                                        ||      ','
                                                        ||      'COMPLIANCE_LABEL_PLACEMENT:'
                                                        ||      CD.COMPLIANCE_LABEL_PLACEMENT AS INSTRUCTIONTEXT1
                                                      , DFLA.FULFILL_LINE_ID
                                                      , DFLA.HEADER_ID
                                                from
                                                        -- DOO_HEADERS_ALL       DHA
                                                        -- , DOO_LINES_ALL         DLA
                                                        DOO_FULFILL_LINES_ALL DFLA
                                                      , CUSTOMER_DETAILS1 CD
                                                where
                                                        1 =1
                                                        -- AND DHA.HEADER_ID      = DLA.HEADER_ID
                                                AND     DFLA.HEADER_ID = CD.HEADER_ID(+)
                                                        -- AND DLA.LINE_ID        = DFLA.LINE_ID
                                                        -- AND DHA.SUBMITTED_FLAG = 'Y'
                                                AND     (
                                                                CD.SHIPPING_LABEL_PLACEMENT is not null
                                                        or CD.COMPLIANCE_LABEL_PLACEMENT is not null) )
                                where
                                        INSTRUCTIONTEXT1 is not null )
                SELECT DISTINCT
                        HZP_BILL_TO.PARTY_NAME                                      AS BILLTONAME
                      , BILL_LOC.ADDRESS1                                           AS BILLTOADDRESS_ADDRESS1
                      , BILL_LOC.ADDRESS2                                           AS BILLTOADDRESS_ADDRESS2
                      , BILL_LOC.ADDRESS3                                           AS BILLTOADDRESS_ADDRESS3
                      , BILL_LOC.CITY                                               AS BILLTOADDRESS_CITY
                      , BILL_LOC.COUNTRY                                            AS BILLTOADDRESS_COUNTRY
                      , BILL_LOC.COUNTY                                             AS BILLTOADDRESS_COUNTY
                      , HZP_BILL_TO.EMAIL_ADDRESS                                   AS BILLTOADDRESS_EMAIL
                      , HZP_BILL_TO.PERSON_TITLE                                    AS BILLTOTITLE
                      , NVL(SHIPMENT_COLLECT_ACCOUNT_NUMBER,COLLECT_ACCOUNT_NUMBER) AS BILLINGACCOUNTNUMBER
                      , HZP_BILL_TO.PERSON_FIRST_NAME                               AS BILLTOADDRESS_FIRSTNAME
                      , HZP_BILL_TO.PERSON_LAST_NAME                                AS BILLTOADDRESS_LASTNAME
                      , HZP_BILL_TO.PRIMARY_PHONE_NUMBER                            AS BILLTOADDRESS_PHONE
                      , BILL_LOC.POSTAL_CODE                                        AS BILLTOADDRESS_POSTALCODE
                      , BILL_LOC.STATE                                              AS BILLTOADDRESS_STATE
                      , (
                                SELECT
                                        SrLookupValueTranslation.MEANING
                                FROM
                                        MSC_SR_LOOKUP_VALUES_TL SrLookupValueTranslation
                                WHERE
                                        SrLookupValueTranslation.LOOKUP_TYPE = 'WSH_FREIGHT_CHARGE_TERMS'
                                AND     SrLookupValueTranslation.LOOKUP_CODE = DFLA.FREIGHT_TERMS_CODE
                                AND     SrLookupValueTranslation.LANGUAGE    ='US'
                                AND     rownum                               =1 ) AS BILLINGMETHODID
                            , NULL                                                      AS CANCELLED
                            , PRT.PARTY_NUMBER                                          AS CUSTOMERID
                            , DECODE(DA.ADDRESS_LINE_1
                              , NULL, SHIP_LOC.ADDRESS1
                                      , DA.ADDRESS_LINE_1) AS DESTINATIONADDRESS_ADDRESS1
                            , DECODE(DA.ADDRESS_LINE_1
                              , NULL , SHIP_LOC.ADDRESS2
                                      , DA.ADDRESS_LINE_2) AS DESTINATIONADDRESS_ADDRESS2
                            , NULL                               AS DESTINATIONADDRESS_ADDRESS3
                            , DECODE(DA.ADDRESS_LINE_1
                              , NULL, SHIP_LOC.CITY
                                      , DA.CITY) AS DESTINATIONADDRESS_CITY
                            , DECODE(DA.ADDRESS_LINE_1
                              , NULL, SHIP_LOC.COUNTRY
                                      , DA.COUNTRY) AS DESTINATIONADDRESS_COUNTRY
                            , DECODE(DA.ADDRESS_LINE_1
                              , NULL, SHIP_LOC.COUNTY
                                      , DA.COUNTY) AS DESTINATIONADDRESS_COUNTY
                            --, NULL                       AS DESTINATIONADDRESS_EMAIL --Commented for P3-PROD-601 on 13Jul2023
                            , DECODE(PT2.STSendShipNotification,'Y',PT2.STEmailAddress) AS DESTINATIONADDRESS_EMAIL --Added for P3-PROD-601 on 13Jul2023
							, REGEXP_SUBSTR (DECODE(DA.ADDRESS_LINE_1
                              , NULL, NVL(
                                        (
                                                select
                                                        ContactPersonParty.PERSON_FIRST_NAME
                                                from
                                                        HZ_CUST_ACCOUNT_ROLES CustomerAccountContact
                                                      , HZ_PARTIES ContactPersonParty
                                                where
                                                        1                                        =1
                                                AND     CustomerAccountContact.STATUS            = 'A'
                                                and     CustomerAccountContact.CONTACT_PERSON_ID = ContactPersonParty.PARTY_ID
                                                and     CustomerAccountContact.CUST_ACCT_SITE_ID = SHIP_CAS.CUST_ACCT_SITE_ID
                                                and     rownum                                   =1 ),PT2.STShipToAttn)
                                      , DA.SHIP_TO_NAME), '[A-z]*' ) AS DESTINATIONADDRESS_FIRSTNAME
                                    , REGEXP_REPLACE
                        ( DECODE(DA.ADDRESS_LINE_1
                                      , NULL, NVL(
                                                (
                                                        select
                                                                ContactPersonParty.PERSON_LAST_NAME
                                                        from
                                                                HZ_CUST_ACCOUNT_ROLES CustomerAccountContact
                                                              , HZ_PARTIES ContactPersonParty
                                                        where
                                                                1                                        =1
                                                        AND     CustomerAccountContact.STATUS            = 'A'
                                                        and     CustomerAccountContact.CONTACT_PERSON_ID = ContactPersonParty.PARTY_ID
                                                        and     CustomerAccountContact.CUST_ACCT_SITE_ID = SHIP_CAS.CUST_ACCT_SITE_ID
                                                        and     rownum                                   =1 ),PT2.STShipToAttn)
                                              , DA.SHIP_TO_NAME), '^[^ ]+ (.*)$', '\1') AS DESTINATIONADDRESS_LASTNAME
                                            , DECODE(DA.ADDRESS_LINE_1
                                            , NULL, NVL(
                                        (
                                                select
                                                        (ContactPersonParty.PRIMARY_PHONE_COUNTRY_CODE
                                                        ||      ContactPersonParty.PRIMARY_PHONE_AREA_CODE
                                                        ||      ContactPersonParty.PRIMARY_PHONE_NUMBER
                                                        ||      ContactPersonParty.PRIMARY_PHONE_EXTENSION)
                                                from
                                                        HZ_CUST_ACCOUNT_ROLES CustomerAccountContact
                                                      , HZ_PARTIES ContactPersonParty
                                                where
                                                        1                                        =1
                                                AND     CustomerAccountContact.STATUS            = 'A'
                                                and     CustomerAccountContact.CONTACT_PERSON_ID = ContactPersonParty.PARTY_ID
                                                and     CustomerAccountContact.CUST_ACCT_SITE_ID = SHIP_CAS.CUST_ACCT_SITE_ID
                                                and     rownum                                   =1 ),PT2.STPhoneNumber)
                                      , DA.PHONE_NUMBER) AS DESTINATIONADDRESS_PHONE
                                    , DECODE(DA.ADDRESS_LINE_1
                                    , NULL, (SHIP_LOC.POSTAL_CODE
                                        ||      SHIP_LOC.POSTAL_PLUS4_CODE)
                                      , DA.POSTAL_CODE) AS DESTINATIONADDRESS_POSTALCODE
                            , DECODE(DA.ADDRESS_LINE_1
                              , NULL, SHIP_LOC.STATE
                                      , DA.STATE)               AS DESTINATIONADDRESS_STATE
                                                  , IOP.ORGANIZATION_CODE                   AS SHIPFROMORGANIZATIONCODE
                                                  , NULL                                    AS SHIPTOORGANIZATIONCODE
                                                  , TO_CHAR(DHA.CREATION_DATE,'YYYY/MM/DD') AS ORDERPLACEDDATETIME
                                                  , OTD.ORDER_TYPE_FOR_PASS_THRU            AS ORDERTYPE
                                                  , DECODE(UPPER(SP.MEANING)
                                                  ,'HIGH', 10
                                      ,'MEDIUM'     , 20
                                              ,'LOW', 30) AS PRIORITY
                      , OTD.RESIDENTIAL_INDICATOR         AS RESIDENTIALDESTINATION
                                        , DECODE(DHA.PARTIAL_SHIP_ALLOWED_FLAG
                                        ,'N','true'
                                      ,'Y','false') AS MEDGFILLALL
                      , DHA.ORDER_NUMBER            AS OriginalOrderId
                            , 'SALES ORDERS'              AS MAINORDERTYPE
                            , DHA.ORDER_NUMBER
                            , OTD.FLOOR_LOADING_REQUIRED
                            , OTD.MAX_PALLET_HEIGHT
                            , OTD.Ship_To_Store_Number
                            , OTD.Ship_To_Store_Name
                            , OTD.Ship_To_Dept_Number
                            , OTD.Shipment_ShipmentRoutingRef_or_Non_Shipment
                            , OTD.EDI_Store_ID
                            , DECODE(DA.ADDRESS_LINE_1
                              , NULL, NVL(PT2.STCity,SHIP_LOC.CITY)
                                      , DA.CITY) CITY
                                             , MEDGIsDropShip
                                             , DECODE(OS.MODE_OF_TRANSPORT
                                             ,'TL_LTL','true'
                                      ,'PARCEL','false') MEDGLTLTL
                      , NULL shipToAttention
                                        , NVL(SHIP_PS.party_site_name,PT2.STCompanyName) AS STCompanyName
                                        , PT2.STShipToAttn
                                        , PT2.STPhoneNumber
                                        , decode(PT2.STSendShipNotification
                                        ,'Y','true'
                                      ,'N','false'
                                              ,'false') STSendShipNotification --modified in SIT call privious value was PT2.STSendShipNotification
                      , PT2.STEmailAddress
                      , PT2.STStreetLine1
                      , PT2.STStreetLine2
                      , PT2.STStreetLine3
                      , PT2.STStreetLine4
                      , PT2.STStreetLine5
                      , PT2.STCity
                      , PT2.STState
                      , PT2.STZipcode
                      , PT2.STCountry
                      , PT2.STCountryISO3Code
                      , PT2.STCountryISO2Code
					  , PT2.Ship_To_DC_Number  
					  , PT2.VendorNumber
                      , OTD.RESERVATION_NUMBER
                      , OTD.CONSUMER_ORDER_NUMBER
                      , OTD.MERCHTYPECODE
					  , OTD.ALLOW_SATURDAY_DELIVERY_IND
                      , PT3.SBTAddressID
                      , PT3.SBTOracleSiteID
                      , PT3.SBTCompanyName
                      , PT3.SBTShipToAttn
                      , PT3.SBTSendShipNotification
                      , PT3.SBTStreetLine1
                      , PT3.SBTStreetLine2
                      , PT3.SBTStreetLine3
                      , PT3.SBTStreetLine4
                      , PT3.SBTStreetLine5
                      , PT3.SBTCity
                      , PT3.SBTState
                      , PT3.SBTZipcode
                      , PT3.SBTCountry
                      , PT3.SBTCountryISO2Code
                      , PT3.SBTCountryISO3Code
                      , PT3.SBTPhoneNumber
                      , PT3.SBTEmailAddress
                      , HZA.ATTRIBUTE24 WMS_PRINT_TEMPLATE
                      , HZA.ACCOUNT_NUMBER SHIP_TO_ACCOUNT_NUMBER
                      , (
                                SELECT
                                        HZAB.ACCOUNT_NUMBER
                                FROM
                                        HZ_CUST_ACCOUNTS HZAB
                                WHERE
                                        HZAB.CUST_ACCOUNT_ID = BILL_CAS.CUST_ACCOUNT_ID
                                AND     ROWNUM               =1 ) BILL_TO_ACCOUNT_NUMBER
                      ,PHD.PRO_SHIP_SHIPPER
                      ,PHD.PRO_SHIP_SERVICE
                      ,PHD.PRO_SHIP_FREIGHT_TERM
                      ,PHD.PRO_SHIP_DUTIES_TERM
                        ----------------------------------------line level ------------
                      , nvl(ESIB1.TP_ITEM_NUMBER, (
                                select
                                        etpi.TP_ITEM_NUMBER
                                from
                                        egp_item_relationships_b eir
                                      , EGP_TRADING_PARTNER_ITEMS etpi
                                        -- , doo_headers_all           dha1
                                where
                                        1                      =1
                                and     eir.tp_item_id         = etpi.tp_item_id
                                and     etpi.TP_TYPE           ='CUSTOMER'
                                and     eir.inventory_item_id  =ESIB.inventory_item_id
                                and     etpi.TRADING_PARTNER_ID=dha.SOLD_TO_PARTY_ID
                                and     (
                                                HZA.ACCOUNT_NUMBER = etpi.ATTRIBUTE1
                                        or HZA.ACCOUNT_NUMBER      = etpi.ATTRIBUTE2
                                        or HZA.ACCOUNT_NUMBER      = etpi.ATTRIBUTE3
                                        or HZA.ACCOUNT_NUMBER      = etpi.ATTRIBUTE4										
										or HZA.ACCOUNT_NUMBER      = etpi.ATTRIBUTE5
										or HZA.ACCOUNT_NUMBER      = etpi.ATTRIBUTE6
										or HZA.ACCOUNT_NUMBER      = etpi.ATTRIBUTE7
										or HZA.ACCOUNT_NUMBER      = etpi.ATTRIBUTE8
										or HZA.ACCOUNT_NUMBER      = etpi.ATTRIBUTE9
										or HZA.ACCOUNT_NUMBER      = etpi.ATTRIBUTE10
										OR NVL(etpi.ATTRIBUTE1,HZA.ACCOUNT_NUMBER)  = HZA.ACCOUNT_NUMBER
										)
                                and     rownum                     =1 ) ) AS CUSTOMERITEMNUMBER
                      , DECODE(OS.RATE_SHOP_EXISTS, 1,'STANDARDR',NULL)              AS DESIGNATEDPARCELRATESHOPGROUPID
                      , OS.ATTRIBUTE1                                     AS DESIGNATEDSHIPVIAID
                      , OTD.Shipment_Number                               AS DESIGNATEDSHIPMENTID
                      , ESIB.ITEM_NUMBER                                  AS ITEMID
                      , DFLA.ORDERED_QTY                                  AS ORDEREDQUANTITY
                      , DLA.SOURCE_LINE_NUMBER                                   AS OriginalOrderLineId
                      , DFLA.ORDERED_UOM                                  AS QUANTITYUOMID
                      , Dha.CUSTOMER_PO_NUMBER                            AS REFERENCEORDER
                      , NULL                                              AS REFERENCEORDERLINE
                      , DFLA.UNIT_SELLING_PRICE                           AS UNITPRICE
                      , OS.PICK_SLIP_NUMBER                               AS MEDGORACLEPICKSLIPNUMBER
                      , OS.pick_slip_LINE_number                          AS MEDGORACLEPICKSLIPLINENUMBER
                      , OS.delivery_id                                    AS MEDGORACLESHIPMENTNUMBER
                      , OS.DELIVERY_DETAIL_ID                             AS MEDGORACLESHIPMENTLINENUMBER
                      , VD.VAS_DETAILS                                    AS VASDETAILS
                      , TO_CHAR(DFLA.SCHEDULE_SHIP_DATE,'YYYY/MM/DD')     AS SCHEDULESHIPDATE
					  , TO_CHAR(NVL(PT.REQUESTED_DELIVERY_END_DATE,DFLA.SCHEDULE_SHIP_DATE+21),'YYYY/MM/DD') AS REQUESTED_DELIVERY_END_DATE
                      , PT.RETAIL_PRICE
                      , PT.PACKING_LIST_MESSAGE
                      , DLA.SOURCE_LINE_NUMBER AS LINE_NUMBER
                      , PT.Generic1_PrepackCode
                      , CD.STORE_ID
                      , OCD.OCD_ProductId
                      , OCD.OCD_ITEM_DESCRIPTION
                      , OCD.OCD_TOTAL_CREDIT
                      , OCD.OCD_TOTAL_TAX
                      , OCD.OCD_TOTAL_SHIPPING
                      , OCD.OCD_ORDER_SUMMARY
                      , OCD.OCD_ORDER_PAYMENT
                      , OCD.OCD_SHIPPING_SURCHARGE
					  , OCD.OCD_RECEIPT
                      , PRO.SHIPPER_REFERENCE
                      , PRO.CONSIGNEE_REFERENCE
                      , PRO.Miscellaneous_Reference_One
                      , PRO.Miscellaneous_Reference_Two
                      , PRO.Miscellaneous_Reference_Three
                      , PRO.Miscellaneous_Reference_Four
                      , DHA.HEADER_ID
                      , DFLA.FULFILL_LINE_ID
                        -- , NULL AS NOTETEXT
                        -- , NULL AS NOTETYPEID
                      ,NT.NOTETEXT
                      ,NT.NOTETYPEID
                      , DFLA.FULFILL_LINE_ID NOTETEXT_FULFILL_LINE_ID
                      , DLA.SOURCE_LINE_NUMBER NOTETEXT_LINE_NUMBER
                        -- ,IT.INSTRUCTIONID
                        -- ,IT.INSTRUCTIONTYPE
                        -- ,IT.INSTRUCTIONTEXT1
                FROM
                        DOO_HEADERS_ALL DHA
                      , DOO_LINES_ALL DLA
                      , DOO_FULFILL_LINES_ALL DFLA
                      , HZ_CUST_ACCOUNTS HZA
                      , HZ_PARTIES HZP_SHIP_TO
                      , DOO_ORDER_ADDRESSES SHIP_DOA
                      , HZ_CUST_SITE_USES_ALL SHIP_SU
                      , HZ_PARTY_SITES SHIP_PS
                      , HZ_LOCATIONS SHIP_LOC
                      , HZ_CUST_ACCT_SITES_ALL SHIP_CAS
                      , DOO_ORDER_ADDRESSES BILL_DOA
                      , HZ_CUST_SITE_USES_ALL BILL_SU
                      , HZ_PARTY_SITES BILL_PS
                      , HZ_LOCATIONS BILL_LOC
                      , HZ_PARTIES PRT
                      , HZ_PARTIES HZP_BILL_TO
                      , HZ_CUST_ACCT_SITES_ALL BILL_CAS
                      , INV_ORG_PARAMETERS IOP
                      , ORDER_SHIPMENTS OS
                      , ORDER_TYPE_DFF OTD
                      , DROPSHIP_ADDRESS DA
                      , SHIPMENT_PRIORITY SP
                      , PASSTHRU2 PT2
                      , PASSTHRU3 PT3   -------------
                      , EGP_TRADING_PARTNER_ITEMS ESIB1
                      , EGP_SYSTEM_ITEMS_B ESIB
                      , VAS_DETAILS VD
                      , PASS_THRU PT
                      , CUSTOMER_DETAILS CD
                      , OCD_DETAILS OCD
                      , PRO_SHIP_DETAILS PRO
                      , notetype NT
                      --, INSTRUCTIONID IT
                      , PROSHIP_HEADER_DETAILS PHD
                WHERE
                        1                         =1
                AND     DHA.HEADER_ID             = DLA.HEADER_ID
                AND     DLA.LINE_ID               = DFLA.LINE_ID
                AND     DHA.SUBMITTED_FLAG        = 'Y'
                AND     PRT.PARTY_ID              = DHA.SOLD_TO_PARTY_ID
                AND     DHA.HEADER_ID             = SHIP_DOA.HEADER_ID (+)
                AND     SHIP_DOA.ADDRESS_USE_TYPE = 'SHIP_TO'
                AND     HZP_SHIP_TO.PARTY_ID(                                      +)  = SHIP_DOA.PARTY_ID
                AND     SHIP_CAS.PARTY_SITE_ID (                                   +)  = SHIP_DOA.PARTY_SITE_ID
                AND     SHIP_SU.CUST_ACCT_SITE_ID    = SHIP_CAS.CUST_ACCT_SITE_ID (+)
                        -- AND SHIP_SU.SITE_USE_CODE      = 'SHIP_TO'-- for 23909209.909507 it shows BILL_TO so commented on 16 May
                AND     SHIP_SU.STATUS                 <>'I'
                AND     HZA.PARTY_ID                   = HZP_SHIP_TO.PARTY_ID
                AND     SHIP_CAS.PARTY_SITE_ID (                            +)    = SHIP_PS.PARTY_SITE_ID
                AND     SHIP_PS.PARTY_ID               = HZP_SHIP_TO.PARTY_ID (+)
                AND     SHIP_CAS.CUST_ACCOUNT_ID       = HZA.CUST_ACCOUNT_ID ( +)
                AND     SHIP_PS.LOCATION_ID            = SHIP_LOC.LOCATION_ID (+)
                AND     DHA.HEADER_ID                  = BILL_DOA.HEADER_ID (  +)
                AND     BILL_DOA.ADDRESS_USE_TYPE      = 'BILL_TO'
                AND     HZP_BILL_TO.PARTY_ID           = BILL_PS.PARTY_ID
                AND     BILL_DOA.CUST_ACCT_SITE_USE_ID = BILL_SU.SITE_USE_ID(        +)
                AND     BILL_SU.CUST_ACCT_SITE_ID      = BILL_CAS.CUST_ACCT_SITE_ID (+)
                AND     BILL_CAS.STATUS                <>'I'
                AND     BILL_CAS.PARTY_SITE_ID         = BILL_PS.PARTY_SITE_ID(+)
                AND     BILL_PS.LOCATION_ID            = BILL_LOC.LOCATION_ID (+)
                AND     DFLA.FULFILL_ORG_ID            = IOP.ORGANIZATION_ID
                AND     DFLA.FULFILL_LINE_ID           = OS.SOURCE_SHIPMENT_ID
                AND     DHA.HEADER_ID                  = OTD.HEADER_ID(+)
                AND     DHA.HEADER_ID                  = DA.HEADER_ID( +)
                AND     IOP.ATTRIBUTE3                 = 'Y'
                AND     IOP.ATTRIBUTE1                 = 'DC'
                AND     DFLA.SHIPMENT_PRIORITY_CODE    = SP.LOOKUP_CODE(+)
                AND     dha.header_id                  = PT2.header_id( +)
                AND     dha.header_id                  = PT3.header_id( +)
                AND     dha.header_id                  = PHD.header_id( +)
                --AND     os.wdd_last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE                                ------------
                AND     os.wnd_last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE                                ------------
                AND     DFLA.customer_ITEM_ID          = ESIB1.TP_ITEM_ID(+)
                AND     DFLA.INVENTORY_ITEM_ID         = ESIB.INVENTORY_ITEM_ID
                AND     DFLA.INVENTORY_ORGANIZATION_ID = ESIB.INVENTORY_ORGANIZATION_ID
                AND     dfla.fulfill_line_id           = PT.fulfill_line_id (+)
                AND     DFLA.FULFILL_LINE_ID           = VD.fulfill_line_id (+)
                AND     DFLA.FULFILL_LINE_ID           = CD.fulfill_line_id (+)
                AND     DFLA.FULFILL_LINE_ID           = OCD.fulfill_line_id(+)
                AND     DFLA.FULFILL_LINE_ID           = PRO.fulfill_line_id(+)
                AND     DFLA.FULFILL_LINE_ID           = NT.fulfill_line_id( +)
                AND     DFLA.HEADER_ID                 = NT.HEADER_ID(       +)
                --AND     DFLA.FULFILL_LINE_ID           = IT.fulfill_line_id( +)
                --AND     DFLA.HEADER_ID                 = IT.HEADER_ID(       +)
                AND     dha.header_id                  = OTD.header_id(      +)
                
                UNION ALL
                
                SELECT DISTINCT
                        NULL                                                          AS BillToName
                      , NVL(TOET.Bill_To_Address1, TOEI.Bill_To_Address1)             AS BILLTOADDRESS_ADDRESS1
                      , NVL(TOET.Bill_To_Address2, TOEI.Bill_To_Address2)             AS BILLTOADDRESS_ADDRESS2
                      , NULL                                                          AS BILLTOADDRESS_ADDRESS3
                      , NVL(TOET.Bill_To_City, TOEI.Bill_To_City )                    AS BILLTOADDRESS_CITY
                      , NVL(TOET.Bill_To_COUNTRY, TOEI.Bill_To_COUNTRY)               AS BILLTOADDRESS_COUNTRY
                      , NULL                                                          AS BILLTOADDRESS_COUNTY
                      , NULL                                                          AS BILLTOADDRESS_EMAIL
                      , NULL                                                          AS BillToTitle
                      , NULL                                                          AS BillingAccountNumber
                      , NULL                                                          AS BILLTOADDRESS_FIRSTNAME
                      , NULL                                                          AS BILLTOADDRESS_LASTNAME
                      , NULL                                                          AS BILLTOADDRESS_PHONE
                      , NULL                                                          AS BILLTOADDRESS_POSTALCODE
                      , NULL                                                          AS BILLTOADDRESS_STATE
                      , NULL                                                          AS BILLINGMETHODID
                      , NULL                                                          AS CANCELLED
                      , NULL                                                          AS CUSTOMERID
                      , TOET.Bill_To_Address1                                         AS DESTINATIONADDRESS_ADDRESS1
                      , TOET.Bill_To_Address2                                         AS DESTINATIONADDRESS_ADDRESS2
                      , NULL                                                          AS DESTINATIONADDRESS_ADDRESS3
                      , TOET.Bill_To_City                                             AS DESTINATIONADDRESS_CITY
                      , TOET.Bill_To_Country                                          AS DESTINATIONADDRESS_COUNTRY
                      , NULL                                                          AS DESTINATIONADDRESS_COUNTY
                      , NULL                                                          AS DESTINATIONADDRESS_EMAIL
                      , TOET.shipToCompanyName                                        AS DESTINATIONADDRESS_FIRSTNAME
                      , NULL                                                          AS DESTINATIONADDRESS_LASTNAME
                      , TOET.shipToPhone                                              AS DESTINATIONADDRESS_PHONE
                      , TOET.Bill_To_ZIP_Code                                         AS DESTINATIONADDRESS_POSTALCODE
                      , TOET.Bill_To_State                                            AS DESTINATIONADDRESS_STATE
                      , IOP.ORGANIZATION_CODE                                         AS SHIPFROMORGANIZATIONCODE
                      , IOP_TR_ORG.ORGANIZATION_CODE                                  AS SHIPTOORGANIZATIONCODE
                      , TO_CHAR(ITH.CREATION_DATE,'YYYY/MM/DD')                       AS ORDERPLACEDDATETIME
                      , NVL(TOET.Order_Type,TOEI.Order_Type)                          AS ORDERTYPE
                      , NULL                                                          AS PRIORITY
                      , NULL                                                          AS RESIDENTIALDESTINATION
                      , 'false'                                                       AS MEDGFillAll
                      , ITH.HEADER_NUMBER                                             AS OriginalOrderId
                      , 'TRANSFER ORDERS'                                             AS MAINORDERTYPE
                      , ITH.HEADER_NUMBER                                             AS ORDER_NUMBER
                      , NVL(TOET.Floor_Loading_Required, TOEI.Floor_Loading_Required) AS Floor_Loading_Required
                      , NVL( TOET.Max_Pallet_Height,TOEI.Max_Pallet_Height)           AS Max_Pallet_Height
                      , NULL                                                          AS Ship_To_Store_Number
                      , NULL                                                          AS Ship_To_Store_Name
                      , NULL                                                          AS Ship_To_Dept_Number
                      , NULL                                                          AS Shipment_ShipmentRoutingRef_or_Non_Shipment
                      , TOET.EDI_Store_ID
                      , NULL AS CITY
                      , 'false' MEDGIsDropShip
                      ,
                        CASE
                        WHEN
                                UPPER(ITH.ATTRIBUTE_CATEGORY) IN ('TRADESHOW'
                                                               , 'TRADESHOW_CRP')
                                AND UPPER(ITL.ATTRIBUTE_CATEGORY) IN ('TRADESHOW'
                                                                   , 'TRADESHOW_CRP')
                        THEN
                                DECODE(SUBSTR(ITL.ATTRIBUTE_CHAR5,INSTR(ITL.ATTRIBUTE_CHAR5,'-',1)+1,INSTR(ITL.ATTRIBUTE_CHAR5,'-',1,2)-(INSTR(ITL.ATTRIBUTE_CHAR5,'-',1)+1))
                                                     ,'TL_LTL','true'
                                              ,'PARCEL','false')
                        ELSE
                                DECODE(OS.MODE_OF_TRANSPORT
                                                     ,'TL_LTL','true'
                                              ,'PARCEL','false')
                        END MEDGLTLTL
                      , TOET.shipToAttention
                      , NULL    AS STCompanyName
                      , NULL    AS STShipToAttn
                      , NULL    AS STPhoneNumber
                      , 'false' AS STSendShipNotification ---modified in SIT call privious value was null
                      , NULL    AS STEmailAddress
                      , NULL    AS STStreetLine1
                      , NULL    AS STStreetLine2
                      , NULL    AS STStreetLine3
                      , NULL    AS STStreetLine4
                      , NULL    AS STStreetLine5
                      , NULL    AS STCity
                      , NULL    AS STState
                      , NULL    AS STZipcode
                      , NULL    AS STCountry
                      , NULL    AS STCountryISO3Code
                      , NULL    AS STCountryISO2Code
					  , NULL    AS Ship_To_DC_Number  
					  , NULL    AS VendorNumber
                      , NULL    AS RESERVATION_NUMBER
                      , NULL    AS CONSUMER_ORDER_NUMBER
                      , NULL    AS MERCHTYPECODE
					  , NULL    AS ALLOW_SATURDAY_DELIVERY_IND
                      , NULL    AS SBTAddressID
                      , NULL    AS SBTOracleSiteID
                      , NULL    AS SBTCompanyName
                      , NULL    AS SBTShipToAttn
                      , NULL    AS SBTSendShipNotification
                      , NULL    AS SBTStreetLine1
                      , NULL    AS SBTStreetLine2
                      , NULL    AS SBTStreetLine3
                      , NULL    AS SBTStreetLine4
                      , NULL    AS SBTStreetLine5
                      , NULL    AS SBTCity
                      , NULL    AS SBTState
                      , NULL    AS SBTZipcode
                      , NULL    AS SBTCountry
                      , NULL    AS SBTCountryISO2Code
                      , NULL    AS SBTCountryISO3Code
                      , NULL    AS SBTPhoneNumber
                      , NULL    AS SBTEmailAddress
                      , NULL    AS WMS_PRINT_TEMPLATE
                      , NULL    AS SHIP_TO_ACCOUNT_NUMBER
                      , NULL    AS BILL_TO_ACCOUNT_NUMBER
                      , NULL    AS PRO_SHIP_SHIPPER
                      , NULL    AS PRO_SHIP_SERVICE
                      , NULL    AS PRO_SHIP_FREIGHT_TERM
                      , NULL    AS PRO_SHIP_DUTIES_TERM
                        -----------------------line level------------------
                      , NULL AS CUSTOMERITEMNUMBER
                      , DECODE((CASE
                        when
                                UPPER(ITL.DESTINATION_SUBINVENTORY_CODE) ='TRADESHOW'
                        then
                                (
                                        select
                                                WOC.ATTRIBUTE1
                                        from
                                                INV_TRANSFER_ORDER_LINES ITOL1
                                              , WSH_ORG_CARRIER WOC
                                        where
                                                ITOL1.ATTRIBUTE_CATEGORY IN ('TRADESHOW')
                                        and     UPPER(ITOL1.ATTRIBUTE_CHAR5)= upper(WOC.SHIPMENT_METHOD)
                                        and     ITOL1.LINE_ID               = ITL.LINE_ID
                                        and     rownum                      =1 )
                        else
                                OS.ATTRIBUTE1
                        END),NULL,'STANDARDR',NULL) AS DESIGNATEDPARCELRATESHOPGROUPID
                      ,
                        CASE
                        when
                                UPPER(ITL.DESTINATION_SUBINVENTORY_CODE) ='TRADESHOW'
                        then
                                (
                                        select
                                                WOC.ATTRIBUTE1
                                        from
                                                INV_TRANSFER_ORDER_LINES ITOL1
                                              , WSH_ORG_CARRIER WOC
                                        where
                                                ITOL1.ATTRIBUTE_CATEGORY IN ('TRADESHOW')
                                        and     UPPER(ITOL1.ATTRIBUTE_CHAR5)= upper(WOC.SHIPMENT_METHOD)
                                        and     ITOL1.LINE_ID               = ITL.LINE_ID
                                        and     rownum                      =1 )
                        else
                                OS.ATTRIBUTE1
                        END                                                             AS DESIGNATEDSHIPVIAID
                      , NVL(TOET.Century_Shipment_Number, TOEI.Century_Shipment_Number) AS DESIGNATEDSHIPMENTID
                      , ESIB.item_number                                                AS ITEMID
                      , ITL.REQUESTED_QTY                                               AS ORDEREDQUANTITY
                      , TO_CHAR(ITL.LINE_NUMBER)                                                 AS OriginalOrderLineId
                      , ITL.QTY_UOM_CODE                                                AS QUANTITYUOMID
                      , NULL                                                            AS REFERENCEORDER
                      , NULL                                                            AS REFERENCEORDERLINE
                      , ITL.UNIT_PRICE                                                  AS UNITPRICE
                      , OS.PICK_SLIP_NUMBER                                             AS MEDGORACLEPICKSLIPNUMBER
                      , OS.PICK_SLIP_LINE_NUMBER                                        AS MEDGORACLEPICKSLIPLINENUMBER
                      , NULL                                                            AS MEDGORACLESHIPMENTNUMBER
                      , OS.DELIVERY_DETAIL_ID                                           AS MEDGORACLESHIPMENTLINENUMBER
                      , NULL                                                            AS VASDETAILS
                      , to_char(os.DATE_SCHEDULED,'YYYY/MM/DD')                         AS SCHEDULESHIPDATE
					  , TO_CHAR(NVL(itl.NEED_BY_DATE,OS.DATE_SCHEDULED+21),'YYYY/MM/DD') AS REQUESTED_DELIVERY_END_DATE  
                      , NULL                                                            AS RETAIL_PRICE
                      , NULL                                                            AS PACKING_LIST_MESSAGE
                      , TO_CHAR(ITL.LINE_NUMBER)                                                 AS LINE_NUMBER
                      , NULL                                                            AS Generic1_PrepackCode
                      , NULL                                                            AS STORE_ID
                      , NULL                                                            AS OCD_ProductId
                      , NULL                                                            AS OCD_ITEM_DESCRIPTION
                      , NULL                                                            AS OCD_TOTAL_CREDIT
                      , NULL                                                            AS OCD_TOTAL_TAX
                      , NULL                                                            AS OCD_TOTAL_SHIPPING
                      , NULL                                                            AS OCD_ORDER_SUMMARY
                      , NULL                                                            AS OCD_ORDER_PAYMENT
                      , NULL                                                            AS OCD_SHIPPING_SURCHARGE
					  , NULL 															AS OCD_RECEIPT
                      , NULL                                                            AS SHIPPER_REFERENCE
                      , NULL                                                            AS CONSIGNEE_REFERENCE
                      , NULL                                                            AS Miscellaneous_Reference_One
                      , NULL                                                            AS Miscellaneous_Reference_Two
                      , NULL                                                            AS Miscellaneous_Reference_Three
                      , NULL                                                            AS Miscellaneous_Reference_Four
                      , NULL                                                            AS HEADER_ID
                      , null                                                            as FULFILL_LINE_ID
                      , NULL                                                            AS NOTETEXT
                      , NULL                                                            AS NOTETYPEID
                      , NULL                                                            AS NOTETEXT_FULFILL_LINE_ID
                      , TO_CHAR(ITL.LINE_NUMBER) NOTETEXT_LINE_NUMBER
                        -- , NULL                                                            AS INSTRUCTIONID
                        -- , NULL                                                            AS INSTRUCTIONTYPE
                        -- , NULL                                                            AS INSTRUCTIONTEXT1
                FROM
                        INV_TRANSFER_ORDER_HEADERS ITH
                      , INV_TRANSFER_ORDER_LINES ITL
                      , EGP_SYSTEM_ITEMS_VL ESIB
                      , inv_org_parameters IOP
                      , inv_org_parameters IOP_TR_ORG
                      , HR_OPERATING_UNITS HOU
                      , HR_LOCATIONS DEST_LOC
                      , ORDER_SHIPMENTS1 OS
                      , TRANSFER_ORDER_EFF_TRADE TOET
                      , TRANSFER_ORDER_EFF_IO TOEI
                WHERE
                        1                                   =1
                AND     ITH.HEADER_ID                       = ITL.HEADER_ID
                AND     ITL.INVENTORY_ITEM_ID               = ESIB.INVENTORY_ITEM_ID
                AND     ESIB.ORGANIZATION_ID                = ITL.SOURCE_ORGANIZATION_ID
                AND     ITL.SOURCE_ORGANIZATION_ID          = IOP.ORGANIZATION_ID
                AND     ITL.DESTINATION_ORGANIZATION_ID     = IOP_TR_ORG.ORGANIZATION_ID
                AND     HOU.ORGANIZATION_ID                 = ITH.REQ_BU_ID
                AND     ITL.DESTINATION_LOCATION_ID         = DEST_LOC.LOCATION_ID (+)
                AND     ith.header_number                   = OS.sales_order_number
                AND     ITL.line_number                     = OS.sales_order_line_number
                AND     ITH.HEADER_ID                       = TOET.HEADER_ID(+)
                AND     ITH.HEADER_ID                       = TOEI.HEADER_ID(+)
                AND     UPPER(IOP.ATTRIBUTE3)               = 'Y'
                AND     UPPER(iop.attribute1)               = 'DC'
                AND     UPPER(ITl.SOURCE_SUBINVENTORY_CODE) <> 'TRADESHOW'
                --AND     os.wdd_last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE )
				AND     os.wnd_last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE )
        --where ORDER_NUMBER = '24176849.917642'\
order by
        OriginalOrderId