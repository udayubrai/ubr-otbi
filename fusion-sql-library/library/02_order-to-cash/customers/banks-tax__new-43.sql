-- ============================================================
-- REPORT  : Banks Tax (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_ACCOUNTS_INT, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, HZ_PERSONS_INT, IBY_EXT_BANK_ACCOUNTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 43.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : banks, tax
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  hca.ORIG_SYSTEM_REFERENCE        Source_System
, hca.ACCOUNT_NUMBER               Account_Number
, hps.PARTY_SITE_NUMBER            Site_Number
, hp.PARTY_NUMBER                  Person_Number
, hps.ORIG_SYSTEM_REFERENCE        Person_Source_Reference
 , hpi.PERSON_PRE_NAME_ADJUNCT      Salutary_Introduction
, hpi.PERSON_FIRST_NAME            First_Name
, hpi.PERSON_MIDDLE_NAME           Middle_Name
, hpi.PERSON_LAST_NAME             Last_Name
, hpi.PERSON_LAST_NAME_PREFIX      Last_Name_Prefix
, hpi.PERSON_NAME_SUFFIX           Suffix
, hpi.PERSON_PREVIOUS_LAST_NAME    Previous_Last_Name
, hpi.PERSON_ACADEMIC_TITLE        Academic_Title
, hpi.PERSON_TITLE                 Title
, hpi.PERSON_INITIALS              Initials
, NULL                            AS Primary_Contact_Indicator --primary_flag
, hpi.DEPARTMENT                     Department
, hpi.JOB_TITLE                      Job_Title
, NULL                            AS Responsibility_Type
, NULL                            AS Primary_Responsibility_Indicator --primary_flag
, hpi.PHONE_COUNTRY_CODE             Phone_Country_Code
, hpi.PHONE_AREA_CODE                Phone_Area_Code
, hpi.PHONE_NUMBER                   Phone_Number
, hpi.PHONE_EXTENSION                Phone_Extension
, NULL                            AS Primary_Phone_Indicator --primary_flag
, NULL                            AS Phone_Purpose
, hpi.RAW_PHONE_NUMBER               Unformatted_Phone_Number
, hl.TIMEZONE_CODE                   Phone_Time_Zone
, hpi.PHONE_COUNTRY_CODE             Mobile_Phone_Country_Code
, hpi.PHONE_AREA_CODE                Mobile_Phone_Area_Code
, hpi.PHONE_AREA_CODE                Mobile_Phone_Number
, NULL                            AS Primary_Mobile_Phone_Indicator
, NULL                            AS Mobile_Phone_Purpose
, hpi.RAW_PHONE_NUMBER               Unformatted_Mobile_Phone_Number
, hl.TIMEZONE_CODE                   Mobile_Phone_Time_Zone
, hpi.EMAIL_ADDRESS                  EMail_Address 
, NULL                            AS Primary_EMail_Indicator
, NULL                            AS EMail_Purpose
, NULL                            AS Social_Network
, NULL                            AS Social_Network_Type
, NULL                            AS Primary_Social_Network_Indicator
, NULL                            AS Social_Network_Purpose
, hp.URL                             Web_URL
, NULL                            AS Primary_Web_URL_Indicator
, NULL                            AS Web_URL_Purpose
, hca.ACCOUNT_NAME                   Account_Description
, hca.CUSTOMER_TYPE                  Account_Type
, hca.CUSTOMER_CLASS_CODE            Customer_Class
, hca.ATTRIBUTE_CATEGORY             Customer_Account_Descriptive_Flexfield_Context_Prompt
, hca.ATTRIBUTE1                     Customer_Account_Descriptive_Flexfield_Segment_1
, hca.ATTRIBUTE2                     Customer_Account_Descriptive_Flexfield_Segment_2
, hca.ATTRIBUTE3                     Customer_Account_Descriptive_Flexfield_Segment_3
, hca.ATTRIBUTE4                     Customer_Account_Descriptive_Flexfield_Segment_4
, hca.ATTRIBUTE5                     Customer_Account_Descriptive_Flexfield_Segment_5
, hca.ATTRIBUTE6                     Customer_Account_Descriptive_Flexfield_Segment_6
, hca.ATTRIBUTE7                     Customer_Account_Descriptive_Flexfield_Segment_7
, hca.ATTRIBUTE8                     Customer_Account_Descriptive_Flexfield_Segment_8
, hca.ATTRIBUTE9                     Customer_Account_Descriptive_Flexfield_Segment_9
, hca.ATTRIBUTE10                    Customer_Account_Descriptive_Flexfield_Segment_10
, hca.ATTRIBUTE11                    Customer_Account_Descriptive_Flexfield_Segment_11
, hca.ATTRIBUTE12                    Customer_Account_Descriptive_Flexfield_Segment_12
, hca.ATTRIBUTE13                    Customer_Account_Descriptive_Flexfield_Segment_13
, hca.ATTRIBUTE14                    Customer_Account_Descriptive_Flexfield_Segment_14
, hca.ATTRIBUTE15                    Customer_Account_Descriptive_Flexfield_Segment_15
, hca.ATTRIBUTE16                    Customer_Account_Descriptive_Flexfield_Segment_16
, hca.ATTRIBUTE17                    Customer_Account_Descriptive_Flexfield_Segment_17
, hca.ATTRIBUTE18                    Customer_Account_Descriptive_Flexfield_Segment_18
, hca.ATTRIBUTE19                    Customer_Account_Descriptive_Flexfield_Segment_19
, hca.ATTRIBUTE20                    Customer_Account_Descriptive_Flexfield_Segment_20
, hcaa.TRANSLATED_CUSTOMER_NAME      Translated_Customer_Name
, hcaa.BILL_TO_FLAG                  Bill_to_Site
, hcsa.TAX_REFERENCE                 Taxpayer_Registration_Number
, hcsa.ORIG_SYSTEM_REFERENCE         Site_Source_Reference
, hcsa. ORIG_SYSTEM_REFERENCE     AS Site_Purpose_Source_Reference
, hcsa.SITE_USE_CODE                 Purpose
, hcsa.LOCATION                      Site
, hps.IDENTIFYING_ADDRESS_FLAG       Identifying_Address
, hps.PARTY_SITE_LANGUAGE            Site_Language
, hps.MAILSTOP                       Mail_Stop
, hps.PARTY_SITE_NAME                Site_Name
, hps.DUNS_NUMBER_C                  DUNS_Number
, hps.ORIG_SYSTEM_REFERENCE          Customer_Source_Reference
, hl.ORIG_SYSTEM_REFERENCE           Location_Source_Reference
, hl.ADDRESS1                        Address_Line_1
, hl.ADDRESS2                        Address_Line_2
, hl.ADDRESS3                        Address_Line_3
, hl.ADDRESS4                        Address_Line_4
, hl.BUILDING                        Building
, hl.FLOOR_NUMBER                    Floor_Number
, hl.HOUSE_TYPE                      Type_of_House
, hl.city                            City
, hl.State                           State
, hl.POSTAL_CODE                     Postal_Code
, hl.POSTAL_PLUS4_CODE               Postal_Code_Extension
, hl.COUNTY                          County
, hl.Country                         Country
, hl.ADDRESS_LINES_PHONETIC          Phonetic_Address_Line
, hl.SHORT_DESCRIPTION               Short_Description
, hl.TIMEZONE_CODE                   Time_Zone_Code
, hl.SALES_TAX_GEOCODE               Sales_Tax_Geocode
, hl.SALES_TAX_INSIDE_CITY_LIMITS    Sales_Tax_Inside_City_Limits
, hp.party_name                      Customer_Name
, hp.JGZZ_FISCAL_CODE                Taxpayer_ID
, hp.GSA_INDICATOR_FLAG              Customer_GSA_Indicator
, hp.PROVINCE                        Province
 , hai.SOURCE_SYSTEM                    Source_System_party
  , hai.PARENT_ACC_PTY_SRC_SYSTEM_REF    Account_Source_Reference
  , hai.ADDR_ELEMENT_ATTRIBUTE1          Additional_Address_Attribute_1
  , hai.ADDR_ELEMENT_ATTRIBUTE2          Additional_Address_Attribute_2
  , hai.ADDR_ELEMENT_ATTRIBUTE3          Additional_Address_Attribute_3
  , hai.ADDR_ELEMENT_ATTRIBUTE4          Additional_Address_Attribute_4
  , hai.ADDR_ELEMENT_ATTRIBUTE5           Additional_Address_Attribute_5
, iby.COUNTRY_CODE                  bank_Country
  , iby.BANK_NAME                     Bank_Name
  , iby.BANK_NUMBER                   Bank_Number
  , iby.BANK_ACCOUNT_NUM              Bank_Account_Number
  , iby.BANK_ACCOUNT_NAME             Bank_Account_Name
  , iby.CURRENCY_CODE                 Bank_Account_Currency
  , iby.DESCRIPTION                   Bank_Account_Description
  , iby.CHECK_DIGITS                  Bank_Account_Check_Digits
  , iby.BANK_BRANCH_NAME              Branch_Name
  , iby.BRANCH_NUMBER                 Branch_Number
  , iby.ATTRIBUTE_CATEGORY            Customer_Bank_Account_Context_Prompt
  , iby.ATTRIBUTE1                    Customer_Bank_Account_Descriptive_Flexfield_Segment_1
  , iby.ATTRIBUTE2                    Customer_Bank_Account_Descriptive_Flexfield_Segment_2
  , iby.ATTRIBUTE3                    Customer_Bank_Account_Descriptive_Flexfield_Segment_3
  , iby.ATTRIBUTE4                    Customer_Bank_Account_Descriptive_Flexfield_Segment_4
  , iby.ATTRIBUTE5                    Customer_Bank_Account_Descriptive_Flexfield_Segment_5
  , iby.ATTRIBUTE6                    Customer_Bank_Account_Descriptive_Flexfield_Segment_6
  , iby.ATTRIBUTE7                    Customer_Bank_Account_Descriptive_Flexfield_Segment_7
  , iby.ATTRIBUTE8                    Customer_Bank_Account_Descriptive_Flexfield_Segment_8
  , iby.ATTRIBUTE9                    Customer_Bank_Account_Descriptive_Flexfield_Segment_9
  , iby.ATTRIBUTE10                   Customer_Bank_Account_Descriptive_Flexfield_Segment_10
  , iby.ATTRIBUTE11                   Customer_Bank_Account_Descriptive_Flexfield_Segment_11
  , iby.ATTRIBUTE12                   Customer_Bank_Account_Descriptive_Flexfield_Segment_12
  , iby.ATTRIBUTE13                   Customer_Bank_Account_Descriptive_Flexfield_Segment_13
  , iby.ATTRIBUTE14                   Customer_Bank_Account_Descriptive_Flexfield_Segment_14
  , iby.ATTRIBUTE15                   Customer_Bank_Account_Descriptive_Flexfield_Segment_15 
  , hp.party_id
FROM
  HZ_CUST_ACCOUNTS       hca
, HZ_PARTIES             hp
, HZ_PERSONS_INT         hpi
, HZ_PARTY_SITES         hps
, HZ_LOCATIONS           hl
, hz_cust_acct_sites_all hcaa
, hz_cust_site_uses_all  hcsa
  , HZ_ACCOUNTS_INT        hai
  , iby_ext_bank_accounts  iby
WHERE
  1                         =1
  AND hca.party_id          =hp.party_id
  AND hps.LOCATION_ID       =hl.LOCATION_ID
  AND hp.party_id           = hpi.party_id(+)
  AND hp.party_id           =hps.party_id
  AND hca.CUST_ACCOUNT_ID   =hcaa.CUST_ACCOUNT_ID
  AND hcaa.CUST_ACCT_SITE_ID=hcsa.CUST_ACCT_SITE_ID(+)
  and hca.party_id          = hai.party_id(+)
  AND NVL(hca.STATUS,'A')   ='A'
  AND NVL(hcsa.STATUS,'A')  ='A'
  AND hp.party_id           =iby.BANK_ID(+)