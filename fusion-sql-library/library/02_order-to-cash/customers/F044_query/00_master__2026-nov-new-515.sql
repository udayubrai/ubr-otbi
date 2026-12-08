-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : DOO_ORDER_ADDRESSES, HZ_CONTACT_POINTS, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 515.sql (last saved 2026-11-25)
-- FAMILY  : F044 (master)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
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
             -- WHERE  Rownumber=1 