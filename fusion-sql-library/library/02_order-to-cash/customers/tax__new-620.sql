-- ============================================================
-- REPORT  : Tax (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CUST_ACCOUNTS, HZ_PARTIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 620.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : tax
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* Customer details*/
SELECT distinct
  NULL                      AS Source_System_customer
, hp.PARTY_NUMBER              Customer_number
, NULL    Customer_Source_Reference
, hp.party_name                Customer_Name
, hp.DUNS_NUMBER_C             DUNS_Number
, hp.JGZZ_FISCAL_CODE          Taxpayer_ID
, NULL                         Taxpayer_Registration_Number
, hp.GSA_INDICATOR_FLAG        Customer_GSA_Indicator
, hp.party_id
FROM
  HZ_PARTIES       hp
, HZ_CUST_ACCOUNTS HCA
  -- , HZ_ACCOUNTS_INT               hai
  -- , hz_cust_site_uses_all         hcsa
-- , HZ_PARTY_SITES hps
WHERE
  1                 =1
  and hca.party_id  = hp.party_id
  AND hp.PARTY_TYPE = 'ORGANIZATION'
  -- and hp.party_id   = hps.party_id