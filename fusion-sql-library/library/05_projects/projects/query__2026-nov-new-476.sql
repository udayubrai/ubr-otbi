-- ============================================================
-- REPORT  : Query (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : PJB_CNTRCT_PROJ_LINKS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 476.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       LINK_ID
     , MAJOR_VERSION
     , VERSION_TYPE
     , CONTRACT_ID
     , CONTRACT_LINE_ID
     , PROJECT_ID
     , PERCENT_COMPLETE
     , FUNDING_AMOUNT
FROM pjb_cntrct_proj_links