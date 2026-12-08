-- ============================================================
-- REPORT  : Employees (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : HR_ORGANIZATION_INFORMATION, PER_PERSON_NAMES_F
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 957.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select distinct
  DISPLAY_NAME
  , EFFECTIVE_START_DATE
  , EFFECTIVE_END_DATE
  , person_id
from
  fusion.per_person_names_F
where
  person_id in
  (
    select
      ORG_INFORMATION6
    from
      fusion.HR_ORGANIZATION_INFORMATION
    where
      ORG_INFORMATION_CONTEXT = 'PER_GL_COST_CENTER_INFO')