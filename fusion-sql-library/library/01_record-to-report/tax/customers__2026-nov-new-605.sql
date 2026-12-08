-- ============================================================
-- REPORT  : Customers (tax)
-- MODULE  : 01_record-to-report / tax
-- TABLES  : FND_LOOKUPS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_PARTIES, HZ_PARTY_SITES, ZX_EXEMPTIONS, ZX_PARTY_TAX_PROFILE, ZX_REGIMES_VL, ZX_REGISTRATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 605.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===========================================================================================================*
|                  				 Customer Tax Details DM Data Model	 							     	  	|
|-----------------------------------------------------------------------------------------------------------|
|                           		MODIFICATION LOG                                         		 		|
|-----------------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 		|
|---------------------  |------------------ |---------------------------------------------------------------|
| 11 Mar 2026    		| Uday Bhasker      | Added TAX EXEMPT DETAILS at site level 	 				 			|
*===========================================================================================================*
*/
WITH TAX_EXEMPT_DETAILS AS
     (
            SELECT
                   PartyTaxProfile.PARTY_TAX_PROFILE_ID
                 , PartyTaxProfile.PARTY_ID
                 , PartyTaxProfile.TAX_CLASSIFICATION_CODE
                 , TaxExemption.EXEMPT_CERTIFICATE_NUMBER
                 , TaxExemption.EXEMPTION_TYPE_CODE
                 , TaxExemption.TAX_EXEMPTION_ID
                 , TaxExemption.TAX_REGIME_CODE
                 , TaxExemption.rate_modifier
                 , TaxExemption.EXEMPTION_STATUS_CODE
                 , TaxRegime.TAX_REGIME_ID
                 , TaxRegime.TAX_REGIME_NAME
                 , zr.registration_number
                 , zr.registration_source_code
                 , fnd.meaning tax_registration_type
            FROM   ZX_PARTY_TAX_PROFILE PartyTaxProfile
                 , ZX_EXEMPTIONS TaxExemption
                 , ZX_REGIMES_VL TaxRegime
                 , zx_registrations zr
                 , fnd_lookups fnd
            WHERE  PartyTaxProfile.PARTY_TAX_PROFILE_ID = TaxExemption.PARTY_TAX_PROFILE_ID(+)
            AND    TaxExemption.TAX_REGIME_CODE = TaxRegime.TAX_REGIME_CODE( +)
            AND    PartyTaxProfile.party_tax_profile_id = zr.party_tax_profile_id( +)
            AND    PartyTaxProfile.PARTY_TYPE_CODE (+)= 'THIRD_PARTY_SITE'
            AND    zr.registration_type_code = fnd.lookup_code(+)
            AND    fnd.lookup_type(+) = 'ZX_REGISTRATIONS_TYPE')
SELECT
       hp.party_number
     , hp.party_name
     , hca.account_number
     , hca.CUST_ACCOUNT_ID
     , PartySite.PARTY_SITE_ID
     , PartySite.PARTY_SITE_NAME
     , PartySite.PARTY_SITE_NUMBER
     , TED.TAX_CLASSIFICATION_CODE
     , TED.TAX_REGIME_CODE
     , TED.REGISTRATION_NUMBER
     , TED.REGISTRATION_SOURCE_CODE
     , TED.TAX_REGISTRATION_TYPE
     , TED.EXEMPT_CERTIFICATE_NUMBER
     , TED.EXEMPTION_TYPE_CODE
     , TED.rate_modifier
     , TED.exemption_status_code
FROM   hz_parties hp
     , hz_cust_accounts hca
     , HZ_CUST_ACCT_SITES_ALL HCAS
     , HZ_PARTY_SITES PartySite
     , TAX_EXEMPT_DETAILS TED
       -- , zx_party_tax_profile zptp
       -- , zx_registrations zr
       -- , fnd_lookups fnd
       -- , zx_exemptions ze
WHERE  1=1
AND    hca.account_number LIKE 'ZZ11%T2'
AND    hp.party_id = hca.party_id
AND    HCA.CUST_ACCOUNT_ID = HCAS.CUST_ACCOUNT_ID
AND    HCAS.PARTY_SITE_ID = PartySite.PARTY_SITE_ID( +)
AND    HCAS.PARTY_SITE_ID = TED.PARTY_ID(+)
       -- AND    hp.party_id = zptp.party_id(+)
       -- AND    zptp.party_tax_profile_id = zr.party_tax_profile_id(+)
       -- AND    zr.registration_type_code = fnd.lookup_code(+)
       -- AND    fnd.lookup_type(+) = 'ZX_REGISTRATIONS_TYPE'
       -- AND    zptp.party_tax_profile_id = ze.party_tax_profile_id(+)
       --AND hp.party_number = '102220'
-- AND    hca.account_number='ZZ114644T2'
       -- GROUP BY hp.party_number
       -- , hp.party_name
       -- , hca.account_number
       -- , zptp.tax_classification_code
       -- , zr.tax_regime_code
       -- , zr.registration_number
       -- , zr.registration_source_code
       -- , fnd.meaning
       -- , ze.exempt_certificate_number
       -- , ze.rate_modifier
       -- ,
       -- ze.exemption_status_code