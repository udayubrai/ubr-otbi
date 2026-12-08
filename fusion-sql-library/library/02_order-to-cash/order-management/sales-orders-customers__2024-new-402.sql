-- ============================================================
-- REPORT  : Sales Orders Customers (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, DOO_STATUSES_VL, EGP_SYSTEM_ITEMS_VL, HZ_PARTIES
-- PARAMS  : :P_CUST_NAME, :P_CUST_NUM, :P_LINE_STATUS, :P_ORDER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 402.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--* $*$ M O D I F I C A T I O N   L O G
--*----------------------------------------------------------------------------------------------*
--* Date             Programmer           Change Req#  Description
--* -------------   -------------------  ----------   -------------------------------------------*
--* 20 Dec 2023   Shivani Kurlapally Intial Development of the report
--*----------------------------------------------------------------------------------------------*
SELECT
  HP_BILL.PARTY_NUMBER BILL_CUSTOMER_NUMBER
  , HP_BILL.PARTY_NAME BILL_CUSTOMER_NAME
  , DHA.CUSTOMER_PO_NUMBER CUSTOMER_PO_NUMBER
  , DHA.ORDER_NUMBER ORDER_NUMBER
  , INITCAP(DSV.DISPLAY_NAME) LINE_STATUS
  , ESIV.ITEM_NUMBER
  , DFLA.ORDERED_UOM
  , DFLA.ORDERED_QTY
  , DFLA.SCHEDULE_SHIP_DATE SCHEDULED_DATE
  , INITCAP (DHA.STATUS_CODE) STATUS
FROM
  DOO_HEADERS_ALL DHA
  , DOO_LINES_ALL DLA
  , DOO_FULFILL_LINES_ALL DFLA
  , HZ_PARTIES HP_BILL
  , DOO_ORDER_ADDRESSES DOA_BILL
  , EGP_SYSTEM_ITEMS_VL ESIV
  , DOO_STATUSES_VL DSV
WHERE
  1 =1
  --AND DHA.ORDER_NUMBER                      ='137'
AND DHA.STATUS_CODE                         <> 'DOO_REFERENCE'
AND DHA.HEADER_ID                           = DOA_BILL.HEADER_ID(+)
AND DOA_BILL.ADDRESS_USE_TYPE (          +) = 'BILL_TO'
AND DOA_BILL.PARTY_ID                       = HP_BILL.PARTY_ID
AND DHA.HEADER_ID                           =DLA.HEADER_ID
AND DLA.LINE_ID                             =DFLA.LINE_ID
AND DLA.INVENTORY_ITEM_ID                   = ESIV.INVENTORY_ITEM_ID
AND DLA.INVENTORY_ORGANIZATION_ID           = ESIV.ORGANIZATION_ID
AND DSV.STATUS_CODE                         =DFLA.STATUS_CODE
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