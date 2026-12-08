-- ============================================================
-- REPORT  : Query (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : MSC_PLAN_DEFINITIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1151.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select distinct compile_designator
from msc_plan_definitions
WHERE 1=1
AND PRIVATE_PLAN=1

order by compile_designator asc