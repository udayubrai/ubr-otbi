-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 763.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- 100000019504920

select
      -- hps.PARTY_SITE_NAME
	  hcsu.*
    from
      -- HZ_PARTY_SITES hps
       HZ_CUST_ACCT_SITES_ALL hcas
	   ,hz_cust_site_uses_all hcsu
    where
      hcsu.site_use_id=100000019505150
    -- and hps.party_site_id   = hcas.party_site_id
	AND hcas.cust_acct_site_id= hcsu.cust_acct_site_id
    -- and l.party_type_code   ='C'
    -- and l.party_type_code   ='C'