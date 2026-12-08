-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : FND_SETID_SETS_VL, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTY_SITES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Bill to site.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
              CustomerAccount.ACCOUNT_NUMBER
              , CustomerAccount.CUST_ACCOUNT_ID AS CUST_ACCT_ID
              , CustomerAccount.STATUS          AS ACCOUNT_STATUS
              , CustomerAccountSiteUse.LOCATION
              , CustomerAccountSiteUse.SITE_USE_CODE
              , CustomerAccountSiteUse.SITE_USE_ID
              , Location.CITY
              , Location.COUNTRY
              , Location.LOCATION_ID
              , CustomerAccountSiteUse.BILL_TO_SITE_USE_ID
              , Location.ADDRESS1
              , Location.ADDRESS2
              , Location.ADDRESS3
              , Location.ADDRESS4
              , CustomerAccountSite.SET_ID AS CustomerAccountSite_SET_ID
            FROM
              HZ_CUST_ACCOUNTS CustomerAccount
              , HZ_CUST_ACCT_SITES_ALL CustomerAccountSite
              , FND_SETID_SETS_VL SetIdSet
              , HZ_PARTY_SITES PartySite
              , HZ_CUST_SITE_USES_ALL CustomerAccountSiteUse
              , HZ_LOCATIONS Location
            WHERE
         
                (
                  CustomerAccount.CUST_ACCOUNT_ID         = CustomerAccountSite.CUST_ACCOUNT_ID(     +)
                AND CustomerAccountSite.SET_ID            = SetIdSet.SET_ID(                         +)
                AND CustomerAccountSite.PARTY_SITE_ID     = PartySite.PARTY_SITE_ID(                 +)
                AND CustomerAccountSite.CUST_ACCT_SITE_ID = CustomerAccountSiteUse.CUST_ACCT_SITE_ID(+)
                AND PartySite.LOCATION_ID                 = Location.LOCATION_ID(                    +)
				and CustomerAccountSiteUse.BILL_TO_SITE_USE_ID = 100000019505023.000000)