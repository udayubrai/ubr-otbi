-- ============================================================
-- REPORT  : Items Revenue (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_ANALYSIS_GROUPS_B, CST_COST_ELEMENTS_B, CST_COST_INV_ORGS, CST_COST_ORG_BOOKS, CST_ELEMENT_ANALYSIS_GROUPS, CST_INV_TRANSACTION_ID, CST_PERIODIC_AVG_COSTS, CST_REVENUE_LINES, CST_TRANSACTION_ID, CST_TRANSACTIONS, DOO_DOCUMENT_REFERENCES, DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, EGP_CATEGORIES_B, EGP_CATEGORY_SETS_B, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, GL_PERIODS, INV_MATERIAL_TXNS, INV_ORG_PARAMETERS, INV_TRANSACTION_TYPES_TL, INV_UOM_CLASS_CONVERSIONS, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RCV_SHIPMENT_LINES
-- PARAMS  : :P_COST_ORG_ID, :P_ITEM_FROM, :P_ITEM_TO, :P_ORGN_ID, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 128@2024-10-01_213529 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items, revenue
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH fg_items AS 
(
    SELECT
        gp.period_name,
        imt.transaction_source_id,
		imt.trx_source_line_id,
        imt.inventory_item_id,
        msi.item_number,
		itt.transaction_type_name,
        SUM(-1 * primary_quantity) primary_quantity
    FROM
        inv_material_txns        imt,
        inv_transaction_types_tl itt,
        egp_system_items_b       msi,
        egp_item_categories      mic,
        egp_categories_b         ecb,
        gl_periods               gp,
		cst_cost_inv_orgs		 civ	
    WHERE
            imt.transaction_type_id = itt.transaction_type_id
        AND itt.transaction_type_name IN ( 'Sales Order Issue', 'RMA Receipt' ) --mmt.transaction_type_id IN ( 17, 44 )
        AND itt.language = 'US'
		AND civ.inv_org_id = imt.organization_id
        AND civ.cost_org_id = :p_cost_org_id
        AND imt.organization_id = nvl(:p_orgn_id, imt.organization_id)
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
        --AND ecb.category_code NOT LIKE 'WIP%'
		AND ecb.category_code NOT LIKE 'RM%'
		AND ecb.category_code NOT LIKE 'PKG%'
		AND ecb.category_code NOT LIKE 'Chemical%'
		AND ecb.category_code NOT LIKE 'Remelt%'
		AND ecb.category_code NOT LIKE 'Waste%'
		AND ecb.category_code NOT LIKE '%Cooling%'
		AND ecb.category_code not like 'DECNT%'
		AND ecb.category_code not like 'OSP%'
		AND msi.item_number  not like '8-%'
        AND trunc(imt.transaction_date) BETWEEN gp.start_date AND gp.end_date
        AND gp.period_set_name = 'SFC Calendar'
    GROUP BY
        gp.period_name,
        imt.transaction_source_id,
		imt.trx_source_line_id,
        imt.inventory_item_id,
        msi.item_number,
		itt.transaction_type_name
    ORDER BY
        imt.inventory_item_id
), 
fg_cost AS 
(
    SELECT
        iop.organization_code,
        cpac.cost_org_id,
        cpac.cost_book_id,
        cpac.inventory_item_id,
        period_name,
		cagb.analysis_group_code,
        ceb.cost_element_code,
        ceb.cost_element_type,
		periodic_avg_cost,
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
		AND civ.cost_org_id = :p_cost_org_id
		AND ceb.cost_element_id = ceag.cost_element_id(+)
		AND ceag.analysis_group_id = cagb.analysis_group_id(+)
        AND cob.primary_book_flag = 'Y'
), 
salesorder AS 
(
	SELECT 
	   SUM(dla.ordered_qty) Qty,
	   SUM(dla.extended_amount) Amount,
	   esi.inventory_item_id,
	   esi.item_number,
	   esi.description item_description,
	   esi.organization_id
	FROM 
		doo_headers_all dha,
		doo_lines_all dla,
		doo_fulfill_lines_all dffl,
		egp_system_items esi,
		gl_periods gp,
		cst_cost_inv_orgs civ
	WHERE	
		1 = 1
		and dha.submitted_flag='Y'
		and dha.header_id=dla.header_id
		and dla.header_id=dffl.header_id
		and dla.line_id=dffl.line_id
		--and dffl.line_type_code='ORA_BUY'
		and dffl.inventory_item_id = esi.inventory_item_id
		and dffl.fulfill_org_id= esi.organization_id
		AND esi.item_number BETWEEN nvl(:p_item_from, esi.item_number) AND nvl(:p_item_to, esi.item_number)
		AND civ.inv_org_id = dffl.fulfill_org_id
		AND civ.cost_org_id = :p_cost_org_id
		and dffl.fulfill_org_id = nvl(:p_orgn_id, dffl.fulfill_org_id)
		and gp.period_name = :p_period
		and gp.period_set_name = 'SFC Calendar'
		and Trunc(dha.creation_date) between gp.start_date and gp.end_date
	GROUP BY 	esi.inventory_item_id,
				esi.item_number,
				esi.description,
				esi.organization_id		--50000254
),
arinvoice AS 
(
	SELECT 
		SUM(
				(CASE
					WHEN ( rcta.trx_class = 'DM') THEN -- RCTA.TRX_CLASS = 'ONACC' OR
						0 
					WHEN ((RCTA.TRX_CLASS = 'INV' AND abs(rctl.quantity_invoiced) = 0)
							OR (rcta.trx_class = 'CM' AND abs(rctl.quantity_credited) = 0)) THEN 
						0			--Added on 01-Jun-2024 To fix -99999 Qty issue
					ELSE
						inv_convert.inv_um_convert_no_precision(rctl.INVENTORY_ITEM_ID,
																(CASE
																	WHEN RCTA.TRX_CLASS = 'CM' THEN
																		(CASE 
																			WHEN RCTL.QUANTITY_CREDITED < 0 THEN 
																				RCTL.QUANTITY_CREDITED
																			ELSE
																				RCTL.QUANTITY_CREDITED * -1 
																		 END)
																	ELSE 
																		RCTL.QUANTITY_INVOICED
																 END),
																rctl.uom_CODE,
																'MT' ,
																NULL,
																NULL
																) 
				END)
			) qty,
		SUM(rctl.extended_amount) Amount,
		esi.inventory_item_id,
		esi.item_number,
		esi.description item_description
	FROM 
		ra_customer_trx_all rcta,
		ra_customer_trx_lines_all rctl,
		egp_system_items esi,
		inv_org_parameters       iop,
		gl_periods gp,
		cst_cost_inv_orgs civ
	WHERE 
		rcta.customer_trx_id = rctl.customer_trx_id
		--and rctl.line_type = 'LINE'
		and rctl.inventory_item_id = esi.inventory_item_id
		AND esi.organization_id = iop.organization_id
		and rctl.org_id = iop.business_unit_id
		AND civ.inv_org_id = iop.organization_id
		AND civ.cost_org_id = :p_cost_org_id
		and iop.organization_id = nvl(:p_orgn_id, iop.organization_id)
		and gp.period_name=:p_period
		and gp.period_set_name = 'SFC Calendar'
		and (SELECT Trunc(gl_date)
			 FROM ra_cust_trx_line_gl_dist_all
			 WHERE customer_trx_line_id = rctl.customer_trx_line_id
			 AND rownum = 1) between gp.start_date and gp.end_date		 
	Group by 	
		esi.inventory_item_id,
		esi.item_number,
		esi.description   
),
cogs AS
(
	SELECT
		period_name,
		inventory_item_id,
		revenue_line_id,
		SUM(quantity) sold_qty
	FROM 	
		(SELECT
			cct.period_name,
			msi.item_number,
			cct.inventory_item_id,
			cct.transaction_date,
			cct.cst_transaction_id,
			cct.revenue_line_id,
			cct.rma_transaction_id,
			ct.txn_source_doc_type,
			ct.quantity,
			ct.uom_code,
			ct.uom_conversion_factor,
			ct.cst_inv_transaction_id
		FROM
			cst_cogs_transactions cct,
			egp_system_items_b       msi,
			cst_transactions ct
		WHERE
			cct.inventory_item_id = msi.inventory_item_id
			AND cct.inventory_org_id = msi.organization_id
			AND cct.cst_transaction_id = ct.transaction_id
			AND cct.period_name = 'May-24'
			AND msi.item_number = 'PBF44M4W70'
		)
	GROUP BY
		period_name,
		inventory_item_id,
		revenue_line_id
),
revenue AS
(
	SELECT
    	msi.item_number,
		msi.description,
		msi.inventory_item_id,
		SUM(inv_convert.inv_um_convert_no_precision(rctl.INVENTORY_ITEM_ID,
													nvl(rctl.quantity_invoiced, 0) - nvl(RCTL.QUANTITY_CREDITED, 0),
													rctl.uom_CODE,
													'MT' ,
													NULL,
													NULL)
			) invoiced_qty
    	/*SUM((CASE
			WHEN (crl.document_type = 'DM') THEN 
				0 
			WHEN ((crl.document_type = 'INV' AND abs(rctl.quantity_invoiced) = 0)
				OR (crl.document_type = 'CM' AND abs(rctl.quantity_credited) = 0)) THEN 
				0			--Added on 01-Jun-2024 To fix -99999 Qty issue
			ELSE
				inv_convert.inv_um_convert_no_precision(rctl.INVENTORY_ITEM_ID,
									(CASE
										WHEN crl.document_type = 'CM' THEN
											(CASE 
												WHEN RCTL.QUANTITY_CREDITED < 0 THEN 
													RCTL.QUANTITY_CREDITED
											 	ELSE
													RCTL.QUANTITY_CREDITED * -1 
									 		 END)
										WHEN crl.document_type = 'INV' THEN
											rctl.quantity_invoiced * crl.revenue_percentage
										ELSE 
											(CASE 
												WHEN rctl.quantity_invoiced> 0 THEN
													rctl.quantity_invoiced * crl.revenue_percentage
												WHEN RCTL.QUANTITY_CREDITED < 0 THEN 
													RCTL.QUANTITY_CREDITED
												ELSE
													RCTL.QUANTITY_CREDITED * -1 
									 		 END)
							 		 END),
									rctl.uom_CODE,
									'MT' ,
									NULL,
									NULL) 
     			END)) invoiced_qty*/
	FROM
		cst_revenue_lines crl,
		gl_periods gp,
		egp_system_items       msi,
		ra_customer_trx_lines_all rctl,
		cst_cost_inv_orgs civ
	WHERE
		crl.inventory_item_id = msi.inventory_item_id
		AND crl.warehouse_id = msi.organization_id
		AND crl.customer_trx_line_id = rctl.customer_trx_line_id
		AND trunc(crl.gl_date) BETWEEN gp.start_date AND gp.end_date
		--AND trunc (crl.invoice_date) BETWEEN gp.start_date AND gp.end_date
		AND gp.period_set_name = 'SFC Calendar'
		AND gp.period_name = :p_period
		AND msi.item_number BETWEEN nvl(:p_item_from, msi.item_number) AND nvl(:p_item_to, msi.item_number)
		AND civ.inv_org_id = crl.warehouse_id
		AND civ.cost_org_id = :p_cost_org_id
		AND crl.warehouse_id = nvl(:p_orgn_id, crl.warehouse_id)
	GROUP BY 
		msi.inventory_item_id,
		msi.item_number,
		msi.description
),			
cogm AS
(SELECT
    	so.inventory_item_id fg_item_id,
    	so.item_number fg_item,
    	(
        SELECT
            	description
        FROM
            egp_system_items_tl
        WHERE
                inventory_item_id = so.inventory_item_id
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
	 WHERE inventory_item_id = so.inventory_item_id) conversion_to_mt,
    	nvl(so.qty, 0) + nvl(rma.qty, 0) sold_qty,
    	((nvl(pkg_cost_curr, 0) * nvl(so.qty, 0)) + nvl(rma.rma_pkg_amount, 0))/(nvl(so.qty, 0) + nvl(rma.qty, 0)) pkg_value,
	(nvl(pkg_cost_curr, 0) * nvl(so.qty, 0)) + nvl(rma.rma_pkg_amount, 0) pkg_amount,
    	((nvl(chm_cost_curr, 0) * nvl(so.qty, 0)) + nvl(rma.rma_chm_amount, 0))/(nvl(so.qty, 0) + nvl(rma.qty, 0)) chm_value,
	(nvl(chm_cost_curr, 0) * nvl(so.qty, 0)) + nvl(rma.rma_chm_amount, 0) chm_amount,
    	((nvl(raw_oil_cost, 0) * nvl(so.qty, 0)) + nvl(rma.rma_raw_oil_amount, 0))/(nvl(so.qty, 0) + nvl(rma.qty, 0)) ref_oil_value,
	(nvl(raw_oil_cost, 0) * nvl(so.qty, 0)) + nvl(rma.rma_raw_oil_amount, 0) ref_oil_amount,
	(nvl(fix_res_cost_curr, 0) * nvl(so.qty, 0)) + nvl(rma_fix_res_amount, 0) process_fix_amount,
	(nvl(var_res_cost_curr, 0) * nvl(so.qty, 0)) + nvl(rma_var_res_amount, 0) process_var_amount,
	((nvl(fg_cost_curr, 0) * nvl(so.qty, 0)) + nvl(rma.rma_amount, 0))/(nvl(so.qty, 0) + nvl(rma.qty, 0)) total_mfg_value,
	(nvl(fg_cost_curr, 0) * nvl(so.qty, 0)) + nvl(rma.rma_amount, 0) total_sold_value,
	nvl(so.qty, 0) + nvl(rma.qty, 0) so_qty,
	--ar.qty Invoiced_qty,
	revenue.invoiced_qty,
	ar.amount Invoiced_amount,
	(nvl(ovh_ipv_cost_curr, 0) * nvl(so.qty, 0)) + nvl(rma_ovh_ipv_amount, 0) overhead_ipv_amount,
	(nvl(ovh_decn_cost_curr, 0) * nvl(so.qty, 0)) + nvl(rma_ovh_decn_amount, 0) overhead_decn_amount,
	((nvl(migration_cost, 0) * nvl(so.qty, 0)) + nvl(rma_migration_amount, 0))/(nvl(so.qty, 0) + nvl(rma.qty, 0)) migration_value,
	(nvl(migration_cost, 0) * nvl(so.qty, 0)) + nvl(rma_migration_amount, 0) migration_amount,
	((nvl(acq_ipv_cost, 0) * nvl(so.qty, 0)) + nvl(rma_acq_ipv_amount, 0))/(nvl(so.qty, 0) + nvl(rma.qty, 0)) acq_ipv_value,
	((nvl(acq_erv_cost, 0) * nvl(so.qty, 0)) + nvl(rma_acq_erv_amount, 0))/(nvl(so.qty, 0) + nvl(rma.qty, 0)) acq_erv_value,
	(nvl(acq_ipv_cost, 0) * nvl(so.qty, 0)) + nvl(rma_acq_ipv_amount, 0) acq_ipv_amount,
	(nvl(acq_erv_cost, 0) * nvl(so.qty, 0)) + nvl(rma_acq_erv_amount, 0) acq_erv_amount,
	(nvl(fix_oh_res_cost_curr, 0) * nvl(so.qty, 0)) + nvl(rma_fix_oh_res_amount, 0) process_fix_oh_amount,
	(nvl(var_oh_res_cost_curr, 0) * nvl(so.qty, 0)) + nvl(rma_var_oh_res_amount, 0) process_var_oh_amount
FROM
	(
        SELECT
            inventory_item_id,
            item_number           ,
            SUM(primary_quantity) qty
		FROM
			(
				SELECT
					inventory_item_id,
					item_number           ,
					trx_source_line_id,
					primary_quantity
				FROM
					fg_items
				WHERE
					transaction_type_name = 'Sales Order Issue'
				AND period_name = :p_period
				UNION				--Added on 02-Jun-2024 to include Items with Returns but No Sales
				SELECT
					inventory_item_id,
					item_number           ,
					trx_source_line_id,
					primary_quantity
				FROM
					fg_items rma_only
				WHERE
					transaction_type_name = 'RMA Receipt'
				AND period_name = :p_period
				AND NOT EXISTS( SELECT 1
								FROM fg_items
								WHERE inventory_item_id = rma_only.inventory_item_id
								AND transaction_type_name = 'Sales Order Issue'
								AND period_name = :p_period)
			)
        GROUP BY
            inventory_item_id,
            item_number
    ) so,
	(
        SELECT
			rma_items.inventory_item_id,
			rma_items.item_number,
			SUM(nvl(rma_items.primary_quantity, 0)) qty,
			SUM(nvl(rma_items.primary_quantity, 0) * nvl(rma_fg_cost, 0))  rma_amount,
			SUM(nvl(rma_items.primary_quantity, 0) * nvl(rma_pkg_cost, 0))  rma_pkg_amount,
			SUM(nvl(rma_items.primary_quantity, 0) * nvl(rma_chm_cost, 0))  rma_chm_amount,
			SUM(nvl(rma_items.primary_quantity, 0) * nvl(rma_raw_oil_cost, 0))  rma_raw_oil_amount,
			SUM(nvl(rma_items.primary_quantity, 0) * nvl(rma_ovh_ipv_cost, 0))  rma_ovh_ipv_amount,
			SUM(nvl(rma_items.primary_quantity, 0) * nvl(rma_ovh_decn_cost, 0))  rma_ovh_decn_amount,
			SUM(nvl(rma_items.primary_quantity, 0) * nvl(rma_fix_res_cost, 0))  rma_fix_res_amount,
			SUM(nvl(rma_items.primary_quantity, 0) * nvl(rma_var_res_cost, 0))  rma_var_res_amount,
			SUM(nvl(rma_items.primary_quantity, 0) * nvl(rma_migration_cost, 0))  rma_migration_amount,
			SUM(nvl(rma_items.primary_quantity, 0) * nvl(rma_fix_oh_res_cost, 0))  rma_fix_oh_res_amount,
			SUM(nvl(rma_items.primary_quantity, 0) * nvl(rma_var_oh_res_cost, 0))  rma_var_oh_res_amount,
			SUM(nvl(rma_items.primary_quantity, 0) * nvl(rma_acq_ipv_cost, 0))  rma_acq_ipv_amount,
			SUM(nvl(rma_items.primary_quantity, 0) * nvl(rma_acq_erv_cost, 0))  rma_acq_erv_amount
		FROM
			(
				SELECT
					gp.period_name,
            		fg_items.inventory_item_id,
            		fg_items.item_number,
            		fg_items.primary_quantity,
					(SELECT 
						trunc(actual_ship_date)
					 FROM 
						doo_fulfill_lines_all
					 WHERE 
						fulfill_line_id = ddr.doc_subline_id) actual_ship_date
				FROM
            		fg_items,
					rcv_shipment_lines rcl,
					doo_document_references ddr,
					doo_fulfill_lines_all dfla,
					gl_periods gp
				WHERE
            		rcl.shipment_line_id = fg_items.trx_source_line_id
					/*AND rcl.ra_orig_doo_header_number = ddr.doc_user_key
					AND rcl.ra_orig_doo_line_number = ddr.doc_line_user_key*/
					AND rcl.ra_doo_header_number = dfla.source_order_number
					AND ddr.fulfill_line_id = dfla.fulfill_line_id
					AND rcl.ra_orig_doo_header_number IS NOT NULL
					--AND ddr.doc_subline_id = dfla.fulfill_line_id
					AND ddr.doc_ref_type = 'ORIGINAL_ORCHESTRATION_ORDER'
					AND fg_items.transaction_type_name = 'RMA Receipt'
					AND fg_items.period_name = :p_period
					and gp.period_set_name = 'SFC Calendar'
					and (SELECT 
							TRUNC(actual_ship_date)
						 FROM 
							doo_fulfill_lines_all
						 WHERE 
							fulfill_line_id = ddr.doc_subline_id) between gp.start_date and gp.end_date
					AND gp.adjustment_period_flag = 'N'
					AND EXISTS( SELECT 1
								FROM fg_items sales
								WHERE sales.inventory_item_id = fg_items.inventory_item_id
								AND sales.transaction_type_name = 'Sales Order Issue'
								AND sales.period_name = :p_period)
				UNION
				SELECT 
				--	DISTINCT
					gp.period_name,
            		fg_items.inventory_item_id,
            		fg_items.item_number,
            		fg_items.primary_quantity,
					rcl.creation_date actual_ship_date
				FROM
            		fg_items,
					rcv_shipment_lines rcl,
					gl_periods gp
				WHERE
            		rcl.shipment_line_id = fg_items.trx_source_line_id
					AND rcl.ra_orig_doo_header_number IS NULL
					AND fg_items.transaction_type_name = 'RMA Receipt'
					AND fg_items.period_name = :p_period
					and gp.period_set_name = 'SFC Calendar'
					and Trunc(rcl.creation_date) between gp.start_date and gp.end_date
					AND gp.adjustment_period_flag = 'N'
					AND EXISTS( SELECT 1
								FROM fg_items sales
								WHERE sales.inventory_item_id = fg_items.inventory_item_id
								AND sales.transaction_type_name = 'Sales Order Issue'
								AND sales.period_name = :p_period)
			) rma_items,
		(
        		SELECT
            			period_name,
				inventory_item_id fg_item_id,
            			SUM(periodic_avg_cost) rma_fg_cost
        		FROM
            			fg_cost
        		GROUP BY
				period_name,
            			inventory_item_id
    		) fg_cost_rma,
		(
        		SELECT
            			period_name,
				inventory_item_id fg_item_id,
            			SUM(periodic_avg_cost) rma_pkg_cost
        		FROM
            			fg_cost
			WHERE
				analysis_group_code = 'PACKAGING'
        		GROUP BY
				period_name,
            			inventory_item_id
    		) pkg_cost_rma,
		(
        		SELECT
            			period_name,
				inventory_item_id fg_item_id,
            			SUM(periodic_avg_cost) rma_chm_cost
        		FROM
            			fg_cost
			WHERE
				analysis_group_code = 'CHEMICAL'
        		GROUP BY
				period_name,
            			inventory_item_id
    		) chm_cost_rma,
		(
        		SELECT
            			period_name,
				inventory_item_id fg_item_id,
            			SUM(periodic_avg_cost) rma_raw_oil_cost
        		FROM
            			fg_cost
			WHERE
				analysis_group_code = 'RAW OIL'
        		GROUP BY
				period_name,
            			inventory_item_id
    		) raw_oil_cost_rma,
		(
        		SELECT
            			period_name,
				inventory_item_id fg_item_id,
            			SUM(periodic_avg_cost) rma_ovh_ipv_cost
        		FROM
            			fg_cost
			WHERE
				analysis_group_code = 'OVERHEAD'
				AND (cost_element_code='IPV-OVH' OR cost_element_code='OVH-IPV')
        		GROUP BY
				period_name,
            			inventory_item_id
    		) ovh_ipv_cost_rma,
		(
        		SELECT
            			period_name,
				inventory_item_id fg_item_id,
            			SUM(periodic_avg_cost) rma_ovh_decn_cost
        		FROM
            			fg_cost
			WHERE
				analysis_group_code = 'OVERHEAD'
				AND (cost_element_code='DECN-OVH' OR cost_element_code='OVH-DECN')
        		GROUP BY
				period_name,
            			inventory_item_id
    		) ovh_decn_cost_rma,
		(
        		SELECT
            			period_name,
				inventory_item_id fg_item_id,
            			SUM(periodic_avg_cost) rma_fix_res_cost
        		FROM
            			fg_cost
			WHERE
				analysis_group_code = 'RESOURCE'
            			AND (cost_element_code like '%SAL%' OR cost_element_code like '%OTH%' OR cost_element_code like '%DEP%')
        		GROUP BY
				period_name,
            			inventory_item_id
    		) fix_res_cost_rma,
		(
        		SELECT
            			period_name,
				inventory_item_id fg_item_id,
            			SUM(periodic_avg_cost) rma_var_res_cost
        		FROM
            			fg_cost
			WHERE
				analysis_group_code = 'RESOURCE'
            			AND (cost_element_code like '%UTL%' OR cost_element_code like '%OTC%' OR cost_element_code like '%R&M%')
        		GROUP BY
				period_name,
            			inventory_item_id
    		) var_res_cost_rma,
		(
        		SELECT
            			period_name,
				inventory_item_id fg_item_id,
            			SUM(periodic_avg_cost) rma_migration_cost
        		FROM
            			fg_cost
			WHERE
				cost_element_code like 'Migration%'
        		GROUP BY
				period_name,
            			inventory_item_id
    		) migration_cost_rma,
		(
        		SELECT
            			period_name,
				inventory_item_id fg_item_id,
            			SUM(periodic_avg_cost) rma_fix_oh_res_cost
        		FROM
            			fg_cost
			WHERE
				upper(analysis_group_code) = upper('OH Resource')
            			AND (cost_element_code like '%SAL%' OR cost_element_code like '%OTH%' OR cost_element_code like '%DEP%')
        		GROUP BY
				period_name,
            			inventory_item_id
    		) fix_oh_res_cost_rma,
		(
        		SELECT
            			period_name,
				inventory_item_id fg_item_id,
            			SUM(periodic_avg_cost) rma_var_oh_res_cost
        		FROM
            			fg_cost
			WHERE
				upper(analysis_group_code) = upper('OH Resource')
            			AND (cost_element_code like '%UTL%' OR cost_element_code like '%OTC%' OR cost_element_code like '%R&M%')
        		GROUP BY
				period_name,
            			inventory_item_id
    		) var_oh_res_cost_rma,
		(
        		SELECT
            			period_name,
				inventory_item_id fg_item_id,
            			SUM(periodic_avg_cost) rma_acq_ipv_cost
        		FROM
            			fg_cost
			WHERE
				upper(analysis_group_code) = upper('ACQUISITION COST')
            			AND cost_element_code = 'IPV'
        		GROUP BY
				period_name,
            			inventory_item_id
    		) acq_ipv_cost_rma,
		(
        		SELECT
            			period_name,
				inventory_item_id fg_item_id,
            			SUM(periodic_avg_cost) rma_acq_erv_cost
        		FROM
            			fg_cost
			WHERE
				upper(analysis_group_code) = upper('ACQUISITION COST')
            			AND cost_element_code = 'ERV'
        		GROUP BY
				period_name,
            			inventory_item_id
    		) acq_erv_cost_rma
		WHERE
			rma_items.inventory_item_id = fg_cost_rma.fg_item_id
			AND fg_cost_rma.period_name = rma_items.period_name
			AND rma_items.inventory_item_id = pkg_cost_rma.fg_item_id(+)
			AND nvl(pkg_cost_rma.period_name, rma_items.period_name) = rma_items.period_name
			AND rma_items.inventory_item_id = chm_cost_rma.fg_item_id(+)
			AND nvl(chm_cost_rma.period_name, rma_items.period_name) = rma_items.period_name
			AND rma_items.inventory_item_id = raw_oil_cost_rma.fg_item_id(+)
			AND nvl(raw_oil_cost_rma.period_name, rma_items.period_name) = rma_items.period_name
			AND rma_items.inventory_item_id = ovh_ipv_cost_rma.fg_item_id(+)
			AND nvl(ovh_ipv_cost_rma.period_name, rma_items.period_name) = rma_items.period_name
			AND rma_items.inventory_item_id = ovh_decn_cost_rma.fg_item_id(+)
			AND nvl(ovh_decn_cost_rma.period_name, rma_items.period_name) = rma_items.period_name
			AND rma_items.inventory_item_id = fix_res_cost_rma.fg_item_id(+)
			AND nvl(fix_res_cost_rma.period_name, rma_items.period_name) = rma_items.period_name
			AND rma_items.inventory_item_id = var_res_cost_rma.fg_item_id(+)
			AND nvl(var_res_cost_rma.period_name, rma_items.period_name) = rma_items.period_name
			AND rma_items.inventory_item_id = migration_cost_rma.fg_item_id(+)
			AND nvl(migration_cost_rma.period_name, rma_items.period_name) = rma_items.period_name
			AND rma_items.inventory_item_id = fix_oh_res_cost_rma.fg_item_id(+)
			AND nvl(fix_oh_res_cost_rma.period_name, rma_items.period_name) = rma_items.period_name
			AND rma_items.inventory_item_id = var_oh_res_cost_rma.fg_item_id(+)
			AND nvl(var_oh_res_cost_rma.period_name, rma_items.period_name) = rma_items.period_name
			AND rma_items.inventory_item_id = acq_ipv_cost_rma.fg_item_id(+)
			AND nvl(acq_ipv_cost_rma.period_name, rma_items.period_name) = rma_items.period_name
			AND rma_items.inventory_item_id = acq_erv_cost_rma.fg_item_id(+)
			AND nvl(acq_erv_cost_rma.period_name, rma_items.period_name) = rma_items.period_name
        GROUP BY
			rma_items.inventory_item_id,
			rma_items.item_number
    	) rma,
    (
        SELECT
            inventory_item_id fg_item_id,
            SUM(periodic_avg_cost) pkg_cost_curr,
            SUM(cost_owned_txn_amount) pkg_cost_value,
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
            SUM(periodic_avg_cost) chm_cost_curr,
            SUM(cost_owned_txn_amount) chm_cost_value,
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
            SUM(periodic_avg_cost) raw_oil_cost,
            SUM(cost_owned_txn_amount) ref_oil_value,
	    AVG(cost_owned_txn_quantity) cost_qty
        FROM
            fg_cost
        WHERE
            analysis_group_code = 'RAW OIL'
            AND period_name = :p_period
        GROUP BY
            inventory_item_id
    ) ref_oil_cost,
	(
        SELECT
            inventory_item_id fg_item_id,
            SUM(periodic_avg_cost) fg_cost_curr,
            SUM(cost_owned_txn_amount) fg_cost_value,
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
            SUM(NVL(periodic_avg_cost, 0)) ovh_cost_curr,
            SUM(nvl(cost_owned_txn_amount,0)) ovh_cost_value,
	    AVG(cost_owned_txn_quantity) cost_qty
        FROM
            fg_cost
        WHERE
            analysis_group_code = 'OVERHEAD'
            AND period_name = :p_period
        GROUP BY
            inventory_item_id
    ) ovh_cost,
	(
        SELECT
            inventory_item_id fg_item_id,
            SUM(periodic_avg_cost) fix_res_cost_curr,
            SUM(cost_owned_txn_amount) fix_res_cost_value,
	    AVG(cost_owned_txn_quantity) cost_qty
        FROM
            fg_cost
        WHERE
            analysis_group_code = 'RESOURCE'
            AND (cost_element_code like '%SAL%' OR cost_element_code like '%OTH%' OR cost_element_code like '%DEP%')
            AND period_name = :p_period
        GROUP BY
            inventory_item_id
    ) fix_res_cost,
	(
        SELECT
            inventory_item_id fg_item_id,
            SUM(periodic_avg_cost) var_res_cost_curr,
            SUM(cost_owned_txn_amount) var_res_cost_value,
	    AVG(cost_owned_txn_quantity) cost_qty
        FROM
            fg_cost
        WHERE
            analysis_group_code = 'RESOURCE'
            AND (cost_element_code like '%UTL%' OR cost_element_code like '%OTC%' OR cost_element_code like '%R&M%')
            AND period_name = :p_period
        GROUP BY
            inventory_item_id
    ) var_res_cost,
	arinvoice ar,
	revenue,
	(
        SELECT
            inventory_item_id fg_item_id,
            SUM(periodic_avg_cost) ovh_ipv_cost_curr,
            SUM(cost_owned_txn_amount) ovh_ipv_cost_value,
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
            SUM(periodic_avg_cost) ovh_decn_cost_curr,
            SUM(cost_owned_txn_amount) ovh_decn_cost_value,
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
            SUM(periodic_avg_cost) migration_cost,
            SUM(cost_owned_txn_amount) migration_value,
	    AVG(cost_owned_txn_quantity) cost_qty
        FROM
            fg_cost
        WHERE
            cost_element_code like 'Migration%'
            AND period_name = :p_period
        GROUP BY
            inventory_item_id
    ) migration_cost,
	(
        SELECT
            inventory_item_id fg_item_id,
            SUM(periodic_avg_cost) fix_oh_res_cost_curr,
            SUM(cost_owned_txn_amount) fix_oh_res_cost_value,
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
            SUM(periodic_avg_cost) var_oh_res_cost_curr,
            SUM(cost_owned_txn_amount) var_oh_res_cost_value,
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
            SUM(periodic_avg_cost) acq_ipv_cost,
            SUM(cost_owned_txn_amount) acq_ipv_value,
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
            SUM(periodic_avg_cost) acq_erv_cost,
            SUM(cost_owned_txn_amount) acq_erv_value,
	    AVG(cost_owned_txn_quantity) cost_qty
        FROM
            fg_cost
        WHERE
            upper(analysis_group_code) = upper('ACQUISITION COST')
            AND cost_element_code = 'ERV'
            AND period_name = :p_period
        GROUP BY
            inventory_item_id
    ) acq_erv_cost
WHERE
	so.inventory_item_id = pkg_cost.fg_item_id (+)
	AND so.inventory_item_id = chm_cost.fg_item_id (+)
	AND so.inventory_item_id = ref_oil_cost.fg_item_id (+)
	AND so.inventory_item_id = fg_cost_curr.fg_item_id (+)
	AND so.inventory_item_id = ovh_cost.fg_item_id (+)
	AND so.inventory_item_id = ar.inventory_item_id(+)
	AND so.inventory_item_id = revenue.inventory_item_id(+)
	AND so.inventory_item_id = ovh_ipv_cost.fg_item_id (+)
	AND so.inventory_item_id = ovh_decn_cost.fg_item_id (+)
	AND so.inventory_item_id = fix_res_cost.fg_item_id (+)
	AND so.inventory_item_id = var_res_cost.fg_item_id (+)
	AND so.inventory_item_id = migration_cost.fg_item_id (+)
	AND so.inventory_item_id = fix_oh_res_cost.fg_item_id (+)
	AND so.inventory_item_id = var_oh_res_cost.fg_item_id (+)
	AND so.inventory_item_id = acq_ipv_cost.fg_item_id (+)
	AND so.inventory_item_id = acq_erv_cost.fg_item_id (+)
	AND so.inventory_item_id = rma.inventory_item_id (+)
)
SELECT
	cogm.fg_item_id,
	fg_item,
	fg_item_desc,
	ROUND(nvl(pkg_value,0),5) pkg_value,
	ROUND(nvl(pkg_amount,0),5) pkg_amount,
	ROUND(nvl(chm_value,0),5) chm_value,
	ROUND(nvl(chm_amount,0),5) chm_amount,
	ROUND(nvl(ref_oil_value,0),5) ref_oil_value,
	ROUND(nvl(ref_oil_amount,0),5) ref_oil_amount,
	ROUND(migration_value,5) migration_value,
	ROUND(migration_amount,5) migration_amount,
	ROUND(acq_ipv_amount, 5) acq_ipv_amount,
	ROUND(acq_erv_amount, 5) acq_erv_amount,
	ROUND((nvl(pkg_value, 0) + nvl(chm_value, 0) + nvl(ref_oil_value, 0) + nvl(migration_value, 0) + nvl(acq_ipv_value, 0) + nvl(acq_erv_value, 0)),5) mtl_value,
	ROUND((nvl(pkg_amount, 0) + nvl(chm_amount, 0) + nvl(ref_oil_amount, 0) + nvl(migration_amount, 0) + nvl(acq_ipv_amount, 0) + nvl(acq_erv_amount, 0)),5) mtl_amount,
	ROUND(nvl(process_fix_amount, 0), 5) process_fix_amount,
	ROUND(nvl(process_var_amount, 0), 5) process_var_amount,
	ROUND(nvl(process_fix_oh_amount,0),5) PROCESS_FIX_OH_AMOUNT,
	ROUND(nvl(process_var_oh_amount,0),5) PROCESS_VAR_OH_AMOUNT,
	ROUND(total_mfg_value, 5) total_per_mt,
	ROUND(total_sold_value, 5) total_cost_amount,
	sold_qty,
	Invoiced_qty,
	Invoiced_amount,
	nvl(overhead_ipv_amount,0) overhead_ipv_amount,
	nvl(overhead_decn_amount,0) overhead_decn_amount,
	nvl(overhead_ipv_amount,0)+nvl(overhead_decn_amount,0) overhead_amount
FROM
	cogm