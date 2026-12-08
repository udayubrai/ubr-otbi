-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_B, CST_COST_ELEMENTS_VL, CST_SCENARIOS, CST_STD_COST_DETAILS, CST_STD_COSTS, CST_VAL_UNIT_COMBINATIONS, CST_VAL_UNITS_B, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS
-- PARAMS  : :P_EFF_DATE, :P_ITEM_NUM, :P_ORG_CODE, :P_VAL_UNIT_CODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1066.sql (last saved 2026-11-25)
-- FAMILY  : F350 (variant)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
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
              AND      nvl( :p_eff_date, trunc(sysdate) ) BETWEEN trunc(nvl(csc.effective_start_date,sysdate)) AND trunc(nvl(csc.effective_end_date, sysdate + 1))
              AND      cvub.val_unit_code = nvl(:p_val_unit_code, cvub.val_unit_code)
              GROUP BY esi.inventory_item_id
                     , cvuc.inv_org_code
                     , cost_element_code
                     , cost_element_type )
   , mat_item_cost AS
     (
              SELECT
                       inventory_item_id
                     , inv_org_code
                     , SUM(total_cost) matl_unit_cost --
              FROM     item_cost
              WHERE    cost_element_type = 'MATERIAL'
              GROUP BY inventory_item_id
                     , inv_org_code )
   , ohd_item_cost AS
     (
              SELECT
                       inventory_item_id
                     , inv_org_code
                     , SUM(total_cost) frt_unit_cost
              FROM     item_cost
              WHERE    cost_element_type = 'OVERHEAD'
              and      COST_ELEMENT_CODE ='Freight'
              GROUP BY inventory_item_id
                     , inv_org_code )
   , tot_cost AS
     (
              SELECT
                       inventory_item_id
                     , inv_org_code
                     , SUM(total_cost) total_cost
              FROM     item_cost
              GROUP BY inventory_item_id
                     , inv_org_code )
SELECT
         *
FROM     (
                           SELECT DISTINCT
                                             all_bom.assembly_num
                                           , all_bom.component_num
                                           , level bom_level
                           FROM              (
                                                             SELECT DISTINCT
                                                                             assembly_num
                                                                           , component_num
                                                             FROM            (
                                                                                    SELECT
                                                                                           esib.item_number    assembly_num
                                                                                         , esib1.item_number   component_num
                                                                                    FROM   egp_components_b    ecc
                                                                                         , egp_structures_b    esb
                                                                                         , egp_system_items_vl esib
                                                                                         , egp_system_items_vl esib1
                                                                                         , inv_org_parameters  inv
                                                                                         , tot_cost
                                                                                           -- , mat_item_cost cst
                                                                                           -- , ohd_item_cost oic
                                                                                    WHERE  esb.pk1_value              = esib.inventory_item_id
                                                                                    AND    ecc.pk1_value              = esib1.inventory_item_id
                                                                                    AND    ecc.bill_sequence_id       = esb.bill_sequence_id
                                                                                    AND    esib.organization_id       = esib1.organization_id
                                                                                    AND    esb.pk2_value              = esib1.organization_id
                                                                                    AND    esib.organization_id       = inv.organization_id
                                                                                    and    tot_cost.inventory_item_id = esib1.inventory_item_id
                                                                                    AND    tot_cost.inv_org_code      = inv.organization_code
                                                                                           -- AND    cst.inventory_item_id(+)   = esib1.inventory_item_id
                                                                                           -- AND    cst.inv_org_code (    +)   = inv.organization_code
                                                                                           -- AND    oic.inventory_item_id(+)   = esib1.inventory_item_id
                                                                                           -- AND    oic.inv_org_code (    +)   = inv.organization_code
                                                                                    AND    inv.organization_code = :p_org_code ) ) all_bom
                                        START WITH all_bom.assembly_num = :p_item_num CONNECT BY NOCYCLE PRIOR all_bom.component_num = all_bom.assembly_num
                           ORDER SIBLINGS BY all_bom.assembly_num )
ORDER BY bom_level
       ,
    assembly_num