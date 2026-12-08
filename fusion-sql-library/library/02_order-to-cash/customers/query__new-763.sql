-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CUST_ACCOUNTS, HZ_PARTIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 763.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With Cust_details as (
SELECT
  CustomerAccountPEO.CUST_ACCOUNT_ID
, CustomerAccountPEO.ACCOUNT_NUMBER
, CustomerPartyPEO.PARTY_NAME
FROM
  HZ_CUST_ACCOUNTS CustomerAccountPEO
, HZ_PARTIES       CustomerPartyPEO
where
  CustomerAccountPEO.PARTY_ID = CustomerPartyPEO.PARTY_ID
  )