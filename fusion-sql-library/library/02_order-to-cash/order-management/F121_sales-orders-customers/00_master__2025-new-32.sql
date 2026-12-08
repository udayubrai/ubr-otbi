-- ============================================================
-- REPORT  : Sales Orders Customers (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_HEADERS_ALL, DOO_ORDER_ADDRESSES, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : :P_CREATION_DATE_FROM, :P_CREATION_DATE_TO, :P_CUSTOMER, :P_ORDER_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 32@2024-11-18_175733 (last saved 2025-07-28)
-- FAMILY  : F121 (master)
-- TAGS    : sales-orders, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with CBE_INBOUND AS
  (
    SELECT
      HZP.PARTY_NAME
      ,HCAS.TP_HEADER_ID
      ,HCA.ACCOUNT_NUMBER
      ,HZP.PARTY_ID
      ,HPS.PARTY_SITE_ID
      -- ,HPS.PARTY_SITE_NUMBER
    FROM
      HZ_CUST_SITE_USES_ALL HCSU
      , HZ_CUST_ACCT_SITES_ALL HCAS
      , HZ_CUST_ACCOUNTS HCA
      , HZ_PARTIES HZP
      , HZ_PARTY_SITES HPS
    WHERE
      1                        = 1
    AND HZP.PARTY_TYPE         = 'ORGANIZATION'
    AND HCAS.CUST_ACCT_SITE_ID = HCSU.CUST_ACCT_SITE_ID
    AND HCAS.CUST_ACCOUNT_ID   = HCA.CUST_ACCOUNT_ID
    AND HZP.PARTY_ID           = HCA.PARTY_ID
    AND HZP.PARTY_ID           = HPS.PARTY_ID
    AND HCAS.PARTY_SITE_ID     = HPS.PARTY_SITE_ID
    AND NVL(HCSU.STATUS,'A')   ='A'
    AND NVL(HCAS.STATUS,'A')   ='A'
    AND HCSU.SITE_USE_CODE     ='SHIP_TO'
    -- AND HCA.ACCOUNT_NUMBER     ='<ACCOUNT_NUMBER>'
  )
  ,SALES_SHIP_TO AS
  (
    SELECT
      doa_ship.header_id
      ,hps_ship.PARTY_SITE_ID
    FROM
      doo_order_addresses doa_ship
      -- , hz_parties             hp_ship
      -- , hz_cust_accounts       hca_ship
      , hz_cust_acct_sites_all hcasa_ship
      , hz_locations hl_ship
      , hz_party_sites hps_ship
    WHERE
      1=1
      -- AND hca_ship.party_id (+)         = hp_ship.party_id
      -- AND hps_ship.party_id             = hp_ship.party_id
    AND hl_ship.location_id (+)  = hps_ship.location_id
    AND hcasa_ship.party_site_id = hps_ship.party_site_id
      -- AND doa_ship.party_id             = hp_ship.party_id(+)
    and doa_ship.PARTY_SITE_ID        = hps_ship.party_site_id
    AND doa_ship.address_use_type (+) = 'SHIP_TO'
    -- AND doa_ship.HEADER_ID=300000007111153
  )
SELECT
  1                         AS KEY
  ,DHA.HEADER_ID            AS HEADER_ID
  ,FABV.BU_NAME             AS BUSINESS_UNIT
  ,DHA.ORDER_NUMBER         AS ORDER_NO
  ,DHA.ORDERED_DATE         AS ORDER_DATE
  ,DOA_BILL.PARTY_ID        AS BILL_TO_CUST_ID
  ,DHA.SOLD_TO_PARTY_ID     AS SOLD_TO_CUST_ID
  ,NULL                     AS SHIP_FROM
  ,SOLD_TO_CUST.PARTY_NAME  AS NAME_DISPLAY
  ,DHA.CUSTOMER_PO_NUMBER   AS CUSTOMER_PO
  ,CBE_INBOUND.TP_HEADER_ID AS CBE_TP_INBOUND_ID
  ,CBE_INBOUND.TP_HEADER_ID AS ISASendReceiverID
  ,'NotRequiredforOutbound' AS IASControlNumber
  ,null                     as Customer_name
  ,'0001089828'             AS VENDOR_REF_ID
  , 'EDI855'                AS Doctype
  -- ,:P_MODE
FROM
  DOO_HEADERS_ALL DHA
  ,FUN_ALL_BUSINESS_UNITS_V FABV
  , HZ_PARTIES SOLD_TO_CUST
  , DOO_ORDER_ADDRESSES DOA_BILL
  ,SALES_SHIP_TO
  ,CBE_INBOUND
WHERE
  1                                                =1
AND DHA.SUBMITTED_FLAG                             ='Y'
AND DHA.ORG_ID                                     = FABV.BU_ID
AND SOLD_TO_CUST.PARTY_ID                          = DHA.SOLD_TO_PARTY_ID
AND DHA.HEADER_ID                                  = DOA_BILL.HEADER_ID( +)
AND DOA_BILL.ADDRESS_USE_TYPE (                 +) = 'BILL_TO'
AND DHA.ORDER_TYPE_CODE                            ='STANDARD_ORDER'
AND dha.header_id                                  = SALES_SHIP_TO.header_id(  +)
AND SOLD_TO_CUST.PARTY_ID                          = CBE_INBOUND.PARTY_ID(     +)
AND SALES_SHIP_TO.PARTY_SITE_ID                    =CBE_INBOUND.party_site_id (+)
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