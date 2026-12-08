-- ============================================================
-- REPORT  : Banks Tax (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : CE_BANK_BRANCHES_V, HZ_ACCOUNTS_INT, HZ_CONTACT_POINTS, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_PROFILE_CLASSES, HZ_CUST_SITE_USES_ALL, HZ_CUSTOMER_PROFILES_F, HZ_LOCATIONS, HZ_ORG_CONTACTS, HZ_PARTIES, HZ_PARTY_SITES, HZ_RELATIONSHIP_TYPES, HZ_RELATIONSHIPS, IBY_ACCOUNT_OWNERS, IBY_EXT_BANK_ACCOUNTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 590.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : banks, tax
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With Cust_profile AS
  (
    SELECT
      CustomerProfile.CUST_ACCOUNT_PROFILE_ID AS PROF_CUST_ACC_PROFILE_ID
    , CustomerProfile.CUST_ACCOUNT_ID         AS PROF_CUST_ACCOUNT_ID
    , CustomerProfileClasses.NAME
    , CustomerProfileClasses.PROFILE_CLASS_ID AS PROFILE_PROFILE_CLASS_ID
    FROM
      HZ_CUSTOMER_PROFILES_F  CustomerProfile
    , HZ_CUST_PROFILE_CLASSES CustomerProfileClasses
    WHERE
      CustomerProfile.PROFILE_CLASS_ID      = CustomerProfileClasses.PROFILE_CLASS_ID(+)
      AND CustomerProfile.SITE_USE_ID IS NULL
  )
, BANK_DETAILS AS
  (
    select
      IEBA.COUNTRY_CODE
    , IEBA.BANK_NAME
    , IEBA.BANK_NUMBER
    , IEBA.BANK_ACCOUNT_NUM
    , IEBA.BANK_ACCOUNT_NAME
    , IEBA.CURRENCY_CODE
    , IEBA.DESCRIPTION
    , IEBA.CHECK_DIGITS
    , IEBA.BANK_BRANCH_NAME
    , IEBA.BRANCH_NUMBER
    , IEBA.ATTRIBUTE_CATEGORY
    , IEBA.ATTRIBUTE1
    , IEBA.ATTRIBUTE2
    , IEBA.ATTRIBUTE3
    , IEBA.ATTRIBUTE4
    , IEBA.ATTRIBUTE5
    , IEBA.ATTRIBUTE6
    , IEBA.ATTRIBUTE7
    , IEBA.ATTRIBUTE8
    , IEBA.ATTRIBUTE9
    , IEBA.ATTRIBUTE10
    , IEBA.ATTRIBUTE11
    , IEBA.ATTRIBUTE12
    , IEBA.ATTRIBUTE13
    , IEBA.ATTRIBUTE14
    , IEBA.ATTRIBUTE15
    , HP.party_id
    from
      IBY_EXT_BANK_ACCOUNTS IEBA
    , IBY_ACCOUNT_OWNERS    IAO
    , hz_parties            HP
    , ce_bank_branches_v    CBBV
    where
      1 =1
      -- and hp.party_number           = '150002'
      and IEBA.ext_bank_account_id   = IAO.ext_bank_account_id
      and IAO.Account_owner_party_id = HP.party_id
      and IEBA.bank_id               = CBBV.bank_party_id
      and IEBA.branch_id             = CBBV.branch_party_id
  )
, Contact_details as
  (
    SELECT
      ContactPersonParty.PARTY_ID
    , ContactPersonParty.PERSON_FIRST_NAME
    , ContactPersonParty.PERSON_MIDDLE_NAME
    , ContactPersonParty.PERSON_LAST_NAME
    , ContactPersonParty.PERSON_NAME_SUFFIX
    , CustomerAccountContact.CONTACT_PERSON_ID
    , CustomerAccountContact.CUST_ACCOUNT_ROLE_ID
    , CustomerAccountContact.CUST_ACCT_SITE_ID
    , CustomerAccountContact.PRIMARY_FLAG
    , CustomerAccountContact.RELATIONSHIP_ID
    , OrganizationContact.contact_number
    FROM
      HZ_CUST_ACCOUNT_ROLES CustomerAccountContact
    , HZ_PARTIES            ContactPersonParty
    , HZ_ORG_CONTACTS       OrganizationContact
    , HZ_RELATIONSHIPS      Relationship
    WHERE
      CustomerAccountContact.CONTACT_PERSON_ID   = ContactPersonParty.PARTY_ID
      AND 1                                      =1
      AND CustomerAccountContact.STATUS          = 'A'
      AND CustomerAccountContact.RELATIONSHIP_ID = Relationship.RELATIONSHIP_ID(+)
      AND Relationship.RELATIONSHIP_ID           = OrganizationContact.PARTY_RELATIONSHIP_ID(+)
  )
, Contact_Point AS 
(
            SELECT
              ContactPoint.CONTACT_POINT_ID
            , ContactPoint.CONTACT_POINT_TYPE
            , (DECODE(ContactPoint.CONTACT_POINT_TYPE
                      , 'EMAIL', ContactPoint.EMAIL_ADDRESS
                      , 'WEB', ContactPoint.URL
                      , 'PHONE' , ContactPoint.RAW_PHONE_NUMBER
                      , 'INSTANT_MESSAGING', ContactPoint.INSTANT_MESSAGING_ADDRESS
                      , NULL)) AS CONTACT_POINT_VALUE
            , ContactPoint.OWNER_TABLE_ID
            , ContactPoint.RELATIONSHIP_ID
            , RelationshipType.RELATIONSHIP_TYPE_ID
            , RelationshipType.ROLE
            FROM
              HZ_CONTACT_POINTS     ContactPoint
            , HZ_RELATIONSHIPS      Relationship
            , HZ_RELATIONSHIP_TYPES RelationshipType
            WHERE
              (
                (
                  ContactPoint.OWNER_TABLE_ID        = Relationship.SUBJECT_ID
                  AND ContactPoint.RELATIONSHIP_ID   = Relationship.RELATIONSHIP_ID
                  AND Relationship.RELATIONSHIP_TYPE = RelationshipType.RELATIONSHIP_TYPE(+)
                  AND Relationship.OBJECT_TYPE       = RelationshipType.OBJECT_TYPE(+)
                  AND Relationship.RELATIONSHIP_CODE = RelationshipType.FORWARD_REL_CODE(+)
                  AND Relationship.SUBJECT_TYPE      = RelationshipType.SUBJECT_TYPE(+)
                )
                AND
                (
                  (
                    1=1
                  )
                )
              )
              AND
              (
                (
                  (
                    ContactPoint.OWNER_TABLE_NAME = 'HZ_PARTIES'
                  )
                  AND
                  (
                    ContactPoint.RELATIONSHIP_ID IS NOT NULL
                  )
                )
              )
          )

select distinct 
  hai.SOURCE_SYSTEM                                     Source_System_customer
, hp.PARTY_NUMBER                                       Customer_Number
, hps.ORIG_SYSTEM_REFERENCE                             Customer_Source_Reference
, hp.party_name                                         Customer_Name
, NVL(hps.DUNS_NUMBER_C,hp.DUNS_NUMBER_C)               DUNS_Number
, hp.JGZZ_FISCAL_CODE                                   Taxpayer_ID
, hcsa.TAX_REFERENCE                                    Taxpayer_Registration_Number
, hp.GSA_INDICATOR_FLAG                                 Customer_GSA_Indicator
, hca.ACCOUNT_NUMBER                                    Account_Number_cust
, hai.PARENT_ACC_PTY_SRC_SYSTEM_REF                     Account_Source_Reference
, hca.ACCOUNT_NAME                                      Account_Description
, hca.CUSTOMER_TYPE                                     Account_Type
, to_char(hca.Account_Established_Date,'mm/dd/yyyy')    Account_Established_Date
, hca.CUSTOMER_CLASS_CODE                               Customer_Class
, CP.NAME                                            AS Customer_Profile_Class
, hps.PARTY_SITE_NUMBER                                 Site_Number_cust
, hcsa.ORIG_SYSTEM_REFERENCE                            Site_Source_Reference
, hps.PARTY_SITE_NAME                                   Site_Name
, NULL                                               AS Account_Address_Set
, hl.ORIG_SYSTEM_REFERENCE                              Location_Source_Reference
, hl.ADDRESS1                                           Address_Line_1
, hl.ADDRESS2                                           Address_Line_2
, hps.MAILSTOP                                          Mail_Stop
, hl.ADDRESS3                                           Address_Line_3
, hl.ADDRESS4                                           Address_Line_4
, hl.BUILDING                                           Building
, hl.FLOOR_NUMBER                                       Floor_Number
, hl.HOUSE_TYPE                                         Type_of_House
, hai.ADDR_ELEMENT_ATTRIBUTE1                           Additional_Address_Attribute_1
, hai.ADDR_ELEMENT_ATTRIBUTE2                           Additional_Address_Attribute_2
, hai.ADDR_ELEMENT_ATTRIBUTE3                           Additional_Address_Attribute_3
, hai.ADDR_ELEMENT_ATTRIBUTE4                           Additional_Address_Attribute_4
, hai.ADDR_ELEMENT_ATTRIBUTE5                           Additional_Address_Attribute_5
, hl.city                                               City
, hl.State                                              State
, hp.PROVINCE                                           Province
, hl.POSTAL_CODE                                        Postal_Code
, hl.POSTAL_PLUS4_CODE                                  Postal_Code_Extension
, hl.COUNTY                                             County
, hl.Country                                            Country_cust
, hl.ADDRESS_LINES_PHONETIC                             Phonetic_Address_Line
, NULL                                               AS Address_Description
, hl.SHORT_DESCRIPTION                                  Short_Description
, hl.TIMEZONE_CODE                                      Time_Zone_Code
, hl.SALES_TAX_GEOCODE                                  Sales_Tax_Geocode
, hl.SALES_TAX_INSIDE_CITY_LIMITS                       Sales_Tax_Inside_City_Limits
, hps.IDENTIFYING_ADDRESS_FLAG                          Identifying_Address
, hps.PARTY_SITE_LANGUAGE                               Site_Language
, hcaa.TRANSLATED_CUSTOMER_NAME                         Translated_Customer_Name
, hcsa. ORIG_SYSTEM_REFERENCE                        AS Site_Purpose_Source_Reference
, hcsa.SITE_USE_CODE                                    Purpose
, NULL                                               AS Site_Purpose_Primary_Indicator
, hcsa.LOCATION                                         Site
, hcaa.BILL_TO_FLAG                                     Bill_to_Site
, NULL                                               AS Payment_Method
, NULL                                               AS Primary_Payment_Method_Indicator
, hca.ATTRIBUTE_CATEGORY                                Customer_Account_Descriptive_Flexfield_Context_Prompt
, hca.ATTRIBUTE1                                        Customer_Account_Descriptive_Flexfield_Segment_1
, hca.ATTRIBUTE2                                        Customer_Account_Descriptive_Flexfield_Segment_2
, hca.ATTRIBUTE3                                        Customer_Account_Descriptive_Flexfield_Segment_3
, hca.ATTRIBUTE4                                        Customer_Account_Descriptive_Flexfield_Segment_4
, hca.ATTRIBUTE5                                        Customer_Account_Descriptive_Flexfield_Segment_5
, hca.ATTRIBUTE6                                        Customer_Account_Descriptive_Flexfield_Segment_6
, hca.ATTRIBUTE7                                        Customer_Account_Descriptive_Flexfield_Segment_7
, hca.ATTRIBUTE8                                        Customer_Account_Descriptive_Flexfield_Segment_8
, hca.ATTRIBUTE9                                        Customer_Account_Descriptive_Flexfield_Segment_9
, hca.ATTRIBUTE10                                       Customer_Account_Descriptive_Flexfield_Segment_10
, hca.ATTRIBUTE11                                       Customer_Account_Descriptive_Flexfield_Segment_11
, hca.ATTRIBUTE12                                       Customer_Account_Descriptive_Flexfield_Segment_12
, hca.ATTRIBUTE13                                       Customer_Account_Descriptive_Flexfield_Segment_13
, hca.ATTRIBUTE14                                       Customer_Account_Descriptive_Flexfield_Segment_14
, hca.ATTRIBUTE15                                       Customer_Account_Descriptive_Flexfield_Segment_15
, hca.ATTRIBUTE16                                       Customer_Account_Descriptive_Flexfield_Segment_16
, hca.ATTRIBUTE17                                       Customer_Account_Descriptive_Flexfield_Segment_17
, hca.ATTRIBUTE18                                       Customer_Account_Descriptive_Flexfield_Segment_18
, hca.ATTRIBUTE19                                       Customer_Account_Descriptive_Flexfield_Segment_19
, hca.ATTRIBUTE20                                       Customer_Account_Descriptive_Flexfield_Segment_20
, NULL                                               AS Customer_Account_Descriptive_Flexfield_Segment_21
, NULL                                               AS Customer_Account_Descriptive_Flexfield_Segment_22
, NULL                                               AS Customer_Account_Descriptive_Flexfield_Segment_23
, NULL                                               AS Customer_Account_Descriptive_Flexfield_Segment_24
, NULL                                               AS Customer_Account_Descriptive_Flexfield_Segment_25
, NULL                                               AS Customer_Account_Descriptive_Flexfield_Segment_26
, NULL                                               AS Customer_Account_Descriptive_Flexfield_Segment_27
, NULL                                               AS Customer_Account_Descriptive_Flexfield_Segment_28
, NULL                                               AS Customer_Account_Descriptive_Flexfield_Segment_29
, NULL                                               AS Customer_Account_Descriptive_Flexfield_Segment_30
, hca.ORIG_SYSTEM_REFERENCE                             Source_System_contacts
, hca.ACCOUNT_NUMBER                                    Account_Number_contacts
, HPI.contact_number                                    Site_Number_contacts
, Null                                                  Person_Number --need clarification from front end  hp.PARTY_NUMBER
, hps.ORIG_SYSTEM_REFERENCE                             Person_Source_Reference
, NULL                                               AS Salutary_Introduction
, hpi.PERSON_FIRST_NAME                                 First_Name
, hpi.PERSON_MIDDLE_NAME                                Middle_Name
, hpi.PERSON_LAST_NAME                                  Last_Name
, Null                                               AS Last_Name_Prefix
, hpi.PERSON_NAME_SUFFIX                                Suffix
, NULL                                               AS Previous_Last_Name
, NULL                                               AS Academic_Title
, NULL                                               AS Title
, NULL                                               AS Initials
, NULL                                               AS Primary_Contact_Indicator --primary_flag
  -- , hpi.DEPARTMENT                                        Department
  -- , hpi.JOB_TITLE                                         Job_Title
, NULL AS Responsibility_Type
, NULL AS Primary_Responsibility_Indicator --primary_flag
  -- , hpi.PHONE_COUNTRY_CODE                                Phone_Country_Code
  -- , hpi.PHONE_AREA_CODE                                   Phone_Area_Code
  -- , hpi.PHONE_NUMBER                                      Phone_Number
  -- , hpi.PHONE_EXTENSION                                   Phone_Extension
, NULL AS Primary_Phone_Indicator --primary_flag
, NULL AS Phone_Purpose
  -- , hpi.RAW_PHONE_NUMBER                                  Unformatted_Phone_Number
, hl.TIMEZONE_CODE Phone_Time_Zone
  -- , hpi.PHONE_COUNTRY_CODE                                Mobile_Phone_Country_Code
  -- , hpi.PHONE_AREA_CODE                                   Mobile_Phone_Area_Code
  -- , hpi.PHONE_AREA_CODE                                   Mobile_Phone_Number
, NULL AS Primary_Mobile_Phone_Indicator
, NULL AS Mobile_Phone_Purpose
  -- , hpi.RAW_PHONE_NUMBER                                  Unformatted_Mobile_Phone_Number
, hl.TIMEZONE_CODE Mobile_Phone_Time_Zone
  -- , hpi.EMAIL_ADDRESS                                     EMail_Address
, NULL                       AS Primary_EMail_Indicator
, NULL                       AS EMail_Purpose
, NULL                       AS Social_Network
, NULL                       AS Social_Network_Type
, NULL                       AS Primary_Social_Network_Indicator
, NULL                       AS Social_Network_Purpose
, hp.URL                        Web_URL
, NULL                       AS Primary_Web_URL_Indicator
, NULL                       AS Web_URL_Purpose
, hca.ORIG_SYSTEM_REFERENCE     Source_System_refernce
, hca.ACCOUNT_NUMBER            Account_Number_reference
, hps.PARTY_SITE_NUMBER         Site_Number_reference
, hcsa.ORIG_SYSTEM_REFERENCE    Site_Purpose_Source_Reference_bill_to
, NULL                       AS Business_Unit_ID
, NULL                       AS Reference_Account_Type
, NULL                       AS Accounting_Flexfield_Segment_1
, NULL                       AS Accounting_Flexfield_Segment_2
, NULL                       AS Accounting_Flexfield_Segment_3
, NULL                       AS Accounting_Flexfield_Segment_4
, NULL                       AS Accounting_Flexfield_Segment_5
, NULL                       AS Accounting_Flexfield_Segment_6
, NULL                       AS Accounting_Flexfield_Segment_7
, NULL                       AS Accounting_Flexfield_Segment_8
, NULL                       AS Accounting_Flexfield_Segment_9
, NULL                       AS Accounting_Flexfield_Segment_10
, NULL                       AS Accounting_Flexfield_Segment_11
, NULL                       AS Accounting_Flexfield_Segment_12
, NULL                       AS Accounting_Flexfield_Segment_13
, NULL                       AS Accounting_Flexfield_Segment_14
, NULL                       AS Accounting_Flexfield_Segment_15
, NULL                       AS Accounting_Flexfield_Segment_16
, NULL                       AS Accounting_Flexfield_Segment_17
, NULL                       AS Accounting_Flexfield_Segment_18
, NULL                       AS Accounting_Flexfield_Segment_19
, NULL                       AS Accounting_Flexfield_Segment_20
, NULL                       AS Accounting_Flexfield_Segment_21
, NULL                       AS Accounting_Flexfield_Segment_22
, NULL                       AS Accounting_Flexfield_Segment_23
, NULL                       AS Accounting_Flexfield_Segment_24
, NULL                       AS Accounting_Flexfield_Segment_25
, NULL                       AS Accounting_Flexfield_Segment_26
, NULL                       AS Accounting_Flexfield_Segment_27
, NULL                       AS Accounting_Flexfield_Segment_28
, NULL                       AS Accounting_Flexfield_Segment_29
, NULL                       AS Accounting_Flexfield_Segment_30
, hca.ORIG_SYSTEM_REFERENCE     Source_System_banks
, NULL                          Account_Number_bank
, NULL                          Site_Number_bank
, iby.COUNTRY_CODE              Country_bank
, iby.BANK_NAME                 Bank_Name
, iby.BANK_NUMBER               Bank_Number
, iby.BANK_ACCOUNT_NUM          Bank_Account_Number
, iby.BANK_ACCOUNT_NAME         Bank_Account_Name
, NULL                       AS Bank_Account_Primary_Indicator
, iby.CURRENCY_CODE             Bank_Account_Currency
, iby.DESCRIPTION               Bank_Account_Description
, iby.CHECK_DIGITS              Bank_Account_Check_Digits
, iby.BANK_BRANCH_NAME          Branch_Name
, iby.BRANCH_NUMBER             Branch_Number
, NULL                       AS Bank_Branch_EFT_User_Number
, iby.ATTRIBUTE_CATEGORY        Customer_Bank_Account_Context_Prompt
, iby.ATTRIBUTE1                Customer_Bank_Account_Descriptive_Flexfield_Segment_1
, iby.ATTRIBUTE2                Customer_Bank_Account_Descriptive_Flexfield_Segment_2
, iby.ATTRIBUTE3                Customer_Bank_Account_Descriptive_Flexfield_Segment_3
, iby.ATTRIBUTE4                Customer_Bank_Account_Descriptive_Flexfield_Segment_4
, iby.ATTRIBUTE5                Customer_Bank_Account_Descriptive_Flexfield_Segment_5
, iby.ATTRIBUTE6                Customer_Bank_Account_Descriptive_Flexfield_Segment_6
, iby.ATTRIBUTE7                Customer_Bank_Account_Descriptive_Flexfield_Segment_7
, iby.ATTRIBUTE8                Customer_Bank_Account_Descriptive_Flexfield_Segment_8
, iby.ATTRIBUTE9                Customer_Bank_Account_Descriptive_Flexfield_Segment_9
, iby.ATTRIBUTE10               Customer_Bank_Account_Descriptive_Flexfield_Segment_10
, iby.ATTRIBUTE11               Customer_Bank_Account_Descriptive_Flexfield_Segment_11
, iby.ATTRIBUTE12               Customer_Bank_Account_Descriptive_Flexfield_Segment_12
, iby.ATTRIBUTE13               Customer_Bank_Account_Descriptive_Flexfield_Segment_13
, iby.ATTRIBUTE14               Customer_Bank_Account_Descriptive_Flexfield_Segment_14
, iby.ATTRIBUTE15               Customer_Bank_Account_Descriptive_Flexfield_Segment_15

, cnt_pt.CONTACT_POINT_TYPE
FROM
  HZ_CUST_ACCOUNTS       hca
, HZ_PARTIES             hp
, Contact_details        hpi
, HZ_PARTY_SITES         hps
, HZ_LOCATIONS           hl
, hz_cust_acct_sites_all hcaa
, hz_cust_site_uses_all  hcsa
, HZ_ACCOUNTS_INT        hai
, BANK_DETAILS           iby
, Cust_profile           CP
,  Contact_Point Cnt_pt
WHERE
  1                   =1
  AND hca.party_id    =hp.party_id
  AND hps.LOCATION_ID =hl.LOCATION_ID
  -- AND hp.party_id           = hpi.party_id(+)
  AND hp.party_id            =hps.party_id
  AND hca.CUST_ACCOUNT_ID    =hcaa.CUST_ACCOUNT_ID
  AND hca.CUST_ACCOUNT_ID    =cp.PROF_CUST_ACCOUNT_ID(+)
  AND hcaa.CUST_ACCT_SITE_ID =hcsa.CUST_ACCT_SITE_ID(+)
  and hca.party_id           = hai.party_id(+)
  AND NVL(hca.STATUS,'A')    ='A'
  AND NVL(hcsa.STATUS,'A')   ='A'
  AND hp.party_id            =iby.party_id(+)
  AND hps.PARTY_SITE_NUMBER  = '51212'
  and hca.ACCOUNT_NUMBER     = '<ACCOUNT_NUMBER>'
  AND hcaa.CUST_ACCT_SITE_ID = hpi.CUST_ACCT_SITE_ID(+)
              AND HPI.RELATIONSHIP_ID        = Cnt_pt.RELATIONSHIP_ID(+)
            AND HPI.CONTACT_PERSON_ID      = Cnt_pt.OWNER_TABLE_ID(+)