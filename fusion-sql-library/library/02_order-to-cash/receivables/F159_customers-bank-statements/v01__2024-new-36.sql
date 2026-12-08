-- ============================================================
-- REPORT  : Customers Bank Statements (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_APP_EXCEPTION_RULES, AR_COLLECTORS, AR_LOOKUPS, FND_CURRENCIES_VL, FND_LOOKUP_VALUES, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_PROFILE_CLASSES, HZ_CUST_SITE_USES_ALL, HZ_CUSTOMER_PROFILES_F, HZ_LOCATIONS, HZ_ORG_CONTACTS, HZ_ORIG_SYS_REFERENCES, HZ_ORIG_SYSTEMS_VL, HZ_PARTIES, HZ_PARTY_SITES, HZ_RELATIONSHIPS, PER_PERSON_NAMES_F_V, RA_GROUPING_RULES, RA_TERMS_TL
-- PARAMS  : :P_FROM_DATE, :P_INTEGRATION_TYPE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 36.sql (last saved 2025-07-28)
-- FAMILY  : F159 (variant)
-- TAGS    : customers, bank-statements
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* Customer details*/
With ORIG_SYSTEM AS
        (
                SELECT
                        /*+ MATERIALIZE FULL PARALLEL(35) */
                        OriginalSystemReference.ORIG_SYSTEM_REF_ID
                      , OriginalSystemReference.ORIG_SYSTEM_REFERENCE
                      , OriginalSystemReference.OWNER_TABLE_ID
                      , OriginalSystemReference.OWNER_TABLE_NAME
                      , OrigSystem.ORIG_SYSTEM_ID
                      , OrigSystem.ORIG_SYSTEM_NAME
                FROM
                        HZ_ORIG_SYS_REFERENCES OriginalSystemReference
                      , HZ_ORIG_SYSTEMS_VL OrigSystem
                WHERE
                        OriginalSystemReference.ORIG_SYSTEM     = OrigSystem.ORIG_SYSTEM(+)
                and     OriginalSystemReference.OWNER_TABLE_NAME='HZ_PARTIES' )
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
                and     Relationship.DIRECTION_CODE              = 'P'
                        -- AND trunc(Relationship.END_DATE)          >= trunc(sysdate)
                        -- AND trunc(Relationship.START_DATE)        <= trunc(sysdate)
                AND     trunc(sysdate) between trunc(Relationship.START_DATE)
                and     trunc(Relationship.END_DATE)
                AND     CustomerAccountContact.STATUS = 'A'
                and     OrganizationContact.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
      , CUST_PROFILE AS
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
                        CUSTOMERPROFILE.PROFILE_CLASS_ID                                                                            = CUSTOMERPROFILECLASSES.PROFILE_CLASS_ID(                             +)
                AND     CUSTOMERPROFILE.collector_id                                                                                = ar.collector_id(                                                     +)
                AND     CustomerProfile.EXCEPTION_RULE_ID                                                                           = ExceptionRule.EXCEPTION_RULE_ID(                                     +)
                AND     CustomerProfile.GROUPING_RULE_ID                                                                            = RaGrpRule.GROUPING_RULE_ID(                                          +)
                AND     CustomerProfile.CREDIT_ANALYST_ID                                                                           = PersonName.PERSON_ID(                                                +)
                AND     RTL.term_id(                                                                                             +)                             = CustomerProfile.STANDARD_TERMS
                AND     FNDLOOKUP.LOOKUP_CODE(                                                                                   +)                             = CustomerProfile.PRINTING_OPTION_CODE
                AND     FNDLOOKUP.LOOKUP_TYPE(                                                                                   +)                             = 'INVOICE_PRINT_OPTIONS'
                AND     CustomerProfile.CREDIT_CURRENCY_CODE                                                                        = CURR.CURRENCY_CODE(    +)
                AND     CustomerProfile.CREDIT_CLASSIFICATION                                                                       = FNDLOOKUP2.LOOKUP_CODE(+)
                AND     FNDLOOKUP2.LOOKUP_TYPE(                                                                                  +) = 'AR_CMGT_CREDIT_CLASSIFICATION'
                AND     ARLOOKUP.LOOKUP_CODE(                                                                                    +) = CustomerProfile.CREDIT_REVIEW_CYCLE
                AND     CUSTOMERPROFILE.SITE_USE_ID IS NULL
                AND     TRUNC(SYSDATE) BETWEEN TRUNC(CustomerProfile.EFFECTIVE_START_DATE)
                AND     TRUNC(CustomerProfile.EFFECTIVE_END_DATE) )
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
                        -- AND trunc(Relationship.END_DATE)          >= trunc(sysdate)
                        -- AND trunc(Relationship.START_DATE)        <= trunc(sysdate)
                AND     trunc(sysdate) between trunc(Relationship.START_DATE)
                and     trunc(Relationship.END_DATE)
                AND     CustomerAccountContact.STATUS = 'A'
                and     ContactPersonParty.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
      , customer_details AS
        (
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
                      ,HCA_LAST_UPDATE_DATE
                      ,HP_LAST_UPDATE_DATE
                      ,HPS_LAST_UPDATE_DATE
                      ,HL_LAST_UPDATE_DATE
                      ,HPI_LAST_UPDATE_DATE
                      ,HPA_LAST_UPDATE_DATE
                from
                        (
                                SELECT
                                        DECODE(OS.ORIG_SYSTEM_NAME
                                              ,'Century', 'Century'
                                                      , 'Oracle') AS SOURCE_SYSTEM_CUSTOMER
                                            , HP.PARTY_NUMBER           AS CUSTOMER_NUMBER
                                            , DECODE(OS.ORIG_SYSTEM_NAME
                                              ,'Century', HP.ORIG_SYSTEM_REFERENCE
                                                      , NULL) AS CUSTOMER_SOURCE_REFERENCE
                                      , REGEXP_REPLACE
                                        (HP.PARTY_NAME , '[^0-9A-Za-z ]+' , ' ') AS CUSTOMER_NAME
                                      , HP.DUNS_NUMBER_C                         AS DUNS_NUMBER
                                      , HP.JGZZ_FISCAL_CODE                      AS TAXPAYER_ID
                                      , NULL                                     AS TAXPAYER_REGISTRATION_NUMBER
                                      , NULL                                     AS CUSTOMER_GSA_INDICATOR
                                      , HP.PARTY_ID                              AS PARTY_ID
                                      , NULL                                     AS PARTY_ATTRIBUTE1
                                      , NULL                                     AS PARTY_ATTRIBUTE2
                                      , NULL                                     AS PARTY_ATTRIBUTE3
                                      , NULL                                     AS PARTY_ATTRIBUTE4
                                      , NULL                                     AS PARTY_ATTRIBUTE5
                                      , OS.ORIG_SYSTEM_NAME
                                      , ROW_NUMBER() OVER
                                                          (
                                                                  PARTITION BY hcaa.CUST_ACCOUNT_ID
                                                                  order by hcaa.creation_date
                                                          )
                                        AS row_num
                                      , ROW_NUMBER () over
                                                           (
                                                                   PARTITION by HCA.PARTY_ID
                                                                   order by hca.creation_date
                                                           )
                                        AS row_num1
                                      ,HCA.LAST_UPDATE_DATE HCA_LAST_UPDATE_DATE
                                      ,HP.LAST_UPDATE_DATE HP_LAST_UPDATE_DATE
                                      ,HPS.LAST_UPDATE_DATE HPS_LAST_UPDATE_DATE
                                      ,HL.LAST_UPDATE_DATE HL_LAST_UPDATE_DATE
                                      ,HPI.LAST_UPDATE_DATE HPI_LAST_UPDATE_DATE
                                      ,HPA.LAST_UPDATE_DATE HPA_LAST_UPDATE_DATE
                                FROM
                                        HZ_PARTIES HP
                                      , HZ_CUST_ACCOUNTS HCA
                                      , ORIG_SYSTEM OS
                                      , HZ_PARTY_SITES hps
                                      , hz_locations hl
                                      , Account_Site_Contacts_details hpi
                                      , Account_Contacts_details HPA
                                      , hz_cust_acct_sites_all hcaa
                                WHERE
                                        1                      =1
                                and     HP.PARTY_ID            = OS.OWNER_TABLE_ID(+)
                                AND     HCA.PARTY_ID           = HP.PARTY_ID
                                AND     HP.PARTY_TYPE          = 'ORGANIZATION'
                                AND     hp.party_id            = hps.party_id
                                AND     hps.LOCATION_ID        = hl.LOCATION_ID
                                AND     hca.CUST_ACCOUNT_ID    = hcaa.CUST_ACCOUNT_ID
                                AND     hcaa.PARTY_SITE_ID     = hps.PARTY_SITE_ID
                                AND     hcaa.CUST_ACCT_SITE_ID = hpi.CUST_ACCT_SITE_ID(+)
                                AND     hca.CUST_ACCOUNT_ID    = HPA.CUST_ACCOUNT_ID(  +)
                                        --and HP.PARTY_NUMBER='200008'
                                        --and hps.PARTY_SITE_NUMBER in ('66672','196081')
                                        -- and hca.account_number in ('330'
                                        --,'2962'
                                        --,'89324'
                                        --,'129620'
                                        --,'198932'
                                        --,'222962')
                                AND     (
                                                (
                                                        HCA.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                                        OR (
                                                        HP.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                                        OR (
                                                        HPS.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                                        OR (
                                                        HL.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                                        OR (
                                                        HPI.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                                        OR (
                                                        HPA.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                                        OR (
                                                        :P_FROM_DATE IS NULL
                                                AND :P_TO_DATE IS NULL )
                                        OR (
                                                        HCAA.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE ) )
                                and     (
                                                :P_INTEGRATION_TYPE= 'INTEGRATION'
                                        OR (
                                                        :P_INTEGRATION_TYPE = 'CONVERSION'
                                                AND OS.ORIG_SYSTEM_NAME     = 'Century'
                                                        -- and OS.ORIG_SYSTEM_NAME is not null
                                                ) )
                                --and HP.ORIG_SYSTEM_REFERENCE in --('95299','202567','220587','1329','29070','Test_423')
                                -- and hca.account_number in ('300002')
                        )
                where
                        row_num =1
                and     row_num1=1 )
      , ACCOUNT_DETAILS AS
        (
                select
                        HCA.ACCOUNT_NUMBER AS ACCOUNT_NUMBER_CUST
                            , DECODE(HCA.ORIG_SYSTEM_REFERENCE,
                              , HCA.ACCOUNT_NUMBER, HCA.ACCOUNT_NUMBER,'0'||HCA.ACCOUNT_NUMBER,HCA.ACCOUNT_NUMBER
                                      , NULL) AS ACCOUNT_SOURCE_REFERENCE
                      , REGEXP_REPLACE
                        (HCA.ACCOUNT_NAME , '[^0-9A-Za-z ]+' , ' ')                   AS ACCOUNT_DESCRIPTION
                      , HCA.CUSTOMER_TYPE                                             AS ACCOUNT_TYPE
                      , TO_CHAR(HCA.ACCOUNT_ESTABLISHED_DATE,'yyyy-mm-dd hh24:mi:ss') AS ACCOUNT_ESTABLISHED_DATE
                      , HCA.CUSTOMER_CLASS_CODE                                       AS CUSTOMER_CLASS
                      , NULL                                                          AS CUSTOMER_PROFILE_CLASS
                      , HP.PARTY_ID                                                   AS ACCOUNT_PARTY_ID
                      , CP.CREDIT_CURRENCY                                            AS CURRENCY_CODE
                      , HCA.CUST_ACCOUNT_ID                                           AS CUST_ACCOUNT_ID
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
                      , CUST_PROFILE CP
                      , Account_Contacts_details HPA
                WHERE
                        HCA.PARTY_ID        =HP.PARTY_ID
                AND     HCA.CUST_ACCOUNT_ID = CP.PROF_CUST_ACCOUNT_ID(+)
                AND     HP.PARTY_TYPE       = 'ORGANIZATION'
                AND     hca.CUST_ACCOUNT_ID = HPA.CUST_ACCOUNT_ID(+)
                AND     (
                                (
                                        HCA.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                        OR (
                                        HP.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                        OR (
                                        HPA.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                        OR (
                                        :P_FROM_DATE IS NULL
                                AND :P_TO_DATE IS NULL ) ) )
      , Site_details AS
        (
                SELECT
                        hps.PARTY_SITE_NUMBER AS SITE_NUMBER_CUST
                            , DECODE(OS.ORIG_SYSTEM_NAME
                              , 'Century', hps.PARTY_SITE_NUMBER
                                      , NULL) AS SITE_SOURCE_REFERENCE
                      , REGEXP_REPLACE
                        (hps.PARTY_SITE_NAME , '[^0-9A-Za-z ]+' , ' ') AS SITE_NAME
                            , NULL                                           AS ACCOUNT_ADDRESS_SET
                            , DECODE(OS.ORIG_SYSTEM_NAME
                              , 'Century', hl.ORIG_SYSTEM_REFERENCE
                                      , NULL) AS LOCATION_SOURCE_REFERENCE
                      , REGEXP_REPLACE
                        (hl.ADDRESS1 , '[^0-9A-Za-z ]+' , ' ') AS ADDRESS_LINE_1
                      , hl.ADDRESS2                            AS ADDRESS_LINE_2
                      , hps.MAILSTOP                           AS MAIL_STOP
                      , hl.ADDRESS3                            AS ADDRESS_LINE_3
                      , hl.ADDRESS4                            AS ADDRESS_LINE_4
                      , hl.BUILDING                            AS BUILDING
                      , hl.FLOOR_NUMBER                        AS FLOOR_NUMBER
                      , hl.HOUSE_TYPE                          AS TYPE_OF_HOUSE
                      , NULL                                   AS ADDITIONAL_ADDRESS_ATTRIBUTE_1
                      , NULL                                   AS ADDITIONAL_ADDRESS_ATTRIBUTE_2
                      , NULL                                   AS ADDITIONAL_ADDRESS_ATTRIBUTE_3
                      , NULL                                   AS ADDITIONAL_ADDRESS_ATTRIBUTE_4
                      , NULL                                   AS ADDITIONAL_ADDRESS_ATTRIBUTE_5
                      , hl.city                                AS CITY
                      , hl.STATE                               AS STATE
                      , hp.PROVINCE                            AS PROVINCE
                      , hl.POSTAL_CODE                         AS POSTAL_CODE
                      , hl.COUNTY                              AS COUNTY
                      , hl.Country                             AS COUNTRY_CUST
                      , NULL                                   AS PHONETIC_ADDRESS_LINE
                      , hl.DESCRIPTION                         AS ADDRESS_DESCRIPTION
                      , NULL                                   AS SHORT_DESCRIPTION
                      , hl.TIMEZONE_CODE                       AS TIME_ZONE_CODE
                      , NULL                                   AS SALES_TAX_GEOCODE
                      , NULL                                   AS SALES_TAX_INSIDE_CITY_LIMITS
                      , hps.IDENTIFYING_ADDRESS_FLAG           AS IDENTIFYING_ADDRESS
                      , hps.PARTY_SITE_LANGUAGE                AS SITE_LANGUAGE
                      , NULL                                   AS TRANSLATED_CUSTOMER_NAME
                      ,
                        CASE
                        WHEN
                                OS.ORIG_SYSTEM_NAME = 'Century'
                        THEN
                                (
                                        SELECT
                                                HOSR.ORIG_SYSTEM_REFERENCE
                                        FROM
                                                HZ_ORIG_SYS_REFERENCES HOSR
                                        WHERE
                                                HOSR.OWNER_TABLE_ID = hcsa.SITE_USE_ID
                                        AND     HOSR.ORIG_SYSTEM_REFERENCE IS NOT NULL
                                        AND     ROWNUM = 1 )
                        ELSE
                                NULL
                        END AS SITE_PURPOSE_SOURCE_REFERENCE
                      , hcsa.ORIG_SYSTEM_REFERENCE ORIG_SYSTEM_REFERENCE123
                      , hcsa.SITE_USE_CODE       AS PURPOSE
                      , hcsa.PRIMARY_FLAG        AS SITE_PURPOSE_PRIMARY_INDICATOR
                      , hcsa.LOCATION            AS SITE
                      , HCSA.BILL_TO_SITE_USE_ID AS BILL_TO_SITE_USE_ID
                      , NULL                     AS PAYMENT_METHOD                   --not availabale
                      , NULL                     AS PRIMARY_PAYMENT_METHOD_INDICATOR --not availabale
                      , hcaa.PARTY_SITE_ID
                      , hcsa.SITE_USE_ID
                      , hcaa.CUST_ACCT_SITE_ID
                      , hca.CUST_ACCOUNT_ID SITE_CUST_ACCOUNT_ID
                      , hcaa.ATTRIBUTE1          AS SITE_ATTRIBUTE1
                      , hcaa.ATTRIBUTE2          AS SITE_ATTRIBUTE2
                      , hcaa.ATTRIBUTE3          AS SITE_ATTRIBUTE3
                      , hcaa.ATTRIBUTE4          AS SITE_ATTRIBUTE4
                      , hcaa.ATTRIBUTE5          AS SITE_ATTRIBUTE5
                      , hcaa.ATTRIBUTE6          AS SITE_ATTRIBUTE6
                      , hcaa.ATTRIBUTE7          AS SITE_ATTRIBUTE7
                      , hcaa.ATTRIBUTE8          AS SITE_ATTRIBUTE8
                      , hcaa.ATTRIBUTE9          AS SITE_ATTRIBUTE9
                      , hcaa.ATTRIBUTE10         AS SITE_ATTRIBUTE10
                      , hcaa.ATTRIBUTE11         AS SITE_ATTRIBUTE11
                      , hcaa.ATTRIBUTE12         AS SITE_ATTRIBUTE12
                      , hcaa.ATTRIBUTE13         AS SITE_ATTRIBUTE13
                      , hcaa.ATTRIBUTE14         AS SITE_ATTRIBUTE14
                      , NULL                     AS SITE_ATTRIBUTE15
                      , NULL                     AS SITE_ATTRIBUTE16
                      , NULL                     AS SITE_ATTRIBUTE17
                      , NULL                     AS SITE_ATTRIBUTE18
                      , NULL                     AS SITE_ATTRIBUTE19
                      , NULL                     AS SITE_ATTRIBUTE20
                      , NULL                     AS SITE_ATTRIBUTE21
                      , NULL                     AS SITE_ATTRIBUTE22
                      , NULL                     AS SITE_ATTRIBUTE23
                      , NULL                     AS SITE_ATTRIBUTE24
                      , NULL                     AS SITE_ATTRIBUTE25
                      , NULL                     AS SITE_ATTRIBUTE26
                      , NULL                     AS SITE_ATTRIBUTE27
                      , NULL                     AS SITE_ATTRIBUTE28
                      , NULL                     AS SITE_ATTRIBUTE29
                      , NULL                     AS SITE_ATTRIBUTE30
                      , NULL                     AS SITE_ATTRIBUTE_NUMBER1
                      , NULL                     AS SITE_ATTRIBUTE_NUMBER2
                      , NULL                     AS SITE_ATTRIBUTE_NUMBER3
                      , NULL                     AS SITE_ATTRIBUTE_NUMBER4
                      , NULL                     AS SITE_ATTRIBUTE_NUMBER5
                      , NULL                     AS SITE_ATTRIBUTE_DATE1
                      , NULL                     AS SITE_ATTRIBUTE_DATE2
                      , NULL                     AS SITE_ATTRIBUTE_DATE3
                      , NULL                     AS SITE_ATTRIBUTE_DATE4
                      , NULL                     AS SITE_ATTRIBUTE_DATE5
                      , hcaa.ATTRIBUTE6          AS EDIDCID
                      , HCSA.BILL_TO_SITE_USE_ID AS BillingParentAddressID
                FROM
                        HZ_PARTY_SITES hps
                      , hz_cust_acct_sites_all hcaa
                      , HZ_CUST_ACCOUNTS HCA
                      , hz_cust_site_uses_all hcsa
                      , HZ_LOCATIONS hl
                      , HZ_PARTIES hp
                      , ORIG_SYSTEM OS
                WHERE
                        hcaa.PARTY_SITE_ID     = hps.PARTY_SITE_ID
                AND     HP.PARTY_ID            = OS.OWNER_TABLE_ID(+)
                AND     hca.CUST_ACCOUNT_ID    = hcaa.CUST_ACCOUNT_ID
                AND     hcaa.CUST_ACCT_SITE_ID = hcsa.CUST_ACCT_SITE_ID
                AND     hps.LOCATION_ID        = hl.LOCATION_ID
                AND     hp.party_id            = hps.party_id
                AND     HCSA.STATUS            != 'I'
                AND     (
                                (
                                        HCA.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                        OR (
                                        hp.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                        OR (
                                        hcaa.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                        OR (
                                        hps.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                        OR (
                                        :P_FROM_DATE IS NULL
                                AND :P_TO_DATE IS NULL ) )
                --and hps.PARTY_SITE_NUMBER in ('66672','196081')
        )
select
        cd.*
      ,AD.*
      ,sd.*
from
        customer_details CD
      , ACCOUNT_DETAILS AD
      , Site_details SD
where
        1                  =1
and     cd.party_id        = ad.ACCOUNT_PARTY_ID
and     ad.Cust_account_id = sd.SITE_CUST_ACCOUNT_ID
--and     ad.ACCOUNT_NUMBER_CUST ='398'