-- ============================================================
-- REPORT  : Banks Bursting (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : FND_VS_VALUE_SETS, FND_VS_VALUES_B, HZ_PARTIES, HZ_RELATIONSHIPS, IBY_EXT_BANK_ACCOUNTS_V, POZ_SUPP_BANK_ACCT_REQUESTS, POZ_SUPP_REQUESTS, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS, POZ_SUPPLIERS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1199.sql (last saved 2026-11-25)
-- FAMILY  : F335 (variant)
-- TAGS    : banks, bursting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Select
psbar.ext_bank_account_id   key,
'SuppBankAcctUpd' TEMPLATE, 
'rtf' AS TEMPLATE_FORMAT,
'en-US' AS LOCALE,
'HTML'       OUTPUT_FORMAT,  
'EMAIL' DEL_CHANNEL, 
'user@example.com' parameter1,
'user@example.com,user@example.com' parameter2,
'user@example.com' parameter3, 
'Notice of Change to Bank Account' parameter4, 
'The Krusteaz Company has completed either a new account setup or a change to your current account.' || CHR(10) || CHR(10) ||
       'All funds after today will be directed to the account noted.' || CHR(10) ||
       'If you have not requested ACH payments or submitted a bank account change, please contact us immediately.' || CHR(10) || CHR(10) ||
       'Supplier: ' || psv.segment1 || CHR(10) || CHR(10) ||
       'Contact for Bank Changes: ' || ct.party_name || CHR(10) || CHR(10) ||
       'If you have any questions regarding this notice, please contact user@example.com.' || CHR(10) || CHR(10) ||
       'Sent to: user@example.com'  parameter5, 
'FALSE' parameter6, 
NULL parameter7, 
NULL parameter8 
FROM
     poz_supp_bank_acct_requests psbar,
     poz_supp_requests           psr,
     IBY_EXT_BANK_ACCOUNTS_V     ieba,
     poz_supplier_sites_v        pssv,
     poz_suppliers_v             psv,
(
SELECT
    hp.party_name,
    hp.email_address,
    hpp.party_id,
    hpp.person_profile_id,
    hpp.attribute1                  AS accounting_contact_type_code,
    hpp.owner_party_id,
    pssa.vendor_site_id
FROM hz_person_profiles hpp,
     hz_parties hp,
     fnd_vs_values_b fvv,
     fnd_vs_value_sets fvs,
     hz_relationships hr,
     poz_suppliers ps,
     poz_supplier_sites_all_m pssa
WHERE hpp.party_id = hp.party_id
AND hpp.attribute1 = fvv.value
AND fvv.value_set_id = fvs.value_set_id
AND hpp.party_id = hr.subject_id
AND hr.relationship_code = 'CONTACT_OF'
AND hr.object_id = ps.party_id
AND ps.vendor_id = pssa.vendor_id
AND fvs.value_set_code = 'CUSTOM_ACCOUNTING_CONTACT_TYPE'
AND hpp.attribute1 = 'ACH BANK CHANGE'
) ct
WHERE psr.supp_request_id = psbar.supp_request_id
AND psr.REQUEST_STATUS_CODE = 'PROCESSED'
AND psbar.ASSOCIATED_ENTITY = 'SITE'
AND psbar.CHANGE_REQ_ROW_TYPE IN ('NEW','CHANGE')
AND ieba.ext_bank_account_id = psbar.ext_bank_account_id
AND pssv.VENDOR_SITE_ID = psbar.VENDOR_SITE_ID
AND psv.vendor_id = pssv.vendor_id
AND ct.vendor_site_id = pssv.vendor_site_id
AND ct.email_address IS NOT NULL
--AND  ieba.ext_bank_account_id IN  (759,419,92)
AND  trunc(from_tz(CAST(sysdate AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') = trunc(from_tz(CAST(psbar.last_update_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST')