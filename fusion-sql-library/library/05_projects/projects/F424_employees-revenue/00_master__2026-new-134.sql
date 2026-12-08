-- ============================================================
-- REPORT  : Employees Revenue (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : GL_PERIOD_NAME, HR_ALL_ORGANIZATION_UNITS_F_VL, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTIES, OKC_K_HEADERS_ALL_B, OKC_K_LINES_B, PAY_PAY_RELATIONSHIPS_DN, PAY_REL_GROUPS_DN, PER_ALL_ASSIGNMENTS_M, PER_ALL_PEOPLE_F, PER_LOCATIONS, PJB_BILLING_EVENTS, PJB_REV_DISTRIBUTIONS, PJC_EXP_ITEMS_ALL, PJF_EVENT_TYPES_TL, PJF_PROJECTS_ALL_B
-- PARAMS  : :P_CONTRACT_NUMBER, :P_CUSTOMER_NAME, :P_PERIOD_NAME, :P_PROJECT_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 134.sql (last saved 2026-11-13)
-- FAMILY  : F424 (master)
-- TAGS    : employees, revenue
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select * from (
SELECT
  hp.party_name AS customer
  , kh.contract_number AS contract_number
  , prd.gl_period_name AS gl_period_name
  , prb.segment1 AS Project_Name
  -- , pje.EVENT_TYPE_NAME AS discipline
  , NVL(paf.ASS_ATTRIBUTE2,'Blank') AS discipline
  -- , SUM(nvl(prd.ledger_curr_revenue_amt, 0)) AS ledger_curr_revenue_amt
  ,prd.ledger_curr_revenue_amt
  , 1 orderby
FROM okc_k_headers_all_b kh
  , okc_k_lines_b kl
  , pjb_rev_distributions prd
  , pjb_billing_events pjb
  , pjf_event_types_tl pje
  , PJC_EXP_ITEMS_ALL pjc
  , per_all_people_f papf
  , pay_pay_relationships_dn pprd
  , pay_rel_groups_dn prg
  , per_all_assignments_m paf
  , per_locations pl
  , hz_cust_site_uses_all hcsu
  , hz_cust_acct_sites_all hcas
  , hz_cust_accounts hca
  , hz_parties hp
  , hr_all_organization_units_f_vl dept
  , pjf_projects_all_b prb
WHERE 1 = 1
  -- AND kh.contract_number = 'Test Project AMS'
  -- AND prd.gl_period_name='Sep-25'
  --AND prb.segment1='Byrne P2 AMS Sup'
AND kh.id = kl.dnz_chr_id
AND kh.version_type = 'C'
AND kh.template_yn = 'N'
AND kh.id = prd.contract_id
AND kl.id = prd.contract_line_id
AND kl.major_version = prd.major_version
AND prd.transaction_id = pjb.event_id (+)
AND pjb.event_type_id = pje.event_type_id (+)
AND pje.language(+) = 'US'
AND prd.transaction_id=pjc.EXPENDITURE_ITEM_ID(+)
AND pjc.incurred_by_person_id = papf.person_id(+)
AND papf.person_id = pprd.person_id(+)
AND pprd.payroll_relationship_id = prg.payroll_relationship_id(+)
AND prg.group_type(+) = 'A'
AND prg.assignment_id = paf.assignment_id(+)
AND paf.effective_latest_change(+) = 'Y'
  -- AND paf.assignment_type(+) = 'E'
AND paf.assignment_status_type(+) = 'ACTIVE'
AND paf.primary_flag(+) = 'Y'
AND paf.location_id = pl.location_id(+)
AND paf.organization_id = dept.organization_id (+)
AND kl.ship_to_site_use_id = hcsu.site_use_id
AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id
AND hcas.cust_account_id = hca.cust_account_id
AND hca.party_id = hp.party_id
AND pjb.organization_id = dept.organization_id(+)
AND prb.project_id = prd.LINKED_PROJECT_ID
AND (
    prd.gl_period_name IN (:p_period_name)
    OR coalesce(:p_period_name, NULL) IS NULL )
AND (
    hp.party_name IN (:p_customer_name)
    OR coalesce(:p_customer_name, NULL) IS NULL )
AND (
    kh.contract_number IN (:p_contract_number)
    OR coalesce(:p_contract_number, NULL) IS NULL )
AND (
    prb.segment1 IN (:p_project_number)
    OR coalesce(:p_project_number, NULL) IS NULL )
-- GROUP BY hp.party_name
  -- , kh.contract_number
  -- , prd.gl_period_name
  -- , dept.name
  -- , prb.segment1
  -- , paf.ASS_ATTRIBUTE2
  -- , pje.EVENT_TYPE_NAME


UNION ALL

SELECT
  hp.party_name AS customer
  , kh.contract_number AS contract_number
  , prd.gl_period_name AS gl_period_name
  , prb.segment1 AS Project_Name
  , NVL(pje.EVENT_TYPE_NAME,'Blank') AS discipline
  -- , paf.ASS_ATTRIBUTE2 AS discipline
  -- , SUM(nvl(prd.ledger_curr_revenue_amt, 0)) AS ledger_curr_revenue_amt
    ,prd.ledger_curr_revenue_amt
, 2 orderby
FROM okc_k_headers_all_b kh
  , okc_k_lines_b kl
  , pjb_rev_distributions prd
  , pjb_billing_events pjb
  , pjf_event_types_tl pje
  , PJC_EXP_ITEMS_ALL pjc
  , per_all_people_f papf
  , pay_pay_relationships_dn pprd
  , pay_rel_groups_dn prg
  , per_all_assignments_m paf
  , per_locations pl
  , hz_cust_site_uses_all hcsu
  , hz_cust_acct_sites_all hcas
  , hz_cust_accounts hca
  , hz_parties hp
  , hr_all_organization_units_f_vl dept
  , pjf_projects_all_b prb
WHERE 1 = 1
  -- AND kh.contract_number = 'Test Project AMS'
  -- AND prd.gl_period_name='Sep-25'
  --AND prb.segment1='Byrne P2 AMS Sup'
AND kh.id = kl.dnz_chr_id
AND kh.version_type = 'C'
AND kh.template_yn = 'N'
AND kh.id = prd.contract_id
AND kl.id = prd.contract_line_id
AND kl.major_version = prd.major_version
AND prd.transaction_id = pjb.event_id (+)
AND pjb.event_type_id = pje.event_type_id (+)
AND pje.language(+) = 'US'
AND prd.transaction_id=pjc.EXPENDITURE_ITEM_ID(+)
AND pjc.incurred_by_person_id = papf.person_id(+)
AND papf.person_id = pprd.person_id(+)
AND pprd.payroll_relationship_id = prg.payroll_relationship_id(+)
AND prg.group_type(+) = 'A'
AND prg.assignment_id = paf.assignment_id(+)
AND paf.effective_latest_change(+) = 'Y'
  -- AND paf.assignment_type(+) = 'E'
AND paf.assignment_status_type(+) = 'ACTIVE'
AND paf.primary_flag(+) = 'Y'
AND paf.location_id = pl.location_id(+)
AND paf.organization_id = dept.organization_id (+)
AND kl.ship_to_site_use_id = hcsu.site_use_id
AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id
AND hcas.cust_account_id = hca.cust_account_id
AND hca.party_id = hp.party_id
AND pjb.organization_id = dept.organization_id(+)
AND prb.project_id = prd.LINKED_PROJECT_ID
AND (
    prd.gl_period_name IN (:p_period_name)
    OR coalesce(:p_period_name, NULL) IS NULL )
AND (
    hp.party_name IN (:p_customer_name)
    OR coalesce(:p_customer_name, NULL) IS NULL )
AND (
    kh.contract_number IN (:p_contract_number)
    OR coalesce(:p_contract_number, NULL) IS NULL )
AND (
    prb.segment1 IN (:p_project_number)
    OR coalesce(:p_project_number, NULL) IS NULL )
-- GROUP BY hp.party_name
  -- , kh.contract_number
  -- , prd.gl_period_name
  -- , dept.name
  -- , prb.segment1
  ,  paf.ASS_ATTRIBUTE2
  -- , pje.EVENT_TYPE_NAME
-- ,2
) order by orderby