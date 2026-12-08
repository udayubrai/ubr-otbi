-- ============================================================
-- REPORT  : Sales Orders Customers (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, EGP_SYSTEM_ITEMS_VL, HZ_PARTIES, MSC_SR_LOOKUP_VALUES_VL
-- PARAMS  : :P_CUST_NAME, :P_ORDER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 489.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--* $*$ M O D I F I C A T I O N   L O G
--*----------------------------------------------------------------------------------------------*
--* DATE             PROGRAMMER           CHANGE REQ#  DESCRIPTION
--* -------------   -------------------  ----------   -------------------------------------------*
--* 20 DEC 2023   SHIVANI KURLAPALLY INTIAL DEVELOPMENT OF THE REPORT
--*----------------------------------------------------------------------------------------------*
SELECT
  DHA.ORDER_NUMBER ORDER_NUMBER
  , DHA.ORDERED_DATE ORDER_DATE
  , HP_BILL.PARTY_NUMBER CUSTOMER_NUMBER
  , HP_BILL.PARTY_NAME CUSTOMER_NAME
  , DFLA.FULFILL_LINE_NUMBER
  , DLA.DISPLAY_LINE_NUMBER
  , ESIV.ITEM_NUMBER
  , ESIV.DESCRIPTION
  , DFLA.CANCELED_QTY
  , DFLA.ORDERED_UOM
  , DFLA.REQUEST_CANCEL_DATE CANCEL_DATE
  , LOOKUP.MEANING CANCEL_REASON_CODE
  , DFLA.COMMENTS
  , DFLA.STATUS_CODE     AS LINE_STATUS
  , DFLA.LAST_UPDATED_BY AS CANCELLED_BY
FROM
  DOO_HEADERS_ALL DHA
  , DOO_LINES_ALL DLA
  , DOO_FULFILL_LINES_ALL DFLA
  , HZ_PARTIES HP_BILL
  , EGP_SYSTEM_ITEMS_VL ESIV
  , MSC_SR_LOOKUP_VALUES_VL LOOKUP
WHERE
  1                               =1
AND DHA.SUBMITTED_FLAG            ='Y'
AND DHA.SOLD_TO_PARTY_ID          = HP_BILL.PARTY_ID(+)
AND DHA.HEADER_ID                 = DLA.HEADER_ID
AND DLA.LINE_ID                   = DFLA.LINE_ID
AND DLA.INVENTORY_ITEM_ID         = ESIV.INVENTORY_ITEM_ID
AND DLA.INVENTORY_ORGANIZATION_ID = ESIV.ORGANIZATION_ID
AND UPPER(DFLA.STATUS_CODE)       = 'CANCELED'
AND LOOKUP.LOOKUP_CODE (+)        = DFLA.CANCEL_REASON_CODE
AND LOOKUP.LOOKUP_TYPE (+)        = 'RETURN_REASON'
  -- AND DHA.ORDER_NUMBER                          = '50000014'
AND (
    DHA.ORDER_NUMBER IN (:P_ORDER )
  OR COALESCE(:P_ORDER, NULL) IS NULL )
AND (
    HP_BILL.PARTY_NAME IN (:P_CUST_NAME )
  OR COALESCE(:P_CUST_NAME, NULL) IS NULL )
ORDER BY
  HP_BILL.PARTY_NAME
  , DHA.ORDER_NUMBER
  , DFLA.FULFILL_LINE_NUMBER