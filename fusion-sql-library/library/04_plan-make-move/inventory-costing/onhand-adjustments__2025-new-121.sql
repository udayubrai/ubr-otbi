-- ============================================================
-- REPORT  : Onhand Adjustments (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_ELEMENTS_B, CST_COST_INV_ORGS, CST_COST_ORG_BOOKS, CST_PAC_USER_ADJ_DETAILS, CST_PERIODIC_AVG_COSTS, CST_VU_ONHAND_VALUATIONS, EGP_CATEGORIES_B, EGP_CATEGORY_SETS_B, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, FUN_ALL_BUSINESS_UNITS_V, GL_PERIODS, INV_ADJ, INV_MATERIAL_TXNS, INV_ORG_PARAMETERS, INV_TRANSACTION_TYPES_TL, INV_TRANSACTION_TYPES_VL
-- PARAMS  : :P_CAT_CODE, :P_ITEM_FROM, :P_ITEM_TO, :P_ORG, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 121@2024-10-01_160037 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand, adjustments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH ref_items AS (
    SELECT
        iop.organization_code,
		msi.inventory_item_id,
        msi.item_number segment1,
        (
            SELECT
                description
            FROM
                egp_system_items_tl
            WHERE
                    inventory_item_id = msi.inventory_item_id
                AND language = 'US'
                AND ROWNUM = 1
        )               description
    FROM
        egp_system_items_b        msi,
        egp_item_categories       mic,
        egp_categories_b          ecb,
	inv_org_parameters       iop,
        fun_all_business_units_v bu
    WHERE
            msi.organization_id = iop.organization_id
        AND iop.business_unit_id = bu.bu_id
        AND iop.organization_id = :p_org
		AND msi.organization_id = mic.organization_id
        AND msi.inventory_item_id = mic.inventory_item_id
        AND msi.item_number BETWEEN nvl(:p_item_from, msi.item_number) AND nvl(:p_item_to, msi.item_number)
        AND mic.category_id = ecb.category_id
        AND mic.category_set_id = (
            SELECT
                category_set_id
            FROM
                egp_category_sets_b
            WHERE
                (catalog_code = 'Inventory_and_Costing_Catalog' OR catalog_code = 'SFC_Cost_Catalog')
        )
        AND ecb.category_code IN ( :p_cat_code )
   --     AND mic.category_concat_segs IN ( 'IFI_RF', 'AICSA_RF' )
    --    AND msi.segment1 NOT IN ( 'REF-FFA-0000', 'REF-FFA-CORN', 'REF-FFA-SFOR' )
    ORDER BY
        msi.inventory_item_id
), 
beg_inv AS (
    SELECT
        cov.inventory_item_id,
        iop.organization_code,
        cov.quantity_onhand,
        cov.unit_cost,
        cov.amount
    FROM
        cst_vu_onhand_valuations cov,
        egp_system_items_b       msi,
        egp_item_categories      mic,
        egp_categories_b         ecb,
        cst_cost_inv_orgs        civ,
        inv_org_parameters       iop,
        fun_all_business_units_v bu
    WHERE
            cov.cost_org_id = civ.cost_org_id
        AND civ.inv_org_id = iop.organization_id
        AND iop.business_unit_id = bu.bu_id
        AND cov.inventory_item_id = msi.inventory_item_id
        AND msi.organization_id = iop.organization_id
        AND msi.organization_id = mic.organization_id
        AND msi.inventory_item_id = mic.inventory_item_id
        AND mic.category_id = ecb.category_id
        AND mic.category_set_id = (
            SELECT
                category_set_id
            FROM
                egp_category_sets_b
            WHERE
                (catalog_code = 'Inventory_and_Costing_Catalog' OR catalog_code = 'SFC_Cost_Catalog')
        )
        AND msi.item_number BETWEEN nvl(:p_item_from, msi.item_number) AND nvl(:p_item_to, msi.item_number)
        AND ecb.category_code IN ( :p_cat_code )
        AND iop.organization_id = :p_org
        AND cov.period_name = (
            SELECT
                period_name
            FROM
                gl_periods
            WHERE
                    period_set_name = 'SFC Calendar'
                AND end_date = (
                    SELECT
                        start_date - 1
                    FROM
                        gl_periods
                    WHERE
                            period_set_name = 'SFC Calendar'
                        AND period_name = :p_period
                )
                AND adjustment_period_flag = 'N'
        )
), 
decant AS (
    SELECT
        msi.item_number item,
        msi.inventory_item_id,
        imt.transaction_id,
        imt.primary_quantity,
        gp.period_name,
        imt.transaction_date,
	itt.transaction_type_name
    FROM
        inv_material_txns           imt,
        egp_system_items_b          msi,
        egp_item_categories         mic,
        egp_categories_b            ecb,
        inv_transaction_types_tl    itt,
	wie_work_orders_b	    wob,
        wis_wd_operation_outputs    woo,
        inv_org_parameters          iop,
        gl_periods                  gp
    WHERE
            msi.inventory_item_id = imt.inventory_item_id
        AND msi.organization_id = imt.organization_id
	AND wob.work_order_id = imt.transaction_source_id
	AND woo.work_definition_id = wob.work_definition_id
        AND woo.inventory_item_id = msi.inventory_item_id
	AND woo.organization_id = msi.organization_id
        AND woo.output_type = 'BY_PRODUCT'
	AND imt.organization_id = iop.organization_id
        AND iop.organization_id = :p_org
        AND imt.transaction_type_id = itt.transaction_type_id
        AND itt.transaction_type_name IN ( 'Work in Process Product Completion', 'Work in Process Product Return' )
	AND itt.language = 'US'
        AND trunc(imt.transaction_date) BETWEEN gp.start_date AND gp.end_date
        AND gp.period_set_name = 'SFC Calendar'
        AND msi.item_number BETWEEN nvl(:p_item_from, msi.item_number) AND nvl(:p_item_to, msi.item_number)
        AND msi.organization_id = mic.organization_id
        AND msi.inventory_item_id = mic.inventory_item_id
        AND mic.category_id = ecb.category_id
        AND mic.category_set_id = (
            SELECT
                category_set_id
            FROM
                egp_category_sets_b
            WHERE
                (catalog_code = 'Inventory_and_Costing_Catalog' OR catalog_code = 'SFC_Cost_Catalog')
        )
        AND ecb.category_code IN ( :p_cat_code )
        AND gp.period_name = :p_period
), 
ref_oil_prod AS (
    SELECT 
        gp.period_name,
		imt.transaction_source_id,
        imt.inventory_item_id ref_item_id,
		SUM(imt.primary_quantity) primary_quantity
    FROM
        inv_material_txns           imt,
        egp_system_items_b          msi,
        egp_item_categories         mic,
        egp_categories_b            ecb,
        inv_transaction_types_tl    itt,
		wie_work_orders_b	    	wob,
        wis_wd_operation_outputs    woo,
        inv_org_parameters          iop,
        gl_periods                  gp
    WHERE
    	msi.inventory_item_id = imt.inventory_item_id
        AND msi.organization_id = imt.organization_id
        AND wob.work_order_id = imt.transaction_source_id
		AND imt.transaction_type_id = itt.transaction_type_id
		AND wob.work_definition_id = woo.work_definition_id
        AND woo.inventory_item_id = msi.inventory_item_id
        AND woo.output_type = 'PRODUCT'
        AND iop.organization_id = :p_org
        AND itt.transaction_type_name IN ( 'Work in Process Product Completion', 'Work in Process Product Return' )
        AND trunc(imt.transaction_date) BETWEEN gp.start_date AND gp.end_date
        AND gp.period_set_name = 'SFC Calendar'
        AND msi.item_number BETWEEN nvl(:p_item_from, msi.item_number) AND nvl(:p_item_to, msi.item_number)
        AND msi.organization_id = mic.organization_id
        AND msi.inventory_item_id = mic.inventory_item_id
        AND mic.category_id = ecb.category_id
        AND mic.category_set_id = (
            SELECT
                category_set_id
            FROM
                egp_category_sets_b
            WHERE
                (catalog_code = 'Inventory_and_Costing_Catalog' OR catalog_code = 'SFC_Cost_Catalog')
        )
        AND ecb.category_code IN ( :p_cat_code )
        AND gp.period_name = :p_period
   GROUP BY
		gp.period_name,
		imt.transaction_source_id,
        imt.inventory_item_id
), 
ref_blend AS (
    SELECT 
        imt.inventory_item_id ref_item_id,
		SUM(imt.primary_quantity) blended_quantity
    FROM
        inv_material_txns           imt,
        egp_system_items_b          msi,
        egp_item_categories         mic,
        egp_categories_b            ecb,
        inv_transaction_types_tl    itt,
		wie_work_orders_b	    	wob,
        wis_wd_operation_outputs    woo,
		wie_wo_operations_b			woob,
		wis_work_centers_b			wwc,
        inv_org_parameters          iop,
        gl_periods                  gp
    WHERE
    	msi.inventory_item_id = imt.inventory_item_id
        AND msi.organization_id = imt.organization_id
        AND wob.work_order_id = imt.transaction_source_id
		AND imt.transaction_type_id = itt.transaction_type_id
		AND wob.work_definition_id = woo.work_definition_id
        AND woo.inventory_item_id = msi.inventory_item_id
        AND woo.output_type = 'PRODUCT'
		AND woob.work_order_id = wob.work_order_id
		AND woob.work_center_id = wwc.work_center_id
		AND wwc.work_center_code = 'REFBLENDING'
        AND iop.organization_id = :p_org
        AND itt.transaction_type_name IN ( 'Work in Process Product Completion', 'Work in Process Product Return' )
        AND trunc(imt.transaction_date) BETWEEN gp.start_date AND gp.end_date
        AND gp.period_set_name = 'SFC Calendar'
        AND msi.item_number BETWEEN nvl(:p_item_from, msi.item_number) AND nvl(:p_item_to, msi.item_number)
        AND msi.organization_id = mic.organization_id
        AND msi.inventory_item_id = mic.inventory_item_id
        AND mic.category_id = ecb.category_id
        AND mic.category_set_id = (
            SELECT
                category_set_id
            FROM
                egp_category_sets_b
            WHERE
                (catalog_code = 'Inventory_and_Costing_Catalog' OR catalog_code = 'SFC_Cost_Catalog')
        )
        AND ecb.category_code IN ( :p_cat_code )
        AND gp.period_name = :p_period
   GROUP BY
		gp.period_name,
		imt.transaction_source_id,
        imt.inventory_item_id
),
inv_adj AS (
    SELECT
        msi.item_number item,
        msi.inventory_item_id,
        imt.transaction_id,
        imt.primary_quantity,
        gp.period_name,
        imt.transaction_date,
	itt.transaction_type_name
    FROM
        inv_material_txns           imt,
        egp_system_items_b          msi,
        egp_item_categories         mic,
        egp_categories_b            ecb,
        inv_transaction_types_tl    itt,
        inv_org_parameters          iop,
        fun_all_business_units_v    bu,
        gl_periods                  gp
    WHERE
            msi.inventory_item_id = imt.inventory_item_id
        AND msi.organization_id = imt.organization_id
        AND imt.transaction_type_id = itt.transaction_type_id
        AND iop.business_unit_id = bu.bu_id
        AND iop.organization_id = :p_org
        AND itt.transaction_type_name IN ( 'Miscellaneous Receipt', 'Miscellaneous issue', 'Account Alias Receipt', 'Account Alias Issue' )
	AND itt.language = 'US'
        AND trunc(imt.transaction_date) BETWEEN gp.start_date AND gp.end_date
        AND gp.period_set_name = 'SFC Calendar'
        AND msi.item_number BETWEEN nvl(:p_item_from, msi.item_number) AND nvl(:p_item_to, msi.item_number)
        AND msi.organization_id = mic.organization_id
        AND msi.inventory_item_id = mic.inventory_item_id
        AND mic.category_id = ecb.category_id
        AND mic.category_set_id = (
            SELECT
                category_set_id
            FROM
                egp_category_sets_b
            WHERE
                catalog_code = 'Inventory_and_Costing_Catalog' OR catalog_code = 'SFC_Cost_Catalog'
        )
        AND ecb.category_code IN ( :p_cat_code )
        AND gp.period_name = :p_period
), 
cost_adj AS
(
	SELECT
		inventory_item_id,
		DECODE (MAX(nvl(adjustment_type, 'VALUE')), 
			'OPENING_BALANCE', 
			(MAX(nvl(beg_amount, 0)) - (MAX(nvl(beg_quantity_onhand, 0)) * SUM(unit_cost))) * -1, 
			MAX(nvl(value_cost, 0))
			) value_cost
	FROM (SELECT
		adjustment_number,
		adjustment_type,
		adjustment_date,
		period_name,
		cpuah.inventory_item_id,
		item_number,
		uom_code,
		adjustment_reason_code,
		total_unit_cost,
		processed_flag,
		update_flag,
		cpuad.unit_cost,
		cpuad.value_cost,
		beg_inv.amount beg_amount,
		beg_inv.quantity_onhand beg_quantity_onhand,
		base_txn_type_id,
		base_txn_source_type_id,
		base_txn_action_id
	FROM 
		cst_pac_user_adj_headers cpuah,
		cst_pac_user_adj_details cpuad,
		egp_system_items_b msi,
		cst_cost_inv_orgs      civ,
		cst_cost_org_books     cob,
		egp_item_categories         mic,
        	egp_categories_b            ecb,
		beg_inv
	WHERE
		cpuah.pac_user_adjustment_id = cpuad.pac_user_adjustment_id
		and cpuah.inventory_item_id = msi.inventory_item_id
		AND cpuah.cost_org_id = civ.cost_org_id
		AND civ.inv_org_id = msi.organization_id
		AND civ.cost_org_id = cob.cost_org_id
		AND cob.primary_book_flag = 'Y'
		AND msi.item_number BETWEEN nvl(:p_item_from, msi.item_number) AND nvl(:p_item_to, msi.item_number)
        	AND msi.organization_id = mic.organization_id
        	AND msi.inventory_item_id = mic.inventory_item_id
        	AND mic.category_id = ecb.category_id
		AND msi.inventory_item_id = beg_inv.inventory_item_id (+)
		AND cpuad.unit_cost > 0
        	AND mic.category_set_id = (
            					SELECT
                					category_set_id
            					FROM
                					egp_category_sets_b
            					WHERE
                					(catalog_code = 'Inventory_and_Costing_Catalog' OR catalog_code = 'SFC_Cost_Catalog')
        				   )
        	AND ecb.category_code IN ( :p_cat_code )
		AND cpuah.period_name = :p_period
		AND msi.organization_id = :p_org)
	GROUP BY
		inventory_item_id
),
issue_item_cost AS (
				  SELECT item.period_name, item.organization_id, item.inventory_item_id, 
						 ROUND(SUM(cost.periodic_avg_cost*issued_quantity)/SUM(issued_quantity),5) periodic_avg_cost
					FROM
					   (SELECT cpac.inventory_item_id, iop.organization_id, SUM(periodic_avg_cost)periodic_avg_cost
						  FROM
							cst_periodic_avg_costs cpac,
							cst_cost_elements_b    ceb,
							cst_cost_inv_orgs      civ,
							inv_org_parameters     iop,
							cst_cost_org_books     cob
						WHERE 1 = 1
							AND cpac.cost_element_id = ceb.cost_element_id
							AND cpac.cost_org_id = civ.cost_org_id
							AND civ.inv_org_id = iop.organization_id
							AND civ.cost_org_id = cob.cost_org_id
							AND cob.primary_book_flag = 'Y'
							AND cpac.period_name = :p_period
						GROUP BY cpac.inventory_item_id, iop.organization_id
						)cost,
						(SELECT gp.period_name, wob.inventory_item_id, wwom.inventory_item_id material_item_id,
								iop.organization_id, ABS(SUM(imt.transaction_quantity))issued_quantity
						  FROM
							inv_material_txns           imt,
							egp_system_items_b          msi,
							egp_item_categories         mic,
							egp_categories_b            ecb,
							inv_transaction_types_vl    itt,
							wie_work_orders_b	        wob,
							inv_org_parameters          iop,
							gl_periods                  gp,
							wie_wo_operation_materials  wwom
						WHERE
							msi.inventory_item_id = wwom.inventory_item_id
							AND msi.organization_id = wwom.organization_id
							AND msi.inventory_item_id = imt.inventory_item_id
							AND msi.organization_id = imt.organization_id
							AND msi.organization_id = iop.organization_id
							AND wob.work_order_id = imt.transaction_source_id
							AND imt.transaction_type_id = itt.transaction_type_id
							AND iop.organization_id = :p_org
							AND itt.transaction_type_name IN ('Work in Process Material Issue', 'Work in Process Material Return' )
							AND trunc(imt.transaction_date) BETWEEN gp.start_date AND gp.end_date
							AND gp.period_set_name = 'SFC Calendar'
							AND msi.item_number BETWEEN nvl(:p_item_from, msi.item_number) AND nvl(:p_item_to, msi.item_number)
							AND msi.organization_id = mic.organization_id
							AND msi.inventory_item_id = mic.inventory_item_id
							AND mic.category_id = ecb.category_id
							AND wob.work_order_id = wwom.work_order_id
							AND wwom.material_type = 'COMPONENT'
							AND gp.period_name = :p_period
							--AND ecb.category_code IN ( :p_cat_code )
							AND NVL(wwom.issued_quantity,0) <> 0
							AND (ecb.category_code LIKE 'RM%' ) --OR ecb.category_code LIKE 'WIP%'
							AND mic.category_set_id = (
								SELECT
									category_set_id
								FROM
									egp_category_sets_b
								WHERE 1 = 1
								  AND (catalog_code = 'Inventory_and_Costing_Catalog' OR catalog_code = 'SFC_Cost_Catalog')
							)
							GROUP BY gp.period_name, wob.inventory_item_id, wwom.inventory_item_id, iop.organization_id
						)item
					 WHERE item.material_item_id = cost.inventory_item_id
					   AND item.organization_id  = cost.organization_id
					GROUP BY item.period_name, item.organization_id, item.inventory_item_id
			),

item_cost AS (
    SELECT
        iop.organization_code,
        cpac.cost_org_id,
        cpac.cost_book_id,
        cpac.inventory_item_id,
        period_name,
		--cagb.analysis_group_code,
        ceb.cost_element_code,
        ceb.cost_element_type,
		periodic_avg_cost,
        calculated_periodic_avg_cost
    FROM
        cst_periodic_avg_costs cpac,
        cst_cost_elements_b    ceb,
        cst_cost_inv_orgs      civ,
        inv_org_parameters     iop,
        cst_cost_org_books     cob/*,
		cst_element_analysis_groups ceag,
		cst_analysis_groups_b cagb*/
    WHERE
            cpac.cost_element_id = ceb.cost_element_id
        AND cpac.cost_org_id = civ.cost_org_id
        AND civ.inv_org_id = iop.organization_id
        AND civ.cost_org_id = cob.cost_org_id
		AND iop.organization_id = :p_org
		/*AND ceb.cost_element_id = ceag.cost_element_id
		AND ceag.analysis_group_id = cagb.analysis_group_id*/
        AND cob.primary_book_flag = 'Y'
), 		
end_inv AS (
    SELECT
        cov.inventory_item_id,
        iop.organization_code,
        cov.quantity_onhand,
        cov.unit_cost,
        cov.amount
    FROM
        cst_vu_onhand_valuations cov,
        egp_system_items_b       msi,
        egp_item_categories      mic,
        egp_categories_b         ecb,
        cst_cost_inv_orgs        civ,
        inv_org_parameters       iop,
        fun_all_business_units_v bu
    WHERE
            cov.cost_org_id = civ.cost_org_id
        AND civ.inv_org_id = iop.organization_id
        AND iop.business_unit_id = bu.bu_id
        AND cov.inventory_item_id = msi.inventory_item_id
        AND msi.organization_id = iop.organization_id
        AND msi.organization_id = mic.organization_id
        AND msi.inventory_item_id = mic.inventory_item_id
        AND mic.category_id = ecb.category_id
        AND mic.category_set_id = (
            SELECT
                category_set_id
            FROM
                egp_category_sets_b
            WHERE
                catalog_code = 'Inventory_and_Costing_Catalog' OR catalog_code = 'SFC_Cost_Catalog'
        )
        AND msi.item_number BETWEEN nvl(:p_item_from, msi.item_number) AND nvl(:p_item_to, msi.item_number)
        AND ecb.category_code IN ( :p_cat_code )
        AND iop.organization_id = :p_org
        AND cov.period_name = :p_period
), 
ref_oil_issue AS (
    SELECT
        msi.item_number item,
        msi.inventory_item_id,
        imt.transaction_id,
        imt.primary_quantity,
        gp.period_name,
        imt.transaction_date,
	itt.transaction_type_name
    FROM
        inv_material_txns           imt,
        egp_system_items_b          msi,
        egp_item_categories         mic,
        egp_categories_b            ecb,
        inv_transaction_types_tl    itt,
        inv_org_parameters          iop,
        fun_all_business_units_v    bu,
        gl_periods                  gp
    WHERE
            msi.inventory_item_id = imt.inventory_item_id
        AND msi.organization_id = imt.organization_id
        AND imt.transaction_type_id = itt.transaction_type_id
        AND iop.business_unit_id = bu.bu_id
        AND iop.organization_id = :p_org
        AND itt.transaction_type_name IN ( 'Work in Process Material Issue', 'Work in Process Material Return' )
	AND itt.language = 'US'
        AND trunc(imt.transaction_date) BETWEEN gp.start_date AND gp.end_date
        AND gp.period_set_name = 'SFC Calendar'
        AND msi.item_number BETWEEN nvl(:p_item_from, msi.item_number) AND nvl(:p_item_to, msi.item_number)
        AND msi.organization_id = mic.organization_id
        AND msi.inventory_item_id = mic.inventory_item_id
        AND mic.category_id = ecb.category_id
		AND EXISTS(SELECT 1 
		             FROM 
						wie_work_orders_b   wwob,
						wie_wo_operations_b woob,
						wis_work_centers_b	wwc
				    WHERE 
						imt.transaction_source_id = wwob.work_order_id
						AND woob.work_order_id = wwob.work_order_id
						AND woob.work_center_id = wwc.work_center_id
						AND wwc.work_center_code = 'REFBLENDING'
				   )
        AND mic.category_set_id = (
            SELECT
                category_set_id
            FROM
                egp_category_sets_b
            WHERE
                catalog_code = 'Inventory_and_Costing_Catalog' OR catalog_code = 'SFC_Cost_Catalog'
        )
        AND ecb.category_code IN ( :p_cat_code )
        AND gp.period_name = :p_period
),
issued_items AS
(
        SELECT
            ref_item_id,
            -1 * SUM(imt.primary_quantity) cf_issues_month_qty
        FROM
            inv_material_txns        imt,
            ref_oil_prod,
            egp_item_categories      mic,
            egp_categories_b         ecb,
            inv_transaction_types_tl itt
        WHERE
                imt.transaction_source_id = ref_oil_prod.transaction_source_id
            AND imt.transaction_type_id = itt.transaction_type_id
            AND itt.transaction_type_name IN ( 'Work in Process Material Issue', 'Work in Process Material Return' )
		AND itt.language = 'US'
		AND imt.inventory_item_id = mic.inventory_item_id
            AND imt.organization_id = mic.organization_id
		AND mic.category_id = ecb.category_id
            AND mic.category_set_id = (
                SELECT
                    category_set_id
                FROM
                    egp_category_sets_b
                WHERE
                    catalog_code = 'Inventory_and_Costing_Catalog' OR catalog_code = 'SFC_Cost_Catalog'
            )
            AND ecb.category_code NOT LIKE 'PKG%'
		AND ecb.category_code NOT LIKE 'Chemical%'
		AND ecb.category_code NOT LIKE 'Remelt%'
		AND ecb.category_code NOT LIKE 'Waste%'
		AND ecb.category_code NOT LIKE '%Cooling%'
		AND ecb.category_code NOT LIKE '%WIP%'
		AND period_name = :p_period
        GROUP BY ref_item_id
)
SELECT
    ref_items.organization_code 																		cf_orgn,
	:p_period 																							cf_period,
	:p_item_from 																						cf_item_from,
	:p_item_to 																							cf_item_to,
	ref_items.segment1,
	ref_items.inventory_item_id,
	ref_items.description,
	beg_inv.quantity_onhand                    															cf_beg_item_qty,
	beg_inv.unit_cost                          															cf_beg_item_cost,
	beg_inv.amount                             															cf_beg_item_value,
	SUM(nvl(beg_inv.quantity_onhand, 0))OVER (PARTITION BY :p_period)									cp_beg_item_qty_tot,
	SUM(nvl(beg_inv.amount, 0)) OVER (PARTITION BY :p_period)											cp_beg_item_value_tot,
	nvl(cf_from_process_qty, 0) 																		cf_from_process_qty,
	item_cost_curr 																						cf_from_process_cost,
	nvl(cf_from_process_qty, 0) * item_cost_curr 														cf_from_process_value,
	SUM(nvl(cf_from_process_qty, 0)) OVER (PARTITION BY :p_period)										cp_process_qty_tot,
	(SUM(nvl(cf_from_process_qty, 0) * nvl(item_cost_curr, 0)) OVER(PARTITION BY :p_period))			cp_from_process_value_tot,
	nvl(cf_issues_month_qty, 0) 																		cf_issues_month_qty,
    issue_item_cost_curr																				cf_issues_month_cost,
    nvl(cf_issues_month_qty, 0) * issue_item_cost_curr													cf_issues_month_value,
	SUM(nvl(cf_issues_month_qty, 0)) OVER (PARTITION BY :p_period)										cp_issues_month_qty_tot,
	(SUM(nvl(cf_issues_month_qty, 0) * nvl(issue_item_cost_curr, 0)) OVER(PARTITION BY :p_period))		cp_issues_month_value_tot,
	0 																									cf_rework_qty,
	0 																									cf_rework_cost,
	0 																									cf_rework_value,
	0 																									cp_rework_qty_tot,
	0 																									cp_rework_value_tot,
    NVL(ref_blend.blended_quantity, 0) 																	cf_blending_qty,
	item_cost_curr																						cf_blending_cost,
	NVL(ref_blend.blended_quantity, 0) * item_cost_curr													cf_blending_value,
	SUM(nvl(ref_blend.blended_quantity, 0)) OVER (PARTITION BY :p_period) 								cp_blending_qty_tot,
	SUM(nvl(ref_blend.blended_quantity, 0) * item_cost_curr) OVER (PARTITION BY :p_period)				cp_blending_value_tot,
	nvl(cf_issues_month_qty, 0) + nvl(cf_from_process_qty, 0) + NVL(ref_blend.blended_quantity, 0)		cf_total_oil_process_qty,  --+ nvl(:cf_rework_qty,0) + 
	issue_item_cost_curr                                                             					cf_total_oil_process_cost,
	(nvl(cf_issues_month_qty, 0) * issue_item_cost_curr)
	 + ((nvl(cf_from_process_qty, 0) + NVL(ref_blend.blended_quantity, 0)) * item_cost_curr)  	 		cf_total_oil_process_value,
	SUM(nvl(cf_issues_month_qty, 0) + nvl(cf_from_process_qty, 0) + NVL(ref_blend.blended_quantity, 0)) 
	OVER (PARTITION BY :p_period)																		cp_total_oil_process_qty_tot,
	(SUM((nvl(cf_issues_month_qty, 0) * issue_item_cost_curr)
		  + ((nvl(cf_from_process_qty, 0) + NVL(ref_blend.blended_quantity, 0)) * item_cost_curr))
	OVER (PARTITION BY :p_period))																		cp_total_oil_process_value_tot,
	nvl(cf_net_ref_oil_qty, 0) 																			cf_net_ref_oil_qty,
	item_cost_curr 																						cf_net_ref_oil_cost,
	nvl(cf_net_ref_oil_qty, 0) * item_cost_curr 														cf_net_ref_oil_value,
	nvl(cf_net_ref_oil_qty, 0)
	- (nvl(cf_issues_month_qty, 0) + nvl(cf_from_process_qty, 0) + NVL(ref_blend.blended_quantity, 0)) 	cf_crude_oil_loss_qty,
	SUM(nvl(cf_net_ref_oil_qty, 0)) OVER (PARTITION BY :p_period)										cp_net_ref_oil_qty_tot,
	(SUM(nvl(cf_net_ref_oil_qty, 0)) OVER(PARTITION BY :p_period)) * nvl(item_cost_curr, 0)				cp_net_ref_oil_value_tot,
	(CASE 
		WHEN nvl(cf_issues_month_qty, 0) + nvl(cf_from_process_qty, 0) + NVL(ref_blend.blended_quantity, 0) > 0 THEN
			(nvl(cf_net_ref_oil_qty, 0) - (nvl(cf_issues_month_qty, 0)
			 + nvl(cf_from_process_qty, 0) + NVL(ref_blend.blended_quantity, 0))) * 100
			/(nvl(cf_issues_month_qty, 0) + nvl(cf_from_process_qty, 0) + NVL(ref_blend.blended_quantity, 0))
		ELSE
			0
	END) 																								cf_crude_oil_loss_percent,
	SUM(nvl(cf_net_ref_oil_qty, 0)
		- (nvl(cf_issues_month_qty, 0) + nvl(cf_from_process_qty, 0) + NVL(ref_blend.blended_quantity, 0))
		) OVER (partition by :p_period) 																cp_crude_oil_loss_qty_tot,
	nvl(beg_inv.quantity_onhand,0) + nvl(cf_net_ref_oil_qty, 0) 										cf_weighted_avg_qty,
	SUM(nvl(beg_inv.quantity_onhand,0) + nvl(cf_net_ref_oil_qty, 0)) OVER (PARTITION BY :p_period)		cp_weighted_avg_qty_tot,
	(SUM(nvl(beg_inv.amount, 0) + nvl(cf_adjust_cost, 0)) OVER (PARTITION BY :p_period))
	 + ((SUM(nvl(cf_net_ref_oil_qty, 0) * nvl(item_cost_curr, 0)) OVER(PARTITION BY :p_period)))		cp_weighted_avg_value_tot,
	(CASE 
		WHEN nvl(beg_inv.quantity_onhand,0) + nvl(cf_net_ref_oil_qty, 0) > 0 THEN
			(nvl(beg_inv.amount, 0) + nvl(cf_adjust_cost, 0) + (cf_net_ref_oil_qty * item_cost_curr))
			/(nvl(beg_inv.quantity_onhand,0) + nvl(cf_net_ref_oil_qty, 0))
		ELSE
			0
	END) 																								cf_weighted_avg_cost,
	nvl(beg_inv.amount, 0) + nvl(cf_adjust_cost, 0) + (cf_net_ref_oil_qty * item_cost_curr) 			cf_weighted_avg_value,
	nvl(cf_adjustment_qty, 0) 																			cf_adjustment_qty,
	item_cost_curr 																						cf_adjustment_cost,
	nvl(cf_adjustment_qty, 0) * item_cost_curr + nvl(cf_adjust_cost, 0)									cf_adjustment_value,
	SUM(nvl(cf_adjustment_qty, 0)) OVER (PARTITION BY :p_period)										cp_adjustment_qty_tot,	
	(SUM(nvl(cf_adjustment_qty, 0) * nvl(item_cost_curr, 0)) OVER(PARTITION BY :p_period))
	 + SUM(nvl(cf_adjust_cost, 0)) OVER (PARTITION BY :p_period)										cp_adjustment_value_tot,
	ABS(cf_blending_bat_qty)																			cf_blending_bat_qty,
	item_cost_curr 																						cf_blending_bat_cost,
	ABS(cf_blending_bat_qty * item_cost_curr)															cf_blending_bat_value,
	SUM(nvl(cf_blending_bat_qty, 0)) OVER (PARTITION BY :p_period)										cp_blending_bat_qty_tot,
	(SUM(nvl(cf_blending_bat_qty, 0) * nvl(item_cost_curr, 0)) OVER(PARTITION BY :p_period))			cp_blending_bat_value_tot,
	end_inv.quantity_onhand                    															cf_process_ending_qty,
    end_inv.unit_cost                          															cf_process_ending_cost,
    end_inv.amount                             															cf_process_ending_value,
	SUM(nvl(end_inv.quantity_onhand, 0)) OVER (PARTITION BY :p_period)        							cp_process_ending_qty_tot,
	(SUM(nvl(end_inv.quantity_onhand, 0) * nvl(end_inv.unit_cost,0)) OVER (PARTITION BY :p_period))     cp_process_ending_value_tot,
	nvl(beg_inv.quantity_onhand, 0) + nvl(cf_net_ref_oil_qty, 0) + nvl(cf_adjustment_qty, 0)
	 + nvl(cf_blending_bat_qty, 0) - nvl(end_inv.quantity_onhand, 0) 									cf_oil_trans_fil_qty,
	item_cost_curr 																						cf_oil_trans_fil_cost,
	(nvl(beg_inv.quantity_onhand, 0) + nvl(cf_net_ref_oil_qty, 0) + nvl(cf_adjustment_qty, 0)
	 + nvl(cf_blending_bat_qty, 0) - nvl(end_inv.quantity_onhand, 0)) * item_cost_curr					cf_oil_trans_fil_value,
	SUM(nvl(beg_inv.quantity_onhand, 0) + nvl(cf_net_ref_oil_qty, 0) + nvl(cf_adjustment_qty, 0)
	 + nvl(cf_blending_bat_qty, 0) - nvl(end_inv.quantity_onhand , 0)) OVER (PARTITION BY :p_period)	cp_oil_trans_fil_qty_tot,
	(SUM((nvl(beg_inv.quantity_onhand, 0) + nvl(cf_net_ref_oil_qty, 0) + nvl(cf_adjustment_qty, 0)+ 
	nvl(cf_blending_bat_qty, 0) - nvl(end_inv.quantity_onhand , 0))  * nvl(item_cost_curr,0))
	 OVER (PARTITION BY :p_period))																		cp_oil_trans_fil_value_tot,
	item_cost_curr 																						cf_process_end_cost_total,
	nvl(end_inv.quantity_onhand, 0) * nvl(item_cost_curr, 0)											cf_process_value_end_total,
	(SUM(nvl(end_inv.quantity_onhand, 0) * nvl(item_cost_curr,0)) OVER (PARTITION BY :p_period))     	cp_process_end_value_rpt_tot1
FROM
	beg_inv,
	ref_items,
	ref_blend,
	(
		SELECT
			inventory_item_id,
			SUM(primary_quantity) cf_from_process_qty
		FROM
			decant
		GROUP BY
			inventory_item_id
	) sum_decant,
	issued_items,
	(
        SELECT
            ref_oil_prod.ref_item_id,
            SUM(primary_quantity) cf_net_ref_oil_qty
        FROM
		    ref_oil_prod
		GROUP BY ref_oil_prod.ref_item_id
	) sum_ref_oil,
	(
        	SELECT
            		ref_oil_issue.inventory_item_id,
            		SUM(primary_quantity) cf_blending_bat_qty
        	FROM
		    	ref_oil_issue
		GROUP BY 
			ref_oil_issue.inventory_item_id
	) sum_ref_oil_issue,
	(
        SELECT
            inventory_item_id,
            SUM(primary_quantity) cf_adjustment_qty
        FROM
            inv_adj
        GROUP BY
            inventory_item_id
    ) sum_inv_adj,
	(
        	SELECT
            		inventory_item_id,
            		SUM(nvl(value_cost, 0)) cf_adjust_cost
        	FROM
            		cost_adj
        	GROUP BY
            		inventory_item_id
    ) sum_cost_adj,
	(
		SELECT
			inventory_item_id ref_item_id,
			SUM(periodic_avg_cost) item_cost_curr
		FROM
			item_cost
		WHERE
			period_name = :p_period
		GROUP BY
			inventory_item_id
	) item_cost_curr,
	(
		SELECT
			inventory_item_id ref_item_id,
			SUM(periodic_avg_cost) issue_item_cost_curr
		FROM
			issue_item_cost
		WHERE
			period_name = :p_period
		GROUP BY
			inventory_item_id
	) issue_item_cost_curr,
	end_inv
WHERE
        ref_items.inventory_item_id = beg_inv.inventory_item_id (+)
    AND ref_items.inventory_item_id = sum_decant.inventory_item_id (+)
    AND ref_items.inventory_item_id = issued_items.ref_item_id (+)
	AND ref_items.inventory_item_id = sum_ref_oil.ref_item_id (+)
	AND ref_items.inventory_item_id = sum_inv_adj.inventory_item_id (+)
	AND ref_items.inventory_item_id = sum_cost_adj.inventory_item_id (+)
	AND ref_items.inventory_item_id = item_cost_curr.ref_item_id
	AND ref_items.inventory_item_id = issue_item_cost_curr.ref_item_id(+)
	AND ref_items.inventory_item_id = end_inv.inventory_item_id (+)
	AND ref_items.inventory_item_id = sum_ref_oil_issue.inventory_item_id (+)
	AND ref_items.inventory_item_id = ref_blend.ref_item_id (+)