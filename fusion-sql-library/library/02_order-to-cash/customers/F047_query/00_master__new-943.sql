-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : FND_LOOKUP_VALUES_TL, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_ORG_CONTACTS, HZ_PARTIES, HZ_RELATIONSHIPS, HZ_ROLE_RESPONSIBILITY
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 943.sql (last saved 2025-07-28)
-- FAMILY  : F047 (master)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*contact details*/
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
      -- , OrganizationContact.*
    , ContactPersonParty.party_number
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
        , Lookup.LANGUAGE                 LANG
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
  hca.ORIG_SYSTEM_REFERENCE AS Source_System_contacts
, hca.ACCOUNT_NUMBER        AS Account_Number_contacts
  -- , hps.PARTY_SITE_NUMBER          AS Site_Number_contacts
, HPI.Party_number AS Person_Number --need clarification from front end  hp.PARTY_NUMBER
  -- , HPI.ORIG_SYSTEM_REFERENCE      AS Person_Source_Reference
, case
    when SUBSTR(HPI.ORIG_SYSTEM_REFERENCE,-instr(REVERSE(HPI.ORIG_SYSTEM_REFERENCE),'-',1)) = CONCAT('-',HPI.Party_number)
      then Party_number
      else Null
  end                            AS Person_Source_Reference
, HPI.SALUTATION                 AS Salutary_Introduction
, hpi.PERSON_FIRST_NAME          AS First_Name
, hpi.PERSON_MIDDLE_NAME         AS Middle_Name
, hpi.PERSON_LAST_NAME           AS Last_Name
, HPI.PERSON_LAST_NAME_PREFIX    AS Last_Name_Prefix
, hpi.PERSON_NAME_SUFFIX         AS Suffix
, HPI.PERSON_PREVIOUS_LAST_NAME  AS Previous_Last_Name
, HPI.PERSON_ACADEMIC_TITLE      AS Academic_Title
, HPI.PERSON_TITLE               AS Title
, NULL                           AS Initials
, HPI.PRIMARY_FLAG               AS Primary_Contact_Indicator --primary_flag
, NULL                           AS Department
, hpi.JOB_TITLE_CODE             AS Job_Title
, RSY.RESP_TYPE                  AS Responsibility_Type
, RSY.PRIMARY_RESP               AS Primary_Responsibility_Indicator --primary_flag
, HPI.PRIMARY_PHONE_COUNTRY_CODE AS Phone_Country_Code
, HPI.PRIMARY_PHONE_AREA_CODE    AS Phone_Area_Code
, HPI.PRIMARY_PHONE_NUMBER       AS Phone_Number
, HPI.PRIMARY_PHONE_EXTENSION    AS Phone_Extension
, null                           AS Primary_Phone_Indicator --primary_flag
, null                           AS Phone_Purpose
, null                           AS Unformatted_Phone_Number
  -- , hl.TIMEZONE_CODE               AS Phone_Time_Zone
, NULL AS Mobile_Phone_Country_Code
, NULL AS Mobile_Phone_Area_Code
, NULL AS Mobile_Phone_Number
, NULL AS Primary_Mobile_Phone_Indicator
, NULL AS Mobile_Phone_Purpose
, NULL AS Unformatted_Mobile_Phone_Number
  -- , hl.TIMEZONE_CODE               AS Mobile_Phone_Time_Zone
, HPI.EMAIL_ADDRESS AS EMail_Address
, null              AS Primary_EMail_Indicator
, null              AS EMail_Purpose
, NULL              AS Social_Network
, NULL              AS Social_Network_Type
, NULL              AS Primary_Social_Network_Indicator
, NULL              AS Social_Network_Purpose
, null              AS Web_URL
, null              AS Primary_Web_URL_Indicator
, null              AS Web_URL_Purpose
  -- hpi.PERSON_FIRST_NAME
  -- ,hpi.PERSON_LAST_NAME
  -- ,hpi.PRIMARY_PHONE_NUMBER
  -- ,hpi.EMAIL_ADDRESS
  -- , hpi.CUST_ACCT_SITE_ID
, hca.CUST_ACCOUNT_ID Acc_contact_CUST_ACCOUNT_ID
, hpi.party_number
from
  Account_Site_Contacts_details hpi
, Responsibility                RSY
  -- , HZ_LOCATIONS                  hl
  -- , HZ_PARTY_SITES                hps
, HZ_CUST_ACCOUNTS hca
  -- , hz_cust_acct_sites_all        hcaa
WHERE
  1                            =1
  AND hpi.CUST_ACCOUNT_ROLE_ID = RSY.ROLE_ID(+)
  --    AND hps.LOCATION_ID          = hl.LOCATION_ID
  -- AND hca.CUST_ACCOUNT_ID      = hcaa.CUST_ACCOUNT_ID
  AND hca.CUST_ACCOUNT_ID = hpi.CUST_ACCOUNT_ID
  -- AND hcaa.PARTY_SITE_ID       = hps.PARTY_SITE_ID
  -- AND hcaa.CUST_ACCT_SITE_ID   = hpi.CUST_ACCT_SITE_ID(+)
  AND
  (
    (
      HCA.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
    OR
    (
      hpi.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
    OR
    (
      :P_FROM_DATE   IS NULL
      AND :P_TO_DATE IS NULL
    )
  )
  -- and hca.ACCOUNT_NUMBER ='<ACCOUNT_NUMBER>'