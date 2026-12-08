-- ============================================================
-- REPORT  : Sales Orders Customers (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, DOO_STATUSES_VL, EGP_SYSTEM_ITEMS_VL, HZ_PARTIES, MSC_SR_LOOKUP_VALUES_VL
-- PARAMS  : :P_CUST_NAME, :P_ORDER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 404.sql (last saved 2025-07-28)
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
  , HP_BILL.PARTY_NUMBER BILL_CUSTOMER_NUMBER
  , HP_BILL.PARTY_NAME BILL_CUSTOMER_NAME
  , DFLA.FULFILL_LINE_NUMBER
  , DLA.DISPLAY_LINE_NUMBER
  , ESIV.ITEM_NUMBER
  , ESIV.DESCRIPTION
  , DFLA.CANCELED_QTY
  , DFLA.ORDERED_UOM
  , DFLA.REQUEST_CANCEL_DATE CANCEL_DATE
  , LOOKUP.MEANING CANCEL_REASON_CODE
  , DFLA.COMMENTS
  , DSV.DISPLAY_NAME AS LINE_STATUS
  , NULL             AS CANCELLED_BY
FROM
  DOO_HEADERS_ALL DHA
  , DOO_LINES_ALL DLA
  , DOO_FULFILL_LINES_ALL DFLA
  , HZ_PARTIES HP_BILL
  , DOO_ORDER_ADDRESSES DOA_BILL
  , EGP_SYSTEM_ITEMS_VL ESIV
  , DOO_STATUSES_VL DSV
  , MSC_SR_LOOKUP_VALUES_VL LOOKUP
WHERE
  1=1
  -- DHA.STATUS_CODE                         <> 'DOO_REFERENCE'
AND DHA.SUBMITTED_FLAG                         ='Y'
AND DHA.HEADER_ID                              = DOA_BILL.HEADER_ID(+)
AND DOA_BILL.ADDRESS_USE_TYPE (             +) = 'BILL_TO'
AND DOA_BILL.PARTY_ID                          = HP_BILL.PARTY_ID
AND DHA.HEADER_ID                              = DLA.HEADER_ID
AND DLA.LINE_ID                                = DFLA.LINE_ID
AND DLA.INVENTORY_ITEM_ID                      = ESIV.INVENTORY_ITEM_ID
AND DLA.INVENTORY_ORGANIZATION_ID              = ESIV.ORGANIZATION_ID
AND DSV.STATUS_CODE                            = DFLA.STATUS_CODE
AND DSV.DISPLAY_NAME                           = 'CANCELED'
AND LOOKUP.LOOKUP_CODE                         = DFLA.CANCEL_REASON_CODE(+)
AND LOOKUP.LOOKUP_TYPE                         = 'RETURN_REASON'
  -- AND LOOKUP.LANGUAGE                       = 'US'
  -- AND DHA.ORDER_NUMBER                      = '26'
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