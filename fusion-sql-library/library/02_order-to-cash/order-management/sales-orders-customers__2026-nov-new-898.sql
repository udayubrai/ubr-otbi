-- ============================================================
-- REPORT  : Sales Orders Customers (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, DOO_STATUSES_VL, EGP_SYSTEM_ITEMS_V, FND_TERRITORIES_VL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, HZ_RELATIONSHIPS, XLE_ENTITY_PROFILES, XLE_JURISDICTIONS_VL, XLE_REGISTRATIONS
-- PARAMS  : :P_BUSINESS_UNIT, :P_LINE_STATUS, :P_ORDER, :P_ORDER_DATE_FROM, :P_ORDER_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 898.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- =============================================*********============================================
-- REPORT  : Sales Order Details Report 
-- CLIENT  : Krusteaz / Continental Mills, Inc.
-- MODULE  : Order Management
-- TABLES  : DOO_HEADERS_ALL DHA, DOO_LINES_ALL DLA, DOO_FULFILL_LINES_ALL DFLA, 
--			 FUN_ALL_BUSINESS_UNITS_V HOUFT, EGP_SYSTEM_ITEMS_V ESIV, LEGAL_ENTITY LE
-- PARAMS  : P_ORDER,P_BUSINESS_UNIT,P_ORDER_DATE_FROM,P_ORDER_DATE_TO
-- VERSION : Oracle Fusion 26B
-- AUTHOR  : Uday Bhaskar
-- DATE    : 2026-06-30
-- OUTPUT  : HTML, PDF, EXCEL, INETRACTIVE
-- Path    : /shared/Custom/Supply Chain Management/Order Management/Data Model/Sales Order Details 
-- ============================================*********==============================================

WITH BILL_TO AS
     (
            SELECT
                   HCA_BILL.ACCOUNT_NUMBER AS BILL_ACCOUNT_NUM
                 , HP_BILL.PARTY_NAME AS BILL_CUSTOMER_NAME
                 , HL_BILL.ADDRESS1 AS BILL_ADDRESS1
                 , HL_BILL.ADDRESS2 AS BILL_ADDRESS2
                 , HL_BILL.COUNTRY AS BILL_COUNTRY
                 , NVL2(TRIM(HL_BILL.CITY),
                   CONCAT(TRIM(HL_BILL.CITY),', '),TRIM(HL_BILL.CITY))
                   ||NVL2(TRIM(HL_BILL.STATE),TRIM(HL_BILL.STATE)
                   ||'. '
                   ||TRIM(HL_BILL.POSTAL_CODE),TRIM(HL_BILL.STATE)
                   ||TRIM(HL_BILL.POSTAL_CODE)) BILL_CITY_STATE_ZIP
                 , DOA_BILL.HEADER_ID
                 , FTB.TERRITORY_SHORT_NAME BILL_COUNTRY_NAME
                 , BLCSUA.TAX_REFERENCE
            FROM   HZ_PARTIES HP_BILL
                 , HZ_CUST_ACCOUNTS HCA_BILL
                 , HZ_CUST_ACCT_SITES_ALL HCASA_BILL
                 , HZ_CUST_SITE_USES_ALL BLCSUA
                 , HZ_LOCATIONS HL_BILL
                 , HZ_PARTY_SITES HPS_BILL
                 , DOO_ORDER_ADDRESSES DOA_BILL
                 , FND_TERRITORIES_VL FTB
            WHERE  1=1
            AND    DOA_BILL.ADDRESS_USE_TYPE (+) = 'BILL_TO'
            AND    DOA_BILL.CUST_ACCT_SITE_USE_ID = BLCSUA.SITE_USE_ID (+)
            AND    BLCSUA.CUST_ACCT_SITE_ID = HCASA_BILL.CUST_ACCT_SITE_ID (+)
            AND    HCASA_BILL.PARTY_SITE_ID = HPS_BILL.PARTY_SITE_ID (+)
            AND    HPS_BILL.LOCATION_ID = HL_BILL.LOCATION_ID (+)
            AND    DOA_BILL.CUST_ACCT_ID = HCA_BILL.CUST_ACCOUNT_ID
            AND    HCA_BILL.PARTY_ID = HP_BILL.PARTY_ID
            AND    HL_BILL.COUNTRY =FTB.TERRITORY_CODE)
   , SHIP_TO AS
     (
            SELECT
                   HP_SHIP.PARTY_NAME AS SHIP_CUSTOMER_NAME
                 , HL_SHIP.ADDRESS1 AS SHIP_ADDRESS1
                 , HL_SHIP.ADDRESS2 AS SHIP_ADDRESS2
                 , HL_SHIP.COUNTRY AS SHIP_COUNTRY
                 , NVL2(TRIM(HL_SHIP.CITY),
                   CONCAT(TRIM(HL_SHIP.CITY),', '),TRIM(HL_SHIP.CITY))
                   ||NVL2(TRIM(HL_SHIP.STATE),TRIM(HL_SHIP.STATE)
                   ||'. '
                   ||TRIM(HL_SHIP.POSTAL_CODE),TRIM(HL_SHIP.STATE)
                   ||TRIM(HL_SHIP.POSTAL_CODE)) SHIP_CITY_STATE_ZIP
                 , DOA_SHIP.HEADER_ID
                 , FTB.TERRITORY_SHORT_NAME SHIP_COUNTRY_NAME
            FROM   DOO_ORDER_ADDRESSES DOA_SHIP
                 , HZ_PARTIES HP_SHIP
                 , HZ_LOCATIONS HL_SHIP
                 , HZ_PARTY_SITES HPS_SHIP
                 , FND_TERRITORIES_VL FTB
            WHERE  1=1
            AND    HPS_SHIP.PARTY_ID = HP_SHIP.PARTY_ID
            AND    HL_SHIP.LOCATION_ID (+) = HPS_SHIP.LOCATION_ID
            AND    DOA_SHIP.PARTY_ID = HP_SHIP.PARTY_ID(+)
            AND    DOA_SHIP.PARTY_SITE_ID = HPS_SHIP.PARTY_SITE_ID
            AND    DOA_SHIP.ADDRESS_USE_TYPE (+) = 'SHIP_TO'
            AND    HL_SHIP.COUNTRY =FTB.TERRITORY_CODE )
   , BILL_CONT AS
     (
            SELECT
                   ORDERADDRESSBILLTO.HEADER_ID
                 , HP_CONTACT_BILL.PARTY_NAME
            FROM   DOO_ORDER_ADDRESSES ORDERADDRESSBILLTO
                 , HZ_CUST_ACCOUNT_ROLES CUSTOMERACCOUNTCONTACT
                 , HZ_RELATIONSHIPS HR_CONTACT_BILL
                 , HZ_PARTIES HP_CONTACT_BILL
            WHERE  ORDERADDRESSBILLTO.CUST_ACCOUNT_CONTACT_ID = CUSTOMERACCOUNTCONTACT.CUST_ACCOUNT_ROLE_ID
            AND    ORDERADDRESSBILLTO.ADDRESS_USE_TYPE = 'BILL_TO'
            AND    HR_CONTACT_BILL.OBJECT_ID(+) = HP_CONTACT_BILL.PARTY_ID
            AND    HR_CONTACT_BILL.RELATIONSHIP_CODE = 'CONTACT'
            AND    CUSTOMERACCOUNTCONTACT.RELATIONSHIP_ID = HR_CONTACT_BILL.RELATIONSHIP_ID )
   , SHIP_CONT AS
     (
            SELECT
                   ORDERADDRESSSHIPTO.HEADER_ID
                 , HP_CONTACT_BILL.PARTY_NAME
            FROM   DOO_ORDER_ADDRESSES ORDERADDRESSSHIPTO
                 , HZ_RELATIONSHIPS HR_CONTACT_BILL
                 , HZ_PARTIES HP_CONTACT_BILL
            WHERE  1 =1
            AND    ORDERADDRESSSHIPTO.ADDRESS_USE_TYPE = 'SHIP_TO'
            AND    HR_CONTACT_BILL.OBJECT_ID = HP_CONTACT_BILL.PARTY_ID
            AND    HR_CONTACT_BILL.RELATIONSHIP_CODE = 'CONTACT'
            AND    ORDERADDRESSSHIPTO.CONTACT_ID = HR_CONTACT_BILL.RELATIONSHIP_ID )
   , Header_DFF AS
     (
            SELECT
                   DHE.ATTRIBUTE_CHAR1 SF_Order_number
                 , DHE.ATTRIBUTE_CHAR2 SF_Quote_Number
                 , DHE.ATTRIBUTE_CHAR3 SF_Repair_Number
                 , DHE.ATTRIBUTE_CHAR4 SF_IRIS_PROFILE
                 , DHE.ATTRIBUTE_CHAR5 SF_Sales_Rep
                 , DHE.ATTRIBUTE_CHAR6 SF_Opportunity
                 , DHE.ATTRIBUTE_CHAR7 SF_External_doc
                 , DHE.ATTRIBUTE_CHAR8 SF_End_User
                 , DHE.HEADER_ID
            FROM   DOO_HEADERS_EFF_B DHE
            WHERE  1=1
            AND    UPPER(DHE.CONTEXT_CODE) ='SALES FORCE INFO')
   , SUB_FULFILL_LINE_DFF AS
     (
            SELECT
                   DFLE.ATTRIBUTE_CHAR1 SUBS_SERIAL_NUMBER
                 , DFLE.ATTRIBUTE_CHAR2 SUB_LOT_NUMBER
                 , DFLE.ATTRIBUTE_CHAR3 GL_Additional_details
                 , DFLE.ATTRIBUTE_CHAR4 GL_Warranty_Expirtation_date
                 , DFLE.ATTRIBUTE_CHAR5 GL_PROJECT
                 , DFLE.ATTRIBUTE_CHAR6 GL_SERIAL
                 , DFLE.ATTRIBUTE_CHAR8 GL_Lot_Number
                 , DFLE.ATTRIBUTE_CHAR9 GL_Product_Line
                 , DFLE.FULFILL_LINE_ID
            FROM   DOO_FULFILL_LINES_EFF_B DFLE
            WHERE  1=1
            AND    UPPER(DFLE.CONTEXT_CODE) ='GENERAL')
   , LEGAL_ENTITY AS
     (
              SELECT
                       xep.NAME
                     , xjv.registration_code_le registration_code
                     , xr.registration_number
                     , hl.address1
                     , hl.address2
                     , hl.address3
                     , hl.address4
                     , hl.city
                     , hl.postal_code
                     , hl.state
                     , hl.province
                     , hl.country
                     , hl.county
                     , ftv.territory_short_name
                     , xep.legal_entity_id
              FROM     xle_registrations xr
                     , xle_jurisdictions_vl xjv
                     , hz_locations hl
                     , fnd_territories_vl ftv
                     , xle_entity_profiles xep
              WHERE    1 = 1
              AND      xr.source_table = 'XLE_ENTITY_PROFILES'
              AND      xr.source_id = xep.legal_entity_id
              AND      xjv.jurisdiction_id = xr.jurisdiction_id
              AND      hl.location_id = xr.location_id
              AND      ftv.territory_code = hl.country
              AND      SYSDATE BETWEEN NVL (xr.effective_from, SYSDATE - 1) AND NVL (xr.effective_to, SYSDATE + 1)
              ORDER BY xep.NAME)
			  , Line_Status AS
     (
            select
                   STATUS_CODE
                 , DISPLAY_NAME
            from   DOO_STATUSES_VL
            where  ORCHESTRATION_APPLICATION_ID = 10008)
SELECT
         -- FLV.MEANING AS ORDER_TYPE
         DHA.ORDER_NUMBER AS ORDER_NUMBER
       , DLA.DISPLAY_LINE_NUMBER AS LINE_NUMBER
       , LE.REGISTRATION_NUMBER AS US_TAX_ID#
         -- , dha.SOURCE_DOCUMENT_TYPE_CODE
       , DHA.CUSTOMER_PO_NUMBER AS PO_NUMBER
       , DHA.ORDERED_DATE AS ORDERED_DATE
       , ESIV.ITEM_NUMBER AS ITEM_NUMBER
       , ESIV.DESCRIPTION AS ITEM_DESCRIPTION
       , DFLA.SCHEDULE_SHIP_DATE AS SHIP_DATE
       , DFLA.ORDERED_QTY AS QTY
       , DFLA.ORDERED_UOM AS UOM
       , DFLA.UNIT_SELLING_PRICE AS UNIT_PRICE
       , DFLA.EXTENDED_AMOUNT AS EXTENDED_PRICE
       , DHA.TRANSACTIONAL_CURRENCY_CODE CURRENCY
       , houft.Bu_name BUSINESS_UNIT
       , REPLACE(LE.address1,CHR(10),' ')
         ||' , '
         ||LE.city
         ||' , '
         ||LE.state
         ||' , '
         ||LE.POSTAL_CODE as SHIP_FROM_ADDRESS
		 , LS.DISPLAY_NAME as Line_Status
FROM     DOO_HEADERS_ALL DHA
       , DOO_LINES_ALL DLA
       , DOO_FULFILL_LINES_ALL DFLA
       , FUN_ALL_BUSINESS_UNITS_V HOUFT
       , EGP_SYSTEM_ITEMS_V ESIV
       , LEGAL_ENTITY LE
	   , Line_Status LS
WHERE    1 =1
AND      dha.ORG_ID = HOUFT.BU_ID
AND      HOUFT.legal_entity_id =LE.legal_entity_id(+)
AND      DHA.SUBMITTED_FLAG = 'Y'
AND      DHA.HEADER_ID =DLA.HEADER_ID
AND      DLA.LINE_ID =DFLA.LINE_ID
AND      dha.SOURCE_DOCUMENT_TYPE_CODE IS NULL
AND      DLA.INVENTORY_ITEM_ID = ESIV.INVENTORY_ITEM_ID
AND      DLA.INVENTORY_ORGANIZATION_ID = ESIV.ORGANIZATION_ID
AND             ls.status_code     = dfla.status_code
-- Parameters--
AND (
    DHA.ORDER_NUMBER IN (:P_ORDER )
    OR COALESCE(:P_ORDER, NULL) IS NULL )
AND (
    dha.ORG_ID IN (:P_BUSINESS_UNIT)
    OR COALESCE (:P_BUSINESS_UNIT,NULL) IS NULL )
	AND (
    ls.DISPLAY_NAME IN (:P_LINE_STATUS)
    OR COALESCE (:P_LINE_STATUS,NULL) IS NULL )
AND (
    (
      TRUNC(DHA.ORDERED_DATE) ) BETWEEN NVL(:P_ORDER_DATE_FROM, TRUNC(DHA.ORDERED_DATE)) AND NVL(:P_ORDER_DATE_TO, TRUNC(DHA.ORDERED_DATE)) )
ORDER BY DHA.ORDER_NUMBER
       , DLA.DISPLAY_LINE_NUMBER