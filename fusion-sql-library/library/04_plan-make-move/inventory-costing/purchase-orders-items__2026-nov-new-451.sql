-- ============================================================
-- REPORT  : Purchase Orders Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_VL, CST_COST_ELEMENTS_VL, CST_COST_ORG_BOOKS, CST_COST_ORGS_V, CST_STD_COST_DETAILS, CST_STD_COSTS, CST_VAL_UNITS_VL, EGP_SYSTEM_ITEMS_VL
-- PARAMS  : :P_ITEM_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 451.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
ReportName/DataModelName:MT Review Item Cost Report/MTReview Item Cost  DM
DataSetName: Datamodel
Purpose:Review Item Cost
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              Description
** --   --------       -------           -------------------------------
** 1    24/10/22        Satyanarayana        Initial Version 1.0
** 2    31/10/22        Satyanarayana        Initial Version 1.1
** 3    19/01/23        Satyanarayana        Initial Version 1.2
** 4    28/02/23        Satyanarayana        Initial Version 1.3
** 5    24/05/23        Satyanarayana        Initial Version 1.4
** 6    14/03/24        Satyanarayana        Initial Version 1.5
** 7    19/06/24        Satyanarayana        Initial Version 1.6 --Common Org workaround
** 8    18/04/25        Rajasekhar Kora      # INC0563924 Added created_by,creation_date
** 9    05/05/25        Divya Sri            INC0574390 05_MAY_2025 added PL1, PL2,PL3,PL4 category name
**************************************************************************
*/
with Std_Cost as
     (
              SELECT
                       cco.cost_org_name cost_organization
                     , cco.cost_org_code
                     , cbok.cost_book_code cost_book
                     -- ,
                       --iop.organization_code,
                       -- NVL(com1.inv_org_code,iop.organization_code) organization_code
                     , val.val_unit_code valuation_unit
                     -- , st.val_structure_code val_structure_code
                     , esi.attribute1 product_class_matrix
                     , esi.description item_description
                     , csc.effective_start_date snapshot_date
                     , esi.item_number
                     , decode(esi.planning_make_buy_code
                            , 1,'Make'
                            , 'Buy') make_buy_flg
                     , csc.inventory_item_id
                     -- , eicb.item_class_name item_class
                     , uom_code
                     , csc.currency_code currency_code1
                     -- , cp.cost_method_code cost_method_code
                     , csc.status_code
                     -- , cs.scenario_number
                     -- , iop.organization_id
                     , csob.cost_book_id
                     , csc.cost_org_id
                     , csc.effective_end_date eff_to_date
                     , csc.scenario_id
                     , (sum (
                         case
                         when
                           cel.cost_element_type = 'MATERIAL'
                         then
                           unit_cost
                         else
                           0
                         end ) ) material_cost
                     , (sum (
                         case
                         when
                           cel.cost_element_type = 'OVERHEAD'
                         then
                           unit_cost
                         else
                           0
                         end ) ) overhead_cost
                     , (sum (
                         case
                         when
                           cel.cost_element_type = 'RESOURCE'
                         then
                           unit_cost
                         else
                           0
                         end ) ) resource_cost
                     , (sum (
                         case
                         when
                           cel.cost_element_type = 'MATERIAL'
                           and cel.cost_element_code LIKE 'Direct Material'
                         then
                           unit_cost
                         else
                           0
                         end ) ) direct_material_cost
                     , (sum (
                         case
                         when
                           cel.cost_element_type = 'MATERIAL'
                           and cel.cost_element_code LIKE 'Outside Ops'
                         then
                           unit_cost
                         else
                           0
                         end ) ) outside_ops_cost
                     , (sum (
                         case
                         when
                           cel.cost_element_type = 'RESOURCE'
                           and cel.cost_element_code LIKE 'Direct Labor%'
                         then
                           unit_cost
                         else
                           0
                         end ) ) direct_labour_cost
                     , (sum (
                         case
                         when
                           cel.cost_element_type = 'OVERHEAD'
                           and cel.cost_element_code LIKE 'Duty'
                         then
                           unit_cost
                         else
                           0
                         end ) ) duty_cost
                     , (sum (
                         case
                         when
                           cel.cost_element_type = 'OVERHEAD'
                           and cel.cost_element_code LIKE 'Fixed Overhead'
                         then
                           unit_cost
                         else
                           0
                         end ) ) fixed_overhead_cost
                     , (sum (
                         case
                         when
                           cel.cost_element_type = 'OVERHEAD'
                           and cel.cost_element_code LIKE 'Freight'
                         then
                           unit_cost
                         else
                           0
                         end ) ) freight_cost
                     , (sum (
                         case
                         when
                           cel.cost_element_type = 'OVERHEAD'
                           and cel.cost_element_code LIKE 'Import Duty'
                         then
                           unit_cost
                         else
                           0
                         end ) ) import_duty_cost
                     , (sum (
                         case
                         when
                           cel.cost_element_type = 'OVERHEAD'
                           and cel.cost_element_code LIKE 'Import Fees'
                         then
                           unit_cost
                         else
                           0
                         end ) ) import_fees_cost
                     , (sum (
                         case
                         when
                           cel.cost_element_type = 'OVERHEAD'
                           and cel.cost_element_code LIKE 'Purchase Burden'
                         then
                           unit_cost
                         else
                           0
                         end ) ) purchase_burden_cost
                     , (sum (
                         case
                         when
                           cel.cost_element_type = 'OVERHEAD'
                           and cel.cost_element_code LIKE 'Variable Overhead'
                         then
                           unit_cost
                         else
                           0
                         end ) ) variable_overhead_cost
                     , (sum (
                         case
                         when
                           cel.cost_element_type = 'RESOURCE'
                           and cel.cost_element_code LIKE 'Direct Labor%'
                         then
                           unit_cost
                         else
                           0
                         end ) ) direct_labor1_cost
                     , (sum (
                         case
                         when
                           cel.cost_element_type = 'RESOURCE'
                           and cel.cost_element_code LIKE 'Equipment'
                         then
                           unit_cost
                         else
                           0
                         end ) ) equipment_cost
                     , (sum (
                         case
                         when --cel.cost_element_type not in('MATERIAL', 'RESOURCE', 'OVERHEAD') and
                           cel.cost_element_code not in('Direct Labor'
                                                      , 'Direct Labor1'
                                                      , 'Direct Material'
                                                      , 'Duty'
                                                      , 'Equipment'
                                                      , 'Import Duty'
                                                      , 'Fixed Overhead'
                                                      , 'Freight'
                                                      , 'Import Fees'
                                                      , 'Outside Ops'
                                                      , 'Purchase Burden'
                                                      , 'Variable Overhead')
                         then
                           unit_cost
                         else
                           0
                         end ) ) OTHER_COST
                     , (sum(unit_cost) ) total_unit_cost
                     -- , eist.inventory_item_status_name item_status
                     , esi.created_by
                     , --INC0563924
                       esi.creation_date --INC0563924
                     -- , ec_pl1.category_name PL1Category --INC0574390 05_MAY_2025
                     -- , ec_pl2.category_name PL2Category --INC0574390 05_MAY_2025
                     -- , ec_pl3.category_name PL3Category --INC0574390 05_MAY_2025
                     -- , ec_pl4.category_name PL4Category --INC0574390 05_MAY_2025
              FROM     cst_std_costs csc
                     , cst_std_cost_details csd
                     -- , cst_cost_org_parameters corg
                     , cst_cost_orgs_v cco
                     , cst_cost_elements_vl cel
                     , cst_val_units_vl val
                     -- , cst_val_unit_details det
                     -- , cst_val_structures_vl st
                     -- , CST_COST_INV_ORGS com
                     -- , cst_val_unit_combinations com1
                     , cst_cost_org_books csob
                     , cst_cost_books_vl cbok
                     , egp_system_items_vl esi
                     -- , inv_org_parameters iop
                     -- , cst_scenarios cs
                     -- , cst_cost_profiles_b cp
                     -- , egp_item_status_vl eist
                     -- , egp_item_classes_vl eicb
                     -- , egp_item_categories eic_pl1
                     -- , egp_categories_vl ec_pl1
                     -- , egp_item_categories eic_pl2
                     -- , egp_categories_vl ec_pl2
                     -- , egp_item_categories eic_pl3
                     -- , egp_categories_vl ec_pl3
                     -- , egp_item_categories eic_pl4
                     -- , egp_categories_vl ec_pl4
              WHERE    1 = 1
              AND      csc.std_cost_id = csd.std_cost_id
              -- AND      csc.cost_org_id = corg.cost_org_id(+)
              AND      csc.cost_org_id = cco.cost_org_id
              AND      csd.cost_element_id = cel.cost_element_id
              AND      csc.val_unit_id = val.val_unit_id
              -- AND      csc.val_unit_id = det.val_unit_id
              -- AND      det.val_unit_combination_id = com1.val_unit_combination_id
              -- AND      com.COST_ORG_ID =cco.cost_org_id
              -- AND      csc.val_structure_id = st.val_structure_id
              -- AND      det.val_structure_id = st.val_structure_id
              AND      csob.primary_book_flag = 'Y'
              AND      csc.cost_book_id = csob.cost_book_id
              AND      csob.cost_book_id = cbok.cost_book_id
              AND      csc.cost_book_id = cbok.cost_book_id
              AND      csob.cost_org_id = val.cost_org_id
              AND      csob.cost_book_id = val.cost_book_id
              AND      csc.inventory_item_id = esi.inventory_item_id
              -- AND      corg.validation_organization_id = esi.organization_id
              -- AND      csc.scenario_id = cs.scenario_id
              -- AND      st.val_structure_type_code = 'ASSET'
              -- AND      csc.cost_profile_id = cp.cost_profile_id
              -- AND      csc.val_structure_id = cp.val_structure_id
              -- AND      csc.status_code = 'PUBLISHED'
              -- AND      cp.cost_method_code = 'STANDARD'
              -- AND      esi.inventory_item_status_code =eist.inventory_item_status_code
              -- AND      esi.item_catalog_group_id = eicb.item_class_id (+)
              -- AND      eicb.ITEM_CLASS_CODE <>'MRO'
                       --AND nvl(com.inv_org_code,ccio.organization_code) = iop.organization_code
              -- AND      csc.cost_org_id = com.cost_org_id
              -- AND      com.inv_org_id =iop.organization_id
                       --05MAY--
              -- AND      esi.inventory_item_id = eic_pl1.inventory_item_id (+)
              -- AND      esi.organization_id = eic_pl1.organization_id (+)
/*               -- and      eic_pl1.category_set_id(+) = to_number(:p_cs_pl1)
              AND      eic_pl1.category_id = ec_pl1.category_id (+)
              AND      esi.inventory_item_id = eic_pl2.inventory_item_id (+)
              AND      esi.organization_id = eic_pl2.organization_id (+)
              -- and      eic_pl2.category_set_id(+) = to_number(:p_cs_pl2)
              AND      eic_pl2.category_id = ec_pl2.category_id (+)
              AND      esi.inventory_item_id = eic_pl3.inventory_item_id (+)
              AND      esi.organization_id = eic_pl3.organization_id (+)
              -- and      eic_pl3.category_set_id(+) = to_number(:p_cs_pl3)
              AND      eic_pl3.category_id = ec_pl3.category_id (+)
              AND      esi.inventory_item_id = eic_pl4.inventory_item_id (+)
              AND      esi.organization_id = eic_pl4.organization_id (+)
              -- and      eic_pl4.category_set_id(+) = to_number(:p_cs_pl4)
              AND      eic_pl4.category_id = ec_pl4.category_id (+) */
                       --PARAMETERS
              -- AND      (
                         -- st.val_structure_id IN (:p_val_str_name)
                         -- OR coalesce(:p_val_str_name, NULL) IS NULL )
              -- AND      (
                         -- iop.organization_id IN (:p_org_code)
                         -- OR coalesce(:p_org_code, NULL) IS NULL )
              AND      (
                         esi.inventory_item_id IN (:p_item_number)
                         OR coalesce(:p_item_number, NULL) IS NULL )
              -- AND      (
                         -- esi.planning_make_buy_code IN (:p_make_buy)
                         -- OR coalesce(:p_make_buy, NULL) IS NULL )
              -- AND      (
                         -- esi.item_catalog_group_id IN (:p_item_class)
                         -- OR coalesce(:p_item_class, NULL) IS NULL )
              -- and      trunc(:p_as_of_date) between csc.effective_start_date and csc.effective_end_date
              GROUP BY cco.cost_org_name
                     , cco.cost_org_code
                     , cbok.cost_book_code
                     -- , iop.organization_code
                     , val.val_unit_code
                  
                     , esi.attribute1
                     , esi.description
                     , csc.effective_start_date
                     , esi.item_number
                     , esi.planning_make_buy_code
                     , csc.inventory_item_id
                     -- , eicb.item_class_name
                     , uom_code
                     , csc.currency_code
                     -- , cp.cost_method_code
                     , csc.status_code
                     -- , cs.scenario_number
                     -- , iop.organization_id
                     , csob.cost_book_id
                     , csc.cost_org_id
                     , csc.effective_end_date
                     , csc.scenario_id
                     -- , eist.inventory_item_status_name
                     , esi.planner_code
                     , --INC0563924
                       esi.created_by
                     , --INC0563924
                       esi.creation_date --INC0563924
 )
--**********************
--  MAIN
--**********************
select
       d.cost_organization
     , d.cost_book
     -- , hou.name organization_name
     -- , d.organization_code
     , d.valuation_unit
     -- , d.val_structure_code
     , d.inventory_item_id
     , d.product_class_matrix
     , d.item_description
     , d.snapshot_date
     , d.item_number
     -- , d.item_class
     , d.resource_cost
     , d.uom_code
     , d.currency_code1 currency_code
     -- , d.cost_method_code
     , d.total_unit_cost d_tot_cost
     , d.material_cost
     , d.overhead_cost
     , d.direct_material_cost
     , d.outside_ops_cost
     , d.direct_labour_cost
     , d.duty_cost
     , d.fixed_overhead_cost
     , d.freight_cost
     , d.import_duty_cost
     , d.import_fees_cost
     , d.purchase_burden_cost
     , d.variable_overhead_cost
     , d.direct_labor1_cost
     , d.equipment_cost
     , d.OTHER_COST
     , d.status_code
     -- , d.scenario_number
     -- , d.make_buy_flg
     -- , item_status
     , d.created_by
     , --INC0563924
       To_char(d.creation_date,'MM/DD/YYYY') creation_date --INC0563924
     -- , d.PL1Category
     -- , d.PL2Category
     -- , d.PL3Category
     -- , d.PL4Category
from   Std_Cost d
     -- , hr_all_organization_units_x hou
where  1=1
       --InvOrgName Joins
-- and    d.organization_id = hou.organization_id