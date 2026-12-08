-- ============================================================
-- REPORT  : Customers Bank Statements (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_APP_EXCEPTION_RULES, AR_COLLECTORS, AR_LOOKUPS, FND_CURRENCIES_VL, FND_LOOKUP_VALUES, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_PROFILE_CLASSES, HZ_CUSTOMER_PROFILES_F, HZ_ORG_CONTACTS, HZ_PARTIES, HZ_RELATIONSHIPS, PER_PERSON_NAMES_F_V, RA_GROUPING_RULES, RA_TERMS_TL
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 57.sql (last saved 2025-07-28)
-- FAMILY  : F240 (master)
-- TAGS    : customers, bank-statements
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*ACCOUNT DETAILS*/
WITH CUST_PROFILE AS
        (
                SELECT
                        /*+ MATERIALIZE FULL PARALLEL(35) */
                        CUSTOMERPROFILE.CUST_ACCOUNT_PROFILE_ID AS PROF_CUST_ACC_PROFILE_ID
                      , CUSTOMERPROFILE.CUST_ACCOUNT_ID         AS PROF_CUST_ACCOUNT_ID
                      , CUSTOMERPROFILECLASSES.NAME
                      , CUSTOMERPROFILECLASSES.PROFILE_CLASS_ID AS PROFILE_PROFILE_CLASS_ID
                      , CURR.CURRENCY_CODE
                        ||      DECODE(CURR.CURRENCY_CODE
                              , NULL, NULL
                                      ,'-'
                                                ||      CURR.NAME)                            AS CREDIT_CURRENCY
                      , ar.NAME                                                               AS Collector
                      , TO_CHAR(CustomerProfile.EFFECTIVE_END_DATE, 'yyyy-mm-dd hh24:mi:ss')  AS PROFILE_EFFECTIVE_END_DATE
                      , TO_CHAR(CustomerProfile.EFFECTIVE_START_DATE,'yyyy-mm-dd hh24:mi:ss') AS PROFILE_EFFECTIVE_START_DATE
                      , CustomerProfile.ORDER_AMOUNT_LIMIT
                      , CustomerProfile.EXCHANGE_RATE_TYPE
                      , CustomerProfile.CREDIT_LIMIT
                      , CustomerProfile.PERCENT_COLLECTABLE
                      , CustomerProfile.RISK_CODE
                      , CustomerProfile.TOLERANCE
                      , FNDLOOKUP2.MEANING AS CREDIT_CLASSIFICATION
                      , CustomerProfile.CREDIT_RATING
                      , CustomerProfile.CONS_BILL_LEVEL           AS PROF_CONS_BILL_LEVEL
                      , CustomerProfile.CONS_INV_TYPE             AS PROF_CONS_INV_TYPE
                      , CustomerProfile.CREDIT_BALANCE_STATEMENTS AS PROF_CREDIT_BALANCE_STATEMENTS
                      , CustomerProfile.CREDIT_CHECKING           AS PROF_CREDIT_CHECKING
                      , CustomerProfile.CREDIT_HOLD               AS CUST_PROF_CREDIT_HOLD
                      , CustomerProfile.DISCOUNT_GRACE_DAYS       AS PROFILE_DISCOUNT_GRACE_DAYS
                      , CustomerProfile.DISCOUNT_TERMS            AS PROFILE_DISCOUNT_TERMS
                      , CustomerProfile.DUNNING_LETTERS           AS PROFILE_DUNNING_LETTERS
                      , CustomerProfile.LOCKBOX_MATCHING_OPTION
                      , CustomerProfile.ACCOUNT_STATUS
                      , CustomerProfile.OVERRIDE_TERMS
                      , CustomerProfile.PREF_CONTACT_METHOD
                      , CustomerProfile.SEND_STATEMENTS
                      , CustomerProfile.STANDARD_TERMS
                      , CustomerProfile.TXN_DELIVERY_METHOD
                      , CustomerProfile.PRINTING_OPTION_CODE
                      , CustomerProfile.STMT_DELIVERY_METHOD
                      , ExceptionRule.NAME                                                                 AS EXCEPTION_RULE_SET
                      , RaGrpRule.GROUPING_RULE_ID                                                         AS GROUPING_RULE_ID1
                      , RaGrpRule.NAME                                                                     AS NAME1
                      , ARLOOKUP.MEANING                                                                   AS CREDIT_REVIEW_CYCLE
                      , CustomerProfile.OFFSET_DAYS                                                        AS EXPIRATION_OFFSETDAYS
                      , PersonName.DISPLAY_NAME                                                            AS CREDIT_ANALYST
                      , rtl.name                                                                           AS PAYMENT_TERMS
                      , FNDLOOKUP.MEANING                                                                  AS ACCOUNT_PROFILE_GENERATE_BILL
                      , CUSTOMERPROFILE.ATTRIBUTE1                                                         AS Auto_Credit
                      , CUSTOMERPROFILE.ATTRIBUTE2                                                         AS Auto_Credit_Type1
                      , CUSTOMERPROFILE.ATTRIBUTE3                                                         AS Auto_Credit_Type1_Percentage
                      , CUSTOMERPROFILE.ATTRIBUTE4                                                         AS Auto_Credit_Type2
                      , CUSTOMERPROFILE.ATTRIBUTE5                                                         AS Auto_Credit_Type2_Percentage
                      , CUSTOMERPROFILE.ATTRIBUTE6                                                         AS Auto_Credit_Type3
                      , CUSTOMERPROFILE.ATTRIBUTE7                                                         AS Auto_credit_Type3_Percentage
                      , CUSTOMERPROFILE.ATTRIBUTE8                                                         AS Auto_credit_Type4
                      , CUSTOMERPROFILE.ATTRIBUTE9                                                         AS Auto_Credit_Type4_Percentage
                      , CUSTOMERPROFILE.ATTRIBUTE10                                                        AS Credit_Insurance_Amount
                      , to_char(to_date(CUSTOMERPROFILE.ATTRIBUTE11,'yyyy-mm-dd'),'yyyy-mm-dd hh24:mi:ss') AS Insurance_Decline_Date
                FROM
                        HZ_CUSTOMER_PROFILES_F CUSTOMERPROFILE
                      , HZ_CUST_PROFILE_CLASSES CUSTOMERPROFILECLASSES
                      , ar_collectors ar
                      , AR_APP_EXCEPTION_RULES ExceptionRule
                      , RA_GROUPING_RULES RaGrpRule
                      , PER_PERSON_NAMES_F_V PersonName
                      , RA_TERMS_TL RTL
                      , FND_LOOKUP_VALUES FNDLOOKUP
                      , FND_LOOKUP_VALUES FNDLOOKUP2
                      , FND_CURRENCIES_VL CURR
                      , AR_LOOKUPS ARLOOKUP
                WHERE
                        CUSTOMERPROFILE.PROFILE_CLASS_ID                                                                           = CUSTOMERPROFILECLASSES.PROFILE_CLASS_ID(                            +)
                AND     CUSTOMERPROFILE.collector_id                                                                               = ar.collector_id(                                                    +)
                AND     CustomerProfile.EXCEPTION_RULE_ID                                                                          = ExceptionRule.EXCEPTION_RULE_ID(                                    +)
                AND     CustomerProfile.GROUPING_RULE_ID                                                                           = RaGrpRule.GROUPING_RULE_ID(                                         +)
                AND     CustomerProfile.CREDIT_ANALYST_ID                                                                          = PersonName.PERSON_ID(                                               +)
                AND     RTL.term_id(                                                                                            +)                             = CustomerProfile.STANDARD_TERMS
                AND     FNDLOOKUP.LOOKUP_CODE(                                                                                  +)                             = CustomerProfile.PRINTING_OPTION_CODE
                AND     FNDLOOKUP.LOOKUP_TYPE(                                                                                  +)                             = 'INVOICE_PRINT_OPTIONS'
                AND     CustomerProfile.CREDIT_CURRENCY_CODE                                                                       = CURR.CURRENCY_CODE(    +)
                AND     CustomerProfile.CREDIT_CLASSIFICATION                                                                      = FNDLOOKUP2.LOOKUP_CODE(+)
                AND     FNDLOOKUP2.LOOKUP_TYPE(                                                                                 +) = 'AR_CMGT_CREDIT_CLASSIFICATION'
                AND     ARLOOKUP.LOOKUP_CODE(                                                                                   +) = CustomerProfile.CREDIT_REVIEW_CYCLE
                AND     CUSTOMERPROFILE.SITE_USE_ID IS NULL
                AND     TRUNC(SYSDATE) BETWEEN TRUNC(CustomerProfile.EFFECTIVE_START_DATE)
                AND     TRUNC(CustomerProfile.EFFECTIVE_END_DATE) )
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
                      , HZ_PARTIES ContactPersonParty
                      , HZ_RELATIONSHIPS Relationship
                      , HZ_ORG_CONTACTS OrganizationContact
                WHERE
                        CustomerAccountContact.CONTACT_PERSON_ID = ContactPersonParty.PARTY_ID
                AND     CustomerAccountContact.RELATIONSHIP_ID   = Relationship.RELATIONSHIP_ID(             +)
                AND     Relationship.RELATIONSHIP_ID             = OrganizationContact.PARTY_RELATIONSHIP_ID(+)
                AND     Relationship.DIRECTION_CODE              = 'P'
                        -- AND Relationship.END_DATE                 >= trunc(sysdate)
                        -- AND Relationship.START_DATE               <= trunc(sysdate)
                AND     trunc(sysdate) between trunc(Relationship.END_DATE)
                and     trunc(Relationship.START_DATE)
                and     OrganizationContact.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
                AND     CustomerAccountContact.STATUS = 'A' )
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
                      , OrganizationContact.ORG_CONTACT_ID                   -----------------------
                      , Relationship.RELATIONSHIP_ID
                      , CustomerAccountContact.PRIMARY_FLAG
                      , CustomerAccountContact.ROLE_TYPE
                      , CustomerAccountContact.CUST_ACCOUNT_ID
                      , ContactPersonParty.last_update_date
                        -- , OrganizationContact.*
                      , ContactPersonParty.party_number
                      , CustomerAccountContact.STATUS
                FROM
                        HZ_CUST_ACCOUNT_ROLES CustomerAccountContact
                      , HZ_PARTIES ContactPersonParty
                      , HZ_RELATIONSHIPS Relationship
                      , HZ_ORG_CONTACTS OrganizationContact
                WHERE
                        CustomerAccountContact.CONTACT_PERSON_ID = ContactPersonParty.PARTY_ID
                AND     CustomerAccountContact.RELATIONSHIP_ID   = Relationship.RELATIONSHIP_ID(             +)
                AND     Relationship.RELATIONSHIP_ID             = OrganizationContact.PARTY_RELATIONSHIP_ID(+)
                AND     Relationship.DIRECTION_CODE              = 'P'
                        -- AND Relationship.END_DATE                 >= trunc(sysdate)
                        -- AND Relationship.START_DATE               <= trunc(sysdate)
                AND     trunc(sysdate) between trunc(Relationship.END_DATE)
                and     trunc(Relationship.START_DATE)
                AND     CustomerAccountContact.STATUS = 'A'
                and     ContactPersonParty.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
SELECT distinct
        HCA.ACCOUNT_NUMBER AS ACCOUNT_NUMBER_CUST
            , DECODE(LTRIM(HCA.ORIG_SYSTEM_REFERENCE,'0')
              , HCA.ACCOUNT_NUMBER, HCA.ACCOUNT_NUMBER
                      , NULL) AS ACCOUNT_SOURCE_REFERENCE
      , REGEXP_REPLACE
        (HCA.ACCOUNT_NAME , '[^0-9A-Za-z ]+' , ' ')                   AS ACCOUNT_DESCRIPTION
      , HCA.CUSTOMER_TYPE                                             AS ACCOUNT_TYPE
      , TO_CHAR(HCA.ACCOUNT_ESTABLISHED_DATE,'yyyy-mm-dd hh24:mi:ss') AS ACCOUNT_ESTABLISHED_DATE
      , HCA.CUSTOMER_CLASS_CODE                                       AS CUSTOMER_CLASS
      , NULL                                                          AS CUSTOMER_PROFILE_CLASS
      , HP.PARTY_ID                                                   AS ACCOUNT_PARTY_ID
      , CP.CREDIT_CURRENCY                                            AS CURRENCY_CODE
      , HCAA.CUST_ACCOUNT_ID                                          AS CUST_ACCOUNT_ID
      , NULL                                                          AS Customer_Account_Descriptive_Flexfield_Context_Prompt
      , hca.ATTRIBUTE1                                                AS Customer_Account_Descriptive_Flexfield_Segment_1
      , hca.ATTRIBUTE2                                                AS Customer_Account_Descriptive_Flexfield_Segment_2
      , hca.ATTRIBUTE3                                                AS Customer_Account_Descriptive_Flexfield_Segment_3
      , hca.ATTRIBUTE4                                                AS Customer_Account_Descriptive_Flexfield_Segment_4
      , hca.ATTRIBUTE5                                                AS Customer_Account_Descriptive_Flexfield_Segment_5
      , hca.ATTRIBUTE6                                                AS Customer_Account_Descriptive_Flexfield_Segment_6
      , hca.ATTRIBUTE7                                                AS Customer_Account_Descriptive_Flexfield_Segment_7
      , hca.ATTRIBUTE8                                                AS Customer_Account_Descriptive_Flexfield_Segment_8
      , hca.ATTRIBUTE9                                                AS Customer_Account_Descriptive_Flexfield_Segment_9
      , hca.ATTRIBUTE10                                               AS Customer_Account_Descriptive_Flexfield_Segment_10
      , hca.ATTRIBUTE11                                               AS Customer_Account_Descriptive_Flexfield_Segment_11
      , hca.ATTRIBUTE12                                               AS Customer_Account_Descriptive_Flexfield_Segment_12
      , hca.ATTRIBUTE13                                               AS Customer_Account_Descriptive_Flexfield_Segment_13
      , hca.ATTRIBUTE14                                               AS Customer_Account_Descriptive_Flexfield_Segment_14
      , hca.ATTRIBUTE15                                               AS Customer_Account_Descriptive_Flexfield_Segment_15
      , hca.ATTRIBUTE16                                               AS Customer_Account_Descriptive_Flexfield_Segment_16
      , hca.ATTRIBUTE17                                               AS Customer_Account_Descriptive_Flexfield_Segment_17
      , hca.ATTRIBUTE18                                               AS Customer_Account_Descriptive_Flexfield_Segment_18
      , hca.ATTRIBUTE19                                               AS Customer_Account_Descriptive_Flexfield_Segment_19
      , hca.ATTRIBUTE20                                               AS Customer_Account_Descriptive_Flexfield_Segment_20
      , hca.ATTRIBUTE21                                               AS Customer_Account_Descriptive_Flexfield_Segment_21
      , hca.ATTRIBUTE22                                               AS Customer_Account_Descriptive_Flexfield_Segment_22
      , hca.ATTRIBUTE23                                               AS Customer_Account_Descriptive_Flexfield_Segment_23
      , NULL                                                          AS Customer_Account_Descriptive_Flexfield_Segment_24
      , NULL                                                          AS Customer_Account_Descriptive_Flexfield_Segment_25
      , NULL                                                          AS Customer_Account_Descriptive_Flexfield_Segment_26
      , NULL                                                          AS Customer_Account_Descriptive_Flexfield_Segment_27
      , NULL                                                          AS Customer_Account_Descriptive_Flexfield_Segment_28
      , NULL                                                          AS Customer_Account_Descriptive_Flexfield_Segment_29
      , NULL                                                          AS Customer_Account_Descriptive_Flexfield_Segment_30
      , Null                                                          AS ACCOUNT_ATTRIBUTE_NUMBER1
      , Null                                                          AS ACCOUNT_ATTRIBUTE_NUMBER2
      , Null                                                          AS ACCOUNT_ATTRIBUTE_NUMBER3
      , Null                                                          AS ACCOUNT_ATTRIBUTE_NUMBER4
      , Null                                                          AS ACCOUNT_ATTRIBUTE_NUMBER5
      , Null                                                          AS ACCOUNT_ATTRIBUTE_DATE1
      , Null                                                          AS ACCOUNT_ATTRIBUTE_DATE2
      , Null                                                          AS ACCOUNT_ATTRIBUTE_DATE3
      , Null                                                          AS ACCOUNT_ATTRIBUTE_DATE4
      , Null                                                          AS ACCOUNT_ATTRIBUTE_DATE5
      , HPA.STATUS
      , CP.Collector
      , CP.NAME AS PROFILE_CLASS
      , CP.PROFILE_EFFECTIVE_START_DATE
      , CP.PROFILE_EFFECTIVE_END_DATE
      , CP.ORDER_AMOUNT_LIMIT
      , CP.EXCHANGE_RATE_TYPE AS CONVERSION_RATE_TYPE
      , CP.CREDIT_LIMIT
      , CP.PERCENT_COLLECTABLE AS COLLECTIBLE
      , CP.RISK_CODE
      , CP.TOLERANCE
      , CP.CREDIT_CLASSIFICATION AS CREDIT_CLASSIFICATION
      , CP.CREDIT_RATING
      , CP.PROF_CREDIT_BALANCE_STATEMENTS AS SEND_CREDIT_BALANCE
      , CP.PROF_CREDIT_CHECKING           AS INCLUDE_IN_CREDIT_CHECK
      , CP.CUST_PROF_CREDIT_HOLD          AS CREDIT_HOLD
      , CP.NAME1                          AS GROUPING_RULE
      , CP.PROFILE_DISCOUNT_TERMS         AS ALLOW_DISCOUNT
      , CP.PROFILE_DUNNING_LETTERS        AS SEND_DUNNING_LETTERS
      , CP.OVERRIDE_TERMS
      , CP.PREF_CONTACT_METHOD AS PREFERRED_CONTACT_METHOD
      , CP.SEND_STATEMENTS
      , CP.STMT_DELIVERY_METHOD AS STATEMENT_PREFERRED_DELIVERY_METHOD
      , CP.CREDIT_REVIEW_CYCLE
      , CP.EXPIRATION_OFFSETDAYS
      , CP.CREDIT_ANALYST
      , CP.PAYMENT_TERMS
      , CP.ACCOUNT_PROFILE_GENERATE_BILL
      , CP.Auto_Credit
      , CP.Auto_Credit_Type1
      , CP.Auto_Credit_Type1_Percentage
      , CP.Auto_Credit_Type2
      , CP.Auto_Credit_Type2_Percentage
      , CP.Auto_Credit_Type3
      , CP.Auto_credit_Type3_Percentage
      , CP.Auto_credit_Type4
      , CP.Auto_Credit_Type4_Percentage
      , CP.Credit_Insurance_Amount
      , CP.Insurance_Decline_Date
      , CP.ACCOUNT_STATUS
FROM
        HZ_CUST_ACCOUNTS HCA
      , HZ_PARTIES HP
      , HZ_CUST_ACCT_SITES_ALL HCAA
      , CUST_PROFILE CP
        -- , HZ_PARTY_SITES                hps
      , Account_Site_Contacts_details hpi
      , Account_Contacts_details HPA
WHERE
        HCA.PARTY_ID        =HP.PARTY_ID
AND     HCA.CUST_ACCOUNT_ID = HCAA.CUST_ACCOUNT_ID
AND     HCA.CUST_ACCOUNT_ID = CP.PROF_CUST_ACCOUNT_ID(+)
AND     HP.PARTY_TYPE       = 'ORGANIZATION'
        -- AND hp.party_id            = hps.party_id
AND     hcaa.CUST_ACCT_SITE_ID = hpi.CUST_ACCT_SITE_ID(+)
AND     hca.CUST_ACCOUNT_ID    = HPA.CUST_ACCOUNT_ID(  +)
AND     (
                (
                        HCA.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
        OR (
                        HP.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
        OR (
                        HCAA.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                /*OR
                (
                HPS.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
                )*/
        OR (
                        HPI.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
        OR (
                        HPA.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                /*OR
                (
                :P_FROM_DATE   IS NULL
                AND :P_TO_DATE IS NULL
                )*/
        )