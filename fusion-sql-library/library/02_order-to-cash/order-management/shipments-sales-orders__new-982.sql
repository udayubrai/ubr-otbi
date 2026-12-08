-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_ORDER_ADDRESSES, DOO_SALES_CREDITS, DOO_STATUSES_B, DOO_STATUSES_TL, FND_LOOKUPS, HR_OPERATING_UNITS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_MATERIAL_TXNS, INV_TRANSACTION_TYPES_B, INV_TRANSACTION_TYPES_TL, RA_CUSTOMER_TRX_LINES_ALL, RA_RULES, WSH_DELIVERY_DETAILS, WSH_SERIAL_NUMBERS
-- PARAMS  : :P_INVOICE_DATE_FROM, :P_INVOICE_DATE_TO, :P_ORDER_DATE_FROM, :P_ORDER_DATE_TO, :P_ORDER_HEADER_STATUS, :P_ORDER_LINE_STATUS, :P_ORG_CODE, :P_SHIP_DATE_FROM, :P_SHIP_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 982.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--*----------------------------------------------------------------------------------------------*
--*$*$ M O D I F I C A T I O N   L O G
--*----------------------------------------------------------------------------------------------*
--* Date        Programmer   Change Req#  Description
--* ----------  ------------ ----------   -------------------------------------------------------*
--* 28 Feb 2023 Amol Badgujar
--*----------------------------------------------------------------------------------------------*
WITH MD_CUSTOMER_DETAILS AS
     (
            SELECT
                   dheb.ATTRIBUTE_CHAR1 Store_id
            FROM
                   doo_headers_eff_b dheb
            WHERE
                   1                     = 1
                   AND dheb.context_code = 'CUSTOMER_DETAILS'
     )
   , MD_Dropship_Address AS
     (
            SELECT
                   dheb.ATTRIBUTE_CHAR1   SHIP_TO_NAME
                 , dheb.ATTRIBUTE_CHAR2   ADDRESS_LINE_1
                 , dheb.ATTRIBUTE_CHAR3   ADDRESS_LINE_2
                 , dheb.ATTRIBUTE_CHAR4   COUNTY1
                 , dheb.ATTRIBUTE_CHAR5   DISTRICT1
                 , dheb.ATTRIBUTE_CHAR6   CITY1
                 , dheb.ATTRIBUTE_CHAR7   STATE1
                 , dheb.ATTRIBUTE_CHAR8   POSTAL_CODE_1
                 , dheb.ATTRIBUTE_CHAR9   COUNTRY1
                 , dheb.ATTRIBUTE_NUMBER1 PHONE_NUMBER
            FROM
                   doo_headers_eff_b dheb
            WHERE
                   1                     = 1
                   AND dheb.context_code = 'DROPSHIP_ADDRESS'
     )
   , MD_VAS AS
     (
            SELECT
                   dheb.ATTRIBUTE_CHAR1 VAS_SERVICES
            FROM
                   doo_headers_eff_b dheb
            WHERE
                   1                     = 1
                   AND dheb.context_code = 'VAS'
     )
   , MD_ORDER_TYPE_FOR_PASS_THRU AS
     (
            SELECT
                   dhall.header_id
                 , dheb.ATTRIBUTE_CHAR1 Order_Type_For_Pass_Thru
                 , dheb.ATTRIBUTE_CHAR2 Shipment_Number
            FROM
                   Doo_Headers_All   dhall
                 , doo_headers_eff_b dheb
            WHERE
                   1                     = 1
                   AND dhall.header_id   = dheb.header_id
                   AND dheb.context_code = 'ORDER_TYPE_FOR_PASS_THRU'
     )
   ,
      -------- DOO_LINES_EFF_B------------------
     -- MandD_Attachment as (select dleb.context_code
     -- from
     -- DOO_LINES_EFF_B  dleb
     -- where 1=1
     -- and  dleb.context_code = 'M & D Attachment'
     -- ),
      --------  DOO_FULFILL_LINES_EFF_B------------------	
     MD_fullFill_CUSTOMER_DETAILS AS
     (
            SELECT
                   dfleb.attribute_char1 store_id
                 , dfleb.fulfill_line_id
            FROM
                   doo_fulfill_lines_eff_b dfleb
            WHERE
                   1 = 1
                   AND dfleb.context_code IN ('CUST_DETAILS') --,	
     )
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
                   1 = 1
                   AND dfleb.context_code IN ('ORDER_LINE_NOTES') --,
      )
   , MD_full_fill_PASS_THRU AS
     (
            SELECT
                   dfleb.attribute_char1   CENTURY_SALES_ORDER
                 , dfleb.attribute_char2   PDC_CODE
                 , dfleb.ATTRIBUTE_NUMBER1 DISCOUNT_AMOUNT
            FROM
                   doo_fulfill_lines_eff_b dfleb
            WHERE
                   1 = 1
                   AND dfleb.context_code IN ('PASS_THRU')
     )
SELECT *
FROM
       (
                SELECT
                         "DOO_HEADERS_ALL"."ORDER_NUMBER" AS "ORDER NUMBER"
                       , (
                                SELECT
                                       DST.DISPLAY_NAME
                                FROM
                                       DOO_HEADERS_ALL DHA
                                     , DOO_STATUSES_B  DSB
                                     , DOO_STATUSES_TL DST
                                WHERE
                                       1                    = 1
                                       AND DSB.STATUS_CODE  = DHA.STATUS_CODE
                                       AND DST.STATUS_ID    = DSB.STATUS_ID
                                       AND DHA.OPEN_FLAG    = 'Y'
                                       AND DST.LANGUAGE     = 'US'
                                       AND dha.order_number = "DOO_HEADERS_ALL"."ORDER_NUMBER"
                                       --AND ( DST.DISPLAY_NAME =:P_Order_header_status)
                                       AND ROWNUM = 1
                         )
                         AS "HDR STATUS"
                       , (
                                SELECT
                                       fnd.meaning
                                FROM
                                       doo_headers_all       dha
                                     , DOO_FULFILL_LINES_ALL dfla
                                     , FND_LOOKUPS           fnd
                                WHERE
                                       dha.header_id            = dfla.header_id
                                       AND fnd.LOOKUP_CODE      = dfla.STATUS_CODE
                                       AND dha.header_id        = "DOO_HEADERS_ALL"."HEADER_ID"
                                       AND dfla.fulfill_line_id = "DOO_FULFILL_LINES_ALL".fulfill_line_id
                                       AND fnd.LOOKUP_TYPE      = 'ORA_ZCA_SO_LINE_STATUS' --need  a clarification
                                       -- and dha.order_number='331'
                         )
                         "LINE STATUS"
                       ,
                          --"DOO_FULFILL_LINES_ALL"."STATUS_CODE"           AS "LINE STATUS",
                          -- "FND_LOOKUPS".meaning  AS "LINE STATUS",
                         "DOO_FULFILL_LINES_ALL".EXTENDED_AMOUNT AS selling_amount
                       , --new added Column
                         "DOO_FULFILL_LINES_ALL".ORDERED_QTY AS Line_quantity
                       , --new added Column
                         "DOO_FULFILL_LINES_ALL".UNIT_SELLING_PRICE AS UNIT_SELLING_PRICE
                       , --new added Column
                         "DOO_FULFILL_LINES_ALL"."FULFILL_LINE_NUMBER" AS "ORDER_LINE_NUMBER"
                       , --New Added column
                         "DOO_FULFILL_LINES_ALL".ORDERED_UOM AS UOM
                       ,"HZ_PARTIES".party_id
                       , (
                                SELECT
                                       hru.name
                                FROM
                                       hr_operating_units hru
                                       --hr_organization_units hru
                                WHERE
                                       hru.organization_id = DOO_HEADERS_ALL.org_id
                                       --AND ROWNUM = 1
                         )
                         AS bu
                       , --New Added column
                         --WSH_DELIVERY_DETAILS.requested_quantity_uom  AS UOM,       --New Added column
                         "DOO_HEADERS_ALL".order_type_code
                       , --new added
                         --HCA.Account_number ,
                          (
                                SELECT DISTINCT
                                       cust_acct.Account_number
                                       --dha.order_number
                                FROM
                                       hz_locations           bl_loc
                                     , hz_party_sites         blpty_site
                                     , hz_cust_acct_sites_all blcasa
                                     , hz_cust_site_uses_all  blcsua
                                     , doo_order_addresses    bill_doa
                                     , hz_cust_accounts       cust_acct
                                     , doo_headers_all        dha
                                WHERE
                                       1                                  = 1
                                       AND blpty_site.location_id         = bl_loc.location_id
                                       AND blcasa.party_site_id           = blpty_site.party_site_id
                                       AND blcsua.cust_acct_site_id       = blcasa.cust_acct_site_id
                                       AND bill_doa.cust_acct_site_use_id = blcsua.site_use_id
                                       AND dha.header_id                  = bill_doa.header_id
                                       AND bill_doa.address_use_type      = 'BILL_TO'
                                       --and bill_doa.fulfill_line_id(+) is null
                                       AND cust_acct.cust_account_id = blcasa.cust_account_id
                                       AND blcasa.cust_acct_site_id  = blcsua.cust_acct_site_id
                                       --and dha.order_number='10'
                                       AND dha.header_id = "DOO_HEADERS_ALL"."HEADER_ID"
                                       --order by dha.order_number asc
                         )
                         AS "Account Number"
                       , (
                                SELECT
                                       NVL("WSH_LOOKUPS"."MEANING", 'Not Found')
                                FROM
                                       "FUSION"."WSH_LOOKUPS" "WSH_LOOKUPS"
                                WHERE
                                       "WSH_LOOKUPS"."LOOKUP_TYPE"  LIKE 'WSH_DELIVERY_STATUS'
                                       AND "WSH_LOOKUPS"."LOOKUP_CODE" = "WSH_NEW_DELIVERIES"."STATUS_CODE"
                         )
                                                                  AS "DELIVERY STATUS"
                       ,"WSH_NEW_DELIVERIES"."DELIVERY_NAME"      AS "DELIVERY NAME"
                       ,"HZ_PARTIES"."PARTY_NAME"                 AS "PARTY NAME"
                       ,"HZ_PARTIES"."PARTY_NUMBER"               AS "PARTY NUMBER"
                       ,"WSH_DELIVERY_DETAILS"."SHIPPED_QUANTITY" AS "SHIPPED QTY"
                       , (
                                SELECT
                                       NVL("FND_LOOKUP_VALUES"."MEANING", 'Not Found')
                                FROM
                                       "FUSION"."FND_LOOKUP_VALUES" "FND_LOOKUP_VALUES"
                                WHERE
                                       "FND_LOOKUP_VALUES"."LOOKUP_TYPE"     = 'WSH_PICK_STATUS'
                                       AND "FND_LOOKUP_VALUES"."LOOKUP_CODE" = "WSH_DELIVERY_DETAILS"."RELEASED_STATUS"
                         )
                                                                                                                                                                                                   AS "RELEASED STATUS"
                       ,"DOO_HEADERS_ALL"."CUSTOMER_PO_NUMBER"                                                                                                                                     AS "CUST PO NUMBER"
                       ,"INV_ORG_PARAMETERS"."ORGANIZATION_CODE"                                                                                                                                   AS "ORG CODE"
                       ,"WSH_DELIVERY_DETAILS"."SRC_REQUESTED_QUANTITY"                                                                                                                            AS "SRC REQUESTED QTY"
                       ,"EGP_SYSTEM_ITEMS_V"."DESCRIPTION"                                                                                                                                         AS "ITEM DESCRIPTION"
                       ,"DOO_FULFILL_LINES_ALL"."SCHEDULE_SHIP_DATE"                                                                                                                               AS "SCHEDULE SHIP DATE"
                       ,"WSH_NEW_DELIVERIES"."ACTUAL_SHIP_DATE"                                                                                                                                    AS "ACTUAL SHIP DATE"
                       , DOO_CROSS_REFERENCE.GETFULFILLMENTVALUE('LOOKUP_CODE', 'WSH_FREIGHT_CHARGE_TERMS', NVL("DOO_HEADERS_ALL".FREIGHT_TERMS_CODE, "DOO_FULFILL_LINES_ALL".FREIGHT_TERMS_CODE)) AS "FREIGHT TERMS CODE"
                       ,"DOO_HEADERS_ALL"."ORDERED_DATE"                                                                                                                                           AS "ORDERED DATE"
                       , (
                                SELECT
                                       sper.party_name sales_person
                                FROM
                                       hz_parties        sper
                                     , doo_sales_credits dsc
                                WHERE
                                       1                      = 1
                                       AND dsc.header_id      = "DOO_HEADERS_ALL"."HEADER_ID"
                                       AND dsc.salesperson_id = sper.party_id
                         )
                         AS "SALES REP"
                       , (
                                SELECT
                                       HZ_FORMAT_PUB.format_address(bl_loc.location_id)
                                FROM
                                       hz_locations           bl_loc
                                     , hz_party_sites         blpty_site
                                     , hz_cust_acct_sites_all blcasa
                                     , hz_cust_site_uses_all  blcsua
                                     , doo_order_addresses    bill_doa
                                WHERE
                                       1                                     = 1
                                       AND blpty_site.location_id            = bl_loc.location_id(+)
                                       AND blcasa.party_site_id              = blpty_site.party_site_id(+)
                                       AND blcsua.cust_acct_site_id          = blcasa.cust_acct_site_id
                                       AND bill_doa.cust_acct_site_use_id    = blcsua.site_use_id(+)
                                       AND doo_headers_all.header_id         = bill_doa.header_id(+)
                                       AND bill_doa.address_use_type(+)      = 'BILL_TO'
                                       AND bill_doa.fulfill_line_id(+) IS NULL
                         )
                         AS "BILL TO"
                       , (
                                SELECT
                                       HZ_FORMAT_PUB.format_address(sh_loc.location_id)
                                FROM
                                       hz_locations        sh_loc
                                     , hz_party_sites      shpty_site
                                     , doo_order_addresses ship_doa
                                WHERE
                                       1                                  = 1
                                       AND ship_doa.header_id             = "DOO_HEADERS_ALL"."HEADER_ID"
                                       AND ship_doa.address_use_type      = 'SHIP_TO'
                                       AND ship_doa.fulfill_line_id IS NULL
                                       AND ship_doa.party_id              = shpty_site.party_id
                                       AND ship_doa.party_site_id         = shpty_site.party_site_id
                                       AND shpty_site.location_id         = sh_loc.location_id
                         )
                         "SHIP TO"
                       ,"EGP_SYSTEM_ITEMS_V"."ITEM_NUMBER"                                             AS "PRODUCT"
                       , WIE.WORK_ORDER_NUMBER                                                         AS "WO NUMBER"
                       , wie.WO_STATUS                                                                 AS "WO STATUS"
                       , TO_CHAR(WIE.ACTUAL_COMPLETION_DATE, 'dd-MM-yy', 'NLS_DATE_LANGUAGE=AMERICAN') AS "ACTUAL COMPLETION DATE"
                       , DECODE("DOO_FULFILL_LINES_ALL".RESERVATION_ID
                                       , NULL, NVL2(WIE.WORK_ORDER_NUMBER, 'Y', 'N')
                                       , 'Y') "IS SALES ORDER RESERVED"
                       ,"WSH_DELIVERY_DETAILS".SUBINVENTORY
                       , (
                                  SELECT
                                           listagg(wsn.fm_serial_number, ',') within GROUP ( ORDER BY wsn.delivery_detail_id )
                                  FROM
                                           WSH_SERIAL_NUMBERS wsn
                                  WHERE
                                           1                          = 1
                                           AND wsn.DELIVERY_DETAIL_ID = "WSH_DELIVERY_DETAILS"."DELIVERY_DETAIL_ID"
                         )
                         AS "SERIAL NUMBER"
                       , (
                                SELECT
                                       IMT.transaction_date transaction_date
                                FROM
                                       fusion.INV_MATERIAL_TXNS    imt
                                     , fusion.WSH_DELIVERY_DETAILS wdd
                                     , INV_TRANSACTION_TYPES_TL    tl
                                     , INV_TRANSACTION_TYPES_B     tb
                                WHERE
                                       1                                 = 1
                                       AND imt.transaction_quantity      > 0
                                       AND wdd.DELIVERY_DETAIL_ID        = imt.TRX_SOURCE_LINE_ID
                                       AND imt.transaction_source_id     = wdd.source_header_id
                                       AND imt.transfer_transaction_id   = wdd.transaction_id
                                       AND imt.inventory_item_id         = wdd.inventory_item_id
                                       AND wdd.SOURCE_HEADER_NUMBER      = "DOO_HEADERS_ALL".ORDER_NUMBER
                                       AND wdd.SOURCE_LINE_NUMBER        = "DOO_FULFILL_LINES_ALL".source_line_number
                                       AND tl.LANGUAGE                   = 'US'
                                       AND tl.source_lang                = 'US'
                                       AND tl.transaction_type_name      = 'Sales Order Pick'
                                       AND tl.transaction_type_id        = imt.transaction_type_id
                                       AND tb.transaction_type_id        = tl.transaction_type_id
                                       AND tb.TRANSACTION_ACTION_ID      = imt.TRANSACTION_ACTION_ID
                                       AND tb.TRANSACTION_SOURCE_TYPE_ID = imt.TRANSACTION_SOURCE_TYPE_ID
                                       AND rownum                        = 1
                         )
                         AS "PICKED DATE"
                       , (
                                SELECT
                                       "EGP_SYSTEM_ITEMS_V_1".item_number
                                FROM
                                       "FUSION"."EGP_SYSTEM_ITEMS_V" "EGP_SYSTEM_ITEMS_V_1"
                                     ,"FUSION"."DOO_FULFILL_LINES_ALL" "DOO_FULFILL_LINES_ALL_1"
                                WHERE
                                       1                                                              = 1
                                       AND "DOO_FULFILL_LINES_ALL_1"."HEADER_ID"                      = "DOO_HEADERS_ALL"."HEADER_ID"
                                       AND "DOO_FULFILL_LINES_ALL_1"."SOURCE_LINE_NUMBER"             = "DOO_FULFILL_LINES_ALL"."SOURCE_LINE_NUMBER"
                                       AND "DOO_FULFILL_LINES_ALL".CONFIG_INVENTORY_ITEM_ID IS NOT NULL
                                       AND "EGP_SYSTEM_ITEMS_V_1"."INVENTORY_ITEM_ID"                 = "DOO_FULFILL_LINES_ALL"."INVENTORY_ITEM_ID"
                                       AND "EGP_SYSTEM_ITEMS_V_1"."ORGANIZATION_ID"                   = "DOO_FULFILL_LINES_ALL_1"."FULFILL_ORG_ID"
                         )
                         AS "MODEL"
                       , NVL(
                              (
                                     SELECT
                                            RR.DEFERRED_REVENUE_FLAG
                                     FROM
                                            RA_RULES RR
                                     WHERE
                                            RR.RULE_ID = "RA_CUSTOMER_TRX_LINES_ALL".ACCOUNTING_RULE_ID
                             )
                             , 'N')                                                                          AS "DEFERRED REVENUE"
                       ,"RA_CUSTOMER_TRX_ALL"."TRX_NUMBER"                                                   AS "INVOICE NUMBER"
                       , TO_CHAR("RA_CUSTOMER_TRX_ALL"."TRX_DATE", 'dd-MM-yy', 'NLS_DATE_LANGUAGE=AMERICAN') AS "INVOICE DATE"
                       ,"RA_CUSTOMER_TRX_ALL"."INVOICE_CURRENCY_CODE"
                       ,"RA_CUSTOMER_TRX_LINES_ALL"."LINE_NUMBER" AS "AR LINE NUMBER"
                       ,(
                         (
                                SELECT
                                       SUM(t.extended_amount) LINE_AMT
                                FROM
                                       RA_CUSTOMER_TRX_LINES_ALL t
                                WHERE
                                       t.interface_line_attribute5 = "DOO_FULFILL_LINES_ALL".FULFILL_LINE_ID
                                       AND t.customer_trx_id       = "RA_CUSTOMER_TRX_ALL".customer_trx_id
                         )
                         +
                         (
                                SELECT
                                       SUM(i.extended_amount) TAX
                                FROM
                                       "RA_CUSTOMER_TRX_LINES_ALL" i
                                     , (
                                              SELECT
                                                     t.customer_trx_line_id
                                              FROM
                                                     RA_CUSTOMER_TRX_LINES_ALL t
                                              WHERE
                                                     t.interface_line_attribute5 = "DOO_FULFILL_LINES_ALL".FULFILL_LINE_ID
                                                     AND t.customer_trx_id       = "RA_CUSTOMER_TRX_ALL".customer_trx_id
                                       )
                                       t
                                WHERE
                                       t.customer_trx_line_id = i.link_to_cust_trx_line_id
                         )
                         ) AS "AR LINE AMOUNT"
                FROM
                         "FUSION"."DOO_FULFILL_LINES_ALL" "DOO_FULFILL_LINES_ALL"
                       ,"FUSION"."INV_ORG_PARAMETERS" "INV_ORG_PARAMETERS"
                       ,"FUSION"."DOO_HEADERS_ALL" "DOO_HEADERS_ALL"
                       ,"FUSION"."HZ_PARTIES" "HZ_PARTIES"
                       ,"FUSION"."WSH_DELIVERY_ASSIGNMENTS" "WSH_DELIVERY_ASSIGNMENTS"
                       ,"FUSION"."WSH_DELIVERY_DETAILS" "WSH_DELIVERY_DETAILS"
                       ,"FUSION"."WSH_NEW_DELIVERIES" "WSH_NEW_DELIVERIES"
                       ,"FUSION"."EGP_SYSTEM_ITEMS_V" "EGP_SYSTEM_ITEMS_V"
                       ,"FUSION"."RA_CUSTOMER_TRX_LINES_ALL" "RA_CUSTOMER_TRX_LINES_ALL"
                       ,"FUSION"."RA_CUSTOMER_TRX_ALL" "RA_CUSTOMER_TRX_ALL"
                       ,
                         --HZ_cust_accounts  HCA,
                         --Line_status order_line
                         --FND_LOOKUPS "FND_LOOKUPS",
                          (
                                SELECT
                                       "WIE_WORK_ORDERS_B".attribute_char1 AS SERIAL_NUMBER
                                     ,"WIE_WORK_ORDERS_B".WORK_ORDER_ID
                                     ,"WIE_WORK_ORDERS_B"."ACTUAL_COMPLETION_DATE"
                                     ,"WIE_WORK_ORDERS_B".WORK_ORDER_NUMBER
                                     ,"WIE_WO_STATUSES_B"."WO_SYSTEM_STATUS_CODE"               AS "WO_STATUS"
                                     ,(SYSDATE - "WIE_WORK_ORDERS_B"."PLANNED_COMPLETION_DATE") AS WEEKS_IN_FG
                                     ,"DOS_SUPPLY_HEADERS".SUPPLY_ORDER_REFERENCE_ID
                                FROM
                                       "FUSION"."WIE_WORK_ORDERS_B" "WIE_WORK_ORDERS_B"
                                     ,"FUSION"."WIE_WO_STATUSES_B" "WIE_WO_STATUSES_B"
                                     ,"FUSION"."DOS_SUPPLY_HEADERS" "DOS_SUPPLY_HEADERS"
                                WHERE
                                       "DOS_SUPPLY_HEADERS"."HEADER_ID"       = "WIE_WORK_ORDERS_B"."SOURCE_HEADER_REF_ID"
                                       AND "WIE_WO_STATUSES_B"."WO_STATUS_ID" = "WIE_WORK_ORDERS_B"."WORK_ORDER_STATUS_ID"
                         )
                         WIE
                WHERE
                         1                                                       = 1
                         AND "WSH_NEW_DELIVERIES"."DELIVERY_ID" (+)              = "WSH_DELIVERY_ASSIGNMENTS"."DELIVERY_ID"
                         AND "DOO_FULFILL_LINES_ALL".FULFILL_ORG_ID              = "INV_ORG_PARAMETERS"."ORGANIZATION_ID" (+)
                         AND "WSH_DELIVERY_ASSIGNMENTS"."DELIVERY_DETAIL_ID" (+) = "WSH_DELIVERY_DETAILS"."DELIVERY_DETAIL_ID"
                         AND "DOO_HEADERS_ALL".submitted_flag(+)                 = 'Y'
                         AND "DOO_FULFILL_LINES_ALL"."HEADER_ID" (+)             = "DOO_HEADERS_ALL"."HEADER_ID"
                         AND "DOO_FULFILL_LINES_ALL"."SHIP_TO_PARTY_ID"          = "HZ_PARTIES"."PARTY_ID" (+)
                         AND "EGP_SYSTEM_ITEMS_V"."INVENTORY_ITEM_ID"            = "DOO_FULFILL_LINES_ALL".inventory_item_id
                         AND
                         (
                                  (
                                           DECODE("DOO_HEADERS_ALL".order_type_code
                                                         , 'MC-MACHINES', "DOO_FULFILL_LINES_ALL".fulfill_line_id
                                                         , "DOO_FULFILL_LINES_ALL".fulfill_line_id) = DECODE("DOO_HEADERS_ALL".order_type_code
                                                                                                                    , 'MC-MACHINES', "DOO_FULFILL_LINES_ALL".parent_fulfill_line_id
                                                                                                                    , "DOO_FULFILL_LINES_ALL".fulfill_line_id)
                                           OR "EGP_SYSTEM_ITEMS_V"."ITEM_TYPE" = 'FRT'
                                  )
                                  AND
                                  (
                                           DECODE("DOO_HEADERS_ALL".order_type_code
                                                         , 'MC-MACHINES', "DOO_FULFILL_LINES_ALL".item_sub_type_code
                                                         , "DOO_FULFILL_LINES_ALL".item_sub_type_code) = DECODE("DOO_HEADERS_ALL".order_type_code
                                                                                                                       , 'MC-MACHINES', 'ATO'
                                                                                                                       , 'STANDARD')
                                           OR "EGP_SYSTEM_ITEMS_V"."ITEM_TYPE" = 'FRT'
                                  )
                         )
                         AND "EGP_SYSTEM_ITEMS_V"."ORGANIZATION_ID"        = "DOO_FULFILL_LINES_ALL".FULFILL_ORG_ID
                         AND "RA_CUSTOMER_TRX_LINES_ALL"."CUSTOMER_TRX_ID" = "RA_CUSTOMER_TRX_ALL"."CUSTOMER_TRX_ID" (+)
                         AND "DOO_FULFILL_LINES_ALL".fulfill_line_id       = "RA_CUSTOMER_TRX_LINES_ALL".interface_line_attribute6(+)
                         AND "DOO_HEADERS_ALL".order_number                = "WSH_DELIVERY_DETAILS".source_header_number(+)
                         AND "WSH_DELIVERY_DETAILS".source_shipment_id(+)  = "DOO_FULFILL_LINES_ALL".fulfill_line_id
                         AND "DOO_HEADERS_ALL"."HEADER_ID"                 = WIE.SUPPLY_ORDER_REFERENCE_ID(+)
                         AND "INV_ORG_PARAMETERS"."ORGANIZATION_CODE"                             IN (:P_ORG_CODE)
                         AND "DOO_HEADERS_ALL"."ORDERED_DATE" BETWEEN SYSDATE                      - (TRUNC(to_date(TRUNC(SYSDATE), 'yyyy-mm-dd')) - NVL(TRUNC(to_date(TRUNC(:P_ORDER_DATE_FROM), 'yyyy-mm-dd')), SYSDATE - 1000)) AND SYSDATE - (TRUNC(to_date(TRUNC(SYSDATE), 'yyyy-mm-dd')) - NVL(TRUNC(to_date(TRUNC(:P_ORDER_DATE_TO), 'yyyy-mm-dd')), SYSDATE))
                         AND NVL("WSH_NEW_DELIVERIES"."ACTUAL_SHIP_DATE", SYSDATE) BETWEEN SYSDATE - (TRUNC(to_date(TRUNC(SYSDATE), 'yyyy-mm-dd')) - NVL(TRUNC(to_date(TRUNC(:P_SHIP_DATE_FROM), 'yyyy-mm-dd')), SYSDATE - 1000)) AND SYSDATE - (TRUNC(to_date(TRUNC(SYSDATE), 'yyyy-mm-dd')) - NVL(TRUNC(to_date(TRUNC(:P_SHIP_DATE_TO), 'yyyy-mm-dd')), SYSDATE))
                         AND
                         CASE
                                  WHEN :P_INVOICE_DATE_TO IS NULL
                                           THEN NVL("RA_CUSTOMER_TRX_ALL"."TRX_DATE", SYSDATE)
                                           ELSE "RA_CUSTOMER_TRX_ALL"."TRX_DATE"
                         END BETWEEN SYSDATE - (TRUNC(to_date(TRUNC(SYSDATE), 'yyyy-mm-dd')) - NVL(TRUNC(to_date(TRUNC(:P_INVOICE_DATE_FROM), 'yyyy-mm-dd')), SYSDATE - 1000)) AND SYSDATE - (TRUNC(to_date(TRUNC(SYSDATE), 'yyyy-mm-dd')) - NVL(TRUNC(to_date(TRUNC(:P_INVOICE_DATE_TO), 'yyyy-mm-dd')), SYSDATE))
                ORDER BY
                         "INV_ORG_PARAMETERS"."ORGANIZATION_CODE"
                       ,"DOO_HEADERS_ALL"."ORDER_NUMBER"
                       ,"DOO_HEADERS_ALL"."ORDERED_DATE" ASC
       )
       a
WHERE
       1 = 1
       AND
       (
              a."HDR STATUS" IN (:P_Order_header_status)
              OR COALESCE(:P_Order_header_status, NULL) IS NULL
       )
       AND
       (
              "LINE STATUS" IN (:P_Order_line_status)
              OR COALESCE(:P_Order_line_status, NULL) IS NULL
       )
       --and a."ORDER NUMBER" = '331'