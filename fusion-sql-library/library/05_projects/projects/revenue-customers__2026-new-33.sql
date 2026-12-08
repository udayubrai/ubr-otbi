-- ============================================================
-- REPORT  : Revenue Customers (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTIES, OKC_K_HEADERS_ALL_B, OKC_K_LINES_B, OKC_K_PARTY_ROLES_B, PJB_INVOICE_HEADERS, PJB_REV_DISTRIBUTIONS, PJF_PROJECTS_ALL_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 33.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : revenue, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT distinct
     bu.bu_name                                                    AS contract_business_unit
    ,hp.party_name                                                 AS customer_name
    ,kh.contract_number                                            AS contract_name
    ,pp.segment1                                                   AS project_number
    ,pp.project_status_code
 ,pih.RA_INVOICE_NUMBER Trx_number    --pih.invoice_num
,to_char(pih.INVOICE_DATE ,'mm-dd-yyyy')  trx_date
,null trx_type
,null Resource_name
,null Item_Project_Role



FROM
    okc_k_headers_all_b      kh
    ,okc_k_lines_b            kl
    ,pjb_rev_distributions    prd
    ,pjf_projects_all_b       pp
    ,fun_all_business_units_v bu
    ,okc_k_party_roles_b      kr
    ,hz_cust_site_uses_all    hcsu
    ,hz_cust_acct_sites_all   hcas
    ,hz_cust_accounts         hca
    ,hz_parties               hp
,pjb_invoice_headers pih
 
WHERE
        1 = 1
    AND kh.id = kl.chr_id
    AND kh.id = prd.contract_id(+)
    AND kl.id = prd.contract_line_id(+)
    AND kl.major_version = prd.major_version(+)
    AND prd.linked_project_id = pp.project_id
    AND kh.org_id = bu.bu_id
    AND kh.id = kr.dnz_chr_id(+)
    AND kr.rle_code(+) = 'CUSTOMER'
    AND kr.jtot_object1_code(+) = 'OKX_PARTY'
    AND kl.ship_to_site_use_id = hcsu.site_use_id(+)
    AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id(+)
    AND hcas.cust_account_id = hca.cust_account_id(+)
    AND kr.object1_id1 = hca.party_id (+)
    AND hca.party_id = hp.party_id(+)
 and kh.id=pih.contract_id
 and kh.MAJOR_VERSION=pih.MAJOR_VERSION
and kh.id='300000005388512'
 