-- ============================================================
-- REPORT  : Sales Orders Shipments (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, DOO_ORDER_CHARGE_COMPONENTS, DOO_ORDER_CHARGES, EGP_SYSTEM_ITEMS_V, FND_LOOKUP_VALUES_VL, FND_TERRITORIES_VL, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, HZ_RELATIONSHIPS, MSC_XREF_MAPPING, RA_TERMS, XLE_ENTITY_PROFILES, XLE_JURISDICTIONS_VL, XLE_REGISTRATIONS
-- PARAMS  : :P_ORDER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 457.sql (last saved 2026-11-25)
-- FAMILY  : F061 (variant)
-- TAGS    : sales-orders, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* CASE
-- If this is a split line (has a parent)
WHEN DOOL.SPLIT_FROM_LINE_ID IS NOT NULL THEN
TO_CHAR(DOOL.SPLIT_FROM_LINE_NUMBER) || '.' ||
TO_CHAR(ROW_NUMBER() OVER (
PARTITION BY DOOL.HEADER_ID, DOOL.SPLIT_FROM_LINE_ID
ORDER BY DOOL.LINE_ID
))
-- If this is a regular line (no parent)
ELSE
TO_CHAR(DOOL.LINE_NUMBER)
END AS DISPLAY_LINE_NUMBER */
/*
*===========================================================================================================*
|                   			VM Sales Order Report Data Model(DOT006)                        	 		|
|-----------------------------------------------------------------------------------------------------------|
|                           		MODIFICATION LOG                                         		 		|
|-----------------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 		|
|---------------------  |------------------ |---------------------------------------------------------------|
| 27 Oct 2025    		| Uday Bhasker      | Initial Development as per FDD	 				 			|
| 14 Nov 2025    		| Uday Bhasker      | This is only created t get triggered from UI	 	 			|
*===========================================================================================================*
*/
SELECT
       *
FROM   (
       --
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
       --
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
       --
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
       --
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
       --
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
       --
     , FULFILL_LINE_DFF AS
       (
              SELECT
                     DFLE.ATTRIBUTE_CHAR1 GL_Case_Number
                   , DFLE.ATTRIBUTE_CHAR2 GL_Comments
                   , DFLE.ATTRIBUTE_CHAR3 GL_Additional_details
                   , DFLE.ATTRIBUTE_CHAR4 GL_Warranty_Expirtation_date
                   , DFLE.ATTRIBUTE_CHAR5 GL_PROJECT
                   , DFLE.ATTRIBUTE_CHAR6 GL_SERIAL
                   , DFLE.ATTRIBUTE_CHAR8 GL_Lot_Number
                   , DFLE.ATTRIBUTE_CHAR9 GL_Product_Line
                   , DFLE.FULFILL_LINE_ID
              FROM   DOO_FULFILL_LINES_EFF_B DFLE
              WHERE  1=1
              AND    UPPER(DFLE.CONTEXT_CODE) ='GENERIC LINE1 ATTRIBUTES')
       --
     , SUB_FULFILL_LINE_DFF AS
       (
              SELECT
                     DFLE.ATTRIBUTE_CHAR1 SUBS_SERIAL_NUMBER
                   , DFLE.ATTRIBUTE_CHAR2 SUB_LOT_NUMBER
                   , DFLE.ATTRIBUTE_CHAR3 GL_Additional_details
                   , DFLE.ATTRIBUTE_CHAR4 GL_Warranty_Expirtation_date
                   , DFLE.ATTRIBUTE_CHAR5 Line_level_comments
                   , DFLE.ATTRIBUTE_CHAR6 GL_SERIAL
                   , DFLE.ATTRIBUTE_CHAR8 GL_Lot_Number
                   , DFLE.ATTRIBUTE_CHAR9 GL_Product_Line
                   , DFLE.FULFILL_LINE_ID
              FROM   DOO_FULFILL_LINES_EFF_B DFLE
              WHERE  1=1
              AND    UPPER(DFLE.CONTEXT_CODE) ='GENERAL')
       --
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
                         -- AND xep.legal_entity_id = :legal_entity_id
                AND      xr.source_table = 'XLE_ENTITY_PROFILES'
                AND      xr.source_id = xep.legal_entity_id
                AND      xjv.jurisdiction_id = xr.jurisdiction_id
                AND      hl.location_id = xr.location_id
                AND      ftv.territory_code = hl.country
                AND      SYSDATE BETWEEN NVL (xr.effective_from, SYSDATE - 1) AND NVL (xr.effective_to, SYSDATE + 1)
                ORDER BY xep.NAME)
       ---
     , Price_charge_components_List AS
       (
              select
                     docc.HEADER_CURRENCY_UNIT_PRICE
                   , docc.HEADER_CURRENCY_EXT_AMOUNT
                   , doc.parent_entity_id--300000045798226
              from   doo_order_Charges doc
                   , doo_order_charge_components docc
              where  1 =1
              and    docc.order_charge_id = doc.order_charge_id
              and    docc.PRICE_ELEMENT_CODE = 'QP_LIST_PRICE'
              AND    docc.PRICE_ELEMENT_USAGE_CODE = 'LIST_PRICE'
              AND    doc.CHARGE_DEFINITION_CODE IN ('QP_SALE_PRICE'
                                                  , 'QP_RECURRING_SALE_PRICE')
AND DOC.PRIMARY_FLAG='Y'												  )--
     , Price_charge_components AS
       (
              select
                     docc.HEADER_CURRENCY_UNIT_PRICE
                   , docc.HEADER_CURRENCY_EXT_AMOUNT
                   , doc.parent_entity_id
              from   doo_order_Charges doc
                   , doo_order_charge_components docc
              where  1 =1
              and    docc.order_charge_id = doc.order_charge_id
			  AND DOC.PRIMARY_FLAG='Y'	
              and    docc.PRICE_ELEMENT_CODE = 'QP_NET_PRICE'
              AND    docc.PRICE_ELEMENT_USAGE_CODE = 'NET_PRICE'
              AND    doc.CHARGE_DEFINITION_CODE IN ('QP_SALE_PRICE'
                                                  , 'QP_RECURRING_SALE_PRICE') )--
     , Price_charge_components_Dist AS
       (
              select
                     docc.HEADER_CURRENCY_UNIT_PRICE
                   , docc.HEADER_CURRENCY_EXT_AMOUNT
                   , doc.parent_entity_id
              from   doo_order_Charges doc
                   , doo_order_charge_components docc
              where  1 =1
              and    docc.order_charge_id = doc.order_charge_id
              and    docc.PRICE_ELEMENT_CODE = 'QP_CUSTOM_ADJUSTMENT'
			  AND DOC.PRIMARY_FLAG='Y'	
              AND    docc.PRICE_ELEMENT_USAGE_CODE = 'PRICE_ADJUSTMENT'
              AND    doc.CHARGE_DEFINITION_CODE IN ('QP_SALE_PRICE'
                                                  , 'QP_RECURRING_SALE_PRICE') )
       --
     , SHIP_FREIGHT AS
       (
              select
                     docc.HEADER_CURRENCY_UNIT_PRICE
                   , docc.HEADER_CURRENCY_EXT_AMOUNT
                   , doc.parent_entity_id
              from   doo_order_Charges doc
                   , doo_order_charge_components docc
              where  1 =1
              and    docc.order_charge_id = doc.order_charge_id
              and    docc.PRICE_ELEMENT_CODE = 'QP_NET_PRICE'
			  AND DOC.PRIMARY_FLAG='Y'	
              AND    docc.PRICE_ELEMENT_USAGE_CODE = 'NET_PRICE'
              AND    doc.CHARGE_DEFINITION_CODE ='QP_SHIP_FREIGHT')--
     , SHIP_DUTY AS
       (
              select
                     docc.HEADER_CURRENCY_UNIT_PRICE
                   , docc.HEADER_CURRENCY_EXT_AMOUNT
                   , doc.parent_entity_id
              from   doo_order_Charges doc
                   , doo_order_charge_components docc
              where  1 =1
              and    docc.order_charge_id = doc.order_charge_id
              and    docc.PRICE_ELEMENT_CODE = 'QP_NET_PRICE'
			  AND DOC.PRIMARY_FLAG='Y'	
              AND    docc.PRICE_ELEMENT_USAGE_CODE = 'NET_PRICE'
              AND    doc.CHARGE_DEFINITION_CODE ='QP_SHIP_DUTY')
SELECT
         FLV.MEANING AS ORDER_TYPE
       , DHA.ORDER_NUMBER AS ORDER_NUMBER
       , DLA.DISPLAY_LINE_NUMBER AS LINE_NUMBER
         -- Count how many fulfillment lines exist for this source line
       , COUNT(*) OVER
                       (
                         PARTITION BY DFLA.HEADER_ID
                         , DFLA.SOURCE_LINE_NUMBER
                       )
         AS FULFILL_LINE_COUNT
       ,
         -- DISPLAY LINE NUMBER LOGIC
         CASE
           -- If this source line has only 1 fulfillment line (not split)
         WHEN
           COUNT(*) OVER
                         (
                           PARTITION BY DFLA.HEADER_ID
                           , DLA.DISPLAY_LINE_NUMBER
                         )
           = 1
         THEN
           TO_CHAR(DLA.DISPLAY_LINE_NUMBER)
           -- If this source line has multiple fulfillment lines (split)
         ELSE
           TO_CHAR(DLA.DISPLAY_LINE_NUMBER)
           ||'.'
           ||TO_CHAR(DFLA.FULFILL_LINE_NUMBER)
         END AS DISPLAY_LINE_NUMBER
       , dfla.SHIPPING_INSTRUCTIONS AS SHIP_ADVICE
       ,
         CASE
         WHEN
           Upper(ESIV.ITEM_NUMBER) LIKE '%FREIGHT%'
         then
           'FREIGHT'
         ELSE
           ESIV.ITEM_NUMBER
         END AS ITEM_NUMBER
       , ESIV.DESCRIPTION AS ITEM_DESCRIPTION
       , FLD.SUBS_SERIAL_NUMBER AS SERIAL_NUMBER
       , FLD.SUB_LOT_NUMBER AS LOT#
         -- , FLD.Line_level_comments AS Line_level_comments
       , REPLACE(DFLA.packing_instructions,'<br>',CHR(10)) AS Line_level_comments
       , DFLA.SCHEDULE_SHIP_DATE AS SHIP_DATE
       , DFLA.ORDERED_QTY AS QTY
       , DFLA.ORDERED_UOM AS UOM
         -- , Case when SUBSCRIPTION_INTERFACED_FLAG='N' then DFLA.UNIT_SELLING_PRICE else 0.00 END  AS UNIT_PRICE
         -- , DFLA.UNIT_SELLING_PRICE AS UNIT_PRICE
       , NVL(PCCL.HEADER_CURRENCY_UNIT_PRICE, DFLA.UNIT_SELLING_PRICE) AS LIST_PRICE
       , NVL(PCC.HEADER_CURRENCY_UNIT_PRICE, DFLA.UNIT_SELLING_PRICE) AS NET_PRICE
       ,
         CASE
         WHEN
           DLA.ITEM_SUB_TYPE_CODE = 'INCLUDED'
         THEN
           0
         ELSE
           NVL(PCC.HEADER_CURRENCY_EXT_AMOUNT, DFLA.EXTENDED_AMOUNT)
         END AS EXTENDED_PRICE
         /*  , nvl(
         Case
         when
         nvl(SUBSCRIPTION_INTERFACED_FLAG,'N')='N'
         then
         -- DFLA.EXTENDED_AMOUNT
         NVL(PCC.HEADER_CURRENCY_EXT_AMOUNT, DFLA.EXTENDED_AMOUNT)
         else
         (
         select
         OP.PRODUCT_NET_PRICE
         from   OSS_PRODUCTS OP
         where  OP.ORDER_FULFILL_LINE_ID= DFLA.FULFILL_LINE_ID)
         END,0) AS EXTENDED_PRICE */
       , LISTAGG(DISTINCT RT.NAME,',')OVER
                                           (
                                             PARTITION BY DHA.ORDER_NUMBER
                                           )
         AS PAYMENT_TERMS
       , RL.MEANING AS FREIGHT_TERMS
       , DFLA.FULFILL_LINE_ID
       , (
                Select
                       -- PartyPEO.party_name
                       -- ||' '
                       -- ||ModeOfTransportPEO.MEANING
                       -- ||' '
                       -- ||
                       ServiceLevelPEO.MEANING
                from   msc_xref_mapping mxm_LOS
                     , msc_xref_mapping mxm_MOT
                     , RCS_LOOKUPS ServiceLevelPEO
                     , RCS_LOOKUPS ModeOfTransportPEO
                     , msc_xref_mapping mxm_CAR
                     , HZ_PARTIES PartyPEO
                where  (
                         dfla.SHIP_CLASS_OF_SERVICE = mxm_LOS.target_value
                         AND mxm_LOS.entity_name = 'WSH_SERVICE_LEVELS')
                AND    (
                         dfla.SHIP_MODE_OF_TRANSPORT = mxm_MOT.target_value
                         AND mxm_MOT.entity_name = 'WSH_MODE_OF_TRANSPORT' )
                AND    (
                         ModeOfTransportPEO.LOOKUP_CODE = MXM_MOT.SOURCE_VALUE
                         AND ModeOfTransportPEO.LOOKUP_TYPE = 'WSH_MODE_OF_TRANSPORT' )
                AND    (
                         ServiceLevelPEO.LOOKUP_CODE = MXM_LOS.SOURCE_VALUE
                         AND ServiceLevelPEO.LOOKUP_TYPE = 'WSH_SERVICE_LEVELS' )
                AND    (
                         TO_CHAR(dfla.CARRIER_ID) = mxm_CAR.target_value
                         AND mxm_CAR.entity_name = 'CARRIERS' )
                AND    PartyPEO.party_id = mxm_CAR.source_value ) AS SHIP_METHOD
         -- , NVL(SF.HEADER_CURRENCY_EXT_AMOUNT, 0) AS FREIGHT_AMT
       , NVL(SD.HEADER_CURRENCY_EXT_AMOUNT, 0) AS Duty_AMT
       , NVL(PCCD.HEADER_CURRENCY_UNIT_PRICE,0) AS Dist_Price
       , DLA.ITEM_SUB_TYPE_CODE
FROM     DOO_HEADERS_ALL DHA
       , DOO_LINES_ALL DLA
       , DOO_FULFILL_LINES_ALL DFLA
       , FND_LOOKUP_VALUES_VL FLV
       , EGP_SYSTEM_ITEMS_V ESIV
       , SUB_FULFILL_LINE_DFF FLD
       , RA_TERMS RT
         -- , MSC_XREF_MAPPING MXM
       , RCS_LOOKUPS RL
       , Price_charge_components PCC
       , Price_charge_components_List PCCL
       , Price_charge_components_Dist PCCD
       , SHIP_FREIGHT SF
       , SHIP_DUTY SD
WHERE    1 =1
AND      DHA.SUBMITTED_FLAG = 'Y'
AND      DHA.HEADER_ID =DLA.HEADER_ID
AND      DLA.LINE_ID =DFLA.LINE_ID
AND      DHA.ORDER_TYPE_CODE =FLV.LOOKUP_CODE(+)
AND      FLV.LOOKUP_TYPE(+) ='ORA_DOO_ORDER_TYPES'
AND      DLA.INVENTORY_ITEM_ID = ESIV.INVENTORY_ITEM_ID
AND      DLA.INVENTORY_ORGANIZATION_ID = ESIV.ORGANIZATION_ID
AND      DFLA.FULFILL_LINE_ID = FLD.FULFILL_LINE_ID(+)
AND      DFLA.FULFILL_LINE_ID = PCC.parent_entity_id(+)
AND      DFLA.FULFILL_LINE_ID = PCCL.parent_entity_id(+)
AND      DFLA.FULFILL_LINE_ID = PCCD.parent_entity_id(+)
AND      DFLA.FULFILL_LINE_ID = SF.parent_entity_id(+)
AND      DFLA.FULFILL_LINE_ID = SD.parent_entity_id(+)
         -- AND      DLA.ITEM_SUB_TYPE_CODE NOT IN ('INCLUDED')
AND      (
           DOO_CROSS_REFERENCE.GETFULFILLMENTVALUE('TERM_ID', 'PAYMENT_TERMS', DFLA.PAYMENT_TERM_ID))=RT.TERM_ID(+)
         -- AND DHA.FREIGHT_TERMS_CODE= MXM.TARGET_VALUE(+)
         -- AND MXM.Entity_Name(+) = 'WSH_FREIGHT_CHARGE_TERMS'
         -- AND (
         -- RL.LOOKUP_CODE(+) = MXM.SOURCE_VALUE
         -- AND RL.LOOKUP_TYPE(+) = 'WSH_FREIGHT_CHARGE_TERMS' )
AND      (
           DOO_CROSS_REFERENCE.GETFULFILLMENTVALUE('LOOKUP_CODE', 'FOB', dfla.FOB_POINT_CODE ))= RL.LOOKUP_CODE(+)
AND      RL.LOOKUP_TYPE(+)='FOB'
AND      UPPER(FLV.MEANING) NOT LIKE '%RETURN%'
AND DLA.ITEM_SUB_TYPE_CODE!='INCLUDED'
AND      (
           DHA.ORDER_NUMBER IN (:P_ORDER )
           OR COALESCE(:P_ORDER, NULL) IS NULL )
ORDER BY DHA.ORDER_NUMBER
        ) WHERE ITEM_NUMBER!='FREIGHT'
		AND FULFILL_LINE_COUNT>1