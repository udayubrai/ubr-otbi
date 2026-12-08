-- ============================================================
-- REPORT  : Payments (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 744.sql (last saved 2025-07-28)
-- FAMILY  : F040 (variant)
-- TAGS    : payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*Site details*/
select
  hps.PARTY_SITE_NUMBER           AS SITE_NUMBER_CUST
, hps.ORIG_SYSTEM_REFERENCE       AS SITE_SOURCE_REFERENCE
, hps.PARTY_SITE_NAME             AS SITE_NAME
, NULL                            AS ACCOUNT_ADDRESS_SET
, hl.ORIG_SYSTEM_REFERENCE        AS LOCATION_SOURCE_REFERENCE
, hl.ADDRESS1                     AS ADDRESS_LINE_1
, hl.ADDRESS2                     AS ADDRESS_LINE_2
, hps.MAILSTOP                    AS MAIL_STOP
, hl.ADDRESS3                     AS ADDRESS_LINE_3
, hl.ADDRESS4                     AS ADDRESS_LINE_4
, hl.BUILDING                     AS BUILDING
, hl.FLOOR_NUMBER                 AS FLOOR_NUMBER
, hl.HOUSE_TYPE                   AS TYPE_OF_HOUSE
, NULL                            AS ADDITIONAL_ADDRESS_ATTRIBUTE_1
, NULL                            AS ADDITIONAL_ADDRESS_ATTRIBUTE_2
, NULL                            AS ADDITIONAL_ADDRESS_ATTRIBUTE_3
, Null                            AS ADDITIONAL_ADDRESS_ATTRIBUTE_4
, NULL                            AS ADDITIONAL_ADDRESS_ATTRIBUTE_5
, hl.city                         AS CITY
, hl.State                        AS STATE
, hp.PROVINCE                     AS PROVINCE
, hl.POSTAL_CODE                  AS POSTAL_CODE
, hl.COUNTY                       AS COUNTY
, hl.Country                      AS COUNTRY_CUST
, hl.ADDRESS_LINES_PHONETIC       AS PHONETIC_ADDRESS_LINE
, hl.DESCRIPTION                  AS ADDRESS_DESCRIPTION
, hl.SHORT_DESCRIPTION            AS SHORT_DESCRIPTION
, hl.TIMEZONE_CODE                AS TIME_ZONE_CODE
, hl.SALES_TAX_GEOCODE            AS SALES_TAX_GEOCODE
, hl.SALES_TAX_INSIDE_CITY_LIMITS AS SALES_TAX_INSIDE_CITY_LIMITS
, hps.IDENTIFYING_ADDRESS_FLAG    AS IDENTIFYING_ADDRESS
, hps.PARTY_SITE_LANGUAGE         AS SITE_LANGUAGE
, hcaa.TRANSLATED_CUSTOMER_NAME   AS TRANSLATED_CUSTOMER_NAME
, hcsa.ORIG_SYSTEM_REFERENCE      AS SITE_PURPOSE_SOURCE_REFERENCE
, hcsa.SITE_USE_CODE              AS PURPOSE
, hcsa.PRIMARY_FLAG               AS SITE_PURPOSE_PRIMARY_INDICATOR
, hcsa.LOCATION                   AS SITE
, hcaa.BILL_TO_FLAG               AS BILL_TO_SITE
, NULL                            AS PAYMENT_METHOD                   --not availabale
, NULL                            AS PRIMARY_PAYMENT_METHOD_INDICATOR --not availabale
, hcaa.PARTY_SITE_ID
, hcsa.SITE_USE_ID
, hcaa.CUST_ACCT_SITE_ID
from
  HZ_PARTY_SITES         hps
, hz_cust_acct_sites_all hcaa
, HZ_CUST_ACCOUNTS       HCA
, hz_cust_site_uses_all  hcsa
, HZ_LOCATIONS           hl
, HZ_PARTIES             hp
where
  hcaa.PARTY_SITE_ID         = hps.PARTY_SITE_ID
  AND hca.CUST_ACCOUNT_ID    = hcaa.CUST_ACCOUNT_ID
  and hcaa.CUST_ACCT_SITE_ID = hcsa.CUST_ACCT_SITE_ID
  AND hps.LOCATION_ID        = hl.LOCATION_ID
  AND hp.party_id            = hps.party_id
  AND
  (
    (
      HCA.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
    OR
    (
      hp.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
    OR
    (
      hcaa.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
    OR
    (
      hps.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
    OR
    (
      :P_FROM_DATE   IS NULL
      AND :P_TO_DATE IS NULL
    )
  )