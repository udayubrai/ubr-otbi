-- ============================================================
-- REPORT  : Accounting (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : PJB_INV_LINE_DISTS, PJF_PROJECTS_ALL_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 47.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
  PJF_PROJ.Segment1     AS Project_Number
FROM PJB_INV_LINE_DISTS INVDIST
  , PJF_PROJECTS_ALL_VL PJF_PROJ
WHERE 1                            = 1
AND INVDIST.Transaction_Project_Id = Pjf_Proj.Project_Id