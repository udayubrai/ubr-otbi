-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_B, INV_ORG_PARAMETERS
-- PARAMS  : :BASEDON, :P_WDN
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1095.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select distinct
                wwdn.work_def_name
from            wis_work_definitions         wwd
              , wis_work_definition_names_tl wwdn
              , wis_work_methods_tl          wwmtl
              , inv_org_parameters           iop
WHERE           1                           = 1
AND             wwd.work_definition_name_id = wwdn.work_definition_name_id
AND             wwdn.language               = 'US'
AND             wwd.work_method_id          = wwmtl.work_method_id
AND             wwmtl.language              = 'US'
AND             wwmtl.work_method_name      = 'Process Manufacturing'
AND             wwd.organization_id         = iop.organization_id
AND             iop.mfg_plant_flag          = 'Y'
AND             :BasedOn='WD'
AND             wwd.work_definition_name_id IN
                (
                                SELECT DISTINCT
                                                wis_work_definitions.work_definition_name_id
                                FROM            wis_work_definitions wis_work_definitions
                                              , egp_system_items_b   ESIB
                                WHERE           1                                      =1
                                AND             wis_work_definitions.organization_id   = ESIB.organization_id(  +)
                                AND             wis_work_definitions.inventory_item_id = ESIB.inventory_item_id(+)
                                AND             :BasedOn='WD'
								AND ESIB.item_number IN (:p_wdn))
order by        1
---------
SELECT DISTINCT
                ESIB.item_number
              , wis_work_definitions.wwd.work_definition_name_id
FROM            wis_work_definitions wis_work_definitions
              , egp_system_items_b   ESIB
WHERE           1                                      =1
AND             wis_work_definitions.organization_id   = ESIB.organization_id(  +)
AND             wis_work_definitions.inventory_item_id = ESIB.inventory_item_id(+)
AND             :BasedOn='WD'
 AND