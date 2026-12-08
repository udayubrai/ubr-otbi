-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 916.sql (last saved 2025-07-28)
-- FAMILY  : F040 (variant)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*Site details*/
select
       hps.*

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
	   and hca.account_number='<ACCOUNT_NUMBER>'
       -- AND rownum < 5
 /*       AND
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
       ) */