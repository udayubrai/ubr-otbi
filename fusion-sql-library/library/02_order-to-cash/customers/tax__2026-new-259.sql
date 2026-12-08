-- ============================================================
-- REPORT  : Tax (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : DOO_ORDER_ADDRESSES, FND_TERRITORIES_VL, HZ_CUST_ACCOUNT_ROLES, HZ_LOCATIONS, HZ_ORG_CONTACTS, HZ_PARTIES, HZ_PARTY_SITES, HZ_RELATIONSHIPS, ZX_PARTY_TAX_PROFILE
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 259.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : tax
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH CustSiteContact AS
     (
       SELECT
         /*+ MATERIALIZE FULL PARALLEL(35) */
         ContactPersonParty.PARTY_ID CONTACT_PERSON_ID
         , ContactPersonParty.PERSON_FIRST_NAME
         , ContactPersonParty.PERSON_MIDDLE_NAME
         , ContactPersonParty.PERSON_LAST_NAME
         , ContactPersonParty.PERSON_PRE_NAME_ADJUNCT
         , ContactPersonParty.PRIMARY_PHONE_EXTENSION
         , ContactPersonParty.PRIMARY_PHONE_NUMBER
         , ContactPersonParty.EMAIL_ADDRESS
         , ContactPersonParty.PRIMARY_PHONE_LINE_TYPE
         , ContactPersonParty.PRIMARY_PHONE_COUNTRY_CODE
         , ContactPersonParty.PRIMARY_PHONE_AREA_CODE
         , CustomerAccountContact.CUST_ACCOUNT_ROLE_ID
         , CustomerAccountContact.CUST_ACCT_SITE_ID
         , CustomerAccountContact.ORIG_SYSTEM_REFERENCE
         , OrganizationContact.CONTACT_NUMBER
         , OrganizationContact.ORG_CONTACT_ID
         , Relationship.RELATIONSHIP_ID
         , CustomerAccountContact.PRIMARY_FLAG
         , CustomerAccountContact.ROLE_TYPE
         , OrganizationContact.last_update_date
         , CustomerAccountContact.CUST_ACCOUNT_ID
		 -- , HPS_SHIP.PARTY_SITE_ID
       FROM HZ_CUST_ACCOUNT_ROLES CustomerAccountContact
         , HZ_PARTIES ContactPersonParty
    -- , HZ_PARTY_SITES HPS_SHIP
         , HZ_RELATIONSHIPS Relationship
         , HZ_ORG_CONTACTS OrganizationContact
       WHERE CustomerAccountContact.CONTACT_PERSON_ID = ContactPersonParty.PARTY_ID
       AND CustomerAccountContact.RELATIONSHIP_ID = Relationship.RELATIONSHIP_ID(+)
       AND Relationship.RELATIONSHIP_ID = OrganizationContact.PARTY_RELATIONSHIP_ID(+)
       AND Relationship.DIRECTION_CODE = 'P'
       AND CustomerAccountContact.STATUS = 'A'
	     -- AND ContactPersonParty.PARTY_ID = HPS_SHIP.PARTY_ID
	   ) --

  SELECT
    HP_SHIP.PARTY_NAME AS SHIP_CUSTOMER_NAME
    , HL_SHIP.ADDRESS1 AS SHIP_ADDRESS1
    , HL_SHIP.ADDRESS2 AS SHIP_ADDRESS2
    , HL_SHIP.COUNTRY AS SHIP_COUNTRY
    , NVL2(TRIM(HL_SHIP.CITY),CONCAT(TRIM(HL_SHIP.CITY),', '),TRIM(HL_SHIP.CITY)) || NVL2(TRIM(HL_SHIP.STATE),TRIM(HL_SHIP.STATE) || '. ' || TRIM(HL_SHIP.POSTAL_CODE),TRIM(HL_SHIP.STATE) || TRIM(HL_SHIP.POSTAL_CODE)) SHIP_CITY_STATE_ZIP
    , DOA_SHIP.HEADER_ID
    , FTB.TERRITORY_SHORT_NAME SHIP_COUNTRY_NAME
    , HP_SHIP.jgzz_fiscal_code REP_REGISTRATION_NUMBER
    -- , CSC.PERSON_FIRST_NAME
    -- , CSC.EMAIL_ADDRESS
    -- , CSC.PRIMARY_PHONE_COUNTRY_CODE||' '||CSC.PRIMARY_PHONE_NUMBER PRIMARY_PHONE_NUMBER
	, DOA_SHIP.CUST_ACCT_SITE_USE_ID
  FROM DOO_ORDER_ADDRESSES DOA_SHIP
    -- , HZ_CUST_ACCT_SITES_ALL HCASA_SHIP
    -- , HZ_CUST_SITE_USES_ALL SLCSUA
    , HZ_PARTIES HP_SHIP
    , HZ_LOCATIONS HL_SHIP
    , HZ_PARTY_SITES HPS_SHIP
    , FND_TERRITORIES_VL FTB
    , zx_party_tax_profile zptp
    -- , CustSiteContact CSC
  WHERE 1=1
  AND HPS_SHIP.PARTY_ID = HP_SHIP.PARTY_ID
  AND HL_SHIP.LOCATION_ID (+) = HPS_SHIP.LOCATION_ID
  AND DOA_SHIP.PARTY_ID = HP_SHIP.PARTY_ID(+)
  AND DOA_SHIP.PARTY_SITE_ID = HPS_SHIP.PARTY_SITE_ID
  AND DOA_SHIP.ADDRESS_USE_TYPE (+) = 'SHIP_TO'
  -- AND DOA_SHIP.CUST_ACCT_SITE_USE_ID = SLCSUA.SITE_USE_ID (+)
  -- AND SLCSUA.CUST_ACCT_SITE_ID = HCASA_SHIP.CUST_ACCT_SITE_ID (+)
  AND HL_SHIP.COUNTRY =FTB.TERRITORY_CODE
  AND HPS_SHIP.party_site_id = zptp.party_id (+)
  -- AND HCASA_SHIP.CUST_ACCT_SITE_ID = CSC.CUST_ACCT_SITE_ID (+)
  AND DOA_SHIP.HEADER_ID=300000048825664