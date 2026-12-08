-- ============================================================
-- REPORT  : Tax (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_LOCATIONS, HZ_ORG_CONTACTS, HZ_ORIG_SYS_REFERENCES, HZ_ORIG_SYSTEMS_VL, HZ_PARTIES, HZ_PARTY_SITES, HZ_RELATIONSHIPS
-- PARAMS  : :P_FROM_DATE, :P_INTEGRATION_TYPE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Customer G1.sql (last saved 2025-07-28)
-- FAMILY  : F058 (variant)
-- TAGS    : tax
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* Customer details*/
With ORIG_SYSTEM AS
     (
            SELECT  /*+ MATERIALIZE FULL PARALLEL(35) */
                   OriginalSystemReference.ORIG_SYSTEM_REF_ID
                 , OriginalSystemReference.ORIG_SYSTEM_REFERENCE
                 , OriginalSystemReference.OWNER_TABLE_ID
                 , OriginalSystemReference.OWNER_TABLE_NAME
                 , OrigSystem.ORIG_SYSTEM_ID
                 , OrigSystem.ORIG_SYSTEM_NAME
            FROM
                   HZ_ORIG_SYS_REFERENCES OriginalSystemReference
                 , HZ_ORIG_SYSTEMS_VL     OrigSystem
            WHERE
                   OriginalSystemReference.ORIG_SYSTEM         = OrigSystem.ORIG_SYSTEM(+)
                   and OriginalSystemReference.OWNER_TABLE_NAME='HZ_PARTIES'
     )
   , Account_Site_Contacts_details AS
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
                 , ContactPersonParty.PERSON_NAME_SUFFIX
                 , ContactPersonParty.PERSON_LAST_NAME_PREFIX
                 , ContactPersonParty.PERSON_PREVIOUS_LAST_NAME
                 , ContactPersonParty.PERSON_ACADEMIC_TITLE
                 , ContactPersonParty.PERSON_TITLE
                 , ContactPersonParty.SALUTATION
                 , ContactPersonParty.EMAIL_ADDRESS
                 , ContactPersonParty.PRIMARY_PHONE_LINE_TYPE
                 , ContactPersonParty.PRIMARY_PHONE_COUNTRY_CODE
                 , ContactPersonParty.PRIMARY_PHONE_AREA_CODE
                 , CustomerAccountContact.CUST_ACCOUNT_ROLE_ID
                 , CustomerAccountContact.CUST_ACCT_SITE_ID
                 , CustomerAccountContact.ORIG_SYSTEM_REFERENCE
                 , OrganizationContact.CONTACT_NUMBER
                 , OrganizationContact.JOB_TITLE_CODE
                 , OrganizationContact.ORG_CONTACT_ID
                 , Relationship.RELATIONSHIP_ID
                 , CustomerAccountContact.PRIMARY_FLAG
                 , CustomerAccountContact.ROLE_TYPE
                 , OrganizationContact.last_update_date
                 , CustomerAccountContact.CUST_ACCOUNT_ID
            FROM
                   HZ_CUST_ACCOUNT_ROLES CustomerAccountContact
                 , HZ_PARTIES            ContactPersonParty
                 , HZ_RELATIONSHIPS      Relationship
                 , HZ_ORG_CONTACTS       OrganizationContact
            WHERE
                   CustomerAccountContact.CONTACT_PERSON_ID   = ContactPersonParty.PARTY_ID
                   AND CustomerAccountContact.RELATIONSHIP_ID = Relationship.RELATIONSHIP_ID(+)
                   AND Relationship.RELATIONSHIP_ID           = OrganizationContact.PARTY_RELATIONSHIP_ID(+)
                   and Relationship.DIRECTION_CODE            = 'P'
                   -- AND trunc(Relationship.END_DATE)          >= trunc(sysdate)
                   -- AND trunc(Relationship.START_DATE)        <= trunc(sysdate)
                   AND trunc(sysdate) between trunc(Relationship.END_DATE) and trunc(Relationship.START_DATE)
                   AND CustomerAccountContact.STATUS = 'A'
                   and OrganizationContact.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
     )
   , Account_Contacts_details AS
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
                 , ContactPersonParty.PERSON_NAME_SUFFIX
                 , ContactPersonParty.PERSON_LAST_NAME_PREFIX
                 , ContactPersonParty.PERSON_PREVIOUS_LAST_NAME
                 , ContactPersonParty.PERSON_ACADEMIC_TITLE
                 , ContactPersonParty.PERSON_TITLE
                 , ContactPersonParty.SALUTATION
                 , ContactPersonParty.EMAIL_ADDRESS
                 , ContactPersonParty.PRIMARY_PHONE_LINE_TYPE
                 , ContactPersonParty.PRIMARY_PHONE_COUNTRY_CODE
                 , ContactPersonParty.PRIMARY_PHONE_AREA_CODE
                 , CustomerAccountContact.CUST_ACCOUNT_ROLE_ID
                   -- , CustomerAccountContact.CUST_ACCT_SITE_ID
                   -- , CustomerAccountContact.ORIG_SYSTEM_REFERENCE--
                   --------------------
                 , OrganizationContact.ORIG_SYSTEM_REFERENCE
                 , OrganizationContact.CONTACT_NUMBER
                 , OrganizationContact.JOB_TITLE_CODE
                 , OrganizationContact.ORG_CONTACT_ID
                   -----------------------
                 , Relationship.RELATIONSHIP_ID
                 , CustomerAccountContact.PRIMARY_FLAG
                 , CustomerAccountContact.ROLE_TYPE
                 , CustomerAccountContact.CUST_ACCOUNT_ID
                 , ContactPersonParty.last_update_date
                 , ContactPersonParty.party_number
            FROM
                   HZ_CUST_ACCOUNT_ROLES CustomerAccountContact
                 , HZ_PARTIES            ContactPersonParty
                 , HZ_RELATIONSHIPS      Relationship
                 , HZ_ORG_CONTACTS       OrganizationContact
            WHERE
                   CustomerAccountContact.CONTACT_PERSON_ID   = ContactPersonParty.PARTY_ID
                   AND CustomerAccountContact.RELATIONSHIP_ID = Relationship.RELATIONSHIP_ID(+)
                   AND Relationship.RELATIONSHIP_ID           = OrganizationContact.PARTY_RELATIONSHIP_ID(+)
                   AND Relationship.DIRECTION_CODE            = 'P'
                   -- AND trunc(Relationship.END_DATE)          >= trunc(sysdate)
                   -- AND trunc(Relationship.START_DATE)        <= trunc(sysdate)
                   AND trunc(sysdate) between trunc(Relationship.END_DATE) and trunc(Relationship.START_DATE)
                   AND CustomerAccountContact.STATUS = 'A'
                   and ContactPersonParty.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
     )
select
       SOURCE_SYSTEM_CUSTOMER
     , CUSTOMER_NUMBER
     , CUSTOMER_SOURCE_REFERENCE
     , CUSTOMER_NAME
     , DUNS_NUMBER
     , TAXPAYER_ID
     , TAXPAYER_REGISTRATION_NUMBER
     , CUSTOMER_GSA_INDICATOR
     , PARTY_ID
     , PARTY_ATTRIBUTE1
     , PARTY_ATTRIBUTE2
     , PARTY_ATTRIBUTE3
     , PARTY_ATTRIBUTE4
     , PARTY_ATTRIBUTE5
from
       (
                 SELECT DISTINCT
                           DECODE(OS.ORIG_SYSTEM_NAME
                                          ,'Century', 'Century'
                                          , 'Oracle') AS SOURCE_SYSTEM_CUSTOMER
                         , HP.PARTY_NUMBER            AS CUSTOMER_NUMBER
                         , DECODE(OS.ORIG_SYSTEM_NAME
                                          ,'Century', HP.ORIG_SYSTEM_REFERENCE
                                          , NULL) AS CUSTOMER_SOURCE_REFERENCE
                         /* , REGEXP_REPLACE
                           (HP.PARTY_NAME
                                   , '[^0-9A-Za-z ]+'
                                   , ' ')      AS CUSTOMER_NAME */
                                   , HP.PARTY_NAME     AS CUSTOMER_NAME
                         , HP.DUNS_NUMBER_C    AS DUNS_NUMBER
                         , HP.JGZZ_FISCAL_CODE AS TAXPAYER_ID
                         , NULL                AS TAXPAYER_REGISTRATION_NUMBER
                         , NULL                AS CUSTOMER_GSA_INDICATOR
                         , HP.PARTY_ID         AS PARTY_ID
                         , NULL                AS PARTY_ATTRIBUTE1
                         , NULL                AS PARTY_ATTRIBUTE2
                         , NULL                AS PARTY_ATTRIBUTE3
                         , NULL                AS PARTY_ATTRIBUTE4
                         , NULL                AS PARTY_ATTRIBUTE5
                         , OS.ORIG_SYSTEM_NAME
                     --    , ROW_NUMBER() OVER(PARTITION BY hcaa.CUST_ACCOUNT_ID order by
                                             -- hcaa.creation_date ) AS row_num
                       --  , ROW_NUMBER () over (PARTITION by HCA.PARTY_ID order by
                                               -- hca.creation_date) row_num1
                 FROM
                           HZ_PARTIES                    HP
                         , HZ_CUST_ACCOUNTS              HCA
                         , ORIG_SYSTEM                   OS
                         , HZ_PARTY_SITES                hps
                         , hz_locations                  hl
                         , Account_Site_Contacts_details hpi
                         , Account_Contacts_details      HPA
                         , hz_cust_acct_sites_all        hcaa
                 WHERE
                           1                          =1
                           and HP.PARTY_ID            = OS.OWNER_TABLE_ID(+)
                           AND HCA.PARTY_ID           = HP.PARTY_ID
                           AND HP.PARTY_TYPE          = 'ORGANIZATION'
                           AND hp.party_id            = hps.party_id
                           AND hps.LOCATION_ID        = hl.LOCATION_ID
                           AND hca.CUST_ACCOUNT_ID    = hcaa.CUST_ACCOUNT_ID
                           AND hcaa.PARTY_SITE_ID     = hps.PARTY_SITE_ID
                           AND hcaa.CUST_ACCT_SITE_ID = hpi.CUST_ACCT_SITE_ID(+)
                           AND hca.CUST_ACCOUNT_ID    = HPA.CUST_ACCOUNT_ID(+)
                           --and HP.PARTY_NUMBER='200008'
                           --and hps.PARTY_SITE_NUMBER in ('66672','196081')
                           and hps.PARTY_SITE_NUMBER in ('3486344')
                           -- and hca.account_number in ('330'
                           --,'2962'
                           --,'89324'
                           --,'129620'
                           --,'198932'
                           --,'222962')
                           AND
                           (
                                     (
                                               HCA.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
                                     )
                                     OR
                                     (
                                               HP.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
                                     )
                                     OR
                                     (
                                               HPS.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
                                     )
                                     OR
                                     (
                                               HL.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
                                     )
                                     OR
                                     (
                                               HPI.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
                                     )
                                     OR
                                     (
                                               HPA.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
                                     )
                                   /*  OR
                                     (
                                               :P_FROM_DATE   IS NULL
                                               AND :P_TO_DATE IS NULL
                                     )*/
                                     OR
                                     (
                                               HCAA.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
                                     )
                           )
                           and
                           (
                                     :P_INTEGRATION_TYPE= 'INTEGRATION'
                                     OR
                                     (
                                               :P_INTEGRATION_TYPE     = 'CONVERSION'
                                               AND OS.ORIG_SYSTEM_NAME = 'Century'
                                               -- and OS.ORIG_SYSTEM_NAME is not null
                                     )
                           )
                           --and HP.ORIG_SYSTEM_REFERENCE in --('95299','202567','220587','1329','29070','Test_423')
                           -- and hca.account_number in ('300002')
       )
--where
  --     row_num     =1
    --   and row_num1=1