-- ============================================================
-- REPORT  : Sales Orders Payments (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, RA_TERMS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 16@2024-11-12_194319 (last saved 2025-07-28)
-- FAMILY  : F120 (variant)
-- TAGS    : sales-orders, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
ReportName/DataModelName:Commercial Invoice Report/Commercial Invoice Report Data Model
DataSetName: Sales_Order_Q
Purpose: It provides information on sales orders and packing units confirmed for a shipment along with item value information..
************************************************************************
Change History:
** Ver   Date           Author             Description
** --   --------        -------            -------------------------------
** 1     3-10-22        Shivani             Initial Version
**************************************************************************
*/
SELECT
  DHA.ORDER_NUMBER ORDER_NUMBER
  , DHA.CUSTOMER_PO_NUMBER CUSTOMER_PO_NUMBER
  , DHA.ORDERED_DATE ORDER_DATE
  , TRIM(HP_BILL.PARTY_NAME) BILL_CUSTOMER_NAME
  , TRIM(HL_BILL.ADDRESS1) BILL_ADDRESS1
  , TRIM(HL_BILL.ADDRESS2) BILL_ADDRESS2
  , TRIM(HL_BILL.ADDRESS3) BILL_ADDRESS3
  , TRIM(HL_BILL.ADDRESS4) BILL_ADDRESS4
  , TRIM(HL_BILL.COUNTRY) BILL_COUNTRY
  , dfla.fulfill_line_id
  , HCASA_BILL.ORIG_SYSTEM_REFERENCE BILL_TO_SITE_NUMBER
  , NVL2(TRIM(HL_BILL.CITY),CONCAT(TRIM(HL_BILL.CITY),', '),TRIM(HL_BILL.CITY)) || NVL2(TRIM(HL_BILL.STATE),TRIM(HL_BILL.STATE) || '. ' || TRIM(HL_BILL.POSTAL_CODE),TRIM(HL_BILL.STATE) || TRIM(HL_BILL.POSTAL_CODE)) BILL_CITY_STATE_ZIP
  -- ,rt.name
  ,DLA.ORDERED_QTY
  -- , hp_ship.party_name ship_customer_name
  -- , TRIM(hl_ship.address1) ship_address1
  -- , TRIM(hl_ship.address2) ship_address2
  -- , TRIM(hl_ship.address3) ship_address3
  -- , TRIM(hl_ship.address4) ship_address4
  -- , TRIM(hl_ship.country) ship_country
  -- , nvl2(TRIM(hl_ship.city),concat(TRIM(hl_ship.city),', '),TRIM(hl_ship.city)) || nvl2(TRIM(hl_ship.state),TRIM(hl_ship.state) || '. ' || TRIM(hl_ship.postal_code),TRIM(hl_ship.state) || TRIM(hl_ship.postal_code)) ship_city_state_zip
  ,HCA_BILL.ACCOUNT_NAME BILL_TO_ACCOUNT_NAME
  -- ,HCA_SHIP.ACCOUNT_NAME SHIP_TO_ACCOUNT_NAME
  , HPS_SHIP.PARTY_SITE_ID
FROM
  DOO_HEADERS_ALL DHA
  , DOO_LINES_ALL DLA
  , DOO_FULFILL_LINES_ALL DFLA
  , HZ_PARTIES HP_BILL
  , HZ_CUST_ACCOUNTS HCA_BILL
  , HZ_CUST_ACCT_SITES_ALL HCASA_BILL
  , HZ_CUST_SITE_USES_ALL BLCSUA
  , HZ_LOCATIONS HL_BILL
  , HZ_PARTY_SITES HPS_BILL
  , DOO_ORDER_ADDRESSES DOA_BILL
  , RA_TERMS RT
  , DOO_ORDER_ADDRESSES DOA_SHIP
  , HZ_PARTIES HP_SHIP
  -- , HZ_CUST_ACCOUNTS       HCA_SHIP
  , HZ_CUST_ACCT_SITES_ALL HCASA_SHIP
  , HZ_LOCATIONS HL_SHIP
  , HZ_PARTY_SITES HPS_SHIP
WHERE
  dha.submitted_flag                         ='Y'
AND DHA.HEADER_ID                            =DLA.HEADER_ID
AND DLA.LINE_ID                              =DFLA.LINE_ID
AND DHA.HEADER_ID                            = DOA_BILL.HEADER_ID(                                    +)
AND DOA_BILL.ADDRESS_USE_TYPE (                                              +) = 'BILL_TO'
AND DOA_BILL.CUST_ACCT_SITE_USE_ID           = BLCSUA.SITE_USE_ID (          +)
AND BLCSUA.CUST_ACCT_SITE_ID                 = HCASA_BILL.CUST_ACCT_SITE_ID (+)
AND HCASA_BILL.PARTY_SITE_ID                 = HPS_BILL.PARTY_SITE_ID (      +)
AND HPS_BILL.LOCATION_ID                     = HL_BILL.LOCATION_ID (         +)
AND DOA_BILL.CUST_ACCT_ID                    = HCA_BILL.CUST_ACCOUNT_ID
AND HCA_BILL.PARTY_ID                        = HP_BILL.PARTY_ID
AND rt.term_id (+)                           = (doo_cross_reference.GETFULFILLMENTVALUE('TERM_ID','PAYMENT_TERMS',DHA.PAYMENT_TERM_ID))
AND DHA.HEADER_ID                            = DOA_SHIP.HEADER_ID
AND HPS_SHIP.PARTY_ID                        = HP_SHIP.PARTY_ID
AND HL_SHIP.LOCATION_ID (+)                  = HPS_SHIP.LOCATION_ID
AND HCASA_SHIP.PARTY_SITE_ID(+)                 = HPS_SHIP.PARTY_SITE_ID
AND DOA_SHIP.PARTY_ID                        = HP_SHIP.PARTY_ID(+)
AND DOA_SHIP.PARTY_SITE_ID                   = HPS_SHIP.PARTY_SITE_ID
AND DOA_SHIP.ADDRESS_USE_TYPE (+)            = 'SHIP_TO'
and dha.order_number                         ='10107'