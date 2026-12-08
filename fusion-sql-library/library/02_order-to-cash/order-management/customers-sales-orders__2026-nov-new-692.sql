-- ============================================================
-- REPORT  : Customers Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_DOCUMENT_REFERENCES, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_ORDER_ADDRESSES, FND_FLEX_VALUE_SETS, FND_FLEX_VALUES_VL, FND_LOOKUP_VALUES_VL, FND_TERRITORIES_VL, FUN_ALL_BUSINESS_UNITS_V, HZ_CONTACT_POINTS, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, HZ_RELATIONSHIPS, XLE_ENTITY_PROFILES, XLE_JURISDICTIONS_VL, XLE_REGISTRATIONS
-- PARAMS  : :P_BUSINESS_UNIT, :P_CUST_NAME, :P_ORDER, :P_ORDER_DATE_FROM, :P_ORDER_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 692.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===========================================================================================================*
|                   			VM RMA Report Data Model(DOT002)                        	 		|
|-----------------------------------------------------------------------------------------------------------|
|                           		MODIFICATION LOG                                         		 		|
|-----------------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 		|
|---------------------  |------------------ |---------------------------------------------------------------|
| 03 Nov 2025    		| Uday Bhasker      | Initial Development as per FDD	-- Headers		 			|
*===========================================================================================================*
*/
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
                 , HP_SHIP.jgzz_fiscal_code REP_REGISTRATION_NUMBER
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
                 , HP_CONTACT_BILL.PERSON_FIRST_NAME
                 , HP_CONTACT_BILL.EMAIL_ADDRESS
                 , HP_CONTACT_BILL.PRIMARY_PHONE_AREA_CODE
                   ||' '
                   ||HP_CONTACT_BILL.PRIMARY_PHONE_NUMBER
                   ||' '
                   ||HP_CONTACT_BILL.PRIMARY_PHONE_EXTENSION PRIMARY_PHONE_NUMBER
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
                 , HP_CONTACT_BILL.PERSON_FIRST_NAME
                 , HP_CONTACT_BILL.EMAIL_ADDRESS
                 , HP_CONTACT_BILL.PRIMARY_PHONE_AREA_CODE
                   ||' '
                   ||HP_CONTACT_BILL.PRIMARY_PHONE_NUMBER
                   ||' '
                   ||HP_CONTACT_BILL.PRIMARY_PHONE_EXTENSION PRIMARY_PHONE_NUMBER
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
   , DFF_Location_Address AS
     (
            select
                   LOOKUP_CODE AS Location
                 , MEANING AS Address
                 , regexp_substr(description, '[^,]+', 1, 1)
                   ||','
                   ||CHR(13)
                   ||regexp_substr(description, '[^,]+', 1, 2)
                   ||','
                   ||CHR(13)
                   ||regexp_substr(description, '[^,]+', 1, 3)
                   ||','
                   ||regexp_substr(description, '[^,]+', 1, 4)
                   ||','
                   ||CHR(13)
                   ||regexp_substr(description, '[^,]+', 1, 5) Formatted_Address
            from   FND_LOOKUP_VALUES_VL
            WHERE  1 =1
            AND    LOOKUP_TYPE ='XX_RETURN_LOCATION'
            AND    ENABLED_FLAG='Y'
            AND    SYSDATE BETWEEN NVL(START_DATE_ACTIVE, SYSDATE) AND NVL(END_DATE_ACTIVE, SYSDATE) )
   , RMA_TYPE_VALUE AS
     (
            SELECT
                   FFVV.flex_value AS value_Code
                 , FFVV.description AS description
            FROM   fnd_flex_value_sets fvs
                 , FND_FLEX_VALUES_VL FFVV
            WHERE  fvs.flex_value_set_name = 'XX_RMA_TYPE1' -- your value set code
            AND    fvs.flex_value_set_id = FFVV.flex_value_set_id)
   , RMA_Header_DFF AS
     (
            SELECT
                   DHE.ATTRIBUTE_CHAR1 RMA_Reference
                 , RTY.description RMA_TYPE
                 , DHE.ATTRIBUTE_CHAR3 Case_Number
                 , DHE.ATTRIBUTE_CHAR4 HELPDESK_NUMBER
                 , DHE.ATTRIBUTE_CHAR5 End_user
                 , DHE.ATTRIBUTE_CHAR6 RMA_REQUESTED_BY
                 , DHE.ATTRIBUTE_CHAR7 T2_CONTACT
                 , DFFLA.Formatted_Address Return_to_Location
                 , DHE.ATTRIBUTE_CHAR9 RMA_Sales_Person
                 , DHE.ATTRIBUTE_CHAR10 RMA_Original_No
                 , DHE.ATTRIBUTE_CHAR11 RMA_External_Doc
                 , DHE.HEADER_ID
            FROM   DOO_HEADERS_EFF_B DHE
                 , RMA_TYPE_VALUE RTY
                 , DFF_Location_Address DFFLA
            WHERE  1=1
            AND    UPPER(DHE.CONTEXT_CODE) ='RMA INFO'
            AND    DHE.ATTRIBUTE_CHAR2 = RTY.value_Code(+)
            AND    DFFLA.Location(+)=DHE.ATTRIBUTE_CHAR8 )
   , RMA_FULFILL_LINE_DFF AS
     (
            SELECT
                   DFLE.ATTRIBUTE_CHAR1 RMA_Serial_Number
                 , DFLE.ATTRIBUTE_CHAR2 RMA_Lot_Number
                 , DFLE.ATTRIBUTE_CHAR3 RMA_Comments
                 , DFLE.ATTRIBUTE_DATE1 RMA_Warranty_Expiry_Date
                 , DFLE.FULFILL_LINE_ID
            FROM   DOO_FULFILL_LINES_EFF_B DFLE
            WHERE  1=1
            AND    UPPER(DFLE.CONTEXT_CODE) ='RMA LINE INFO')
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
   , Original_Ref_Order AS
     (
            SELECT
                   dcr.HEADER_ID
                 , dcr.LINE_ID
                 , dcr.FULFILL_LINE_ID
                 , dcr.DOC_USER_KEY
            FROM   DOO_DOCUMENT_REFERENCES dcr
            WHERE  dcr.DOC_REF_TYPE = 'ORIGINAL_SALES_ORDER' )
   , SHIP_TO_SITE_CONT AS
     (
            SELECT
                   *
            FROM   (
                          SELECT
                                 ORDERADDRESSBILLTO.HEADER_ID
                               , ContactPersonParty.PERSON_FIRST_NAME
                               , ContactPersonParty.PERSON_LAST_NAME
                                 -- , ContactPoint.CONTACT_POINT_TYPE
                               , DECODE(ContactPoint_EM.CONTACT_POINT_TYPE
                                      , 'EMAIL' , ContactPoint_EM.EMAIL_ADDRESS
                                      , NULL) AS EMAIL_POINT_VALUE
                               , DECODE(ContactPoint.CONTACT_POINT_TYPE
                                      , 'PHONE' , ContactPoint.RAW_PHONE_NUMBER
                                      , NULL) AS Phone_POINT_VALUE
                               , CustomerAccountContact.CUST_ACCT_SITE_ID
                               , HCSU.PRIMARY_FLAG HCSU_PRIMARY_FLAG
                               , HCA.ACCOUNT_NUMBER
                               , HCA.CUST_ACCOUNT_ID
                               , ContactPersonParty.PARTY_ID
                               , HPS_SHIP.PARTY_SITE_ID
                               , ContactPoint.PRIMARY_FLAG Con_PRIMARY_FLAG
                               , CustomerAccountContact.PRIMARY_FLAG Cust_PRIMARY_FLAG
                               , ROW_NUMBER () Over
                                                    (
                                                      PARTITION BY ORDERADDRESSBILLTO.HEADER_ID
                                                      order by ContactPersonParty.PERSON_FIRST_NAME
                                                    )
                                 Rownumber
                          FROM   HZ_CUST_ACCOUNT_ROLES CustomerAccountContact
                               , HZ_PARTIES ContactPersonParty
                               , HZ_CONTACT_POINTS ContactPoint
                               , HZ_CONTACT_POINTS ContactPoint_EM
                               , HZ_CUST_SITE_USES_ALL HCSU
                               , HZ_CUST_ACCT_SITES_ALL HCAS
                               , HZ_CUST_ACCOUNTS HCA
                               , HZ_PARTY_SITES HPS_SHIP
                               , DOO_ORDER_ADDRESSES ORDERADDRESSBILLTO
                          WHERE  CustomerAccountContact.CONTACT_PERSON_ID = ContactPersonParty.PARTY_ID
                          AND    CustomerAccountContact.STATUS = 'A'
                          AND    ContactPoint.OWNER_TABLE_NAME = 'HZ_PARTIES'
                          AND    ContactPoint.RELATIONSHIP_ID IS NOT NULL
                          AND    CustomerAccountContact.RELATIONSHIP_ID = ContactPoint.RELATIONSHIP_ID( +)
                          AND    CustomerAccountContact.CONTACT_PERSON_ID = ContactPoint.OWNER_TABLE_ID( +)
                          AND    ContactPoint_EM.OWNER_TABLE_NAME (+)= 'HZ_PARTIES'
                          AND    CustomerAccountContact.RELATIONSHIP_ID = ContactPoint_EM.RELATIONSHIP_ID( +)
                          AND    CustomerAccountContact.CONTACT_PERSON_ID = ContactPoint_EM.OWNER_TABLE_ID( +)
                          AND    HCAS.CUST_ACCT_SITE_ID = CustomerAccountContact.CUST_ACCT_SITE_ID(+)
                          AND    HCAS.CUST_ACCT_SITE_ID = HCSU.CUST_ACCT_SITE_ID
                          AND    HCAS.CUST_ACCOUNT_ID = HCA.CUST_ACCOUNT_ID
                          AND    HCAS.PARTY_SITE_ID = HPS_SHIP.PARTY_SITE_ID
                          AND    ORDERADDRESSBILLTO.PARTY_SITE_ID = HPS_SHIP.PARTY_SITE_ID
                          AND    ORDERADDRESSBILLTO.ADDRESS_USE_TYPE = 'SHIP_TO'
                          AND    NVL(HCSU.STATUS,'A') ='A'
                          AND    NVL(HCA.STATUS,'A') ='A'
                          and    HCSU.SITE_USE_CODE ='SHIP_TO'
                          and    ContactPoint.CONTACT_POINT_TYPE(+)='PHONE'
                          and    ContactPoint_EM.CONTACT_POINT_TYPE(+)='EMAIL'
                          AND    (
                                   ContactPersonParty.PERSON_FIRST_NAME NOT LIKE '%_INV%'
                                   AND ContactPersonParty.PERSON_FIRST_NAME NOT LIKE '%_DUNN%')
                          AND    ContactPoint.PRIMARY_FLAG ='Y'
                          -- AND    HCSU.PRIMARY_FLAG ='Y'
                          -- AND    CustomerAccountContact.PRIMARY_FLAG ='Y'
                          -- AND    ORDERADDRESSBILLTO.HEADER_ID=300000054369885
                          -- and    HCA.ACCOUNT_NUMBER                    ='T2ZZ014386'
                   )
            WHERE  Rownumber=1 )
   , BILL_TO_SITE_CONT AS
     (
            SELECT
                   *
            FROM   (
                          SELECT
                                 ORDERADDRESSBILLTO.HEADER_ID
                               , ContactPersonParty.PERSON_FIRST_NAME
                               , ContactPersonParty.PERSON_LAST_NAME
                               , DECODE(ContactPoint_EM.CONTACT_POINT_TYPE
                                      , 'EMAIL' , ContactPoint_EM.EMAIL_ADDRESS
                                      , NULL) AS EMAIL_POINT_VALUE
                               , DECODE(ContactPoint.CONTACT_POINT_TYPE
                                      , 'PHONE' , ContactPoint.RAW_PHONE_NUMBER
                                      , NULL) AS Phone_POINT_VALUE
                               , HCA.ACCOUNT_NUMBER
                               , HCA.CUST_ACCOUNT_ID
                               , ROW_NUMBER () Over
                                                    (
                                                      PARTITION BY ORDERADDRESSBILLTO.HEADER_ID
                                                      order by ContactPersonParty.PERSON_FIRST_NAME
                                                    )
                                 Rownumber
                          FROM   HZ_CUST_ACCOUNT_ROLES CustomerAccountContact
                               , HZ_PARTIES ContactPersonParty
                               , HZ_CONTACT_POINTS ContactPoint
                               , HZ_CONTACT_POINTS ContactPoint_EM
                               , HZ_CUST_SITE_USES_ALL HCSU
                               , HZ_CUST_ACCT_SITES_ALL HCAS
                               , HZ_CUST_ACCOUNTS HCA
                               , DOO_ORDER_ADDRESSES ORDERADDRESSBILLTO
                          WHERE  CustomerAccountContact.CONTACT_PERSON_ID = ContactPersonParty.PARTY_ID
                          AND    CustomerAccountContact.STATUS = 'A'
                          AND    ContactPoint.OWNER_TABLE_NAME = 'HZ_PARTIES'
                          AND    CustomerAccountContact.RELATIONSHIP_ID = ContactPoint.RELATIONSHIP_ID( +)
                          AND    CustomerAccountContact.CONTACT_PERSON_ID = ContactPoint.OWNER_TABLE_ID( +)
                          AND    ContactPoint_EM.OWNER_TABLE_NAME (+)= 'HZ_PARTIES'
                          AND    CustomerAccountContact.RELATIONSHIP_ID = ContactPoint_EM.RELATIONSHIP_ID( +)
                          AND    CustomerAccountContact.CONTACT_PERSON_ID = ContactPoint_EM.OWNER_TABLE_ID( +)
                          AND    HCAS.CUST_ACCT_SITE_ID = CustomerAccountContact.CUST_ACCT_SITE_ID(+)
                          AND    HCAS.CUST_ACCT_SITE_ID = HCSU.CUST_ACCT_SITE_ID
                          AND    HCAS.CUST_ACCOUNT_ID = HCA.CUST_ACCOUNT_ID
                          AND    ORDERADDRESSBILLTO.CUST_ACCT_SITE_USE_ID = HCSU.SITE_USE_ID (+)
                          AND    ORDERADDRESSBILLTO.CUST_ACCT_ID = HCA.CUST_ACCOUNT_ID
                          AND    ORDERADDRESSBILLTO.ADDRESS_USE_TYPE = 'BILL_TO'
                          AND    NVL(HCSU.STATUS,'A') ='A'
                          AND    NVL(HCA.STATUS,'A') ='A'
                          and    HCSU.SITE_USE_CODE ='BILL_TO'
                          and    ContactPoint.CONTACT_POINT_TYPE(+) ='PHONE'
                          and    ContactPoint_EM.CONTACT_POINT_TYPE(+)='EMAIL'
                          AND    ContactPoint.PRIMARY_FLAG (+) ='Y'
                          AND    ContactPoint_EM.PRIMARY_FLAG (+) ='Y'
                          AND    (
                                   ContactPersonParty.PERSON_FIRST_NAME NOT LIKE '%_INV%'
                                   AND ContactPersonParty.PERSON_FIRST_NAME NOT LIKE '%_DUNN%')
                          AND    ContactPoint.PRIMARY_FLAG ='Y'
                          -- AND    HCSU.PRIMARY_FLAG ='Y'
                          -- AND    CustomerAccountContact.PRIMARY_FLAG ='Y'
                          -- AND    ORDERADDRESSBILLTO.HEADER_ID=300000054369885
                          -- and    HCA.ACCOUNT_NUMBER                    ='T2ZZ014386'
                   )
            WHERE  Rownumber=1)
   , SHIPTOCONT AS
     (
            SELECT
                   OrderAddressShipTo.ADDRESS_ID
                 , OrderAddressShipTo.CONTACT_ID
                 , OrderAddressShipTo.HEADER_ID
                 , RelationshipPEO.DIRECTIONAL_FLAG AS RELN_DIRECTIONAL_FLAG
                 , RelationshipPEO.RELATIONSHIP_ID
                 , RelationshipPEO.RELATIONSHIP_REC_ID
                 , SubjectPartyPEO.PARTY_ID AS SP_SUBJECT_PARTY_ID
                 , SubjectPartyPEO.PARTY_NAME 			AS SP_SUBJECT_PARTY_NAME
                 , SubjectPartyPEO.PRIMARY_PHONE_NUMBER AS SP_PRIMARY_PHONE_NUMBER
            FROM   DOO_ORDER_ADDRESSES OrderAddressShipTo
                 , HZ_RELATIONSHIPS RelationshipPEO
                 , HZ_PARTIES SubjectPartyPEO
            WHERE  OrderAddressShipTo.ADDRESS_USE_TYPE='SHIP_TO'
            AND    RelationshipPEO.DIRECTIONAL_FLAG='F'
            AND    RelationshipPEO.SUBJECT_ID=SubjectPartyPEO.PARTY_ID
			AND OrderAddressShipTo.CONTACT_ID      =RelationshipPEO.RELATIONSHIP_ID)
SELECT
         LE.NAME AS LE_Name
       , LE.address1
         ||','
         ||CHR(13)
         ||LE.city
         ||','
         ||NVL(LE.state,LE.province)
         ||','
         ||LE.POSTAL_CODE
         ||','
         ||CHR(13)
         ||LE.territory_short_name as SHIP_FROM_ADDRESS
       , LE.registration_number AS US_TAX_ID#
       , HOUFT.BU_NAME BUSINESS_UNIT
       , DHA.ORDER_NUMBER AS ORDER_NUMBER
       , DHA.ORDERED_DATE AS ORDERED_DATE
       , DHA.CUSTOMER_PO_NUMBER AS PO_NUMBER
       , DHA.TRANSACTIONAL_CURRENCY_CODE CURRENCY
       , DHA.request_ship_date AS REQ_ship_date
       , DHA.HEADER_ID AS HEADER_ID
       , HD.SF_IRIS_PROFILE AS IRIS_PROFILE
       , BILL_TO.BILL_CUSTOMER_NAME AS BILL_TO_CUST
       , BILL_TO.BILL_ADDRESS1
       , BILL_TO.BILL_ADDRESS2
       , BILL_TO.BILL_CITY_STATE_ZIP
       , BILL_TO.BILL_COUNTRY_NAME
       , BILL_TO.BILL_ACCOUNT_NUM AS SELL_TO_CUSTOMER_ID
       , SHIP_TO.SHIP_CUSTOMER_NAME AS SHIP_TO_CUST
       , SHIP_TO.SHIP_ADDRESS1
         ||','
         ||SHIP_TO.SHIP_CITY_STATE_ZIP
         ||','
         ||SHIP_TO.SHIP_COUNTRY_NAME AS Ship_Address
       , SHIP_TO.SHIP_ADDRESS1
       , SHIP_TO.SHIP_ADDRESS2
       , SHIP_TO.SHIP_CITY_STATE_ZIP
       , SHIP_TO.SHIP_COUNTRY_NAME
       , SHIP_TO.REP_REGISTRATION_NUMBER AS Customer_EIN
         -- , BILL_CONT.PARTY_NAME AS BILL_TO_CONT
         -- , BILL_CONT.PERSON_FIRST_NAME AS BILL_TO_FIRST_NAME
         -- , BILL_CONT.EMAIL_ADDRESS AS BILL_TO_EMAIL
         -- , BILL_CONT.PRIMARY_PHONE_NUMBER AS BILL_TO_PHONE
         -- , SHIP_CONT.PARTY_NAME AS SHIP_TO_CONT
         -- , SHIP_CONT.PERSON_FIRST_NAME AS SHIP_TO_FIRST_NAME
         -- , SHIP_CONT.EMAIL_ADDRESS AS SHIP_TO_EMAIL
         -- , SHIP_CONT.PRIMARY_PHONE_NUMBER AS SHIP_TO_PHONE
         -- , BILL_CONT.PARTY_NAME AS BILL_TO_CONT
         -- , SHIP_CONT.PARTY_NAME AS SHIP_TO_CONT
       , BILL_TO_SITE_CONT.PERSON_FIRST_NAME AS BILL_TO_FIRST_NAME
       , BILL_TO_SITE_CONT.EMAIL_POINT_VALUE AS BILL_TO_EMAIL
       , BILL_TO_SITE_CONT.Phone_POINT_VALUE AS BILL_TO_PHONE
       , SHIP_TO_SITE_CONT.PERSON_FIRST_NAME AS SHIP_TO_FIRST_NAME
       , SHIP_TO_SITE_CONT.EMAIL_POINT_VALUE AS SHIP_TO_EMAIL
       , SHIP_TO_SITE_CONT.Phone_POINT_VALUE AS SHIP_TO_PHONE
       , RHD.End_user AS END_USER
       , RHD.RMA_Reference
       , RHD.RMA_TYPE
       , RHD.RMA_REQUESTED_BY
       , RHD.T2_CONTACT
       , RHD.Return_to_Location
       , RHD.HELPDESK_NUMBER
       , RHD.RMA_Sales_Person AS SALES_PERSON
       , RHD.RMA_Original_No AS ORIGINAL_NO
       , RHD.RMA_External_Doc AS EXTERNAL_DOC#
       , FLV.MEANING AS ORDER_TYPE
	   , SHIPTOCONT.SP_SUBJECT_PARTY_NAME 
	   , SHIPTOCONT.SP_PRIMARY_PHONE_NUMBER
	   
FROM     DOO_HEADERS_ALL DHA
       , FND_LOOKUP_VALUES_VL FLV
       , FUN_ALL_BUSINESS_UNITS_V HOUFT
       , BILL_TO
       , SHIP_TO
         -- , SHIP_CONT
         -- , BILL_CONT
       , HEADER_DFF HD
       , RMA_Header_DFF RHD
       , LEGAL_ENTITY LE
       , BILL_TO_SITE_CONT
       , SHIP_TO_SITE_CONT
	   , SHIPTOCONT
WHERE    1 =1
AND      DHA.SUBMITTED_FLAG = 'Y'
AND      dha.ORG_ID = HOUFT.BU_ID
AND      HOUFT.legal_entity_id =LE.legal_entity_id(+)
AND      DHA.ORDER_TYPE_CODE =FLV.LOOKUP_CODE(+)
AND      FLV.LOOKUP_TYPE(+) ='ORA_DOO_ORDER_TYPES'
AND      DHA.HEADER_ID = SHIP_TO.HEADER_ID(+)
AND      DHA.HEADER_ID = BILL_TO.HEADER_ID(+)
         -- AND      DHA.HEADER_ID = SHIP_CONT.HEADER_ID(+)
         -- AND      DHA.HEADER_ID = BILL_CONT.HEADER_ID(+)
AND      DHA.HEADER_ID = BILL_TO_SITE_CONT.HEADER_ID(+)
AND      DHA.HEADER_ID = SHIP_TO_SITE_CONT.HEADER_ID(+)
AND      DHA.HEADER_ID = HD.HEADER_ID(+)
AND      DHA.HEADER_ID = RHD.HEADER_ID(+)
AND      DHA.HEADER_ID = SHIPTOCONT.HEADER_ID(+)
         -- AND      UPPER(FLV.MEANING) LIKE '%RETURN%'
         -- AND      UPPER(DHA.ORDER_TYPE_CODE) LIKE '%T2_RMA%'
AND      UPPER(DHA.ORDER_TYPE_CODE) IN ('T2_RMA'
                                      , 'T2_RTN_REF'
                                      , 'T2_RTN_RPL')
AND      (
           DHA.ORDER_NUMBER IN (:P_ORDER )
           OR COALESCE(:P_ORDER, NULL) IS NULL )
AND      (
           dha.ORG_ID IN (:P_BUSINESS_UNIT)
           OR COALESCE (:P_BUSINESS_UNIT,NULL) IS NULL )
AND      (
           (
             TRUNC(DHA.ORDERED_DATE) ) BETWEEN NVL(:P_ORDER_DATE_FROM, TRUNC(DHA.ORDERED_DATE)) AND NVL(:P_ORDER_DATE_TO, TRUNC(DHA.ORDERED_DATE)) )
AND      (
           BILL_TO.BILL_CUSTOMER_NAME IN (:P_CUST_NAME )
           OR COALESCE(:P_CUST_NAME, NULL) IS NULL )
ORDER BY DHA.ORDER_NUMBER