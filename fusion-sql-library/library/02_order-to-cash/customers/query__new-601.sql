-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CUST_ACCOUNTS, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 601.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  Hp.*
FROM
  HZ_CUST_ACCOUNTS hca
, HZ_PARTIES hp
, HZ_PARTY_SITES                hps
where 1=1
  and hca.ACCOUNT_NUMBER = '<ACCOUNT_NUMBER>'
   AND hca.party_id           = hp.party_id
    AND hp.party_id            = hps.party_id
	AND CustomerAccountSite.PARTY_SITE_ID = PartySite.PARTY_SITE_ID(+)