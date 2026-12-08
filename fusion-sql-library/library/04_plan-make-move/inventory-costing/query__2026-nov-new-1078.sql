-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1078.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select distinct wwdn.work_def_name
from 
wis_work_definitions         wwd,
    wis_work_definition_names_tl wwdn,  
    wis_work_methods_tl          wwmtl,
    inv_org_parameters           iop
WHERE
        1 = 1
    AND wwd.work_definition_name_id = wwdn.work_definition_name_id
    AND wwdn.language = 'US'
    AND wwd.work_method_id = wwmtl.work_method_id
    AND wwmtl.language = 'US'
    AND wwmtl.work_method_name = 'Process Manufacturing' 
    AND wwd.organization_id = iop.organization_id
    AND iop.mfg_plant_flag = 'Y'