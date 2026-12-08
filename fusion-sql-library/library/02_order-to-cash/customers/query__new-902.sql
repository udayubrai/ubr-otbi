-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_PARTY_SITES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 902.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  -- fss.SET_CODE
-- , fss.SET_NAME
 -- hps.party_site_number -- Ship-To Site number shown in AR transaction page
-- , hca.account_number
hps.*
FROM
  -- hz_cust_accounts       hca
 -- hz_cust_acct_sites_all hcsa
-- , hz_cust_site_uses_all  hcsu
 hz_party_sites         hps
-- , FND_SETID_SETS         fss
WHERE 1=1
  -- hca.cust_account_id        = hcsa.cust_account_id
  -- AND hcsa.cust_acct_site_id = hcsu.cust_acct_site_id
  -- and hcsa.party_site_id(+)     = hps.party_site_id
  -- AND HCSU.SITE_USE_CODE     = 'SHIP_TO'
  -- and hcsa.set_id            = fss.set_id
  and hps.party_site_number='13'