-- ============================================================
-- REPORT  : Sales Orders Customers (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_HEADERS_ALL, DOO_ORDER_ADDRESSES, FUN_ALL_BUSINESS_UNITS_V, HZ_PARTIES
-- PARAMS  : :P_CREATION_DATE_FROM, :P_CREATION_DATE_TO, :P_CUSTOMER, :P_ORDER_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 147@2024-10-07_174036 (last saved 2025-07-28)
-- FAMILY  : F118 (master)
-- TAGS    : sales-orders, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
1 AS KEY
  ,DHA.HEADER_ID            AS HEADER_ID
  ,FABV.BU_NAME            AS BUSINESS_UNIT
  ,DHA.ORDER_NUMBER        AS ORDER_NO
  ,DHA.ORDERED_DATE        AS ORDER_DATE
  ,DOA_BILL.PARTY_ID       AS BILL_TO_CUST_ID
  ,DHA.SOLD_TO_PARTY_ID    AS SOLD_TO_CUST_ID
  ,NULL                    AS SHIP_FROM
  ,SOLD_TO_CUST.PARTY_NAME AS NAME_DISPLAY
  ,DHA.CUSTOMER_PO_NUMBER  AS CUSTOMER_PO
  ,NULL                    AS CBE_TP_INBOUND_ID
  ,'925485US00'            AS ISASendReceiverID
  ,'NotRequiredforOutbound'AS IASControlNumber
  ,null                    as Customer_name
  ,'0001089828'            AS VENDOR_REF_ID
  -- ,:P_MODE
FROM
  DOO_HEADERS_ALL DHA
  ,FUN_ALL_BUSINESS_UNITS_V FABV
  , HZ_PARTIES SOLD_TO_CUST
  , DOO_ORDER_ADDRESSES DOA_BILL
WHERE
  1                                                =1
AND DHA.SUBMITTED_FLAG                             ='Y'
AND DHA.ORG_ID                                     = FABV.BU_ID
AND SOLD_TO_CUST.PARTY_ID                          = DHA.SOLD_TO_PARTY_ID
AND DHA.HEADER_ID                                  = DOA_BILL.HEADER_ID( +)
AND DOA_BILL.ADDRESS_USE_TYPE (                 +) = 'BILL_TO'
AND DHA.ORDER_TYPE_CODE                            ='STANDARD_ORDER'
AND (
    (
      trunc(DHA.CREATION_DATE)) BETWEEN nvl(:P_CREATION_DATE_FROM, trunc(DHA.CREATION_DATE))
  AND nvl(:P_CREATION_DATE_TO, trunc(DHA.CREATION_DATE))
  OR DHA.CREATION_DATE IS NULL )
AND (
    (
      DHA.ORDER_NUMBER) IN (:P_ORDER_NUMBER)
  OR COALESCE (:P_ORDER_NUMBER,NULL) IS NULL )
AND (
    (
      SOLD_TO_CUST.PARTY_NAME) IN (:P_CUSTOMER)
  OR COALESCE (:P_CUSTOMER,NULL) IS NULL )