-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_B, CST_COST_ELEMENTS_VL, CST_SCENARIOS, CST_STD_COST_DETAILS, CST_STD_COSTS, CST_VAL_UNIT_COMBINATIONS, CST_VAL_UNITS_B, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS
-- PARAMS  : :P_EFF_DATE, :P_ITEM_NUM, :P_ORG_CODE, :P_VAL_UNIT_CODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1067.sql (last saved 2026-11-25)
-- FAMILY  : F350 (variant)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===================================================================================================*
|                   			     Costed BOM Report
|--------------------------------------------------------------------------------------------------- |
|                           		MODIFICATION LOG                                         		 |
|--------------------------------------------------------------------------------------------------- |
|   Date         		|   Author          |   Description                    						 |
|---------------------  |------------------ |--------------------------------------------------------|
| 24 June 2026    		| Sravanthi         |Creation of the report as per the  updated spec document|
*===================================================================================================*
*/
WITH item_cost AS
     (
              SELECT
                       esi.inventory_item_id
                     , cvuc.inv_org_code
                     , cost_element_code
                     , cost_element_type
                     ,--SCENARIO_NUMBER,
                       round( sum(cscd.unit_cost), 5 ) AS total_cost
              FROM     cst_cost_books_b                ccbb
                     , cst_val_unit_combinations       cvuc
                     , cst_val_units_b                 cvub
                     , cst_std_costs                   csc
                     , egp_system_items_b              esi
                     , cst_scenarios                   cs
                     , cst_std_cost_details            cscd
                     , cst_cost_elements_vl            cce
              WHERE    cvub.cost_book_id     = ccbb.cost_book_id
              AND      csc.val_unit_id       = cvub.val_unit_id
              AND      csc.cost_book_id      = ccbb.cost_book_id
              AND      esi.inventory_item_id = csc.inventory_item_id
              AND      esi.organization_id   = csc.inventory_org_id
              AND      csc.scenario_id       = cs.scenario_id
              AND      csc.std_cost_id       = cscd.std_cost_id
              AND      cscd.cost_element_id  = cce.cost_element_id (+)
              AND      cs.state_code         = 'PUBLISH'
              AND      ccbb.cost_book_code   = 'KCO Primary Cost Book'
              AND      cvub.val_unit_code    = 'KCO_CST_ORG_'
                       ||cvuc.inv_org_code
                       ||'_INV'
              AND      csc.status_code = 'PUBLISHED'
              AND      nvl(:p_eff_date, trunc(sysdate)) BETWEEN trunc(nvl(csc.effective_start_date, sysdate)) AND trunc(nvl(csc.effective_end_date, sysdate + 1))
              AND      cvub.val_unit_code = nvl(:p_val_unit_code, cvub.val_unit_code)
              GROUP BY esi.inventory_item_id
                     , cvuc.inv_org_code
                     , cost_element_code
                     , cost_element_type )
SELECT
         assembly_num assembly_num1
       , bom_level    bom_level1
         -- , round( sum(total_cost), 5 ) unit_cost1
         -- ,
         -- cost_element_code cost_element_code1
FROM     (
                           SELECT DISTINCT
                                             CONNECT_BY_ROOT all_bom.assembly_num root_assembly
                                           , all_bom.assembly_num
                                           , substr( sys_connect_by_path(all_bom.assembly_num, ' <-- '), 5 ) assembly_path
                                           , level                                                           bom_level
                                           , CONNECT_BY_ISCYCLE                                              is_cycle
                                             -- ,
                                             -- total_cost,
                                             -- cost_element_code
                           FROM              (
                                                             SELECT DISTINCT
                                                                             assembly_num
                                                                           , component_num
                                                                             -- ,
                                                                             -- total_cost,
                                                                             -- cost_element_code
                                                             FROM            (
                                                                                    SELECT
                                                                                           esib.item_number  assembly_num
                                                                                         , esib1.item_number component_num
                                                                                           -- ,
                                                                                           -- tot_cost.total_cost,
                                                                                           -- cost_element_code
                                                                                    FROM   egp_components_b    ecc
                                                                                         , egp_structures_b    esb
                                                                                         , egp_system_items_vl esib
                                                                                         , egp_system_items_vl esib1
                                                                                         , inv_org_parameters  inv
                                                                                         -- ,
                                                                                           -- item_cost           tot_cost
                                                                                    WHERE  esb.pk1_value        = esib.inventory_item_id
                                                                                    AND    ecc.pk1_value        = esib1.inventory_item_id
                                                                                    AND    ecc.bill_sequence_id = esb.bill_sequence_id
                                                                                    AND    esib.organization_id = esib1.organization_id
                                                                                    AND    esb.pk2_value        = esib1.organization_id
                                                                                    AND    esib.organization_id = inv.organization_id
                                                                                           -- AND tot_cost.inventory_item_id = esib.inventory_item_id
                                                                                           -- AND tot_cost.inv_org_code = inv.organization_code
                                                                                    AND    inv.organization_code = :p_org_code ) ) all_bom START WITH all_bom.assembly_num = :p_item_num CONNECT BY NOCYCLE PRIOR all_bom.component_num = all_bom.assembly_num
                           ORDER SIBLINGS BY all_bom.assembly_num )
where    bom_level=2
         -- GROUP BY root_assembly
         -- , assembly_num
         -- , bom_level
         -- , cost_element_code
ORDER BY bom_level
       ,
    assembly_num