-- ============================================================
-- REPORT  : Payments (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_ORIG_SYS_REFERENCES, HZ_ORIG_SYSTEMS_VL, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 137.sql (last saved 2025-07-28)
-- FAMILY  : F041 (variant)
-- TAGS    : payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With ORIG_SYSTEM AS
        (
                SELECT
                        /*+ MATERIALIZE FULL PARALLEL(35) */
                        -- OriginalSystemReference.ORIG_SYSTEM_REF_ID
                      -- , OriginalSystemReference.ORIG_SYSTEM_REFERENCE
                      distinct  OriginalSystemReference.OWNER_TABLE_ID
                      , OriginalSystemReference.OWNER_TABLE_NAME
                      , OrigSystem.ORIG_SYSTEM_ID
                      , OrigSystem.ORIG_SYSTEM_NAME
                FROM
                        HZ_ORIG_SYS_REFERENCES OriginalSystemReference
                      , HZ_ORIG_SYSTEMS_VL OrigSystem
                WHERE
                        OriginalSystemReference.ORIG_SYSTEM     = OrigSystem.ORIG_SYSTEM(+)
                and     OriginalSystemReference.OWNER_TABLE_NAME='HZ_PARTIES' )
SELECT
                        hps.PARTY_SITE_NUMBER AS SITE_NUMBER_CUST
                            , DECODE(OS.ORIG_SYSTEM_NAME
                              , 'Century', hps.PARTY_SITE_NUMBER
                                      , NULL) AS SITE_SOURCE_REFERENCE
                     /*  , REGEXP_REPLACE
                        (hps.PARTY_SITE_NAME , '[^0-9A-Za-z ]+' , ' ') AS SITE_NAME */
                        , hps.PARTY_SITE_NAME  AS SITE_NAME
						
                            , NULL                                           AS ACCOUNT_ADDRESS_SET
                            , DECODE(OS.ORIG_SYSTEM_NAME
                              , 'Century', hl.ORIG_SYSTEM_REFERENCE
                                      , NULL) AS LOCATION_SOURCE_REFERENCE
                    /*   , REGEXP_REPLACE
                        (hl.ADDRESS1 , '[^0-9A-Za-z ]+' , ' ') AS ADDRESS_LINE_1 */
                        , hl.ADDRESS1  AS ADDRESS_LINE_1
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
                      , HL.PROVINCE                            AS PROVINCE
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
                and hps.PARTY_SITE_NUMBER in ('3486344')