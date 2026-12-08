-- ============================================================
-- REPORT  : Sales Orders Customers (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, DOO_STATUSES_VL, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Nov 24/new 18.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--* $*$ M O D I F I C A T I O N   L O G
--*----------------------------------------------------------------------------------------------*
--* Date             Programmer           Change Req#  Description
--* -------------   -------------------  ----------   -------------------------------------------*
--* 20 Dec 2023   Uday Intial Development of the report
--*----------------------------------------------------------------------------------------------*
WITH STATUS AS
  (
    SELECT DISTINCT
      INITCAP (DSV.DISPLAY_NAME)DISPLAY_NAME
      ,DSV.STATUS_CODE
    FROM
      DOO_STATUSES_VL DSV)
SELECT
  HP_BILL.PARTY_NUMBER                               AS CUSTOMER_NUMBER
  , HP_BILL.PARTY_NAME                               AS CUSTOMER_NAME
  , DHA.CUSTOMER_PO_NUMBER                           AS CUSTOMER_PO_NUMBER
  , DHA.ORDER_NUMBER                                 AS ORDER_NUMBER
  , DHA.ORDERED_DATE                                 AS ORDERED_DATE
  , DSV.DISPLAY_NAME                                 AS LINE_STATUS
  , ESIV.ITEM_NUMBER                                 AS ITEM_NUMBER
  , ESIV.DESCRIPTION                                 AS ITEM_DESCRIPTION
  , DFLA.ORDERED_UOM                                 AS ORDERED_UOM
  , DFLA.ORDERED_QTY                                 AS ORDERED_QTY
  , DFLA.SCHEDULE_SHIP_DATE                          AS SCHEDULED_DATE
  , DFLA.FULFILL_LINE_NUMBER                         AS FULFILL_LINE_NUMBER
  , (DLA.LINE_NUMBER||'.'||DFLA.FULFILL_LINE_NUMBER) AS LINE_NUMBER
  , DLA.DISPLAY_LINE_NUMBER                          AS DISPLAY_LINE_NUMBER
  , INITCAP (DHA.STATUS_CODE)                        AS STATUS
  , HP_SHIP.PARTY_NAME                               AS SHIP_CUSTOMER_NAME
  ,HZ_FORMAT_PUB.FORMAT_ADDRESS(HL_SHIP.LOCATION_ID) AS SHIP_TO_LOCATION
  ,HL_SHIP.CITY                                      AS SHIP_TO_CITY
  ,EICV.ITEM_CLASS_NAME                              AS ITEM_CLASS_NAME
  ,DHE.ATTRIBUTE_CHAR1                               AS SALES_CHANNEL
  ,HCA_SHIP.ATTRIBUTE2                               AS CUSTOMER_CATEGORY
  ,FLV.MEANING                                       AS ORDER_TYPE
FROM
  DOO_HEADERS_ALL DHA
  , DOO_LINES_ALL DLA
  , DOO_FULFILL_LINES_ALL DFLA
  , HZ_PARTIES HP_BILL
  -- , DOO_ORDER_ADDRESSES DOA_BILL
  , EGP_SYSTEM_ITEMS_VL ESIV
  , STATUS DSV
  , DOO_ORDER_ADDRESSES DOA_SHIP
  , HZ_PARTIES HP_SHIP
  , HZ_CUST_ACCOUNTS HCA_SHIP
  , HZ_CUST_ACCT_SITES_ALL HCASA_SHIP
  , HZ_LOCATIONS HL_SHIP
  , HZ_PARTY_SITES HPS_SHIP
  , EGP_ITEM_CLASSES_VL EICV
  , DOO_HEADERS_EFF_B DHE
  , FND_LOOKUP_VALUES_VL FLV
  ,fun_all_business_units_v houft
WHERE
  1 =1
  -- AND DHA.ORDER_NUMBER                      ='50000110'
  -- and DFLA.FULFILL_LINE_NUMBER='3'
AND DHA.SUBMITTED_FLAG            ='Y'
AND DHA.SOLD_TO_PARTY_ID          = HP_BILL.PARTY_ID(+)
AND DHA.HEADER_ID                 =DLA.HEADER_ID
AND DLA.LINE_ID                   =DFLA.LINE_ID
AND DLA.INVENTORY_ITEM_ID         = ESIV.INVENTORY_ITEM_ID
AND DLA.INVENTORY_ORGANIZATION_ID = ESIV.ORGANIZATION_ID
AND DSV.STATUS_CODE               =DFLA.STATUS_CODE
AND DHA.HEADER_ID                 = DOA_SHIP.HEADER_ID
AND HCA_SHIP.PARTY_ID (+)         = HP_SHIP.PARTY_ID
AND HPS_SHIP.PARTY_ID             = HP_SHIP.PARTY_ID
AND HL_SHIP.LOCATION_ID (+)       = HPS_SHIP.LOCATION_ID
AND HCASA_SHIP.PARTY_SITE_ID      = HPS_SHIP.PARTY_SITE_ID
AND DOA_SHIP.PARTY_ID             = HP_SHIP.PARTY_ID(+)
AND DOA_SHIP.PARTY_SITE_ID        = HPS_SHIP.PARTY_SITE_ID
AND DOA_SHIP.ADDRESS_USE_TYPE (+) = 'SHIP_TO'
AND ESIV.item_catalog_group_id    = EICV.item_class_id
AND DHE.HEADER_ID                 =DHA.HEADER_ID
AND DHE.CONTEXT_CODE              ='Additional Information'
AND DHA.ORDER_TYPE_CODE           =FLV.LOOKUP_CODE(+)
AND FLV.LOOKUP_TYPE(+)            ='ORA_DOO_ORDER_TYPES'
AND dha.ORG_ID = houft.BU_ID
/* AND (
      houft.BU_NAME  IN (:P_BUSINESS_UNIT)
  OR COALESCE (:P_BUSINESS_UNIT,NULL) IS NULL )
AND (
    HP_BILL.PARTY_NUMBER IN (:P_CUST_NUM )
  OR COALESCE(:P_CUST_NUM, NULL) IS NULL )
AND (
    HP_BILL.PARTY_NAME IN (:P_CUST_NAME )
  OR COALESCE(:P_CUST_NAME, NULL) IS NULL )
AND (
    DSV.DISPLAY_NAME IN (:P_LINE_STATUS )
  OR COALESCE(:P_LINE_STATUS, NULL) IS NULL )
AND (
    DHA.ORDER_NUMBER IN (:P_ORDER )
  OR COALESCE(:P_ORDER, NULL) IS NULL )
ORDER BY
  2,4
  , DFLA.FULFILL_LINE_NUMBER */