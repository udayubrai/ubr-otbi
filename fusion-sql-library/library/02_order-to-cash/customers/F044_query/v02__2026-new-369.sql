-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : DOO_ORDER_ADDRESSES, HZ_CONTACT_POINTS, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 369.sql (last saved 2026-11-13)
-- FAMILY  : F044 (variant)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       ORDERADDRESSBILLTO.HEADER_ID
     , ContactPersonParty.PERSON_FIRST_NAME
     , ContactPersonParty.PERSON_LAST_NAME
     , ContactPoint.CONTACT_POINT_TYPE
     , (DECODE(ContactPoint.CONTACT_POINT_TYPE
             , 'EMAIL'            , ContactPoint.EMAIL_ADDRESS
             , 'WEB'              , ContactPoint.URL
             , 'PHONE'            , ContactPoint.RAW_PHONE_NUMBER
             , 'INSTANT_MESSAGING', ContactPoint.INSTANT_MESSAGING_ADDRESS
             , NULL)) AS CONTACT_POINT_VALUE
     , CustomerAccountContact.CUST_ACCT_SITE_ID
     , HCSU.PRIMARY_FLAG
     , HCA.ACCOUNT_NUMBER
     , HCA.CUST_ACCOUNT_ID
     , ContactPersonParty.PARTY_ID
     , HPS_SHIP.PARTY_SITE_ID
FROM   HZ_CUST_ACCOUNT_ROLES  CustomerAccountContact
     , HZ_PARTIES             ContactPersonParty
     , HZ_CONTACT_POINTS      ContactPoint
     , HZ_CUST_SITE_USES_ALL  HCSU
     , HZ_CUST_ACCT_SITES_ALL HCAS
     , HZ_CUST_ACCOUNTS       HCA
     , HZ_PARTY_SITES         HPS_SHIP
     , DOO_ORDER_ADDRESSES    ORDERADDRESSBILLTO
WHERE  CustomerAccountContact.CONTACT_PERSON_ID = ContactPersonParty.PARTY_ID
AND    CustomerAccountContact.STATUS            = 'A'
AND    ContactPoint.OWNER_TABLE_NAME            = 'HZ_PARTIES'
AND    ContactPoint.RELATIONSHIP_ID IS NOT NULL
AND    CustomerAccountContact.RELATIONSHIP_ID   = ContactPoint.RELATIONSHIP_ID(            +)
AND    CustomerAccountContact.CONTACT_PERSON_ID = ContactPoint.OWNER_TABLE_ID(             +)
AND    HCAS.CUST_ACCT_SITE_ID                   = CustomerAccountContact.CUST_ACCT_SITE_ID(+)
AND    HCAS.CUST_ACCT_SITE_ID                   = HCSU.CUST_ACCT_SITE_ID
AND    HCAS.CUST_ACCOUNT_ID                     = HCA.CUST_ACCOUNT_ID
       -- AND    ContactPersonParty.PARTY_ID = HPS_SHIP.PARTY_ID(+)
AND    HCAS.PARTY_SITE_ID = HPS_SHIP.PARTY_SITE_ID
       -- AND    ORDERADDRESSBILLTO.CUST_ACCT_ID = HCA.CUST_ACCOUNT_ID
AND    ORDERADDRESSBILLTO.PARTY_SITE_ID    = HPS_SHIP.PARTY_SITE_ID
AND    ORDERADDRESSBILLTO.ADDRESS_USE_TYPE = 'SHIP_TO'
       -- and    HCA.ACCOUNT_NUMBER                    ='T2ZZ014386'
AND    NVL(HCSU.STATUS,'A')                  ='A'
AND    NVL(HCA.STATUS,'A')                   ='A'
and    HCSU.SITE_USE_CODE                    ='SHIP_TO'
and    upper(ContactPoint.CONTACT_POINT_TYPE)='PHONE'
       -- AND    HCSU.PRIMARY_FLAG                     ='Y'
       -- AND ORDERADDRESSBILLTO.header_id=300000050983483
       --select * from DOO_ORDER_ADDRESSES where header_id=300000050983483