-- ============================================================
-- REPORT  : Items Onhand (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_ANALYSIS_GROUPS_B, CST_COST_ELEMENTS_B, CST_COST_INV_ORGS, CST_COST_ORG_BOOKS, CST_ELEMENT_ANALYSIS_GROUPS, CST_PERIODIC_AVG_COSTS, CST_VU_ONHAND_VALUATIONS, EGP_CATEGORIES_B, EGP_CATEGORY_SETS_B, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, FUN_ALL_BUSINESS_UNITS_V, GL_PERIODS, INV_MATERIAL_TXNS, INV_ORG_PARAMETERS, INV_TRANSACTION_TYPES_TL, INV_UOM_CLASS_CONVERSIONS
-- PARAMS  : :P_ITEM_FROM, :P_ITEM_TO, :P_ORGN_ID, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 132@2024-10-03_125617 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items, onhand
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH fg_items AS (
    SELECT
        gp.period_name,
        imt.transaction_source_id,
        imt.inventory_item_id,
        msi.item_number,
        SUM(primary_quantity) primary_quantity
    FROM
        inv_material_txns        imt,
        inv_transaction_types_tl itt,
        egp_system_items_b       msi,
        egp_item_categories      mic,
        egp_categories_b         ecb,
        gl_periods               gp
    WHERE
            imt.transaction_type_id = itt.transaction_type_id
        AND itt.transaction_type_name IN ( 'Work in Process Product Completion', 'Work in Process Product Return' ) 
        AND itt.language = 'US'
        AND imt.organization_id = :p_orgn_id
        AND imt.organization_id = mic.organization_id
        AND imt.inventory_item_id = mic.inventory_item_id
        AND imt.organization_id = msi.organization_id
        AND imt.inventory_item_id = msi.inventory_item_id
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
        AND ecb.category_code NOT LIKE 'WIP%'
		AND ecb.category_code NOT LIKE 'RM%'
		AND ecb.category_code NOT LIKE 'PKG%'
		AND ecb.category_code NOT LIKE 'Chemical%'
		AND ecb.category_code NOT LIKE 'Remelt%'
		AND ecb.category_code NOT LIKE 'Waste%'
		AND ecb.category_code NOT LIKE '%Cooling%'
		AND ecb.category_code NOT LIKE 'DECNT%'
		AND ecb.category_code NOT LIKE 'Scrap%'
		AND NOT EXISTS (SELECT 1
						FROM	
							wie_work_orders_b	    	wob,
							wie_wo_operations_b			woob,
							wis_work_centers_b			wwc
						WHERE
							wob.work_order_id = imt.transaction_source_id
							AND woob.work_order_id = wob.work_order_id
							AND woob.work_center_id = wwc.work_center_id
							AND wwc.work_center_code = 'OSP_PROMOTION'
						)
        AND trunc(imt.transaction_date) BETWEEN gp.start_date AND gp.end_date
        AND gp.period_set_name = 'SFC Calendar'
    GROUP BY
        gp.period_name,
        imt.transaction_source_id,
        imt.inventory_item_id,
        msi.item_number
	UNION
    SELECT
        gp.period_name,
        imt.transaction_source_id,
        imt.inventory_item_id,
        msi.item_number,
        SUM(primary_quantity) primary_quantity
    FROM
        inv_material_txns        imt,
        inv_transaction_types_tl itt,
        egp_system_items_b       msi,
        egp_item_categories      mic,
        egp_categories_b         ecb,
        gl_periods               gp
    WHERE
            imt.transaction_type_id = itt.transaction_type_id
        AND itt.transaction_type_name IN ( 'Work in Process Product Completion', 'Work in Process Product Return' ) 
        AND itt.language = 'US'
        AND imt.organization_id = :p_orgn_id
        AND imt.organization_id = mic.organization_id
        AND imt.inventory_item_id = mic.inventory_item_id
        AND imt.organization_id = msi.organization_id
        AND imt.inventory_item_id = msi.inventory_item_id
        AND msi.item_number = 'BMFAD99P'
        AND mic.category_id = ecb.category_id
        AND mic.category_set_id = (
            SELECT
                category_set_id
            FROM
                egp_category_sets_b
            WHERE
                (catalog_code = 'Inventory_and_Costing_Catalog' OR catalog_code = 'SFC_Cost_Catalog')
        )
        AND ecb.category_code LIKE 'WIP%Fatty%'
        AND trunc(imt.transaction_date) BETWEEN gp.start_date AND gp.end_date
        AND gp.period_set_name = 'SFC Calendar'
    GROUP BY
        gp.period_name,
        imt.transaction_source_id,
        imt.inventory_item_id,
        msi.item_number
), 
fg_cost AS (
    SELECT
        iop.organization_code,
        cpac.cost_org_id,
        cpac.cost_book_id,
        cpac.inventory_item_id,
        period_name,
		cagb.analysis_group_code,
        ceb.cost_element_code,
        ceb.cost_element_type,
		cost_owned_txn_amount,
        cost_owned_txn_quantity
    FROM
        cst_periodic_avg_costs cpac,
        cst_cost_elements_b    ceb,
        cst_cost_inv_orgs      civ,
        inv_org_parameters     iop,
        cst_cost_org_books     cob,
		cst_element_analysis_groups ceag,
		cst_analysis_groups_b cagb
    WHERE
            cpac.cost_element_id = ceb.cost_element_id
        AND cpac.cost_org_id = civ.cost_org_id
        AND civ.inv_org_id = iop.organization_id
        AND civ.cost_org_id = cob.cost_org_id
		AND ceb.cost_element_id = ceag.cost_element_id(+)
		AND ceag.analysis_group_id = cagb.analysis_group_id(+)
        AND cob.primary_book_flag = 'Y'
		AND civ.inv_org_id=:p_orgn_id             -----Added on 01OCT24 to fecth the data only for the Input Org
), 
beg_inv AS 
(
    SELECT DISTINCT
        cov.inventory_item_id,
        iop.organization_code,
        cov.quantity_onhand,
        cov.unit_cost,
        cov.amount
    FROM
        cst_vu_onhand_valuations cov,
        cst_cost_inv_orgs        civ,
        inv_org_parameters       iop,
		cst_cost_org_books     cob,
        fun_all_business_units_v bu
    WHERE
            cov.cost_org_id = civ.cost_org_id
        AND civ.inv_org_id = iop.organization_id
		AND civ.cost_org_id = cob.cost_org_id
		AND cov.cost_book_id = cob.cost_book_id
        AND iop.business_unit_id = bu.bu_id
		AND cob.primary_book_flag = 'Y'
        AND iop.organization_id = :p_orgn_id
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
cogm AS
(SELECT
    sum_fg_items.fg_item_id,
    sum_fg_items.fg_item,
    (
        SELECT
            description
        FROM
            egp_system_items_tl
        WHERE
                inventory_item_id = sum_fg_items.fg_item_id
            AND language = 'US'
            AND ROWNUM = 1
    ) fg_item_desc,
	(SELECT (CASE 
				WHEN nvl(conversion_rate, 0) = 0 THEN
					0
				ELSE
					ROUND(1000/conversion_rate, 2)
			END)
	 FROM inv_uom_class_conversions
	 WHERE inventory_item_id = sum_fg_items.fg_item_id) conversion_to_mt,
    manufactured_qty,
	(CASE 
		WHEN nvl(pkg_cost.cost_qty, 0) <> 0 THEN
			nvl(pkg_cost_curr, 0)/pkg_cost.cost_qty
		ELSE
			0
	 END)	pkg_value,
	(CASE 
		WHEN nvl(pkg_cost.cost_qty, 0) <> 0 THEN
			nvl(pkg_cost_curr, 0)/pkg_cost.cost_qty
		ELSE
			0
	 END) * manufactured_qty pkg_amount,
    (CASE 
		WHEN nvl(chm_cost.cost_qty, 0) <> 0 THEN
			nvl(chm_cost_curr, 0)/chm_cost.cost_qty
		ELSE
			0
	 END) chm_value,
	(CASE 
		WHEN nvl(chm_cost.cost_qty, 0) <> 0 THEN
			nvl(chm_cost_curr, 0)/chm_cost.cost_qty
		ELSE
			0
	 END) * manufactured_qty chm_amount,
    (CASE 
		WHEN nvl(ref_oil_curr.cost_qty, 0) <> 0 THEN
			nvl(ref_oil_curr, 0)/ref_oil_curr.cost_qty
		ELSE
			0
	 END) ref_oil_value,
	(CASE 
		WHEN nvl(ref_oil_curr.cost_qty, 0) <> 0 THEN
			nvl(ref_oil_curr, 0)/ref_oil_curr.cost_qty
		ELSE
			0
	 END) * manufactured_qty ref_oil_amount,
	(CASE 
		WHEN nvl(migration_cost_curr.cost_qty, 0) <> 0 THEN
			nvl(migration_cost_curr, 0)/migration_cost_curr.cost_qty
		ELSE
			0
	 END) migration_value,
	(CASE 
		WHEN nvl(migration_cost_curr.cost_qty, 0) <> 0 THEN
			nvl(migration_cost_curr, 0)/migration_cost_curr.cost_qty
		ELSE
			0
	 END) * manufactured_qty migration_amount,
	(CASE 
		WHEN nvl(acq_ipv_cost.cost_qty, 0) <> 0 THEN
			nvl(acq_ipv_cost, 0)/acq_ipv_cost.cost_qty
		ELSE
			0
	 END) acq_ipv_value,
	(CASE 
		WHEN nvl(acq_ipv_cost.cost_qty, 0) <> 0 THEN
			nvl(acq_ipv_cost, 0)/acq_ipv_cost.cost_qty
		ELSE
			0
	 END) * manufactured_qty acq_ipv_amount,
	(CASE 
		WHEN nvl(acq_erv_cost.cost_qty, 0) <> 0 THEN
			nvl(acq_erv_cost, 0)/acq_erv_cost.cost_qty
		ELSE
			0
	 END) acq_erv_value,
	(CASE 
		WHEN nvl(acq_erv_cost.cost_qty, 0) <> 0 THEN
			nvl(acq_erv_cost, 0)/acq_erv_cost.cost_qty
		ELSE
			0
	 END) * manufactured_qty acq_erv_amount,
	(CASE 
		WHEN nvl(ovh_ipv_cost.cost_qty, 0) <> 0 THEN
			nvl(ovh_ipv_cost_curr, 0)/ovh_ipv_cost.cost_qty
		ELSE
			0
	 END) * manufactured_qty  overhead_ipv_amount,
	(CASE 
		WHEN nvl(ovh_decn_cost.cost_qty, 0) <> 0 THEN
			nvl(ovh_decn_cost_curr, 0)/ovh_decn_cost.cost_qty
		ELSE
			0
	 END) * manufactured_qty overhead_decn_amount,
	(CASE 
		WHEN nvl(fix_res_cost.cost_qty, 0) <> 0 THEN
			nvl(fix_res_cost_curr, 0)/fix_res_cost.cost_qty
		ELSE
			0
	 END) * manufactured_qty process_fix_amount,
	(CASE 
		WHEN nvl(var_res_cost.cost_qty, 0) <> 0 THEN
			nvl(var_res_cost_curr, 0)/var_res_cost.cost_qty
		ELSE
			0
	 END) * manufactured_qty process_var_amount,
	(CASE 
		WHEN nvl(fix_oh_res_cost.cost_qty, 0) <> 0 THEN
			nvl(fix_oh_res_cost_curr, 0)/fix_oh_res_cost.cost_qty
		ELSE
			0
	 END) * manufactured_qty process_fix_oh_amount,
	(CASE 
		WHEN nvl(var_oh_res_cost.cost_qty, 0) <> 0 THEN
			nvl(var_oh_res_cost_curr, 0)/var_oh_res_cost.cost_qty
		ELSE
			0
	 END) * manufactured_qty process_var_oh_amount,
	--nvl(fg_cost_curr, 0) total_mfg_value,
	--nvl(fg_cost_curr, 0) * nvl(manufactured_qty, 0) total_mfg_amount,
	issued_item_id,
	issued_item,
	(
        SELECT
            description
        FROM
            egp_system_items_tl
        WHERE
                inventory_item_id = issued_item_id
            AND language = 'US'
            AND ROWNUM = 1
    ) issued_desc,
	category,
	issued_qty
FROM
    (
        SELECT
            inventory_item_id     fg_item_id,
            item_number           fg_item,
            SUM(primary_quantity) manufactured_qty
        FROM
            fg_items
        WHERE
            period_name = :p_period
        GROUP BY
            inventory_item_id,
            item_number
    ) sum_fg_items,
    beg_inv,
    (
        SELECT
            inventory_item_id fg_item_id,
            SUM(cost_owned_txn_amount) pkg_cost_curr,
			AVG(cost_owned_txn_quantity) cost_qty
        FROM
            fg_cost
        WHERE
            analysis_group_code = 'PACKAGING'
            AND period_name = :p_period
        GROUP BY
            inventory_item_id
    ) pkg_cost,
    (
        SELECT
            inventory_item_id fg_item_id,
            SUM(cost_owned_txn_amount) chm_cost_curr,
			AVG(cost_owned_txn_quantity) cost_qty
        FROM
            fg_cost
        WHERE
            analysis_group_code = 'CHEMICAL'
            AND period_name = :p_period
        GROUP BY
            inventory_item_id
    ) chm_cost,
    (
        SELECT
            inventory_item_id fg_item_id,
            SUM(cost_owned_txn_amount) ref_oil_curr,
			AVG(cost_owned_txn_quantity) cost_qty
        FROM
            fg_cost
        WHERE
            analysis_group_code = 'RAW OIL'
            AND period_name = :p_period
        GROUP BY
            inventory_item_id
    ) ref_oil_curr,
	(
        SELECT
            inventory_item_id fg_item_id,
            SUM(cost_owned_txn_amount) migration_cost_curr,
			AVG(cost_owned_txn_quantity) cost_qty
        FROM
            fg_cost
        WHERE
            cost_element_code like 'Migration%'
            AND period_name = :p_period
        GROUP BY
            inventory_item_id
    ) migration_cost_curr,
	(
        SELECT
            inventory_item_id fg_item_id,
            SUM(cost_owned_txn_amount) fg_cost_curr,
			AVG(cost_owned_txn_quantity) cost_qty
        FROM
            fg_cost
        WHERE
            period_name = :p_period
        GROUP BY
            inventory_item_id
    ) fg_cost_curr,
	(
        SELECT
            inventory_item_id fg_item_id,
            SUM(cost_owned_txn_amount) ovh_ipv_cost_curr,
			AVG(cost_owned_txn_quantity) cost_qty
        FROM
            fg_cost
        WHERE
            analysis_group_code = 'OVERHEAD'
			AND (cost_element_code='IPV-OVH' OR cost_element_code='OVH-IPV')
            AND period_name = :p_period
        GROUP BY
            inventory_item_id
    ) ovh_ipv_cost,
	(
        SELECT
            inventory_item_id fg_item_id,
            SUM(cost_owned_txn_amount) ovh_decn_cost_curr,
			AVG(cost_owned_txn_quantity) cost_qty
        FROM
            fg_cost
        WHERE
            analysis_group_code = 'OVERHEAD'
			AND (cost_element_code='DECN-OVH' OR cost_element_code='OVH-DECN')
            AND period_name = :p_period
        GROUP BY
            inventory_item_id
    ) ovh_decn_cost,
	(
        SELECT
            inventory_item_id fg_item_id,
            SUM(cost_owned_txn_amount) fix_res_cost_curr,
			AVG(cost_owned_txn_quantity) cost_qty
        FROM
            fg_cost
        WHERE
            --analysis_group_code IN ('RESOURCE', 'OH Resource')
			analysis_group_code = 'RESOURCE'
            AND (cost_element_code like '%SAL' OR cost_element_code like '%OTH' OR cost_element_code like '%DEP')
            AND period_name = :p_period
        GROUP BY
            inventory_item_id
    ) fix_res_cost,
	(
        SELECT
            inventory_item_id fg_item_id,
            SUM(cost_owned_txn_amount) var_res_cost_curr,
			AVG(cost_owned_txn_quantity) cost_qty
        FROM
            fg_cost
        WHERE
            analysis_group_code = 'RESOURCE'
            AND (cost_element_code like '%UTL' OR cost_element_code like '%OTC' OR cost_element_code like '%R&M')
            AND period_name = :p_period
        GROUP BY
            inventory_item_id
    ) var_res_cost,
	(
        SELECT
            inventory_item_id fg_item_id,
            SUM(cost_owned_txn_amount) fix_oh_res_cost_curr,
			AVG(cost_owned_txn_quantity) cost_qty
        FROM
            fg_cost
        WHERE
            upper(analysis_group_code) = upper('OH Resource')
            AND (cost_element_code like '%SAL%' OR cost_element_code like '%OTH%' OR cost_element_code like '%DEP%')
            AND period_name = :p_period
        GROUP BY
            inventory_item_id
    ) fix_oh_res_cost,
	(
        SELECT
            inventory_item_id fg_item_id,
            SUM(cost_owned_txn_amount) var_oh_res_cost_curr,
			AVG(cost_owned_txn_quantity) cost_qty
        FROM
            fg_cost
        WHERE
            upper(analysis_group_code) = upper('OH Resource')
            AND (cost_element_code like '%UTL%' OR cost_element_code like '%OTC%' OR cost_element_code like '%R&M%')
            AND period_name = :p_period
        GROUP BY
            inventory_item_id
    ) var_oh_res_cost,
    (
        SELECT
            inventory_item_id fg_item_id,
            SUM(cost_owned_txn_amount) acq_ipv_cost,
			AVG(cost_owned_txn_quantity) cost_qty
        FROM
            fg_cost
        WHERE
            upper(analysis_group_code) = upper('ACQUISITION COST')
            AND cost_element_code = 'IPV'
            AND period_name = :p_period
        GROUP BY
            inventory_item_id
    ) acq_ipv_cost,
    (
        SELECT
            inventory_item_id fg_item_id,
            SUM(cost_owned_txn_amount) acq_erv_cost,
			AVG(cost_owned_txn_quantity) cost_qty
        FROM
            fg_cost
        WHERE
            upper(analysis_group_code) = upper('ACQUISITION COST')
            AND cost_element_code = 'ERV'
            AND period_name = :p_period
        GROUP BY
            inventory_item_id
    ) acq_erv_cost,
    (
		SELECT 
			fg_items.inventory_item_id fg_item_id,
			imt.inventory_item_id issued_item_id,
			msi.item_number issued_item,
			ecb.category_code category,
			ABS(SUM(imt.primary_quantity)) issued_qty
		FROM
			inv_material_txns           imt,
			fg_items,
			egp_system_items_b       msi,
			egp_item_categories         mic,
			egp_categories_b            ecb,
			inv_transaction_types_tl    itt
		WHERE
			imt.transaction_source_id = fg_items.transaction_source_id
			AND imt.transaction_type_id = itt.transaction_type_id
			AND itt.transaction_type_name IN ( 'Work in Process Material Issue', 'Work in Process Material Return' )
			AND itt.language = 'US'
			AND imt.organization_id = :p_orgn_id
			AND imt.inventory_item_id = mic.inventory_item_id
			AND imt.organization_id = mic.organization_id
			AND imt.organization_id = msi.organization_id
			AND imt.inventory_item_id = msi.inventory_item_id
			AND mic.category_id = ecb.category_id
			AND mic.category_set_id = (
				SELECT
					category_set_id
				FROM
					egp_category_sets_b
				WHERE
					(catalog_code = 'Inventory_and_Costing_Catalog' OR catalog_code = 'SFC_Cost_Catalog')
			)
			AND (ecb.category_code LIKE 'RM%' 
			     OR ecb.category_code LIKE 'WIP.REF%' 
				 OR ecb.category_code LIKE 'WIP.Butter%'
				 OR ecb.category_code LIKE 'WIP.CIE%'
				 OR ecb.category_code LIKE 'WIP.Hydrogenated%')
			
			/* AND ecb.category_code NOT LIKE 'PKG%'              ----Commented on 01OCT24 to fetch only Oil items
			AND ecb.category_code NOT LIKE 'Chemical%'
			AND ecb.category_code NOT LIKE 'Remelt%'
			AND ecb.category_code NOT LIKE 'Waste%'
			AND ecb.category_code NOT LIKE '%Cooling%'
			AND ecb.category_code NOT LIKE 'DECNT%'
		AND ecb.category_code NOT LIKE 'Scrap%' */
			AND period_name = :p_period
		GROUP BY fg_items.inventory_item_id,
				 imt.inventory_item_id,
				 msi.item_number,
				 ecb.category_code
	) issued_items
WHERE
        sum_fg_items.fg_item_id = beg_inv.inventory_item_id (+)
    AND sum_fg_items.fg_item_id = pkg_cost.fg_item_id (+)
    AND sum_fg_items.fg_item_id = chm_cost.fg_item_id (+)
    AND sum_fg_items.fg_item_id = ref_oil_curr.fg_item_id (+)
	AND sum_fg_items.fg_item_id = fg_cost_curr.fg_item_id (+)
	AND sum_fg_items.fg_item_id = issued_items.fg_item_id (+)
	AND sum_fg_items.fg_item_id = ovh_ipv_cost.fg_item_id (+)
	AND sum_fg_items.fg_item_id = ovh_decn_cost.fg_item_id (+)
	AND sum_fg_items.fg_item_id = fix_res_cost.fg_item_id (+)
	AND sum_fg_items.fg_item_id = var_res_cost.fg_item_id (+)
	AND sum_fg_items.fg_item_id = migration_cost_curr.fg_item_id (+)
	AND sum_fg_items.fg_item_id = fix_oh_res_cost.fg_item_id (+)
	AND sum_fg_items.fg_item_id = var_oh_res_cost.fg_item_id (+)
	AND sum_fg_items.fg_item_id = acq_ipv_cost.fg_item_id (+)
	AND sum_fg_items.fg_item_id = acq_erv_cost.fg_item_id (+)
)
SELECT
	'Inventory_and_Costing_Catalog' cf_category_set_name,
	category cf_category_name,
	cogm.fg_item_id,
	fg_item,
	fg_item_desc,
	conversion_to_mt,
	cogm.manufactured_qty,
	pkg_value,
	pkg_amount,
	chm_value,
	chm_amount,
	ref_oil_value,
	ref_oil_amount,
	migration_value,
	migration_amount,
	acq_ipv_value,
	acq_ipv_amount,
	acq_erv_value,
	acq_erv_amount,
	nvl(pkg_value, 0) + nvl(chm_value, 0) + nvl(ref_oil_value, 0) + nvl(migration_value, 0) + nvl(acq_ipv_value, 0) + nvl(acq_erv_value, 0) mtl_value,
	nvl(pkg_amount, 0) + nvl(chm_amount, 0) + nvl(ref_oil_amount, 0) + nvl(migration_amount, 0) + nvl(acq_ipv_amount, 0) + nvl(acq_erv_amount, 0) mtl_amount,
	process_fix_amount,
	process_var_amount,
	process_fix_oh_amount,
	process_var_oh_amount,
	overhead_ipv_amount,
	overhead_decn_amount,
	(CASE 
		WHEN nvl(manufactured_qty, 0) <> 0 THEN
			(nvl(pkg_amount, 0) + nvl(chm_amount, 0) + nvl(ref_oil_amount, 0) + nvl(migration_amount, 0) + nvl(acq_ipv_amount, 0) + nvl(acq_erv_amount, 0)
			+ nvl(process_fix_amount, 0) + nvl(process_var_amount, 0) + nvl(process_fix_oh_amount, 0) + nvl(process_var_oh_amount, 0)
			+ nvl(overhead_ipv_amount, 0) + nvl(overhead_decn_amount, 0))/manufactured_qty
	 	ELSE
			0
	END) total_mfg_value,
	nvl(pkg_amount, 0) + nvl(chm_amount, 0) + nvl(ref_oil_amount, 0) + nvl(migration_amount, 0) + nvl(acq_ipv_amount, 0) + nvl(acq_erv_amount, 0)
	+ nvl(process_fix_amount, 0) + nvl(process_var_amount, 0) + nvl(process_fix_oh_amount, 0) + nvl(process_var_oh_amount, 0)
	+ nvl(overhead_ipv_amount, 0) + nvl(overhead_decn_amount, 0) total_mfg_amount,
	issued_item_id,
	issued_item,
	issued_desc,
	issued_qty,
	issued_qty_total,
	(SELECT SUM(primary_quantity)
	 FROM fg_items
	 WHERE period_name = :p_period) CF_MFG_QTY_TOTAL,
	ROUND(SUM(issued_qty) Over (partition by 'Inventory_and_Costing_Catalog' order by 'Inventory_and_Costing_Catalog' ),2) issued_qty_sum,
	(Select ROUND(SUM(ref_oil_value),2)
	 From
	 (Select ref_oil_value
	  From
	 (Select ref_oil_value,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) ref_oil_value_Total,
	 (Select ROUND(SUM(ref_oil_amount),2)
	 From
	 (Select ref_oil_amount
	  From
	 (Select ref_oil_amount,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) ref_oil_amount_Total,
	 (Select ROUND(SUM(chm_value),2)
	 From
	 (Select chm_value
	  From
	 (Select chm_value,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) chm_value_Total,
	  (Select ROUND(SUM(chm_amount),2)
	 From
	 (Select chm_amount
	  From
	 (Select chm_amount,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) chm_amount_Total,
	 (Select ROUND(SUM(pkg_value),2)
	 From
	 (Select pkg_value
	  From
	 (Select pkg_value,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) pkg_value_Total,
	 (Select ROUND(SUM(pkg_amount),2)
	 From
	 (Select pkg_amount
	  From
	 (Select pkg_amount,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) pkg_amount_Total,
	  (Select ROUND(SUM(migration_value),2)
	 From
	 (Select migration_value
	  From
	 (Select migration_value,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) migration_value_Total,
	  (Select ROUND(SUM(migration_amount),2)
	 From
	 (Select migration_amount
	  From
	 (Select migration_amount,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) migration_amount_Total,
	 (Select ROUND(SUM(acq_ipv_amount),2)
	 From
	 (Select acq_ipv_amount
	  From
	 (Select acq_ipv_amount,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) acq_ipv_amount_Total,
	 (Select ROUND(SUM(acq_erv_amount),2)
	 From
	 (Select acq_erv_amount
	  From
	 (Select acq_erv_amount,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) acq_erv_amount_Total,
	  (Select ROUND(SUM(mtl_value),2)
	 From
	 (Select mtl_value
	  From
	 (Select (nvl(pkg_value, 0) + nvl(chm_value, 0) + nvl(ref_oil_value, 0) + nvl(migration_value, 0) + nvl(acq_ipv_value, 0) + nvl(acq_erv_value, 0)) mtl_value,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) mtl_value_Total,
	  (Select ROUND(SUM(mtl_amount),2)
	 From
	 (Select mtl_amount
	  From
	 (Select (nvl(pkg_amount, 0) + nvl(chm_amount, 0) + nvl(ref_oil_amount, 0) + nvl(migration_amount, 0) + nvl(acq_ipv_amount, 0) + nvl(acq_erv_amount, 0)) mtl_amount,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) mtl_amount_Total,
	 (Select ROUND(SUM(process_fix_amount),2)
	 From
	 (Select process_fix_amount
	  From
	 (Select process_fix_amount,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) process_fix_amount_Total,
	 (Select ROUND(SUM(process_var_amount),2)
	 From
	 (Select process_var_amount
	  From
	 (Select process_var_amount,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) process_var_amount_Total,
	  (Select ROUND(SUM(process_fix_oh_amount),2)
	 From
	 (Select process_fix_oh_amount
	  From
	 (Select process_fix_oh_amount,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) process_fix_oh_amount_Total,
	 (Select ROUND(SUM(process_var_oh_amount),2)
	 From
	 (Select process_var_oh_amount
	  From
	 (Select process_var_oh_amount,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) process_var_oh_amount_Total,
	  (Select ROUND(SUM(overhead_ipv_amount),2)
	 From
	 (Select overhead_ipv_amount
	  From
	 (Select overhead_ipv_amount,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) overhead_ipv_amount_Total,
	   (Select ROUND(SUM(overhead_decn_amount),2)
	 From
	 (Select overhead_decn_amount
	  From
	 (Select overhead_decn_amount,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) overhead_decn_amount_Total,
	   (Select ROUND(SUM(total_mfg_value),2)
	 From
	 (Select total_mfg_value
	  From
	 (Select (CASE 
		WHEN nvl(manufactured_qty, 0) <> 0 THEN
			(nvl(pkg_amount, 0) + nvl(chm_amount, 0) + nvl(ref_oil_amount, 0) + nvl(migration_amount, 0) + nvl(acq_ipv_amount, 0) + nvl(acq_erv_amount, 0)
			+ nvl(process_fix_amount, 0) + nvl(process_var_amount, 0) + nvl(process_fix_oh_amount, 0) + nvl(process_var_oh_amount, 0)
			+ nvl(overhead_ipv_amount, 0) + nvl(overhead_decn_amount, 0))/manufactured_qty
	 	ELSE
			0
	END) total_mfg_value,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) total_mfg_value_Total,
	 (Select ROUND(SUM(total_mfg_amount),2)
	 From
	 (Select total_mfg_amount
	  From
	 (Select (nvl(pkg_amount, 0) + nvl(chm_amount, 0) + nvl(ref_oil_amount, 0) + nvl(migration_amount, 0) + nvl(acq_ipv_amount, 0) + nvl(acq_erv_amount, 0)
	+ nvl(process_fix_amount, 0) + nvl(process_var_amount, 0) + nvl(process_fix_oh_amount, 0) + nvl(process_var_oh_amount, 0)
	+ nvl(overhead_ipv_amount, 0) + nvl(overhead_decn_amount, 0)) total_mfg_amount,
	        ROW_NUMBER() Over (Partition by fg_item_id order by fg_item_id) Rank_num
	 From cogm)
	 Where Rank_num=1
	 )) total_mfg_amount_Total
	 
FROM
	cogm,
	(
		SELECT
			fg_item_id,
			SUM(issued_qty) issued_qty_total
		FROM
			cogm
		GROUP BY
			fg_item_id
	) sum_cogm
WHERE
	cogm.fg_item_id = sum_cogm.fg_item_id
ORDER BY
	cogm.fg_item_id