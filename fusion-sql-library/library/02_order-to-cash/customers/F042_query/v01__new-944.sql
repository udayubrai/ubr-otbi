-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : FND_LOOKUP_VALUES_TL, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_LOCATIONS, HZ_ORG_CONTACTS, HZ_PARTIES, HZ_PARTY_SITES, HZ_RELATIONSHIPS, HZ_ROLE_RESPONSIBILITY
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 944.sql (last saved 2025-07-28)
-- FAMILY  : F042 (variant)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*Account Site contact details*/
with Account_Site_Contacts_details AS
     (
            SELECT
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
				 , OrganizationContact.last_update_date last_update_date_con
            FROM
                   HZ_CUST_ACCOUNT_ROLES CustomerAccountContact
                 , HZ_PARTIES            ContactPersonParty
                 , HZ_RELATIONSHIPS      Relationship
                 , HZ_ORG_CONTACTS       OrganizationContact
            WHERE
                   (
                          (
                                 CustomerAccountContact.CONTACT_PERSON_ID   = ContactPersonParty.PARTY_ID
                                 AND CustomerAccountContact.RELATIONSHIP_ID = Relationship.RELATIONSHIP_ID(+)
                                 AND Relationship.RELATIONSHIP_ID           = OrganizationContact.PARTY_RELATIONSHIP_ID(+)
                          )
                          AND
                          (
                                 (
                                        1=1
                                 )
                                 AND
                                 (
                                        1=1
                                 )
                          )
                   )
                   AND
                   (
                          (
                                 (
                                        (
                                               Relationship.DIRECTION_CODE = 'P'
                                        )
                                        AND
                                        (
                                               Relationship.END_DATE >= trunc(sysdate)
                                        )
                                        AND
                                        (
                                               Relationship.START_DATE <= trunc(sysdate)
                                        )
                                 )
                          )
                          AND
                          (
                                 (
                                        (
                                               CustomerAccountContact.STATUS = 'A'
                                        )
                                 )
                          )
                   )
     )
   , Responsibility AS
     (
              SELECT
                       ROLE_ID
                     , LANG
                     , LISTAGG (PRIMERESP, ',') WITHIN GROUP ( ORDER BY RESPTYPE) AS PRIMARY_RESP
                     , LISTAGG (RESPTYPE, ',') WITHIN GROUP ( ORDER BY RESPTYPE)  AS RESP_TYPE
              FROM
                       (
                              SELECT
                                     Responsibility.RESPONSIBILITY_ID    RESP_ID
                                   , Responsibility.CUST_ACCOUNT_ROLE_ID ROLE_ID
                                   , Responsibility.PRIMARY_FLAG         PRIMERESPFLAG
                                   , DECODE(Upper(Lookup.MEANING)
                                                 ,'NO', NULL
                                                 , Responsibility.RESPONSIBILITY_TYPE) RESPTYPE
                                   , DECODE(Upper(Lookup.MEANING)
                                                 ,'NO', NULL
                                                 , Upper(Lookup.MEANING)) PRIMERESP
                                   , Lookup.LANGUAGE                      LANG
                              FROM
                                     HZ_ROLE_RESPONSIBILITY Responsibility
                                   , FND_LOOKUP_VALUES_TL   Lookup
                              WHERE
                                     Lookup.LOOKUP_TYPE              ='YES_NO'
                                     AND Lookup.LANGUAGE             =USERENV('LANG')
                                     AND Responsibility.PRIMARY_FLAG = Lookup.LOOKUP_CODE(+)
                                     AND Lookup.VIEW_APPLICATION_ID  =0
                       )
              GROUP BY
                       ROLE_ID
                     , LANG
     )
SELECT
       hca.ORIG_SYSTEM_REFERENCE      AS CONTACT_SOURCE_SYSTEM_CONTACTS
     , hps.PARTY_SITE_NUMBER          AS SITE_NUMBER_CONTACTS
     , HPI.CONTACT_NUMBER             AS CONTACT_PERSON_NUMBER --NEED CLARIFICATION FRom front end  hp.PARTY_NUMBER
     , HPI.ORIG_SYSTEM_REFERENCE      AS CONTACT_PERSON_SOURCE_REFERENCE
     , HPI.SALUTATION                 AS CONTACT_SALUTARY_INTRODUCTION
     , hpi.PERSON_FIRST_NAME          AS CONTACT_FIRST_NAME
     , hpi.PERSON_MIDDLE_NAME         AS CONTACT_MIDDLE_NAME
     , hpi.PERSON_LAST_NAME           AS CONTACT_LAST_NAME
     , HPI.PERSON_LAST_NAME_PREFIX    AS CONTACT_LAST_NAME_PREFIX
     , hpi.PERSON_NAME_SUFFIX         AS CONTACT_SUFFIX
     , HPI.PERSON_PREVIOUS_LAST_NAME  AS CONTACT_PREVIOUS_LAST_NAME
     , HPI.PERSON_ACADEMIC_TITLE      AS CONTACT_ACADEMIC_TITLE
     , HPI.PERSON_TITLE               AS CONTACT_TITLE
     , NULL                           AS CONTACT_INITIALS
     , HPI.PRIMARY_FLAG               AS CONTACT_PRIMARY_CONTACT_INDICATOR --PRIMARY_Flag
     , NULL                           AS CONTACT_DEPARTMENT
     , hpi.JOB_TITLE_CODE             AS CONTACT_JOB_TITLE
     , RSY.RESP_TYPE                  AS CONTACT_RESPONSIBILITY_TYPE
     , RSY.PRIMARY_RESP               AS CONTACT_PRIMARY_RESPONSIBILITY_INDICATOR --PRimary_flag
     , HPI.PRIMARY_PHONE_COUNTRY_CODE AS CONTACT_PHONE_COUNTRY_CODE
     , HPI.PRIMARY_PHONE_AREA_CODE    AS CONTACT_PHONE_AREA_CODE
     , HPI.PRIMARY_PHONE_NUMBER       AS CONTACT_PHONE_NUMBER
     , HPI.PRIMARY_PHONE_EXTENSION    AS CONTACT_PHONE_EXTENSION
     , null                           AS CONTACT_PRIMARY_PHONE_INDICATOR --PRIMARY_FLAg
     , null                           AS CONTACT_PHONE_PURPOSE
     , null                           AS CONTACT_UNFORMATTED_PHONE_NUMBER
     , hl.TIMEZONE_CODE               AS PHONE_TIME_ZONE
     , NULL                           AS CONTACT_MOBILE_PHONE_COUNTRY_CODE
     , NULL                           AS CONTACT_MOBILE_PHONE_AREA_CODE
     , NULL                           AS CONTACT_MOBILE_PHONE_NUMBER
     , NULL                           AS CONTACT_PRIMARY_MOBILE_PHONE_INDICATOR
     , NULL                           AS CONTACT_MOBILE_PHONE_PURPOSE
     , NULL                           AS CONTACT_UNFORMATTED_MOBILE_PHONE_NUMBER
     , hl.TIMEZONE_CODE               AS MOBILE_PHONE_TIME_ZONE
     , HPI.EMAIL_ADDRESS              AS CONTACT_EMAIL_ADDRESS
     , null                           AS CONTACT_PRIMARY_EMAIL_INDICATOR
     , null                           AS CONTACT_EMAIL_PURPOSE
     , NULL                           AS CONTACT_SOCIAL_NETWORK
     , NULL                           AS CONTACT_SOCIAL_NETWORK_TYPE
     , NULL                           AS CONTACT_PRIMARY_SOCIAL_NETWORK_INDICATOR
     , NULL                           AS CONTACT_SOCIAL_NETWORK_PURPOSE
     , null                           AS CONTACT_WEB_URL
     , null                           AS CONTACT_PRIMARY_WEB_URL_INDICATOR
     , null                           AS CONTACT_WEB_URL_PURPOSE
       --  hpi.PERSON_FIRST_NAME
       -- ,hpi.PERSON_LAST_NAME
       -- ,hpi.PRIMARY_PHONE_NUMBER
       -- ,hpi.EMAIL_ADDRESS
     , hpi.CUST_ACCT_SITE_ID as CONTACT_CUST_ACCT_SITE_ID
	 , hca.last_update_date last_update_date_hca
	 , hcaa.last_update_date last_update_date_hcaa
	 , hps.last_update_date last_update_date_hps
	 , hpi.last_update_date_con
from
       Account_Site_Contacts_details hpi
     , Responsibility                RSY
     , HZ_LOCATIONS                  hl
     , HZ_PARTY_SITES                hps
     , HZ_CUST_ACCOUNTS              hca
     , hz_cust_acct_sites_all        hcaa
WHERE
       1                            =1
       AND hpi.CUST_ACCOUNT_ROLE_ID = RSY.ROLE_ID(+)
       AND hps.LOCATION_ID          = hl.LOCATION_ID
       AND hca.CUST_ACCOUNT_ID      = hcaa.CUST_ACCOUNT_ID
       AND hcaa.PARTY_SITE_ID       = hps.PARTY_SITE_ID
       AND hcaa.CUST_ACCT_SITE_ID   = hpi.CUST_ACCT_SITE_ID(+)
	   and hca.account_number='330'
       -- AND
       -- (
              -- (
                     -- HCA.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE
              -- )
              -- OR
              -- (
                     -- hcaa.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE
              -- )
              -- OR
              -- (
                     -- hps.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE
              -- )
              -- OR
              -- (
                     -- :P_FROM_DATE   IS NULL
                     -- AND :P_TO_DATE IS NULL
              -- )
       -- )