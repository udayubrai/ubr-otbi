-- ============================================================
-- REPORT  : Query (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : PJC_EXP_ITEMS_ALL, PJF_EXP_TYPES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 454.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
,EXP_Type_name as
(
  select
    PET.EXPENDITURE_TYPE_NAME
    , PEI.PROJECT_ID
  from
    PJF_EXP_TYPES_vL PET
    , pjc_exp_items_all PEI
  where
    1                         =1
  AND PET.EXPENDITURE_TYPE_ID = PEI.EXPENDITURE_TYPE_ID)