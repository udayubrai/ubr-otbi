-- ============================================================
-- REPORT  : Customers Accounting (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : HZ_CUST_ACCOUNTS, OKC_K_HEADERS_ALL_B, PJB_INV_LINE_DISTS, PJF_PROJECTS_ALL_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 43.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : customers, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  hz_cust.account_name                 AS Customer_Name
  , okc_hdr.contract_number            AS Contract_Number
  , pjf_proj.segment1                  AS Project_Number
  , invdist.bill_transaction_type_code AS Transaction_Type
  , invdist.transaction_date           AS Transaction_Date
  , invdist.transaction_id             AS Transaction_Number
  -- , per_people.display_name            AS Resource_Name
  -- , pjf_roles.role_name                AS Item_Project_Role
FROM pjb_inv_line_dists                invdist
  , okc_k_headers_all_b                okc_hdr
  , hz_cust_accounts                   hz_cust
  , pjf_projects_all_b                 pjf_proj
  -- , per_all_people_f                   per_people
  -- , pjf_project_parties                pjf_parties
  -- , pjf_proj_role_types_vl             pjf_roles
  -- , pjt_project_resource               pjt_res
WHERE invdist.contract_id          = okc_hdr.id(                 +)
AND invdist.major_version          = okc_hdr.major_version(      +)
AND okc_hdr.customer_id            = hz_cust.cust_account_id(    +)
AND invdist.transaction_project_id = pjf_proj.project_id(        +)
-- AND invdist.transaction_project_id = pjf_parties.project_id(     +)
-- AND pjf_parties.resource_source_id = per_people.person_id(       +)
-- AND pjf_parties.project_role_id    = pjf_roles.proj_role_type_id(+)
-- AND invdist.transaction_project_id = pjt_res.project_id(         +)
-- AND pjt_res.resource_id            = per_people.person_id(       +)
-- AND TRUNC(SYSDATE) BETWEEN per_people.effective_start_date(      +) AND per_people.effective_end_date(+)