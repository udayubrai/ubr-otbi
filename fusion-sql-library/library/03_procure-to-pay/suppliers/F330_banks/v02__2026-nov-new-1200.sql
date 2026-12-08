-- ============================================================
-- REPORT  : Banks Accounting (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : FND_VS_VALUE_SETS, FND_VS_VALUES_B, HZ_PARTIES, HZ_PERSON_PROFILES, HZ_RELATIONSHIPS, IBY_EXT_BANK_ACCOUNTS_V, POZ_SUPP_BANK_ACCT_REQUESTS, POZ_SUPP_REQUESTS, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS, POZ_SUPPLIERS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1200.sql (last saved 2026-11-25)
-- FAMILY  : F330 (variant)
-- TAGS    : banks, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===================================================================================================*
|                   	Supplier Bank Account Update Notification Report                  	 |
|--------------------------------------------------------------------------------------------------- |
|                           		MODIFICATION LOG                                         		 |
|--------------------------------------------------------------------------------------------------- |
|   Date         		|   Author         |   Description                    						 |
|---------------------  |------------------|-------------------------------------------------------- |
|  22 May 2026    		| Samuel           | Creation of the report as per the   spec document	     |
|  16 Oct 2026    		| Uday             | 	last_update_date and sysdate in PST    				 |
*===================================================================================================*
*/
WITH contact AS
     (
            SELECT
                   hp.party_name
                 , hp.email_address
                 , hpp.party_id
                 , hpp.person_profile_id
                 , hpp.attribute1 AS accounting_contact_type_code
                 , hpp.owner_party_id
                 , pssa.vendor_site_id
            FROM   hz_person_profiles       hpp
                 , hz_parties               hp
                 , fnd_vs_values_b          fvv
                 , fnd_vs_value_sets        fvs
                 , hz_relationships         hr
                 , poz_suppliers            ps
                 , poz_supplier_sites_all_m pssa
            WHERE  hpp.party_id         = hp.party_id
            AND    hpp.attribute1       = fvv.value
            AND    fvv.value_set_id     = fvs.value_set_id
            AND    hpp.party_id         = hr.subject_id
            AND    hr.relationship_code = 'CONTACT_OF'
            AND    hr.object_id         = ps.party_id
            AND    ps.vendor_id         = pssa.vendor_id
            AND    fvs.value_set_code   = 'CUSTOM_ACCOUNTING_CONTACT_TYPE'
            AND    hpp.attribute1       = 'ACH BANK CHANGE' )
------------------Main Query---------------------
SELECT
       psbar.ext_bank_account_id
     , psbar.CHANGE_REQ_ROW_TYPE
     , psbar.CREATION_DATE
     , psbar.LAST_UPDATED_BY
     , psbar.last_update_date
     , psbar.VENDOR_SITE_ID
     , psbar.supp_request_id
     , psv.vendor_name
     , psv.segment1 sup_number
     , ieba.bank_name
     , ieba.bank_branch_name
     , ieba.bank_account_number
     , ct.party_name
     , ct.email_address
     , TRUNC(psbar.last_update_date)
     , TRUNC(SYSDATE)
     , trunc(from_tz(CAST(psbar.last_update_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') PST
     , trunc(from_tz(CAST(sysdate AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST')                sys_pst
FROM   poz_supp_bank_acct_requests                                                         psbar
     , poz_supp_requests                                                                   psr
     ,
       --iby_ext_bank_accounts       ieba,
       IBY_EXT_BANK_ACCOUNTS_V ieba
     , poz_supplier_sites_v    pssv
     , poz_suppliers_v         psv
     , contact                 ct
WHERE  1                       = 1
AND    psr.supp_request_id     = psbar.supp_request_id
AND    psr.REQUEST_STATUS_CODE = 'PROCESSED'
AND    psbar.ASSOCIATED_ENTITY = 'SITE'
AND    psbar.CHANGE_REQ_ROW_TYPE IN ('NEW'
                                   , 'CHANGE')
AND    ieba.ext_bank_account_id = psbar.ext_bank_account_id
       -- AND  ieba.ext_bank_account_id IN  (759,419,92)
AND    pssv.VENDOR_SITE_ID = psbar.VENDOR_SITE_ID
AND    psv.vendor_id       = pssv.vendor_id
AND    ct.vendor_site_id   = pssv.vendor_site_id
AND    ct.email_address IS NOT NULL
       -- AND  TRUNC(psbar.last_update_date) = TRUNC(SYSDATE)
AND    trunc(from_tz(CAST(sysdate AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST')=trunc(from_tz(CAST(psbar.last_update_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST')
       -- trunc(from_tz(CAST(psbar.last_update_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST')