-- ============================================================
-- REPORT  : Employees (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : HR_ALL_ORGANIZATION_UNITS_F, HR_ORG_UNIT_CLASSIFICATIONS_F, HR_ORGANIZATION_UNITS_F_TL, PER_ALL_ASSIGNMENTS_M, PER_ALL_PEOPLE_F
-- PARAMS  : :PERSONNUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 956.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  papf.person_number
  , hauft.NAME Department
  , papf.person_id
FROM
  HR_ORG_UNIT_CLASSIFICATIONS_F houcf
  , HR_ALL_ORGANIZATION_UNITS_F haouf
  , HR_ORGANIZATION_UNITS_F_TL hauft
  , per_all_assignments_m paam
  , per_all_people_f papf
WHERE
  haouf.ORGANIZATION_ID   = houcf.ORGANIZATION_ID
AND haouf.ORGANIZATION_ID = hauft.ORGANIZATION_ID
AND haouf.EFFECTIVE_START_DATE BETWEEN houcf.EFFECTIVE_START_DATE AND houcf.EFFECTIVE_END_DATE
AND hauft.LANGUAGE             = 'US'
AND hauft.EFFECTIVE_START_DATE = haouf.EFFECTIVE_START_DATE
AND hauft.EFFECTIVE_END_DATE   = haouf.EFFECTIVE_END_DATE
AND houcf.CLASSIFICATION_CODE  = 'DEPARTMENT'
AND SYSDATE BETWEEN hauft.effective_start_date AND hauft.effective_end_date
AND hauft.organization_id        = paam.organization_id
and paam.person_id               = papf.person_id
and paam.primary_assignment_flag = 'Y'
and paam.assignment_type         = 'E'
and paam.effective_latest_change = 'Y'
and sysdate between paam.effective_start_date and paam.effective_end_date
and sysdate between papf.effective_start_date and papf.effective_end_date
and papf.person_number = nvl(:personnumber,papf.person_number)
and hauft.NAME= 'Administration & Facilities'
order by
  papf.person_number asc
  ,hauft.name asc nulls first