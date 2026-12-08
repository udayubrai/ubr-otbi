-- ============================================================
-- REPORT  : Banks Tax (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : FND_LOOKUP_VALUES_TL, HZ_ACCOUNTS_INT, HZ_CONTACT_POINTS, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_PROFILE_CLASSES, HZ_CUST_SITE_USES_ALL, HZ_CUSTOMER_PROFILES_F, HZ_LOCATIONS, HZ_ORG_CONTACTS, HZ_ORGANIZATION_PROFILES, HZ_PARTIES, HZ_PARTY_SITES, HZ_RELATIONSHIP_TYPES, HZ_RELATIONSHIPS, IBY_EXT_BANK_ACCOUNTS, IBY_EXTERNAL_PAYERS_ALL, IBY_PMT_INSTR_USES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 593.sql (last saved 2025-07-28)
-- FAMILY  : F057 (variant)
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
      BankAccount.COUNTRY_CODE
    , Bank.ORGANIZATION_NAME BANK_NAME
    , Bank.PARTY_NUMBER BANK_NUMBER
    , BankAccount.BANK_ACCOUNT_NUM
    , BankAccount.BANK_ACCOUNT_NAME
    , BankAccount.CURRENCY_CODE
    , BankAccount.DESCRIPTION
    , BankAccount.CHECK_DIGITS
    , BankBranch.ORGANIZATION_NAME BANK_BRANCH_NAME
    , BankBranch.PARTY_NUMBER BRANCH_NUMBER
    , BankAccount.ATTRIBUTE_CATEGORY
    , BankAccount.ATTRIBUTE1
    , BankAccount.ATTRIBUTE2
    , BankAccount.ATTRIBUTE3
    , BankAccount.ATTRIBUTE4
    , BankAccount.ATTRIBUTE5
    , BankAccount.ATTRIBUTE6
    , BankAccount.ATTRIBUTE7
    , BankAccount.ATTRIBUTE8
    , BankAccount.ATTRIBUTE9
    , BankAccount.ATTRIBUTE10
    , BankAccount.ATTRIBUTE11
    , BankAccount.ATTRIBUTE12
    , BankAccount.ATTRIBUTE13
    , BankAccount.ATTRIBUTE14
    , BankAccount.ATTRIBUTE15
    , Payers.ACCT_SITE_USE_ID
    , USE.PRIMARY_FLAG
    , BankBranchContact.EFT_USER_NUMBER
    FROM
      IBY_PMT_INSTR_USES_ALL   Use
    , IBY_EXTERNAL_PAYERS_ALL  Payers
    , IBY_EXT_BANK_ACCOUNTS    BankAccount
    , HZ_ORGANIZATION_PROFILES BankBranch
    , HZ_ORGANIZATION_PROFILES Bank
    , HZ_CONTACT_POINTS        BankBranchContact
    WHERE
      Use.EXT_PMT_PARTY_ID                  = Payers.EXT_PAYER_ID(+)
      AND Use.INSTRUMENT_ID                 = BankAccount.EXT_BANK_ACCOUNT_ID(+)
      AND BankAccount.BRANCH_ID             = BankBranch.PARTY_ID(+)
      AND BankAccount.BANK_ID               = Bank.PARTY_ID
      AND Use.INSTRUMENT_TYPE               = 'BANKACCOUNT'
      AND Use.PAYMENT_FLOW                  = 'FUNDS_CAPTURE'
      AND Payers.ACCT_SITE_USE_ID IS NOT NULL
      AND BankAccount.BANK_ID               = BankBranchContact.OWNER_TABLE_ID(+)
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
      -- , (DECODE(ContactPoint.CONTACT_POINT_TYPE
      -- , 'EMAIL', ContactPoint.EMAIL_ADDRESS
      -- , 'WEB', ContactPoint.URL
      -- , 'PHONE' , ContactPoint.RAW_PHONE_NUMBER
      -- , 'INSTANT_MESSAGING', ContactPoint.INSTANT_MESSAGING_ADDRESS
      -- , NULL)) AS CONTACT_POINT_VALUE
    , ContactPoint.OWNER_TABLE_ID
    , ContactPoint.RELATIONSHIP_ID
    , RelationshipType.RELATIONSHIP_TYPE_ID
    , RelationshipType.ROLE
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='PHONE'
            and ContactPoint.PHONE_LINE_TYPE  ='MOBILE'
            THEN ContactPoint.PHONE_AREA_CODE
        end
      )
      MOBILE_AREA_CODE
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='PHONE'
            and ContactPoint.PHONE_LINE_TYPE  ='MOBILE'
            THEN ContactPoint.PHONE_COUNTRY_CODE
        end
      )
      MOBILE_COUNTRY_CODE
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='PHONE'
            and ContactPoint.PHONE_LINE_TYPE  ='MOBILE'
            THEN ContactPoint.PHONE_NUMBER
        end
      )
      MOBILE_NUMBER
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='PHONE'
            and ContactPoint.PHONE_LINE_TYPE  ='MOBILE'
            THEN ContactPoint.CONTACT_POINT_PURPOSE
        end
      )
      MOBILE_CONTACT_POINT_PURPOSE
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='PHONE'
            and ContactPoint.PHONE_LINE_TYPE  ='MOBILE'
            THEN ContactPoint.PRIMARY_BY_PURPOSE
        end
      )
      MOBILE_PRIMARY_BY_PURPOSE
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='PHONE'
            and ContactPoint.PHONE_LINE_TYPE  ='MOBILE'
            THEN ContactPoint.PHONE_EXTENSION
        end
      )
      MOBILE_EXTENSION
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='PHONE'
            and ContactPoint.PHONE_LINE_TYPE  ='MOBILE'
            THEN ContactPoint.RAW_PHONE_NUMBER
        end
      )
      Unformatted_Mobile_Phone_Number
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='PHONE'
            and ContactPoint.PHONE_LINE_TYPE  ='GEN'
            THEN ContactPoint.RAW_PHONE_NUMBER
        end
      )
      Unformatted_Phone_Number
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='PHONE'
            and ContactPoint.PHONE_LINE_TYPE  ='GEN'
            THEN ContactPoint.PHONE_AREA_CODE
        end
      )
      PHONE_AREA_CODE
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='PHONE'
            and ContactPoint.PHONE_LINE_TYPE  ='GEN'
            THEN ContactPoint.PHONE_NUMBER
        end
      )
      PHONE_NUMBER
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='PHONE'
            and ContactPoint.PHONE_LINE_TYPE  ='GEN'
            THEN ContactPoint.PHONE_EXTENSION
        end
      )
      PHONE_EXTENSION
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='PHONE'
            and ContactPoint.PHONE_LINE_TYPE  ='GEN'
            THEN ContactPoint.PRIMARY_BY_PURPOSE
        end
      )
      PRIMARY_BY_PURPOSE
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='PHONE'
            and ContactPoint.PHONE_LINE_TYPE  ='GEN'
            THEN ContactPoint.CONTACT_POINT_PURPOSE
        end
      )
      CONTACT_POINT_PURPOSE
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='PHONE'
            and ContactPoint.PHONE_LINE_TYPE  ='GEN'
            THEN ContactPoint.PHONE_COUNTRY_CODE
        end
      )
      PHONE_COUNTRY_CODE
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='EMAIL'
            THEN ContactPoint.EMAIL_ADDRESS
        end
      )
      EMail_Address
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='EMAIL'
            THEN ContactPoint.PRIMARY_FLAG
        end
      )
      EMail_PRIMARY_FLAG
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='EMAIL'
            THEN ContactPoint.PRIMARY_BY_PURPOSE
        end
      )
      EMail_PRIMARY_BY_PURPOSE
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='WEB'
            THEN ContactPoint.URL
        end
      )
      URL
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='WEB'
            THEN ContactPoint.PRIMARY_FLAG
        end
      )
      URL_PRIMARY_FLAG
    ,
      (
        case
          when ContactPoint.CONTACT_POINT_TYPE='WEB'
            THEN ContactPoint.PRIMARY_BY_PURPOSE
        end
      )
      URL_PRIMARY_BY_PURPOSE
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
          and ContactPoint.STATUS            = 'A'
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
, Account_Site_Contacts_details AS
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
    , CustomerAccountContact.CUST_ACCOUNT_ROLE_ID
    , CustomerAccountContact.CUST_ACCT_SITE_ID
    , CustomerAccountContact.ORIG_SYSTEM_REFERENCE
    , OrganizationContact.CONTACT_NUMBER
    , OrganizationContact.JOB_TITLE_CODE
    , OrganizationContact.ORG_CONTACT_ID
    , Relationship.RELATIONSHIP_ID
    , CustomerAccountContact.PRIMARY_FLAG
    , CustomerAccountContact.ROLE_TYPE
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
        , Responsibility.RESPONSIBILITY_TYPE  RESPTYPE
        , Lookup.MEANING                      PRIMERESP
        , Lookup.LANGUAGE                     LANG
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
, hcsa.ORIG_SYSTEM_REFERENCE                         AS Site_Purpose_Source_Reference
, hcsa.SITE_USE_CODE                                    Purpose
, hcsa.PRIMARY_FLAG                                  AS Site_Purpose_Primary_Indicator
, hcsa.LOCATION                                         Site
, hcaa.BILL_TO_FLAG                                     Bill_to_Site
, NULL                                               AS Payment_Method                   --not availabale
, NULL                                               AS Primary_Payment_Method_Indicator --not availabale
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
, hca.ORIG_SYSTEM_REFERENCE                          AS Source_System_contacts
, hca.ACCOUNT_NUMBER                                 AS Account_Number_contacts
, hps.PARTY_SITE_NUMBER                              AS Site_Number_contacts
, HPI.CONTACT_NUMBER                                 AS Person_Number --need clarification from front end  hp.PARTY_NUMBER
, HPI.ORIG_SYSTEM_REFERENCE                          AS Person_Source_Reference
, HPI.SALUTATION                                     AS Salutary_Introduction
, hpi.PERSON_FIRST_NAME                              AS First_Name
, hpi.PERSON_MIDDLE_NAME                             AS Middle_Name
, hpi.PERSON_LAST_NAME                               AS Last_Name
, HPI.PERSON_LAST_NAME_PREFIX                        AS Last_Name_Prefix
, hpi.PERSON_NAME_SUFFIX                             AS Suffix
, HPI.PERSON_PREVIOUS_LAST_NAME                      AS Previous_Last_Name
, HPI.PERSON_ACADEMIC_TITLE                          AS Academic_Title
, HPI.PERSON_TITLE                                   AS Title
, NULL                                               AS Initials
, HPI.PRIMARY_FLAG                                   AS Primary_Contact_Indicator --primary_flag
, NULL                                               AS Department
, hpi.JOB_TITLE_CODE                                 AS Job_Title
, RSY.RESP_TYPE                                      AS Responsibility_Type
, RSY.PRIMARY_RESP                                   AS Primary_Responsibility_Indicator --primary_flag
, Cnt_pt.PHONE_COUNTRY_CODE                          AS Phone_Country_Code
, Cnt_pt.PHONE_AREA_CODE                             AS Phone_Area_Code
, Cnt_pt.PHONE_NUMBER                                AS Phone_Number
, Cnt_pt.PHONE_EXTENSION                             AS Phone_Extension
, Cnt_pt.PRIMARY_BY_PURPOSE                          AS Primary_Phone_Indicator --primary_flag
, Cnt_pt.CONTACT_POINT_PURPOSE                       AS Phone_Purpose
, Cnt_pt.Unformatted_Phone_Number                    AS Unformatted_Phone_Number
, hl.TIMEZONE_CODE                                   AS Phone_Time_Zone
, Cnt_pt.Mobile_COUNTRY_CODE                         AS Mobile_Phone_Country_Code
, Cnt_pt.Mobile_AREA_CODE                            AS Mobile_Phone_Area_Code
, Cnt_pt.MOBILE_NUMBER                               AS Mobile_Phone_Number
, Cnt_pt.Mobile_PRIMARY_BY_PURPOSE                   AS Primary_Mobile_Phone_Indicator
, Cnt_pt.Mobile_CONTACT_POINT_PURPOSE                AS Mobile_Phone_Purpose
, Cnt_pt.Unformatted_Mobile_Phone_Number             AS Unformatted_Mobile_Phone_Number
, hl.TIMEZONE_CODE                                   AS Mobile_Phone_Time_Zone
, Cnt_pt.EMail_Address                               AS EMail_Address
, Cnt_pt.EMail_PRIMARY_FLAG                          AS Primary_EMail_Indicator
, Cnt_pt.EMail_PRIMARY_BY_PURPOSE                    AS EMail_Purpose
, NULL                                               AS Social_Network
, NULL                                               AS Social_Network_Type
, NULL                                               AS Primary_Social_Network_Indicator
, NULL                                               AS Social_Network_Purpose
, Cnt_pt.URL                                         AS Web_URL
, Cnt_pt.URL_PRIMARY_FLAG                            AS Primary_Web_URL_Indicator
, Cnt_pt.URL_PRIMARY_BY_PURPOSE                      AS Web_URL_Purpose
, hca.ORIG_SYSTEM_REFERENCE                          AS Source_System_refernce
, hca.ACCOUNT_NUMBER                                 AS Account_Number_reference
, hps.PARTY_SITE_NUMBER                              AS Site_Number_reference
, hcsa.ORIG_SYSTEM_REFERENCE                         AS Site_Purpose_Source_Reference_bill_to
, NULL                                               AS Business_Unit_ID
, NULL                                               AS Reference_Account_Type
, NULL                                               AS Accounting_Flexfield_Segment_1
, NULL                                               AS Accounting_Flexfield_Segment_2
, NULL                                               AS Accounting_Flexfield_Segment_3
, NULL                                               AS Accounting_Flexfield_Segment_4
, NULL                                               AS Accounting_Flexfield_Segment_5
, NULL                                               AS Accounting_Flexfield_Segment_6
, NULL                                               AS Accounting_Flexfield_Segment_7
, NULL                                               AS Accounting_Flexfield_Segment_8
, NULL                                               AS Accounting_Flexfield_Segment_9
, NULL                                               AS Accounting_Flexfield_Segment_10
, NULL                                               AS Accounting_Flexfield_Segment_11
, NULL                                               AS Accounting_Flexfield_Segment_12
, NULL                                               AS Accounting_Flexfield_Segment_13
, NULL                                               AS Accounting_Flexfield_Segment_14
, NULL                                               AS Accounting_Flexfield_Segment_15
, NULL                                               AS Accounting_Flexfield_Segment_16
, NULL                                               AS Accounting_Flexfield_Segment_17
, NULL                                               AS Accounting_Flexfield_Segment_18
, NULL                                               AS Accounting_Flexfield_Segment_19
, NULL                                               AS Accounting_Flexfield_Segment_20
, NULL                                               AS Accounting_Flexfield_Segment_21
, NULL                                               AS Accounting_Flexfield_Segment_22
, NULL                                               AS Accounting_Flexfield_Segment_23
, NULL                                               AS Accounting_Flexfield_Segment_24
, NULL                                               AS Accounting_Flexfield_Segment_25
, NULL                                               AS Accounting_Flexfield_Segment_26
, NULL                                               AS Accounting_Flexfield_Segment_27
, NULL                                               AS Accounting_Flexfield_Segment_28
, NULL                                               AS Accounting_Flexfield_Segment_29
, NULL                                               AS Accounting_Flexfield_Segment_30
, NULL                                               AS Source_System_banks
, hca.ACCOUNT_NUMBER                                 AS Account_Number_bank
, hps.PARTY_SITE_NUMBER                              AS Site_Number_bank
, iby.COUNTRY_CODE                                   AS Country_bank
, iby.BANK_NAME                                      AS Bank_Name
, iby.BANK_NUMBER                                    AS Bank_Number
, iby.BANK_ACCOUNT_NUM                               AS Bank_Account_Number
, iby.BANK_ACCOUNT_NAME                              AS Bank_Account_Name
, iby.PRIMARY_FLAG                                   AS Bank_Account_Primary_Indicator
, iby.CURRENCY_CODE                                  AS Bank_Account_Currency
, iby.DESCRIPTION                                    AS Bank_Account_Description
, iby.CHECK_DIGITS                                   AS Bank_Account_Check_Digits
, iby.BANK_BRANCH_NAME                               AS Branch_Name
, iby.BRANCH_NUMBER                                  AS Branch_Number
, iby.EFT_USER_NUMBER                                AS Bank_Branch_EFT_User_Number
, iby.ATTRIBUTE_CATEGORY                             AS Customer_Bank_Account_Context_Prompt
, iby.ATTRIBUTE1                                     AS Customer_Bank_Account_Descriptive_Flexfield_Segment_1
, iby.ATTRIBUTE2                                     AS Customer_Bank_Account_Descriptive_Flexfield_Segment_2
, iby.ATTRIBUTE3                                     AS Customer_Bank_Account_Descriptive_Flexfield_Segment_3
, iby.ATTRIBUTE4                                     AS Customer_Bank_Account_Descriptive_Flexfield_Segment_4
, iby.ATTRIBUTE5                                     AS Customer_Bank_Account_Descriptive_Flexfield_Segment_5
, iby.ATTRIBUTE6                                     AS Customer_Bank_Account_Descriptive_Flexfield_Segment_6
, iby.ATTRIBUTE7                                     AS Customer_Bank_Account_Descriptive_Flexfield_Segment_7
, iby.ATTRIBUTE8                                     AS Customer_Bank_Account_Descriptive_Flexfield_Segment_8
, iby.ATTRIBUTE9                                     AS Customer_Bank_Account_Descriptive_Flexfield_Segment_9
, iby.ATTRIBUTE10                                    AS Customer_Bank_Account_Descriptive_Flexfield_Segment_10
, iby.ATTRIBUTE11                                    AS Customer_Bank_Account_Descriptive_Flexfield_Segment_11
, iby.ATTRIBUTE12                                    AS Customer_Bank_Account_Descriptive_Flexfield_Segment_12
, iby.ATTRIBUTE13                                    AS Customer_Bank_Account_Descriptive_Flexfield_Segment_13
, iby.ATTRIBUTE14                                    AS Customer_Bank_Account_Descriptive_Flexfield_Segment_14
, iby.ATTRIBUTE15                                    AS Customer_Bank_Account_Descriptive_Flexfield_Segment_15
  -- , cnt_pt.CONTACT_POINT_TYPE
  , hcaa.CUST_ACCT_SITE_ID
FROM
  HZ_CUST_ACCOUNTS              hca
, HZ_PARTIES                    hp
, Account_Site_Contacts_details hpi
, HZ_PARTY_SITES                hps
, HZ_LOCATIONS                  hl
, hz_cust_acct_sites_all        hcaa
, hz_cust_site_uses_all         hcsa
, HZ_ACCOUNTS_INT               hai
, BANK_DETAILS                  iby
, Cust_profile                  CP
, Contact_Point                 Cnt_pt
, Responsibility                RSY
WHERE
  1                            = 1
  AND hcsa.SITE_USE_CODE       = 'BILL_TO'
  AND hca.party_id             = hp.party_id
  AND hps.LOCATION_ID          = hl.LOCATION_ID
  AND hp.party_id              = hps.party_id
  AND hca.CUST_ACCOUNT_ID      = hcaa.CUST_ACCOUNT_ID
  AND hca.CUST_ACCOUNT_ID      = cp.PROF_CUST_ACCOUNT_ID(+)
  AND hcaa.CUST_ACCT_SITE_ID   = hcsa.CUST_ACCT_SITE_ID(+)
  and hca.party_id             = hai.party_id(+)
  AND NVL(hca.STATUS,'A')      = 'A'
  AND NVL(hcsa.STATUS,'A')     = 'A'
  AND hcsa.SITE_USE_ID         = iby.ACCT_SITE_USE_ID(+)
  AND hps.PARTY_SITE_NUMBER    = '51212'
  and hca.ACCOUNT_NUMBER       = '<ACCOUNT_NUMBER>'
  and hcaa.SHIP_TO_FLAG        = 'N'
  AND hcaa.BILL_TO_FLAG        = 'P'
  AND HPI.RELATIONSHIP_ID      = Cnt_pt.RELATIONSHIP_ID(+)
  AND HPI.CONTACT_PERSON_ID    = Cnt_pt.OWNER_TABLE_ID(+)
  AND hcaa.CUST_ACCT_SITE_ID   = hpi.CUST_ACCT_SITE_ID(+)
  AND hpi.CUST_ACCOUNT_ROLE_ID = RSY.ROLE_ID(+)