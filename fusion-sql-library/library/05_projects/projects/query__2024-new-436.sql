-- ============================================================
-- REPORT  : Query (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : PJF_PROJ_ELEMENTS_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 436.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
ppev.NAME task_name
FROM 
  ,PJF_PROJ_ELEMENTS_VL ppev
  AND prda.PJC_TASK_ID                 = ppev.PROJ_ELEMENT_ID(  +)