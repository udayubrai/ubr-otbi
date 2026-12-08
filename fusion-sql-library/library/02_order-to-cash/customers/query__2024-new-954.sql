-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTIES, HZ_PARTY_SITE_USES, HZ_PARTY_SITES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 954.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
      hzp.party_id
      , hpsu.party_site_use_id
      , hzp.party_name     as ship_to_party_name
      , hca.account_number as ship_acct_num
      , hps.party_site_name
      , hps.party_site_number as ship_site_num
      , hcsu.location         as ship_site_loc
      , hps.party_site_id
      -- , a_ship_loc.ADDRESS1
      -- , a_ship_loc.address2
      -- , a_ship_loc.CITY
      -- , a_ship_loc.postal_code
      -- , a_ship_loc.country
      -- , a_ship_loc.county
      , hcas.cust_acct_site_id
      , hcas.cust_account_id
      , hcas.orig_system_reference
      , hca.ACCOUNT_NAME
	  -- , a_ship_loc.location_id SHip_to_Location
    FROM
      hz_parties hzp
      , hz_party_sites hps
      , hz_party_site_uses hpsu
      , hz_cust_accounts hca
      , hz_cust_acct_sites_all hcas
      , hz_cust_site_uses_all hcsu
      -- , hz_locations a_ship_loc
    WHERE
      1                        =1
    AND hzp.party_id           = hps.party_id
    AND hzp.party_id           = hca.party_id
    AND hcas.party_site_id     = hps.party_site_id
    AND hcas.cust_account_id   = hca.cust_account_id
    AND hcas.cust_acct_site_id = hcsu.cust_acct_site_id
    AND hps.party_site_id      = hpsu.party_site_id
    AND hpsu.site_use_type     = hcsu.site_use_code
    -- AND a_ship_loc.location_id = hps.location_id
    AND hcsu.site_use_code     ='SHIP_TO'
	-- and hps.party_site_id= 
	
	
	300000070794097