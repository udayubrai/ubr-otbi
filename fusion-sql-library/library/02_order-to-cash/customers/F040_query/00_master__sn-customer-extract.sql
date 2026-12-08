-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : SN_Customer_extract.sql (last saved 2025-07-28)
-- FAMILY  : F040 (master)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  HP.PARTY_NAME        AS Customer_Name
  , HCA.ACCOUNT_NAME   AS Account_Name
  , HCA.ACCOUNT_NUMBER AS ACCOUNT_NUMBER
  , HPS.PARTY_SITE_NAME
  , HP.PARTY_TYPE
  , hcsa.SITE_USE_CODE AS PURPOSE
  , NULL               AS Address_set_name
  , Hl.ADDRESS1        AS Address_Line_1
  , Hl.ADDRESS2        AS Address_Line_2
  , Hl.COUNTRY         AS Country
  , Hl.CITY            AS City
  , Hl.STATE           AS State
FROM
  HZ_PARTIES HP
  , HZ_CUST_ACCOUNTS HCA
  , HZ_PARTY_SITES hps
  , hz_locations hl
  , hz_cust_acct_sites_all hcaa
  , hz_cust_site_uses_all hcsa
WHERE
  1                                                    =1
AND HCA.PARTY_ID                                       = i.PARTY_ID
AND hp.party_id                                        = hps.party_id
AND hps.LOCATION_ID                                    = hl.LOCATION_ID
AND hca.CUST_ACCOUNT_ID                                = hcaa.CUST_ACCOUNT_ID(  +)
AND hcaa.CUST_ACCT_SITE_ID                             = hcsa.CUST_ACCT_SITE_ID(+)
AND hcaa.PARTY_SITE_ID(                             +) = hps.PARTY_SITE_ID
  -- AND HCSA.STATUS(+)   != 'I'
order by
  1
  , 2