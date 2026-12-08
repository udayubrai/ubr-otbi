-- ============================================================
-- REPORT  : Onhand Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_ATTR_ONHAND_VALUATIONS, CST_VAL_STRUCTURES_B, CST_VAL_UNITS_B, EGP_CATEGORIES_VL, EGP_DEFAULT_CATEGORY_SETS, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_VL, INV_UNITS_OF_MEASURE_VL
-- PARAMS  : :P_COST_BOOK_ID, :P_COST_ORG_ID, :P_COST_SUMMARIZATION, :P_FROM_CATEGORY, :P_FROM_ITEM, :P_FROM_VAL_UNIT_CODE, :P_INCLUDE_NEGATIVE_QTY, :P_INCLUDE_ZERO_COST, :P_ITEM_TYPE, :P_PERIOD_NAME, :P_TO_CATEGORY, :P_TO_ITEM, :P_TO_VAL_UNIT_CODE, :P_UNACCOUNTED_ONLY, :P_VALUATION_STRUCTURE_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 109@2024-09-28_234600 (last saved 2025-07-28)
-- FAMILY  : F361 (variant)
-- TAGS    : onhand, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH qty AS
  (
    SELECT
      caov.cost_org_id
      , caov.cost_book_id
      , caov.val_unit_id
      , caov.inventory_item_id
      , caov.period_name
      ,
      CASE
        caov.cost_method_code
      WHEN
        'STANDARD'
      THEN
        caov.standard_cost
      WHEN
        'PERPETUAL_AVERAGE'
      THEN
        caov.perp_average_cost
      WHEN
        'ACTUAL'
      THEN
        caov.vu_unit_cost
      WHEN
        'PERIODIC_AVERAGE'
      THEN
        caov.periodic_avg_cost
      ELSE
        NULL
      END total_unit_cost
      ,
      CASE
        nvl(caov1.cost_method_code,'NULL')
      WHEN
        'STANDARD'
      THEN
        caov1.standard_cost
      WHEN
        'PERPETUAL_AVERAGE'
      THEN
        caov1.perp_average_cost
      WHEN
        'ACTUAL'
      THEN
        caov1.vu_unit_cost
      WHEN
        'PERIODIC_AVERAGE'
      THEN
        caov1.periodic_avg_cost
      WHEN
        'NULL'
      THEN
        0
      ELSE
        NULL
      END prior_per_total_unit_cost
                                  , MAX(caov.inventory_org_id) inventory_org_id
                                  , MAX(caov.uom_code) uom_code
                                  , SUM(caov.quantity_onhand) quantity_onhand
                                  , SUM(caov.starting_quantity) starting_quantity
                                  , SUM(caov.new_receipt_quantity) new_receipt_quantity
                                  , SUM(caov.new_issue_quantity) new_issue_quantity
                                  , SUM(caov.quantity_onhand * DECODE(caov.cost_method_code
                                  , 'PERPETUAL_AVERAGE', caov.perp_average_cost
          , 'ACTUAL'              , caov.vu_unit_cost
            , 'STANDARD'          , caov.standard_cost
              , 'PERIODIC_AVERAGE', caov.PERIODIC_AVG_COST)) AS current_period_inv_val
      , SUM(caov1.quantity_onhand * DECODE(caov1.cost_method_code
                                  , 'PERPETUAL_AVERAGE', caov1.perp_average_cost
          , 'ACTUAL'              , caov1.vu_unit_cost
            , 'STANDARD'          , caov1.standard_cost
              , 'PERIODIC_AVERAGE', caov1.PERIODIC_AVG_COST)) AS prior_period_inv_val
      , SUM(caov.quantity_onhand * DECODE(caov.cost_method_code
                                  , 'PERPETUAL_AVERAGE', caov.perp_average_cost
          , 'ACTUAL'              , caov.vu_unit_cost
            , 'STANDARD'          , caov.standard_cost
              , 'PERIODIC_AVERAGE', caov.PERIODIC_AVG_COST) - NVL(caov1.quantity_onhand * DECODE(caov1.cost_method_code
        , 'PERPETUAL_AVERAGE'     , caov1.perp_average_cost
          , 'ACTUAL'              , caov1.vu_unit_cost
            , 'STANDARD'          , caov1.standard_cost
              , 'PERIODIC_AVERAGE', caov1.PERIODIC_AVG_COST), 0)) AS net_activity
      , SUM((caov.amount      + caov.writeoff_amount )-(NVL(caov1.amount + caov1.writeoff_amount,0))) costed_amount
      , SUM((caov.acctd_amount+caov.acctd_writeoff_amount)-NVL((caov1.acctd_amount+caov1.acctd_writeoff_amount),0)) acctd_amount
      , SUM(((( caov.amount   + caov.writeoff_amount ) - NVL((caov1.amount + caov1.writeoff_amount), 0)) - (( caov.acctd_amount + caov.acctd_writeoff_amount + caov.excl_from_acctg_amount + caov.excl_from_acctg_wo_amount) - NVL((caov1.acctd_amount + caov1.acctd_writeoff_amount + caov1.excl_from_acctg_amount + caov1.excl_from_acctg_wo_amount), 0)))) AS unacctd_amount
    FROM
      cst_attr_onhand_valuations caov
      , cst_attr_onhand_valuations caov1
    WHERE
      caov.cost_org_id =:p_cost_org_id
    AND caov.cost_book_id =:p_cost_book_id
    AND caov.period_name =:p_period_name
    AND caov.prior_valuation_id = caov1.valuation_id (+)
    AND caov.cost_org_id        = caov1.cost_org_id ( +)
    AND caov.cost_book_id       = caov1.cost_book_id (+)
    GROUP BY
      caov.cost_org_id
      , caov.cost_book_id
      , caov.val_unit_id
      , caov.inventory_item_id
      , caov.period_name
      ,
      CASE
        caov.cost_method_code
      WHEN
        'STANDARD'
      THEN
        caov.standard_cost
      WHEN
        'PERPETUAL_AVERAGE'
      THEN
        caov.perp_average_cost
      WHEN
        'ACTUAL'
      THEN
        caov.vu_unit_cost
      WHEN
        'PERIODIC_AVERAGE'
      THEN
        caov.periodic_avg_cost
      ELSE
        NULL
      END
      ,
      CASE
        nvl(caov1.cost_method_code,'NULL')
      WHEN
        'STANDARD'
      THEN
        caov1.standard_cost
      WHEN
        'PERPETUAL_AVERAGE'
      THEN
        caov1.perp_average_cost
      WHEN
        'ACTUAL'
      THEN
        caov1.vu_unit_cost
      WHEN
        'PERIODIC_AVERAGE'
      THEN
        caov1.periodic_avg_cost
      WHEN
        'NULL'
      THEN
        0
      ELSE
        NULL
      END )
  ,ec AS
  (
    SELECT
      eic.inventory_item_id
      , eic.category_id
      , eic.organization_id
      , ecv.category_name
      , ecv.category_code
    FROM
      egp_item_categories eic
      , egp_default_category_sets edc
      , egp_categories_vl ecv
    WHERE
      eic.category_set_id      = edc.category_set_id
    AND edc.functional_area_id = 5
    AND eic.category_id        = ecv.category_id )
SELECT
  /*+ leading(qty) USE_HASH(amt) */
  vu.val_unit_code val_unit_code_8
  , esi.item_number item_number_8
  , esi.description description_8
  ,
  /*Added this as part of Bug# 35381965*/
  iuom.unit_of_measure uom_code_8
  , ec.category_name category_name_8
  , qty.quantity_onhand quantity_onhand_8
  , qty.starting_quantity starting_quantity_8
  , qty.new_receipt_quantity new_receipt_quantity_8
  , qty.new_issue_quantity new_issue_quantity_8
  , 'All' cost_element_code_8
  , qty.total_unit_cost unit_cost_8
  , SUM(qty.current_period_inv_val) curr_inv_val_8
  , SUM(qty.prior_period_inv_val) prior_inv_val_8
  , SUM(qty.net_activity) net_activity_8
  , SUM(qty.costed_amount) period_costed_amount_8
  , SUM(qty.acctd_amount) period_acctd_amount_8
  , SUM(qty.unacctd_amount) unacctd_amount_8
FROM
  qty
  ,
  --    cst_cost_org_parameters ccop,
  egp_system_items_vl esi
  ,
  /*Replaced egp_system_items_b_v with egp_system_items_vl as part of Bug# 35381965*/
  cst_val_structures_b vs
  , cst_val_units_b vu
  , ec
  , inv_units_of_measure_vl iuom
WHERE
  --       qty.cost_org_id = ccop.cost_org_id
  --    AND
  qty.inventory_org_id = esi.organization_id (+)
  /*Replaced inner join with outer join as part of Bug# 35381965*/
AND qty.inventory_item_id = esi.inventory_item_id (+)
  /*Replaced inner join with outer join as part of Bug# 35381965*/
AND iuom.uom_code = qty.uom_code
AND (
    :p_item_type IS NULL
  OR esi.item_type =:p_item_type )
AND vs.val_structure_id        = vu.val_structure_id
AND vs.val_structure_type_code = DECODE(:p_valuation_structure_type
                ,'CONSIGNED','CONSIGNED'
      ,'EXPENSE','EXPENSE'
        ,'ASSET')
AND qty.val_unit_id       = vu.val_unit_id
AND qty.inventory_item_id = ec.inventory_item_id (+)
AND qty.inventory_org_id  = ec.organization_id (  +)
AND (
    (
      nvl(:p_include_negative_qty,'Y') = 'Y' )
  OR (
      :p_include_negative_qty = 'N'
    AND qty.quantity_onhand   > 0 )
  OR (
      :p_include_negative_qty = 'NEGATIVE_ONLY'
    AND qty.quantity_onhand   < 0 ) )
  --AND ( ( nvl(:p_include_negative_qty,'Y') = 'Y' ) OR (
  --    :p_include_negative_qty = 'N'
  --    AND qty.quantity_onhand > 0
  --)
  --                                          OR (
  --    :p_include_negative_qty = 'NEG_ONLY'
  --    AND qty.quantity_onhand < 0
  --) )
AND (
    (
      NVL(:p_include_zero_cost, 'Y') = 'Y' )
  OR (
      :p_include_zero_cost = 'N'
    AND (
        abs(qty.total_unit_cost)            > 0
      OR abs(qty.prior_per_total_unit_cost) > 0 )
      /* Fix for bug 35698287 */
    ) )
AND (
    (
      nvl(:p_unaccounted_only,'N') = 'N' )
  OR (
      :p_unaccounted_only  = 'Y'
    AND qty.unacctd_amount <> 0 ) )
AND (
    (
      :p_from_item IS NULL )
  OR esi.item_number BETWEEN nvl(:p_from_item,esi.item_number)
  AND nvl(:p_to_item,esi.item_number) )
AND (
    (
      :p_from_val_unit_code IS NULL )
  OR vu.val_unit_code BETWEEN nvl(:p_from_val_unit_code,vu.val_unit_code)
  AND nvl(:p_to_val_unit_code,vu.val_unit_code) )
AND (
    (
      :p_from_category IS NULL )
  OR ec.category_name BETWEEN nvl(:p_from_category,ec.category_name)
  AND nvl(:p_to_category,ec.category_name) )
AND nvl(:p_cost_summarization,'Y') = 'Y'
GROUP BY
  vu.val_unit_code
  , esi.item_number
  , esi.description
  ,
  /*Added this as part of Bug# 35381965*/
  ec.category_name
  , iuom.unit_of_measure
  , qty.quantity_onhand
  , qty.starting_quantity
  , qty.new_receipt_quantity
  , qty.new_issue_quantity
  , 'All'
  , qty.total_unit_cost
ORDER BY
  vu.val_unit_code
  , ec.category_name
  , esi.item_number