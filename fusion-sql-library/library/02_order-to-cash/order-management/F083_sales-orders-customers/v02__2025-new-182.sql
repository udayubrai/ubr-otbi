-- ============================================================
-- REPORT  : Sales Orders Customers (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGP_SYSTEM_ITEMS_VL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_ORGANIZATION_DEFINITIONS_V
-- PARAMS  : :P_BUSINESS_UNIT, :P_ORDER_NUMBER, :P_SUBINVENTORY, :SCHEDULE_SHIP_DATE_FROM, :SCHEDULE_SHIP_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 182@2024-10-16_101957 (last saved 2025-07-28)
-- FAMILY  : F083 (variant)
-- TAGS    : sales-orders, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH INVOICE_DETAILS AS
  (
    SELECT distinct 
      HP.PARTY_NAME       AS CUSTOMER_NAME
      , HC.ACCOUNT_NUMBER AS CUSTOMER_NUMBER
      , hl.CITY
      , HCSU.ATTRIBUTE1 REGION
      , HP.PARTY_ID
    FROM
      HZ_CUST_ACCOUNTS HC
      , HZ_PARTIES HP
      , HZ_PARTY_SITES HPS
      , HZ_LOCATIONS hl
      , HZ_CUST_SITE_USES_ALL HCSU
      , HZ_CUST_ACCT_SITES_ALL HCAS
    WHERE
      1                        = 1
    AND HC.STATUS              = 'A'
    AND HP.PARTY_ID            = HC.PARTY_ID
    AND HP.PARTY_ID            = HPS.PARTY_ID
    AND hl.LOCATION_ID         = HPS.LOCATION_ID
    AND HCAS.PARTY_SITE_ID     = HPS.PARTY_SITE_ID
    AND HCAS.CUST_ACCT_SITE_ID = HCSU.CUST_ACCT_SITE_ID
    AND HCAS.CUST_ACCOUNT_ID   = hc.CUST_ACCOUNT_ID
    AND HP.PARTY_TYPE          = 'ORGANIZATION'
    AND hcsu.site_use_code     ='SHIP_TO'
AND HCSU.PRIMARY_FLAG='Y'	)
  , ship_to as
  (
    SELECT
      sh_loc.CITY
      , ship_doa.header_id
    FROM
      ---SHIP_TO
      hz_locations sh_loc
      , hz_parties sh_party
      , hz_party_sites shpty_site
      , doo_order_addresses ship_doa
      -- , doo_headers_all dha2
    WHERE
      1 = 1
      ------SHIP_TO:
    AND sh_party.party_id         = shpty_site.party_id
    AND ship_doa.address_use_type = 'SHIP_TO'
    AND ship_doa.fulfill_line_id IS NULL
    AND ship_doa.party_id      = shpty_site.party_id
    AND ship_doa.party_site_id = shpty_site.party_site_id
    AND shpty_site.location_id = sh_loc.location_id)
  , Additional_Information AS
  (
    SELECT
      DHE.ATTRIBUTE_CHAR2
      , DHE.HEADER_ID
    FROM
      DOO_HEADERS_EFF_B DHE
    where
      1=1AND DHE.CONTEXT_CODE ='Additional Information')
 
SELECT
      DHA.ORDER_NUMBER                                       AS ORDER_NUMBER
      ,NULL                                                  AS CC
      ,DLA.SOURCE_LINE_NUMBER||'.'||DFLA.FULFILL_LINE_NUMBER AS LINE
      ,ESIV.ITEM_NUMBER                                      AS ORDERED_ITEM
      ,ESIV.DESCRIPTION                                      AS ITEM_DESCRIPTION
      ,DFLA.ORDERED_QTY                                      AS REQUESTED_QTY
      ,DFLA.SHIPPED_QTY                                      AS SHIPPED_QTY
      ,DFLA.CANCELED_QTY                                     AS QTY_CANCELLED
      ,DFLA.SCHEDULE_SHIP_DATE                               AS SCHEDULE_SHIP_DATE
      ,DFLA.ACTUAL_SHIP_DATE                                 AS ACTUAL_SHIP_DATE
      ,DFLA.STATUS_CODE                                      AS STATUS
      ,DFLA.SUBINVENTORY --Added
      -- ,ID.CUSTOMER_NAME AS CUSTOMER_NAME
      -- ,ID.CITY
      -- ,ID.REGION
      , IOP.ORGANIZATION_NAME Warehouse
      , iop.ORGANIZATION_CODE Warehouse_new
      , AI.ATTRIBUTE_CHAR2 AS Customer_channel
      ,
      case
      when
        DFLA.SHIPPED_QTY is null
      then
        0
      else
        (ROUND((nvl(decode(DFLA.SHIPPED_QTY
              ,0,1,DFLA.SHIPPED_QTY),1)/nvl(decode(DFLA.ORDERED_QTY
          ,0,1,DFLA.ORDERED_QTY),1)),2)*100)
      end                                                                  AS IN_FULL
      ,TO_CHAR(DFLA.SCHEDULE_SHIP_DATE,'MON','NLS_DATE_LANGUAGE =ENGLISH') AS MONTH
      ,
      case
      when
        (DFLA.ACTUAL_SHIP_DATE -2)<=DFLA.SCHEDULE_SHIP_DATE
      then
        100
      when
        (DFLA.ACTUAL_SHIP_DATE -2)>DFLA.SCHEDULE_SHIP_DATE
      then
        0
      else
        0
      end ON_TIME
      , ST.CITY SHIP_TO_LOCATION
	  , dha.sold_to_party_id
    FROM
      DOO_HEADERS_ALL DHA
      ,DOO_LINES_ALL DLA
      ,DOO_FULFILL_LINES_ALL DFLA
      ,EGP_SYSTEM_ITEMS_VL ESIV
      ,fun_all_business_units_v houft
      -- ,INVOICE_DETAILS ID
      , INV_ORGANIZATION_DEFINITIONS_V iop
      , SHIP_TO ST
      , Additional_Information AI
    WHERE
      1                               =1
	  AND DHa.order_number='025782-21-00123'
    -- and dha.sold_to_party_id          = ID.PARTY_ID
    AND DHA.HEADER_ID                 = AI.HEADER_ID(+)
    AND dha.ORG_ID                    = houft.BU_ID
    AND DHA.HEADER_ID                 =DLA.HEADER_ID
    AND DLA.LINE_ID                   =DFLA.LINE_ID
    AND DHA.SUBMITTED_FLAG            ='Y'
    AND DLA.INVENTORY_ITEM_ID         = ESIV.INVENTORY_ITEM_ID
    AND DLA.INVENTORY_ORGANIZATION_ID = ESIV.ORGANIZATION_ID
    and dfla.FULFILL_ORG_ID           = iop.ORGANIZATION_ID
    AND dha.HEADER_ID                 =ST.header_id
    AND UPPER(DFLA.STATUS_CODE) IN('CLOSED'
                                   ,'CANCELED')
    AND (
        houft.BU_NAME IN (:P_BUSINESS_UNIT)
      OR COALESCE (:P_BUSINESS_UNIT,NULL) IS NULL )
    AND (
        DFLA.SUBINVENTORY IN (:P_SUBINVENTORY)
      OR COALESCE (:P_SUBINVENTORY,NULL) IS NULL )
    AND (
        trunc(DFLA.SCHEDULE_SHIP_DATE) between nvl(:schedule_ship_date_from,trunc(DFLA.SCHEDULE_SHIP_DATE))
      and nvl(:schedule_ship_date_to,trunc(DFLA.SCHEDULE_SHIP_DATE) )
      or DFLA.SCHEDULE_SHIP_DATE is null)
    AND (
        DHA.ORDER_NUMBER IN (:P_ORDER_NUMBER)
      OR COALESCE(:P_ORDER_NUMBER, NULL) IS NULL )
    -- AND   DHA.ORDER_NUMBER in('50000321') 	