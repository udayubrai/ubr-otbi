-- ============================================================
-- REPORT  : Employees (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : HR_ORGANIZATION_INFORMATION_F, PER_ALL_PEOPLE_F, PER_PERSON_NAMES_F
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : CC manager.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  ORG_INFORMATION3 company
  , ORG_INFORMATION1 cost_center
  , org_information6 manage_id
  , pernames.full_name
FROM
  HR_ORGANIZATION_INFORMATION_F orgInfo
  , per_all_people_f p
  , PER_PERSON_NAMES_F PERNAMES
WHERE
  1                                 =1
AND orgInfo.ORG_INFORMATION_CONTEXT = 'PER_GL_COST_CENTER_INFO'
AND TRUNC(SYSDATE) BETWEEN orgInfo.effective_start_date AND orgInfo.effective_end_date
and org_information6= p.person_id
and p.person_id     = pernames.person_id