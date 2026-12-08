-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, DOO_SALES_CREDITS, DOO_STATUSES_VL, EGP_SYSTEM_ITEMS_V, FND_LOOKUP_VALUES, FND_LOOKUP_VALUES_VL, HR_OPERATING_UNITS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_MATERIAL_TXNS, INV_ORG_PARAMETERS, INV_TRANSACTION_TYPES_B, INV_TRANSACTION_TYPES_TL, INV_UNITS_OF_MEASURE_VL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_LOOKUPS, WSH_NEW_DELIVERIES, WSH_SERIAL_NUMBERS
-- PARAMS  : :ACCOUNT_NUMBER, :ORDER_NUMBER, :P_CUSTOMER_PO_NUMBER, :P_ITEM, :P_ITEM_DESCRIPTION, :P_ORDER_DATE_FROM, :P_ORDER_DATE_TO, :P_ORDER_HEADER_STATUS, :P_ORDER_LINE_STATUS, :P_ORDER_TYPE, :P_ORG_CODE, :P_SHIP_DATE_FROM, :P_SHIP_DATE_TO, :P_SHIPMENT_NUMBER, :P_SHIPMENT_STATUS, :PARTY_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : MD SHIPMENT.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--*-----------------------------------------------------------------------------------------------------------------------*
--*$*$ M O D I F I C A T I O N   L O G
--*-----------------------------------------------------------------------------------------------------------------------*
--* Date             Programmer    Change Req#  Description
--* --------------  ------------   ------------ --------------------------------------------------------------------------*
--* 28 Feb   2023   Amol Badgujar
--* 27 April 2023   Uday Bhaskar               Modified the overall query and added parameters
-- Order Header status,Order Header status,Order Line status, Order type, Customer PO,
-- Customer Account,Customer Name, Item, Item Description, Shipment Number,
-- Shipment Status          	
--*-----------------------------------------------------------------------------------------------------------------------*
-- select
-- count(*)
-- from
-- (
WITH MD_CUSTOMER_DETAILS AS
        (
                SELECT
                        dheb.ATTRIBUTE_CHAR1 Store_id
                FROM
                        doo_headers_eff_b dheb
                WHERE
                        1                 =1
                AND     dheb.context_code = 'CUSTOMER_DETAILS' )
      , MD_Dropship_Address AS
        (
                SELECT
                        dheb.ATTRIBUTE_CHAR1 SHIP_TO_NAME
                      , dheb.ATTRIBUTE_CHAR2 ADDRESS_LINE_1
                      , dheb.ATTRIBUTE_CHAR3 ADDRESS_LINE_2
                      , dheb.ATTRIBUTE_CHAR4 COUNTY1
                      , dheb.ATTRIBUTE_CHAR5 DISTRICT1
                      , dheb.ATTRIBUTE_CHAR6 CITY1
                      , dheb.ATTRIBUTE_CHAR7 STATE1
                      , dheb.ATTRIBUTE_CHAR8 POSTAL_CODE_1
                      , dheb.ATTRIBUTE_CHAR9 COUNTRY1
                      , dheb.ATTRIBUTE_NUMBER1 PHONE_NUMBER
                FROM
                        doo_headers_eff_b dheb
                WHERE
                        1                 = 1
                AND     dheb.context_code = 'DROPSHIP_ADDRESS' )
      , MD_VAS AS
        (
                SELECT
                        dheb.ATTRIBUTE_CHAR1 AS VAS_SERVICES
                FROM
                        doo_headers_eff_b dheb
                WHERE
                        1                 =1
                AND     dheb.context_code = 'VAS' )
      , MD_ORDER_TYPE_FOR_PASS_THRU AS
        (
                SELECT
                        dhall.header_id
                      , dheb.ATTRIBUTE_CHAR1 Order_Type_For_Pass_Thru
                      , dheb.ATTRIBUTE_CHAR2 Shipment_Number
                FROM
                        Doo_Headers_All dhall
                      , doo_headers_eff_b dheb
                WHERE
                        1                 =1
                AND     dhall.header_id   = dheb.header_id
                AND     dheb.context_code = 'ORDER_TYPE_FOR_PASS_THRU' )
      , MD_fullFill_CUSTOMER_DETAILS AS
        (
                SELECT
                        dfleb.attribute_char1 store_id
                      , dfleb.fulfill_line_id
                FROM
                        doo_fulfill_lines_eff_b dfleb
                WHERE
                        1=1
                AND     dfleb.context_code IN('CUST_DETAILS') )
      , MD_FULL_FILL_ORDER_LINE_NOTES AS
        (
                SELECT
                        dfleb.attribute_char1 LINE_NOTE_1
                      , dfleb.attribute_char2 LINE_NOTE_2
                      , dfleb.attribute_char3 LINE_NOTE_3
                      , dfleb.attribute_char4 LINE_NOTE_4
                      , dfleb.attribute_char5 LINE_NOTE_5
                      , dfleb.attribute_char6 GIFT_MESSAGE_1
                      , dfleb.attribute_char7 GIFT_MESSAGE_2
                      , dfleb.attribute_char8 GIFT_MESSAGE_3
                      , dfleb.fulfill_line_id
                FROM
                        doo_fulfill_lines_eff_b dfleb
                WHERE
                        1=1
                AND     dfleb.context_code IN('ORDER_LINE_NOTES') )
      , MD_full_fill_PASS_THRU AS
        (
                SELECT
                        dfleb.attribute_char1 CENTURY_SALES_ORDER
                      , dfleb.attribute_char2 PDC_CODE
                      , dfleb.ATTRIBUTE_NUMBER1 DISCOUNT_AMOUNT
                FROM
                        doo_fulfill_lines_eff_b dfleb
                WHERE
                        1=1
                AND     dfleb.context_code IN('PASS_THRU') )
SELECT
        *
FROM
        (
                SELECT
                        dhal.ORDER_NUMBER  AS ORDER_NUMBER
                      , dhal.CREATION_DATE AS Entered_date
                      , (
                                SELECT  DISTINCT
                                        INITCAP(DSV.DISPLAY_NAME)
                                FROM
                                        DOO_STATUSES_VL DSV
                                WHERE
                                        1               = 1
                                AND     DSV.STATUS_CODE = DHAL.STATUS_CODE ) AS HDR_STATUS
                      , (
                                SELECT DISTINCT
                                        INITCAP(DSV.DISPLAY_NAME) AS DISPLAY_NAME
                                FROM
                                        DOO_STATUSES_VL DSV
                                WHERE
                                        1               = 1
                                AND     DSV.STATUS_CODE = DFLA.STATUS_CODE ) AS LINE_STATUS
                      , dfla.EXTENDED_AMOUNT                                 AS selling_amount
                      , dfla.ORDERED_QTY                                     AS Line_quantity
                      , dfla.UNIT_SELLING_PRICE                              AS UNIT_SELLING_PRICE
                      , dla.LINE_NUMBER                                      AS ORDER_LINE_NUMBER
                      , invuom.UNIT_OF_MEASURE                               AS UOM
                      , hzp.party_id
                      , (
                                SELECT
                                        hru.name
                                FROM
                                        hr_operating_units hru
                                WHERE
                                        hru.organization_id = dhal.org_id ) AS bu
                      , (
                                SELECT
                                        FLV.MEANING
                                FROM
                                        FND_LOOKUP_VALUES FLV
                                WHERE
                                        FLV.LOOKUP_TYPE = 'ORA_DOO_ORDER_TYPES'
                                AND     FLV.LOOKUP_CODE = dhal.order_type_code ) AS order_type_code
                      , (
                                SELECT DISTINCT
                                        cust_acct.Account_number
                                FROM
                                        hz_locations bl_loc
                                      , hz_party_sites blpty_site
                                      , hz_cust_acct_sites_all blcasa
                                      , hz_cust_site_uses_all  blcsua
                                      , doo_order_addresses bill_doa
                                      , hz_cust_accounts cust_acct
                                      , doo_headers_all dha
                                WHERE
                                        1                              =1
                                AND     blpty_site.location_id         = bl_loc.location_id
                                AND     blcasa.party_site_id           = blpty_site.party_site_id
                                AND     blcsua.cust_acct_site_id       = blcasa.cust_acct_site_id
                                AND     bill_doa.cust_acct_site_use_id = blcsua.site_use_id
                                AND     dha.header_id                  = bill_doa.header_id
                                AND     bill_doa.address_use_type      = 'BILL_TO'
                                AND     cust_acct.cust_account_id      = blcasa.cust_account_id
                                AND     blcasa.cust_acct_site_id       = blcsua.cust_acct_site_id
                                AND     dha.header_id                  = dhal.HEADER_ID ) AS Account_Number
                      , (
                                SELECT
                                        NVL(wsh.MEANING , 'Not Found')
                                FROM
                                        WSH_LOOKUPS wsh
                                WHERE
                                        wsh.LOOKUP_TYPE LIKE 'WSH_DELIVERY_STATUS'
                                AND     wsh.LOOKUP_CODE = wnd.STATUS_CODE ) AS DELIVERY_STATUS
                      , wnd.DELIVERY_NAME                                   AS DELIVERY_NAME
                      , hzp.PARTY_NAME                                      AS PARTY_NAME
                      , hzp.PARTY_NUMBER                                    AS PARTY_NUMBER
                      , wshdd.SHIPPED_QUANTITY                              AS SHIPPED_QTY
                      , (
                                SELECT
                                        NVL(fnd.MEANING , 'Not Found')
                                FROM
                                        FND_LOOKUP_VALUES fnd
                                WHERE
                                        fnd.LOOKUP_TYPE = 'WSH_PICK_STATUS'
                                AND     fnd.LOOKUP_CODE = wshdd.RELEASED_STATUS )                                                                                 AS "RELEASED STATUS"
                      , dhal.CUSTOMER_PO_NUMBER                                                                                                                   AS CUST_PO_NUMBER
                      , inv.ORGANIZATION_CODE                                                                                                                     AS ORG_CODE
                      , wshdd.SRC_REQUESTED_QUANTITY                                                                                                              AS SRC_REQUESTED_QTY
                      , egpi.DESCRIPTION                                                                                                                          AS ITEM_DESCRIPTION
                      , dfla.SCHEDULE_SHIP_DATE                                                                                                                   AS SCHEDULE_SHIP_DATE
                      , wnd.ACTUAL_SHIP_DATE                                                                                                                      AS ACTUAL_SHIP_DATE
                      , DOO_CROSS_REFERENCE.GETFULFILLMENTVALUE('LOOKUP_CODE', 'WSH_FREIGHT_CHARGE_TERMS', NVL(dhal.FREIGHT_TERMS_CODE,dfla.FREIGHT_TERMS_CODE )) AS FREIGHT_TERMS_CODE
                      , dhal.ORDERED_DATE                                                                                                                         AS ORDERED_DATE
                      , (
                                SELECT
                                        sper.party_name sales_person
                                FROM
                                        hz_parties sper
                                      , doo_sales_credits dsc
                                WHERE
                                        1                  =1
                                AND     dsc.header_id      = dhal.HEADER_ID
                                AND     dsc.salesperson_id = sper.party_id ) AS SALES_REP
                      , (
                                SELECT
                                        HZ_FORMAT_PUB.format_address(bl_loc.location_id)
                                FROM
                                        hz_locations bl_loc
                                      , hz_party_sites blpty_site
                                      , hz_cust_acct_sites_all blcasa
                                      , hz_cust_site_uses_all blcsua
                                      , doo_order_addresses bill_doa
                                WHERE
                                        1                                                       =1
                                AND     blpty_site.location_id                                  = bl_loc.location_id(      +)
                                AND     blcasa.party_site_id                                    = blpty_site.party_site_id(+)
                                AND     blcsua.cust_acct_site_id                                = blcasa.cust_acct_site_id
                                AND     bill_doa.cust_acct_site_use_id                          = blcsua.site_use_id( +)
                                AND     dhal.header_id                                          = bill_doa.header_id (+)
                                AND     bill_doa.address_use_type(                           +) = 'BILL_TO'
                                AND     bill_doa.fulfill_line_id(                            +) IS NULL ) AS BILL_TO
                      , (
                                SELECT
                                        HZ_FORMAT_PUB.format_address(sh_loc.location_id)
                                FROM
                                        hz_locations sh_loc
                                      , hz_party_sites shpty_site
                                      , doo_order_addresses ship_doa
                                WHERE
                                        1                         =1
                                AND     ship_doa.header_id        = dhal.HEADER_ID
                                AND     ship_doa.address_use_type = 'SHIP_TO'
                                AND     ship_doa.fulfill_line_id IS NULL
                                AND     ship_doa.party_id      = shpty_site.party_id
                                AND     ship_doa.party_site_id = shpty_site.party_site_id
                                AND     shpty_site.location_id = sh_loc.location_id ) AS SHIP_TO
                      , egpi.ITEM_NUMBER                                              AS ITEM
                      , wshdd.SUBINVENTORY
                      , (
                                SELECT
                                        listagg(wsn.fm_serial_number,',') within GROUP (ORDER BY wsn.delivery_detail_id)
                                FROM
                                        WSH_SERIAL_NUMBERS wsn
                                WHERE
                                        1                      = 1
                                AND     wsn.DELIVERY_DETAIL_ID = wshdd.DELIVERY_DETAIL_ID ) AS SERIAL_NUMBER
                      , (
                                SELECT
                                        IMT.transaction_date AS transaction_date
                                FROM
                                        INV_MATERIAL_TXNS imt
                                      , WSH_DELIVERY_DETAILS wdd
                                      , INV_TRANSACTION_TYPES_TL tl
                                      , INV_TRANSACTION_TYPES_B tb
                                WHERE
                                        1                             = 1
                                AND     imt.transaction_quantity      > 0
                                AND     wdd.DELIVERY_DETAIL_ID        = imt.TRX_SOURCE_LINE_ID
                                AND     imt.transaction_source_id     = wdd.source_header_id
                                AND     imt.transfer_transaction_id   = wdd.transaction_id
                                AND     imt.inventory_item_id         = wdd.inventory_item_id
                                AND     wdd.SOURCE_HEADER_NUMBER      = dhal.ORDER_NUMBER
                                AND     wdd.SOURCE_LINE_NUMBER        = dfla.source_line_number
                                AND     tl.language                   = 'US'
                                AND     tl.source_lang                = 'US'
                                AND     tl.transaction_type_name      = 'Sales Order Pick'
                                AND     tl.transaction_type_id        = imt.transaction_type_id
                                AND     tb.transaction_type_id        = tl.transaction_type_id
                                AND     tb.TRANSACTION_ACTION_ID      = imt.TRANSACTION_ACTION_ID
                                AND     tb.TRANSACTION_SOURCE_TYPE_ID = imt.TRANSACTION_SOURCE_TYPE_ID
                                AND     ROWNUM                        = 1 ) AS PICKED_DATE
                      , Pass_Thru.Order_Type_For_Pass_Thru
                      , (
                                select distinct
                                        meaning
                                from
                                        FND_LOOKUP_VALUES_VL
                                where
                                        LOOKUP_TYPE = 'ORA_DOO_ORDER_TYPES'
                                and     LOOKUP_CODE =Pass_Thru.Order_Type_For_Pass_Thru ) Order_type_descrption
                FROM
                        DOO_FULFILL_LINES_ALL dfla
                      , INV_ORG_PARAMETERS inv
                      , DOO_HEADERS_ALL dhal
                      , HZ_PARTIES hzp
                      , WSH_DELIVERY_ASSIGNMENTS wda
                      , WSH_DELIVERY_DETAILS wshdd
                      , WSH_NEW_DELIVERIES wnd
                      , EGP_SYSTEM_ITEMS_V egpi
                      , RA_CUSTOMER_TRX_LINES_ALL rctla
                      , RA_CUSTOMER_TRX_ALL rcta
                      , MD_ORDER_TYPE_FOR_PASS_THRU Pass_Thru
                      , DOO_LINES_ALL dla
                      , INV_UNITS_OF_MEASURE_VL invuom
                WHERE
                        1                                                                                 =1
                AND     wnd.DELIVERY_ID(                                                   +)                                                                = wda.DELIVERY_ID
                AND     dfla.FULFILL_ORG_ID                                                               = inv.ORGANIZATION_ID(                         +)
                AND     wda.DELIVERY_DETAIL_ID(                                            +)                                      = wshdd.DELIVERY_DETAIL_ID
                AND     dhal.submitted_flag(                                               +)                                      = 'Y'
                AND     dfla.HEADER_ID(                                                    +)                                      = dhal.HEADER_ID
                AND     dhal.HEADER_ID                                                                    = Pass_Thru.HEADER_ID(+)
                AND     dfla.SHIP_TO_PARTY_ID                                                             = hzp.PARTY_ID(       +)
                AND     egpi.INVENTORY_ITEM_ID                                                            = dfla.inventory_item_id
                AND     dla.HEADER_ID                                                                     = dhal.HEADER_ID
                AND     dfla.LINE_ID                                                                      = dla.LINE_ID
                AND     invuom.uom_code                                                                   = dfla.ORDERED_UOM
                AND     egpi.ORGANIZATION_ID                                                              = dfla.FULFILL_ORG_ID
                AND     rctla.CUSTOMER_TRX_ID                                                             = rcta.CUSTOMER_TRX_ID(           +)
                AND     dfla.fulfill_line_id                                                              = rctla.interface_line_attribute6(+)
                AND     dhal.order_number                                                                 = wshdd.source_header_number(     +)
                AND     wshdd.source_shipment_id(                                                      +) = dfla.fulfill_line_id
                AND     inv.ORGANIZATION_CODE                                                          IN ( :P_ORG_CODE )
                AND     (
                                (
                                        :P_CUSTOMER_PO_NUMBER ) IS NULL
                        OR (
                                        UPPER (dhal.CUSTOMER_PO_NUMBER ) LIKE UPPER ( '%'
                                        ||      :P_CUSTOMER_PO_NUMBER
                                        ||      '%' ) ) )
                AND     (
                                (
                                        :P_Item ) IS NULL
                        OR (
                                        UPPER (egpi.ITEM_NUMBER ) LIKE UPPER ( '%'
                                        ||      :P_Item
                                        ||      '%' ) ) )
                AND     (
                                (
                                        :P_Item_Description ) IS NULL
                        OR (
                                        UPPER ( egpi.DESCRIPTION ) LIKE UPPER ( '%'
                                        ||      :P_Item_Description
                                        ||      '%' ) ) )
                AND     (
                                Pass_Thru.Order_Type_For_Pass_Thru IN (:P_ORDER_TYPE )
                        OR COALESCE(:P_ORDER_TYPE, NULL) IS NULL )
                AND     (
                                (
                                        :P_Shipment_Number ) IS NULL
                        OR (
                                        UPPER ( wnd.DELIVERY_NAME ) LIKE UPPER ( '%'
                                        ||      :P_Shipment_Number
                                        ||      '%' ) ) )
                AND     (
                                (
                                        TRUNC(dhal.ORDERED_DATE) ) BETWEEN NVL(:P_ORDER_DATE_FROM, TRUNC(dhal.ORDERED_DATE))
                        AND NVL(:P_ORDER_DATE_TO, TRUNC(dhal.ORDERED_DATE)) )
                AND     (
                                (
                                        TRUNC(wnd.ACTUAL_SHIP_DATE) between NVL(:P_SHIP_DATE_FROM,wnd.ACTUAL_SHIP_DATE)
                                and NVL(:P_SHIP_DATE_TO,wnd.ACTUAL_SHIP_DATE) )
                        OR--- When the Actual ship date is Null or no input parameter are provided--
                                (
                                        (
                                                :P_SHIP_DATE_FROM IS NULL
                                        AND :P_SHIP_DATE_TO IS NULL )
                                and (
                                                wnd.ACTUAL_SHIP_DATE is null
                                        or wnd.ACTUAL_SHIP_DATE is not null ) ) )
                ORDER BY
                        inv.ORGANIZATION_CODE
                      , dhal.ORDER_NUMBER
                      , dla.LINE_NUMBER
                      , dhal.ORDERED_DATE ASC ) a
WHERE
        1=1
AND     (
                INITCAP (a.HDR_STATUS) IN (:P_Order_header_status )
        OR COALESCE(:P_Order_header_status, NULL) IS NULL )
AND     (
                INITCAP (a.LINE_STATUS) IN (:P_Order_line_status )
        OR COALESCE(:P_Order_line_status, NULL) IS NULL )
AND     (
                (
                        :Order_number ) IS NULL
        OR (
                        UPPER ( a.ORDER_NUMBER ) LIKE UPPER ( '%'
                        ||      :Order_number
                        ||      '%' ) ) )
AND     (
                (
                        a.Account_Number ) IN (:Account_Number )
        OR COALESCE(:Account_Number, NULL) IS NULL )
AND     (
                (
                        :PARTY_NAME ) IS NULL
        OR (
                        UPPER ( a.PARTY_NAME ) LIKE UPPER ( '%'
                        ||      :PARTY_NAME
                        ||      '%' ) ) )
AND     (
                INITCAP (a.DELIVERY_STATUS) IN (:P_Shipment_status )
        OR COALESCE(:P_Shipment_status, NULL) IS NULL )
        -- )