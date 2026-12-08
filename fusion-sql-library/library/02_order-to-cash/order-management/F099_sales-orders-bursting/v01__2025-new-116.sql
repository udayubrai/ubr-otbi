-- ============================================================
-- REPORT  : Sales Orders Bursting (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_ORDER_ADDRESSES, FUN_ALL_BUSINESS_UNITS_V, HZ_PARTIES
-- PARAMS  : :P_CREATION_DATE_FROM, :P_CREATION_DATE_TO, :P_CUSTOMER, :P_MODE, :P_ORDER_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 116@2024-09-30_201126 (last saved 2025-07-28)
-- FAMILY  : F099 (variant)
-- TAGS    : sales-orders, bursting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  ORDER_NO                AS KEY
  , 'Combe EDI855 Report' AS TEMPLATE
  , 'EN-US' LOCALE
  , 'XML' OUTPUT_FORMAT
  , 'FTP' DEL_CHANNEL
  , 'Combe EDI855 Report'||'_'||Sysdate OUTPUT_NAME
  , 'sgeusdev2orcerp.blob.core.windows.net'PARAMETER1
  ,
  CASE
  WHEN
    :P_MODE='Trigger 855'
  THEN
    'sgeusdev2orcerp.upload.combedevoicsftp'
  else
    'abc'
  end PARAMETER2
  , '7txU9UX720KNWPYIhAqjvjg0501ZlH4G' PARAMETER3
  , '/Outbound/Cleo' PARAMETER4
  , 'XXCMB_EDI855_POAcknowledgement'||' '||TRUNC(SYSDATE)PARAMETER5
  , 'TRUE' PARAMETER6
from
  (
    SELECT
      DHA.HEADER_ID            AS HEADER_ID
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
      OR COALESCE (:P_CUSTOMER,NULL) IS NULL ) )