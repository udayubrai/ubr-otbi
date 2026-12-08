-- ============================================================
-- REPORT  : Onhand Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_ATTR_ONHAND_DETAILS, CST_ATTR_ONHAND_VALUATIONS, CST_COST_ELEMENTS_B, EGP_CATEGORIES_VL, EGP_DEFAULT_CATEGORY_SETS, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_VL, GL_LEDGERS, HR_ORGANIZATION_UNITS_F_TL
-- PARAMS  : :P_COST_BOOK_ID, :P_COST_ORG_ID, :P_ORGANIZATION_ID, :P_PERIOD_NAME, :P_SUBINVENTORY_CODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 94@2024-09-24_100258 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH qty AS (
    SELECT
        cost_org_id,
        cost_book_id,
        val_unit_id,
        period_name,
        inventory_org_id,
        subinventory_code,
        inventory_item_id,
--        CASE cost_method_code
--            WHEN 'STANDARD'           THEN standard_cost
--            WHEN 'PERPETUAL_AVERAGE'  THEN decode(sign(quantity_onhand),1,perp_average_cost,-1,
--vu_unit_cost,perp_average_cost)
--            WHEN 'ACTUAL'             THEN vu_unit_cost
--            WHEN 'PERIODIC_AVERAGE'   THEN PERIODIC_AVG_COST
--            ELSE NULL
--        END                           total_unit_cost,
        MAX(uom_code)                 uom_code,
        SUM(quantity_onhand)          quantity_onhand,
        SUM(starting_quantity)        starting_quantity,
        SUM(new_receipt_quantity)     new_receipt_quantity,
        SUM(new_issue_quantity)       new_issue_quantity
    FROM
        cst_attr_onhand_valuations
    WHERE
            cost_org_id = :p_cost_org_id
        AND cost_book_id = :p_cost_book_id
        AND period_name = :p_period_name
        AND :p_organization_id IS NULL
        AND :p_subinventory_code IS NULL
    GROUP BY
        cost_org_id,
        cost_book_id,
        val_unit_id,
        period_name,
        inventory_org_id,
        subinventory_code,
        inventory_item_id
--        ,CASE cost_method_code
--            WHEN 'STANDARD'           THEN standard_cost
--            WHEN 'PERPETUAL_AVERAGE'  THEN decode(sign(quantity_onhand),1,perp_average_cost,-1,
--vu_unit_cost,perp_average_cost)
--            WHEN 'ACTUAL'             THEN vu_unit_cost
--            WHEN 'PERIODIC_AVERAGE'   THEN PERIODIC_AVG_COST
--            ELSE NULL
--        END
	UNION
	SELECT
        cost_org_id,
        cost_book_id,
        val_unit_id,
        period_name,
        inventory_org_id,
        subinventory_code,
        inventory_item_id,
--        CASE cost_method_code
--            WHEN 'STANDARD'           THEN standard_cost
--            WHEN 'PERPETUAL_AVERAGE'  THEN decode(sign(quantity_onhand),1,perp_average_cost,-1,
--vu_unit_cost,perp_average_cost)
--            WHEN 'ACTUAL'             THEN vu_unit_cost
--            WHEN 'PERIODIC_AVERAGE'   THEN PERIODIC_AVG_COST
--            ELSE NULL
--        END                           total_unit_cost,
        MAX(uom_code)                 uom_code,
        SUM(quantity_onhand)          quantity_onhand,
        SUM(starting_quantity)        starting_quantity,
        SUM(new_receipt_quantity)     new_receipt_quantity,
        SUM(new_issue_quantity)       new_issue_quantity
    FROM
        cst_attr_onhand_valuations
    WHERE
            cost_org_id = :p_cost_org_id
        AND cost_book_id = :p_cost_book_id
        AND period_name = :p_period_name
	AND :p_organization_id IS NOT NULL
        AND inventory_org_id = :p_organization_id		
        AND :p_subinventory_code IS NULL
    GROUP BY
        cost_org_id,
        cost_book_id,
        val_unit_id,
        period_name,
        inventory_org_id,
        subinventory_code,
        inventory_item_id
--        ,CASE cost_method_code
--            WHEN 'STANDARD'           THEN standard_cost
--            WHEN 'PERPETUAL_AVERAGE'  THEN decode(sign(quantity_onhand),1,perp_average_cost,-1,
--vu_unit_cost,perp_average_cost)
--            WHEN 'ACTUAL'             THEN vu_unit_cost
--            WHEN 'PERIODIC_AVERAGE'   THEN PERIODIC_AVG_COST
--            ELSE NULL
--        END
	UNION 
	SELECT
        cost_org_id,
        cost_book_id,
        val_unit_id,
        period_name,
        inventory_org_id,
        subinventory_code,
        inventory_item_id,
--        CASE cost_method_code
--            WHEN 'STANDARD'           THEN standard_cost
--            WHEN 'PERPETUAL_AVERAGE'  THEN decode(sign(quantity_onhand),1,perp_average_cost,-1,
--vu_unit_cost,perp_average_cost)
--            WHEN 'ACTUAL'             THEN vu_unit_cost
--            WHEN 'PERIODIC_AVERAGE'   THEN PERIODIC_AVG_COST
--            ELSE NULL
--        END                           total_unit_cost,
        MAX(uom_code)                 uom_code,
        SUM(quantity_onhand)          quantity_onhand,
        SUM(starting_quantity)        starting_quantity,
        SUM(new_receipt_quantity)     new_receipt_quantity,
        SUM(new_issue_quantity)       new_issue_quantity
    FROM
        cst_attr_onhand_valuations
    WHERE
            cost_org_id = :p_cost_org_id
        AND cost_book_id = :p_cost_book_id
        AND period_name = :p_period_name
        AND :p_organization_id IS NULL
	AND :p_subinventory_code IS NOT NULL
        AND subinventory_code = :p_subinventory_code		
    GROUP BY
        cost_org_id,
        cost_book_id,
        val_unit_id,
        period_name,
        inventory_org_id,
        subinventory_code,
        inventory_item_id
--        ,CASE cost_method_code
--            WHEN 'STANDARD'           THEN standard_cost
--            WHEN 'PERPETUAL_AVERAGE'  THEN decode(sign(quantity_onhand),1,perp_average_cost,-1,
--vu_unit_cost,perp_average_cost)
--            WHEN 'ACTUAL'             THEN vu_unit_cost
--            WHEN 'PERIODIC_AVERAGE'   THEN PERIODIC_AVG_COST
--            ELSE NULL
--        END
	UNION 
	SELECT
        cost_org_id,
        cost_book_id,
        val_unit_id,
        period_name,
        inventory_org_id,
        subinventory_code,
        inventory_item_id,
--        CASE cost_method_code
--            WHEN 'STANDARD'           THEN standard_cost
--            WHEN 'PERPETUAL_AVERAGE'  THEN decode(sign(quantity_onhand),1,perp_average_cost,-1,
--vu_unit_cost,perp_average_cost)
--            WHEN 'ACTUAL'             THEN vu_unit_cost
--            WHEN 'PERIODIC_AVERAGE'   THEN PERIODIC_AVG_COST
--            ELSE NULL
--        END                           total_unit_cost,
        MAX(uom_code)                 uom_code,
        SUM(quantity_onhand)          quantity_onhand,
        SUM(starting_quantity)        starting_quantity,
        SUM(new_receipt_quantity)     new_receipt_quantity,
        SUM(new_issue_quantity)       new_issue_quantity
    FROM
        cst_attr_onhand_valuations
    WHERE
            cost_org_id = :p_cost_org_id
        AND cost_book_id = :p_cost_book_id
        AND period_name = :p_period_name
	AND :p_organization_id IS NOT NULL
        AND inventory_org_id = :p_organization_id
	AND :p_subinventory_code IS NOT NULL
        AND subinventory_code = :p_subinventory_code
    GROUP BY
        cost_org_id,
        cost_book_id,
        val_unit_id,
        period_name,
        inventory_org_id,
        subinventory_code,
        inventory_item_id
--        ,CASE cost_method_code
--            WHEN 'STANDARD'           THEN standard_cost
--            WHEN 'PERPETUAL_AVERAGE'  THEN decode(sign(quantity_onhand),1,perp_average_cost,-1,
--vu_unit_cost,perp_average_cost)
--            WHEN 'ACTUAL'             THEN vu_unit_cost
--            WHEN 'PERIODIC_AVERAGE'   THEN PERIODIC_AVG_COST
--            ELSE NULL
--        END
), amt AS (
    SELECT
        caod.cost_org_id,
        caod.cost_book_id,
        caod.val_unit_id,
        caod.period_name,
        caod.inventory_org_id,
        caod.subinventory_code,
        caod.inventory_item_id,
        ce.cost_element_code                                                         cost_element_code,
        MAX(caod.currency_code)                                                      currency_code,
        MAX(caod.cost_method_code)                                                   cost_method_code,
--        CASE caod.cost_method_code
--                  WHEN 'STANDARD'           THEN caod.standard_cost
--                  WHEN 'PERPETUAL_AVERAGE'  THEN
--decode(sign(caod.quantity_onhand),1,caod.perp_average_cost,-1,
--caod.vu_unit_cost,caod.perp_average_cost)
--                  WHEN 'ACTUAL'             THEN caod.vu_unit_cost
--                  WHEN 'PERIODIC_AVERAGE'   THEN caod.PERIODIC_AVG_COST
--                  ELSE NULL
--        END                                                                          element_unit_cost,
        SUM(caod.amount+ caod.writeoff_amount)  curr_total_costed_amount,
        SUM(NVL(caod1.amount + caod1.writeoff_amount,0)) prior_total_costed_amount,
        SUM((caod.amount + caod.writeoff_amount )-(NVL(caod1.amount + caod1.writeoff_amount,0))) costed_amount,
        SUM((caod.acctd_amount+caod.acctd_writeoff_amount)-NVL((caod1.acctd_amount+caod1.acctd_writeoff_amount),0))                          acctd_amount,
        SUM(((( caod.amount+ caod.writeoff_amount ) - NVL((caod1.amount + caod1.writeoff_amount), 0)) - (( caod.acctd_amount + caod.acctd_writeoff_amount + caod.excl_from_acctg_amount + caod.excl_from_acctg_wo_amount) - NVL((caod1.acctd_amount + caod1.acctd_writeoff_amount + caod1.excl_from_acctg_amount + caod1.excl_from_acctg_wo_amount), 0))))        AS  unacctd_amount
    FROM
        cst_attr_onhand_details  caod,cst_attr_onhand_details  caod1,
        cst_cost_elements_b      ce
    WHERE
            caod.cost_element_id = ce.cost_element_id
        AND caod.cost_org_id = :p_cost_org_id
        AND caod.cost_book_id = :p_cost_book_id
        AND caod.period_name = :p_period_name
        AND :p_organization_id IS NULL
        AND :p_subinventory_code IS NULL
        AND caod.prior_val_detail_id = caod1.val_detail_id (+)
        AND caod.cost_org_id          = caod1.cost_org_id (+)
        AND caod.cost_book_id         = caod1.cost_book_id (+)
    GROUP BY
        caod.cost_org_id,
        caod.cost_book_id,
        caod.val_unit_id,
        caod.period_name,
        caod.inventory_org_id,
        caod.subinventory_code,
        caod.inventory_item_id,
        ce.cost_element_code
--        ,CASE caod.cost_method_code
--            WHEN 'STANDARD'           THEN caod.standard_cost
--            WHEN 'PERPETUAL_AVERAGE'  THEN decode(sign(caod.quantity_onhand),1,caod.perp_average_cost,-1,
--caod.vu_unit_cost,caod.perp_average_cost)
--            WHEN 'ACTUAL'             THEN caod.vu_unit_cost
--            WHEN 'PERIODIC_AVERAGE'   THEN caod.PERIODIC_AVG_COST
--            ELSE NULL
--        END
	UNION 
	SELECT
        caod.cost_org_id,
        caod.cost_book_id,
        caod.val_unit_id,
        caod.period_name,
        caod.inventory_org_id,
        caod.subinventory_code,
        caod.inventory_item_id,
        ce.cost_element_code                                                         cost_element_code,
        MAX(caod.currency_code)                                                      currency_code,
        MAX(caod.cost_method_code)                                                   cost_method_code,
--        CASE caod.cost_method_code
--                  WHEN 'STANDARD'           THEN caod.standard_cost
--                  WHEN 'PERPETUAL_AVERAGE'  THEN
--decode(sign(caod.quantity_onhand),1,caod.perp_average_cost,-1,
--caod.vu_unit_cost,caod.perp_average_cost)
--                  WHEN 'ACTUAL'             THEN caod.vu_unit_cost
--                  WHEN 'PERIODIC_AVERAGE'   THEN caod.PERIODIC_AVG_COST
--                  ELSE NULL
--        END                                                                         element_unit_cost,
        SUM(caod.amount+ caod.writeoff_amount)  curr_total_costed_amount,
        SUM(NVL(caod1.amount + caod1.writeoff_amount,0)) prior_total_costed_amount,
        SUM((caod.amount + caod.writeoff_amount )-(NVL(caod1.amount + caod1.writeoff_amount,0))) costed_amount,
        SUM((caod.acctd_amount+caod.acctd_writeoff_amount)-NVL((caod1.acctd_amount+caod1.acctd_writeoff_amount),0))                          acctd_amount,
        SUM(((( caod.amount + caod.writeoff_amount ) - NVL((caod1.amount + caod1.writeoff_amount), 0)) - (( caod.acctd_amount + caod.acctd_writeoff_amount + caod.excl_from_acctg_amount + caod.excl_from_acctg_wo_amount) - NVL((caod1.acctd_amount + caod1.acctd_writeoff_amount + caod1.excl_from_acctg_amount + caod1.excl_from_acctg_wo_amount), 0))))        AS  unacctd_amount
    FROM
        cst_attr_onhand_details  caod,cst_attr_onhand_details  caod1,
        cst_cost_elements_b      ce
    WHERE
            caod.cost_element_id = ce.cost_element_id
        AND caod.cost_org_id = :p_cost_org_id
        AND caod.cost_book_id = :p_cost_book_id
        AND caod.period_name = :p_period_name
	AND :p_organization_id IS NOT NULL
        AND caod.inventory_org_id = :p_organization_id 
        AND :p_subinventory_code IS NULL
        AND caod.prior_val_detail_id = caod1.val_detail_id (+)
        AND caod.cost_org_id          = caod1.cost_org_id (+)
        AND caod.cost_book_id         = caod1.cost_book_id (+)
    GROUP BY
        caod.cost_org_id,
        caod.cost_book_id,
        caod.val_unit_id,
        caod.period_name,
        caod.inventory_org_id,
        caod.subinventory_code,
        caod.inventory_item_id,
        ce.cost_element_code
--        ,CASE caod.cost_method_code
--            WHEN 'STANDARD'           THEN caod.standard_cost
--            WHEN 'PERPETUAL_AVERAGE'  THEN decode(sign(caod.quantity_onhand),1,caod.perp_average_cost,-1,
--caod.vu_unit_cost,caod.perp_average_cost)
--            WHEN 'ACTUAL'             THEN caod.vu_unit_cost
--            WHEN 'PERIODIC_AVERAGE'   THEN caod.PERIODIC_AVG_COST
--            ELSE NULL
--        END
	UNION
	SELECT
        caod.cost_org_id,
        caod.cost_book_id,
        caod.val_unit_id,
        caod.period_name,
        caod.inventory_org_id,
        caod.subinventory_code,
        caod.inventory_item_id,
        ce.cost_element_code                                                         cost_element_code,
        MAX(caod.currency_code)                                                      currency_code,
        MAX(caod.cost_method_code)                                                   cost_method_code,
--        CASE caod.cost_method_code
--                  WHEN 'STANDARD'           THEN caod.standard_cost
--                  WHEN 'PERPETUAL_AVERAGE'  THEN
--decode(sign(caod.quantity_onhand),1,caod.perp_average_cost,-1,
--caod.vu_unit_cost,caod.perp_average_cost)
--                  WHEN 'ACTUAL'             THEN caod.vu_unit_cost
--                  WHEN 'PERIODIC_AVERAGE'   THEN caod.PERIODIC_AVG_COST
--                  ELSE NULL
--        END                                                                          element_unit_cost,
        SUM(caod.amount+ caod.writeoff_amount)  curr_total_costed_amount,
        SUM(NVL(caod1.amount + caod1.writeoff_amount,0)) prior_total_costed_amount,
        SUM((caod.amount + caod.writeoff_amount )-(NVL(caod1.amount + caod1.writeoff_amount,0))) costed_amount,
        SUM((caod.acctd_amount+caod.acctd_writeoff_amount)-NVL((caod1.acctd_amount+caod1.acctd_writeoff_amount),0))                          acctd_amount,
        SUM(((( caod.amount       + caod.writeoff_amount ) - NVL((caod1.amount + caod1.writeoff_amount), 0)) - (( caod.acctd_amount + caod.acctd_writeoff_amount + caod.excl_from_acctg_amount + caod.excl_from_acctg_wo_amount) - NVL((caod1.acctd_amount + caod1.acctd_writeoff_amount + caod1.excl_from_acctg_amount + caod1.excl_from_acctg_wo_amount), 0))))        AS  unacctd_amount
    FROM
        cst_attr_onhand_details  caod,cst_attr_onhand_details  caod1,
        cst_cost_elements_b      ce
    WHERE
            caod.cost_element_id = ce.cost_element_id
        AND caod.cost_org_id = :p_cost_org_id
        AND caod.cost_book_id = :p_cost_book_id
        AND caod.period_name = :p_period_name
        AND :p_organization_id IS NULL
	AND :p_subinventory_code IS NOT NULL
        AND caod.subinventory_code = :p_subinventory_code
        AND caod.prior_val_detail_id = caod1.val_detail_id (+)
        AND caod.cost_org_id          = caod1.cost_org_id (+)
        AND caod.cost_book_id         = caod1.cost_book_id (+)
    GROUP BY
        caod.cost_org_id,
        caod.cost_book_id,
        caod.val_unit_id,
        caod.period_name,
        caod.inventory_org_id,
        caod.subinventory_code,
        caod.inventory_item_id,
        ce.cost_element_code
--        ,CASE caod.cost_method_code
--            WHEN 'STANDARD'           THEN caod.standard_cost
--            WHEN 'PERPETUAL_AVERAGE'  THEN decode(sign(caod.quantity_onhand),1,caod.perp_average_cost,-1,
--caod.vu_unit_cost,caod.perp_average_cost)
--            WHEN 'ACTUAL'             THEN caod.vu_unit_cost
--            WHEN 'PERIODIC_AVERAGE'   THEN caod.PERIODIC_AVG_COST
--            ELSE NULL
--        END
	UNION
	SELECT
        caod.cost_org_id,
        caod.cost_book_id,
        caod.val_unit_id,
        caod.period_name,
        caod.inventory_org_id,
        caod.subinventory_code,
        caod.inventory_item_id,
        ce.cost_element_code                                                         cost_element_code,
        MAX(caod.currency_code)                                                      currency_code,
        MAX(caod.cost_method_code)                                                   cost_method_code,
--        CASE caod.cost_method_code
--                  WHEN 'STANDARD'           THEN caod.standard_cost
--                  WHEN 'PERPETUAL_AVERAGE'  THEN
--decode(sign(caod.quantity_onhand),1,caod.perp_average_cost,-1,
--caod.vu_unit_cost,caod.perp_average_cost)
--                  WHEN 'ACTUAL'             THEN caod.vu_unit_cost
--                  WHEN 'PERIODIC_AVERAGE'   THEN caod.PERIODIC_AVG_COST
--                  ELSE NULL
--        END                                                                          element_unit_cost,
        SUM(caod.amount+ caod.writeoff_amount)  curr_total_costed_amount,
        SUM(NVL(caod1.amount + caod1.writeoff_amount,0)) prior_total_costed_amount,
        SUM((caod.amount + caod.writeoff_amount )-(NVL(caod1.amount + caod1.writeoff_amount,0))) costed_amount,
        SUM((caod.acctd_amount+caod.acctd_writeoff_amount)-NVL((caod1.acctd_amount+caod1.acctd_writeoff_amount),0))                          acctd_amount,
        SUM(((( caod.amount       + caod.writeoff_amount ) - NVL((caod1.amount + caod1.writeoff_amount), 0)) - (( caod.acctd_amount + caod.acctd_writeoff_amount + caod.excl_from_acctg_amount + caod.excl_from_acctg_wo_amount) - NVL((caod1.acctd_amount + caod1.acctd_writeoff_amount + caod1.excl_from_acctg_amount + caod1.excl_from_acctg_wo_amount), 0))))        AS  unacctd_amount
    FROM
        cst_attr_onhand_details  caod,cst_attr_onhand_details  caod1,
        cst_cost_elements_b      ce
    WHERE
            caod.cost_element_id = ce.cost_element_id
        AND caod.cost_org_id = :p_cost_org_id
        AND caod.cost_book_id = :p_cost_book_id
        AND caod.period_name = :p_period_name
	AND :p_organization_id IS NOT NULL
        AND caod.inventory_org_id = :p_organization_id
	AND :p_subinventory_code IS NOT NULL
        AND caod.subinventory_code = :p_subinventory_code
        AND caod.prior_val_detail_id = caod1.val_detail_id (+)
        AND caod.cost_org_id          = caod1.cost_org_id (+)
        AND caod.cost_book_id         = caod1.cost_book_id (+)
    GROUP BY
        caod.cost_org_id,
        caod.cost_book_id,
        caod.val_unit_id,
        caod.period_name,
        caod.inventory_org_id,
        caod.subinventory_code,
        caod.inventory_item_id,
        ce.cost_element_code
--        ,CASE caod.cost_method_code
--            WHEN 'STANDARD'           THEN caod.standard_cost
--            WHEN 'PERPETUAL_AVERAGE'  THEN decode(sign(caod.quantity_onhand),1,caod.perp_average_cost,-1,
--caod.vu_unit_cost,caod.perp_average_cost)
--            WHEN 'ACTUAL'             THEN caod.vu_unit_cost
--            WHEN 'PERIODIC_AVERAGE'   THEN caod.PERIODIC_AVG_COST
--            ELSE NULL
--        END
	
), org AS (
    SELECT /*+ materialize */
        hou.organization_id,
        hou.name                    organization_name
    FROM
        hr_organization_units_f_tl  hou
    WHERE
            trunc(sysdate) BETWEEN hou.effective_start_date AND hou.effective_end_date
        AND language = userenv('LANG')
), ec AS (
    SELECT
        eic.inventory_item_id,
        eic.category_id,
        eic.organization_id,
        ecv.category_name,
        ecv.category_code
    FROM
        egp_item_categories        eic,
        egp_default_category_sets  edc,
        egp_categories_vl          ecv
    WHERE
            eic.category_set_id = edc.category_set_id
        AND edc.functional_area_id = 5
        AND eic.category_id = ecv.category_id
)
SELECT
  esi.item_number
FROM
  gl_ledgers gl
  , egp_system_items_vl esi
  , qty
WHERE
AND cob.ledger_id         = gl.ledger_id (         +)
AND qty.inventory_item_id = esi.inventory_item_id (+)
AND qty.inventory_org_id  = esi.organization_id