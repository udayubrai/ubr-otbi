-- ============================================================
-- REPORT  : Sales Orders Items (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_DOCUMENT_REFERENCES, DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGP_CATEGORIES_TL, EGP_CATEGORY_SETS_TL, EGP_COMPONENTS_B, EGP_ITEM_CATEGORIES, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_V, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_ORG_PARAMETERS
-- PARAMS  : :P_DATE_SHIPPED_FROM, :P_DATE_SHIPPED_TO, :P_ORDER_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1126.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH
	master AS (
		SELECT master_organization_id
		FROM   inv_org_parameters
		WHERE  master_organization_id = organization_id
	),
	returned_fulfill_lines AS (
		SELECT DISTINCT dcr.doc_id,
			   dcr.doc_subline_id AS original_fulfill_line_id
		FROM   doo_document_references dcr
		WHERE  dcr.doc_ref_type = 'ORIGINAL_SALES_ORDER'
	),
	shipto AS (
		SELECT
			ship_site.party_site_id,
			ship_party.party_name,
			hca.account_number,
			ship_party.party_number,
			hcsu.site_use_id,
			hcsu.cust_acct_site_id,
			ship_site.party_site_name   AS ship_to_site_name,
			ship_site.party_site_number,
			ship_loc.address1           AS ship_to_address1,
			ship_loc.address2           AS ship_to_address2,
			ship_loc.address3           AS ship_to_address3,
			ship_loc.city               AS ship_to_city,
			ship_loc.state              AS ship_to_state,
			ship_loc.postal_code        AS ship_to_postal_code,
			ship_loc.country,
			hcsu.attribute3              AS region_name,
			hcsu.attribute16             AS sales_channel
		FROM   hz_party_sites          ship_site
		JOIN   hz_parties              ship_party ON ship_party.party_id = ship_site.party_id
		JOIN   hz_cust_accounts        hca        ON hca.party_id = ship_party.party_id
		LEFT JOIN hz_locations         ship_loc   ON ship_loc.location_id = ship_site.location_id
		JOIN   hz_cust_acct_sites_all  hcas       ON hcas.cust_account_id = hca.cust_account_id
												  AND hcas.party_site_id  = ship_site.party_site_id
		JOIN   hz_cust_site_uses_all   hcsu       ON hcsu.cust_acct_site_id = hcas.cust_acct_site_id
												  AND hcsu.site_use_code    = 'SHIP_TO'
	),
	item_struct_org AS (
		SELECT DISTINCT
			   TO_NUMBER(x.pk1_value) AS inventory_item_id,
			   TO_NUMBER(x.pk2_value) AS organization_id
		FROM   egp_structures_b x
		WHERE  x.alternate_bom_designator = 'Primary'
		AND    x.effectivity_control      = 1
	),
	sugar_ingredients AS (
		SELECT DISTINCT
			   ing_item.inventory_item_id,
			   ing_item.organization_id
		FROM   egp_system_items_vl ing_item
		JOIN   egp_item_categories eic
		  ON   eic.inventory_item_id = ing_item.inventory_item_id
		 AND   eic.organization_id   = ing_item.organization_id
		JOIN   egp_category_sets_tl ecst
		  ON   ecst.category_set_id = eic.category_set_id
		 AND   ecst.language        = USERENV('LANG')
		JOIN   egp_categories_tl ect
		  ON   ect.category_id = eic.category_id
		 AND   ect.language    = USERENV('LANG')
		WHERE  ing_item.item_type       = 'ING'
		AND    ing_item.item_class_code = 'Ingredient'
		AND    ing_item.language        = USERENV('LANG')
		AND    ecst.category_set_name   = 'Enterprise Product Catalog'
		AND    ect.category_name        = 'Sugar'
	),
	powdered_sugar_items AS (
		SELECT DISTINCT
			   item.inventory_item_id,
			   item.organization_id
		FROM   egp_system_items_vl item
		WHERE  item.language = USERENV('LANG')
		AND    UPPER(item.description) LIKE '%POWDERED SUGAR%'
	),
	order_lines AS (
		SELECT
			iop.organization_code AS ship_from,
			dfla.fulfill_org_id,
			dfla.inventory_item_id,
			dha.order_number,
			dfla.fulfill_line_id,
			dfla.fulfillment_date       AS date_shipped,
			NVL(dfla.shipped_qty, 0)    AS shipped_qty,
			dfla.shipped_uom,
			shipto.party_name           AS customer_name,
			shipto.country,
			esiv.item_number,
			COALESCE(dfla.shipped_uom, dfla.ordered_uom) AS UOM,
	inv_convert.inv_um_convert(
		item_id         => esiv.inventory_item_id,
		lot_number      => NULL,
		organization_id => esiv.organization_id,
		precision       => NULL,
		from_quantity   => 1,
		from_unit       => COALESCE(dfla.shipped_uom, dfla.ordered_uom),
		to_unit         => esiv.primary_uom_code,
		from_name       => NULL,
		to_name         => NULL
	)*NVL(dfla.shipped_qty, 0) AS shipped_qty_uom 
		FROM   doo_headers_all         dha
		JOIN   doo_lines_all           dla   ON dla.header_id = dha.header_id
		JOIN   doo_fulfill_lines_all   dfla  ON dfla.line_id  = dla.line_id
		JOIN   doo_order_addresses     doa   ON doa.header_id = dha.header_id
											 AND doa.address_use_type = 'SHIP_TO'
		LEFT JOIN shipto                     ON shipto.party_site_id = doa.party_site_id
		JOIN   inv_org_parameters      iop   ON iop.organization_id = dfla.fulfill_org_id
		JOIN   egp_system_items_v      esiv  ON esiv.inventory_item_id = dfla.inventory_item_id
											 AND esiv.organization_id  = dfla.fulfill_org_id
		WHERE  dha.submitted_flag = 'Y'
		AND    dha.status_code    IN ('OPEN', 'CLOSED')
		AND    dfla.status_code   IN ('SHIPPED', 'CLOSED', 'AWAIT_BILLING')
		AND    NVL(dha.source_document_type_code, 'SO') = 'SO'
		AND    (COALESCE(:P_ORDER_NUMBER, NULL) IS NULL OR dha.order_number IN (:P_ORDER_NUMBER))
	  --  AND    dha.order_number = '60035229'  -- *** flagged above: overrides :P_ORDER_NUMBER — confirm/remove ***
		AND    TRUNC(dfla.fulfillment_date) BETWEEN TRUNC(:P_DATE_SHIPPED_FROM) AND TRUNC(:P_DATE_SHIPPED_TO)
		AND    ( shipto.country != 'US'
				 OR EXISTS (
					 SELECT 1 FROM fnd_lookup_values flv
					 WHERE flv.lookup_type    = 'CUST_INTERIM_STOP_SUGAR_EXPORT'
					 AND   flv.enabled_flag   = 'Y'
					 AND   NVL(flv.end_date_active, SYSDATE + 1) > SYSDATE
					 AND   flv.language       = USERENV('LANG')
					 AND   flv.lookup_code    = shipto.party_site_number
				 )
			   )
		AND NOT EXISTS (
				 SELECT 1 FROM returned_fulfill_lines rfl
				 WHERE rfl.doc_id                   = TO_CHAR(dha.header_id)
				 AND   rfl.original_fulfill_line_id = TO_CHAR(dfla.fulfill_line_id)
			)
	),
	distinct_items AS (
		SELECT DISTINCT inventory_item_id, fulfill_org_id
		FROM   order_lines
	),
	-- Handles items shipped DIRECTLY as raw sugar or powdered sugar (no FG/CU/Formula wrapper at all)
	direct_powdered_sugar_bom AS (
		SELECT
			di.inventory_item_id AS item_id,
			di.fulfill_org_id    AS org_id,
			SUM(child_comp.component_quantity) AS nested_sugar_qty
		FROM   distinct_items di
		CROSS JOIN master mas
		JOIN   powdered_sugar_items psi
		  ON   psi.inventory_item_id = di.inventory_item_id
		LEFT JOIN item_struct_org iso
		  ON   iso.inventory_item_id = di.inventory_item_id
		 AND   iso.organization_id   = di.fulfill_org_id
		JOIN   egp_structures_b item_bs
		  ON   TO_NUMBER(item_bs.pk1_value) = di.inventory_item_id
		 AND   TO_NUMBER(item_bs.pk2_value) = COALESCE(iso.organization_id, mas.master_organization_id)
		 AND   item_bs.alternate_bom_designator = 'Primary'
		 AND   item_bs.effectivity_control      = 1
		JOIN   egp_components_b child_comp
		  ON   child_comp.bill_sequence_id = item_bs.common_bill_sequence_id
		 AND   TO_NUMBER(child_comp.pk2_value) = (
					CASE WHEN EXISTS (
							 SELECT 1 FROM egp_components_b c2
							 WHERE c2.bill_sequence_id = item_bs.common_bill_sequence_id
							 AND   TO_NUMBER(c2.pk2_value) = di.fulfill_org_id
						 ) THEN di.fulfill_org_id ELSE mas.master_organization_id END
			   )
		 AND   child_comp.effectivity_date <= SYSDATE
		 AND   NVL(child_comp.disable_date, SYSDATE + 1) > SYSDATE
		JOIN   sugar_ingredients sugar_item                     -- matches whichever org child_comp actually resolved to above
		  ON   sugar_item.inventory_item_id = TO_NUMBER(child_comp.pk1_value)
		 AND   sugar_item.organization_id   = TO_NUMBER(child_comp.pk2_value)
		GROUP BY di.inventory_item_id, di.fulfill_org_id
	),
	direct_item_sugar_ratio AS (
		SELECT
			di.inventory_item_id AS fg_item_id,
			di.fulfill_org_id    AS fg_org_id,
			CASE
				WHEN si.inventory_item_id IS NOT NULL THEN 1                            -- shipped item IS the raw sugar ingredient -> 100%
				WHEN psi.inventory_item_id IS NOT NULL THEN NVL(dpsb.nested_sugar_qty,1) -- shipped item is powdered sugar -> its own sugar fraction, default 100% if it has no sub-BOM
			END AS direct_sugar_ratio
		FROM   distinct_items di
		LEFT JOIN sugar_ingredients si
		  ON   si.inventory_item_id = di.inventory_item_id
		 AND   si.organization_id   = di.fulfill_org_id
		LEFT JOIN powdered_sugar_items psi
		  ON   psi.inventory_item_id = di.inventory_item_id
		 AND   psi.organization_id   = di.fulfill_org_id
		LEFT JOIN direct_powdered_sugar_bom dpsb
		  ON   dpsb.item_id = di.inventory_item_id
		 AND   dpsb.org_id  = di.fulfill_org_id
		WHERE  si.inventory_item_id IS NOT NULL OR psi.inventory_item_id IS NOT NULL
	),
	-- FG -> CU
	fg_to_cu AS (
		SELECT
			main_item.inventory_item_id AS fg_item_id,
			main_item.organization_id   AS fg_org_id,
			main_bs.common_bill_sequence_id                                 AS fg_bill_sequence_id,
			COALESCE(iso_main.organization_id, mas.master_organization_id)  AS fg_structure_org_id,
			cu_item.inventory_item_id   AS cu_item_id,
			cu_item.organization_id     AS cu_org_id,
			cu_comp.component_quantity  AS cu_qty
		FROM   distinct_items di
		CROSS JOIN master mas
		JOIN   egp_system_items_vl main_item
		  ON   main_item.inventory_item_id = di.inventory_item_id
		 AND   main_item.organization_id   = di.fulfill_org_id
		 AND   main_item.language          = USERENV('LANG')
		LEFT JOIN item_struct_org iso_main
		  ON   iso_main.inventory_item_id = main_item.inventory_item_id
		 AND   iso_main.organization_id   = main_item.organization_id
		LEFT JOIN egp_structures_b main_bs                    -- was JOIN: FG may have no BOM structure at all
		  ON   TO_NUMBER(main_bs.pk1_value) = main_item.inventory_item_id
		 AND   TO_NUMBER(main_bs.pk2_value) = COALESCE(iso_main.organization_id, mas.master_organization_id)
		 AND   main_bs.alternate_bom_designator = 'Primary'
		 AND   main_bs.effectivity_control      = 1
		LEFT JOIN egp_components_b cu_comp                    -- was JOIN: FG's BOM may have no component at all
		  ON   cu_comp.bill_sequence_id = main_bs.common_bill_sequence_id
		 AND   TO_NUMBER(cu_comp.pk2_value) = (
					CASE WHEN EXISTS (
							 SELECT 1 FROM egp_components_b cc
							 JOIN   egp_system_items_vl ci
							   ON   ci.inventory_item_id = TO_NUMBER(cc.pk1_value)
							  AND   ci.organization_id   = di.fulfill_org_id
							  AND   ci.language          = USERENV('LANG')
							  AND   ci.item_type         = 'CU'
							  AND   ci.item_class_code   = 'Finished_Good'
							 WHERE  cc.bill_sequence_id = main_bs.common_bill_sequence_id
							 AND    TO_NUMBER(cc.pk2_value) = di.fulfill_org_id
						 ) THEN di.fulfill_org_id ELSE mas.master_organization_id END
			   )
		 AND   cu_comp.effectivity_date <= SYSDATE
		 AND   NVL(cu_comp.disable_date, SYSDATE + 1) > SYSDATE
		 AND   EXISTS (                                        -- keep ONLY the sibling that is actually CU-type; drops the packaging/ingredient siblings that used to fan this out
					 SELECT 1 FROM egp_system_items_vl ci2
					 WHERE  ci2.inventory_item_id = TO_NUMBER(cu_comp.pk1_value)
					 AND    ci2.organization_id   = TO_NUMBER(cu_comp.pk2_value)
					 AND    ci2.language          = USERENV('LANG')
					 AND    ci2.item_type         = 'CU'
					 AND    ci2.item_class_code   = 'Finished_Good'
				 )
		LEFT JOIN egp_system_items_vl cu_item                 -- now resolves deterministically since cu_comp is already restricted above
		  ON   cu_item.inventory_item_id = TO_NUMBER(cu_comp.pk1_value)
		 AND   cu_item.organization_id   = TO_NUMBER(cu_comp.pk2_value)
		 AND   cu_item.language          = USERENV('LANG')
		 AND   cu_item.item_type         = 'CU'
		 AND   cu_item.item_class_code   = 'Finished_Good'
	),
	-- CU -> Formula
	cu_to_formula AS (
		SELECT
			fcu.fg_item_id, fcu.fg_org_id, fcu.cu_item_id, fcu.cu_org_id,
			NVL(fcu.cu_qty, 1)          AS cu_qty,             -- no CU found -> pass-through multiplier of 1, not a dead end
			frm_item.inventory_item_id  AS formula_item_id,
			frm_item.organization_id    AS formula_org_id,
			frm_comp.component_quantity AS formula_qty
		FROM   fg_to_cu fcu
		CROSS JOIN master mas
		LEFT JOIN egp_structures_b cu_bs                       -- only resolves when a CU was actually found
		  ON   TO_NUMBER(cu_bs.pk1_value) = fcu.cu_item_id
		 AND   TO_NUMBER(cu_bs.pk2_value) = fcu.cu_org_id
		 AND   cu_bs.alternate_bom_designator = 'Primary'
		 AND   cu_bs.effectivity_control      = 1
		LEFT JOIN egp_components_b frm_comp                    -- was JOIN; falls back to the FG's OWN already-resolved bill sequence when there's no CU
		  ON   frm_comp.bill_sequence_id   = COALESCE(cu_bs.common_bill_sequence_id, fcu.fg_bill_sequence_id)
		 AND   TO_NUMBER(frm_comp.pk2_value) = (
					CASE WHEN EXISTS (
							 SELECT 1 FROM egp_components_b fc2
							 JOIN   egp_system_items_vl fi
							   ON   fi.inventory_item_id = TO_NUMBER(fc2.pk1_value)
							  AND   fi.organization_id   = fcu.fg_org_id
							  AND   fi.language          = USERENV('LANG')
							  AND   fi.item_type         = 'ORA_ITEM_TYPE_FORMULA'
							  AND   fi.item_class_code   LIKE '%Formula%'
							 WHERE  fc2.bill_sequence_id = COALESCE(cu_bs.common_bill_sequence_id, fcu.fg_bill_sequence_id)
							 AND    TO_NUMBER(fc2.pk2_value) = fcu.fg_org_id
						 ) THEN fcu.fg_org_id ELSE mas.master_organization_id END
			   )
		 AND   frm_comp.effectivity_date <= SYSDATE
		 AND   NVL(frm_comp.disable_date, SYSDATE + 1) > SYSDATE
		 AND   EXISTS (                                         -- keep ONLY the sibling that is actually Formula-type; drops the packaging/ingredient siblings that used to fan this out
					 SELECT 1 FROM egp_system_items_vl fi2
					 WHERE  fi2.inventory_item_id = TO_NUMBER(frm_comp.pk1_value)
					 AND    fi2.organization_id   = TO_NUMBER(frm_comp.pk2_value)
					 AND    fi2.language          = USERENV('LANG')
					 AND    fi2.item_type         = 'ORA_ITEM_TYPE_FORMULA'
					 AND    fi2.item_class_code   LIKE '%Formula%'
				 )
		LEFT JOIN egp_system_items_vl frm_item                 -- now resolves deterministically since frm_comp is already restricted above
		  ON   frm_item.inventory_item_id = TO_NUMBER(frm_comp.pk1_value)
		 AND   frm_item.organization_id   = TO_NUMBER(frm_comp.pk2_value)
		 AND   frm_item.language          = USERENV('LANG')
		 AND   frm_item.item_type         = 'ORA_ITEM_TYPE_FORMULA'
		 AND   frm_item.item_class_code   LIKE '%Formula%'
	),
	-- Formula -> all components
	formula_components AS (
		SELECT
			ctf.fg_item_id, ctf.fg_org_id, ctf.cu_item_id, ctf.cu_org_id, ctf.cu_qty,
			ctf.formula_item_id, ctf.formula_qty,
			comp.component_quantity,
			comp_item.inventory_item_id AS component_item_id,
			comp_item.organization_id   AS component_org_id
		FROM   cu_to_formula ctf
		CROSS JOIN master mas
		JOIN   egp_structures_b frm_bs
		  ON   TO_NUMBER(frm_bs.pk1_value) = ctf.formula_item_id
		 AND   TO_NUMBER(frm_bs.pk2_value) = ctf.formula_org_id
		 AND   frm_bs.alternate_bom_designator = 'Primary'
		 AND   frm_bs.effectivity_control      = 1
		JOIN   egp_components_b comp
		  ON   comp.bill_sequence_id = frm_bs.common_bill_sequence_id
		 AND   TO_NUMBER(comp.pk2_value) = (
					CASE WHEN EXISTS (
							 SELECT 1 FROM egp_components_b c2
							 WHERE c2.bill_sequence_id = frm_bs.common_bill_sequence_id
							 AND   TO_NUMBER(c2.pk2_value) = ctf.fg_org_id
						 ) THEN ctf.fg_org_id ELSE mas.master_organization_id END
			   )
		 AND   comp.effectivity_date <= SYSDATE
		 AND   NVL(comp.disable_date, SYSDATE + 1) > SYSDATE
		JOIN   egp_system_items_vl comp_item                    -- matches whichever org comp actually resolved to above
		  ON   comp_item.inventory_item_id = TO_NUMBER(comp.pk1_value)
		 AND   comp_item.organization_id   = TO_NUMBER(comp.pk2_value)
		 AND   comp_item.language          = USERENV('LANG')
	),
	-- Sugar nested one level inside Powdered Sugar
	powdered_sugar_to_sugar AS (
		SELECT
			fc.fg_item_id, fc.fg_org_id, fc.cu_item_id, fc.cu_org_id, fc.cu_qty,
			fc.formula_item_id, fc.formula_qty,
			fc.component_quantity         AS powdered_sugar_qty,
			child_comp.component_quantity AS nested_sugar_qty
		FROM   formula_components fc
		CROSS JOIN master mas
		JOIN   powdered_sugar_items psi
		  ON   psi.inventory_item_id = fc.component_item_id
		 AND   psi.organization_id   = fc.component_org_id
		JOIN   egp_structures_b child_bs
		  ON   TO_NUMBER(child_bs.pk1_value) = fc.component_item_id
		 AND   TO_NUMBER(child_bs.pk2_value) = fc.component_org_id
		 AND   child_bs.alternate_bom_designator = 'Primary'
		 AND   child_bs.effectivity_control      = 1
		JOIN   egp_components_b child_comp
		  ON   child_comp.bill_sequence_id = child_bs.common_bill_sequence_id
		 AND   TO_NUMBER(child_comp.pk2_value) = (
					CASE WHEN EXISTS (
							 SELECT 1 FROM egp_components_b c2
							 WHERE c2.bill_sequence_id = child_bs.common_bill_sequence_id
							 AND   TO_NUMBER(c2.pk2_value) = fc.fg_org_id
						 ) THEN fc.fg_org_id ELSE mas.master_organization_id END
			   )
		 AND   child_comp.effectivity_date <= SYSDATE
		 AND   NVL(child_comp.disable_date, SYSDATE + 1) > SYSDATE
		JOIN   sugar_ingredients sugar_item                     -- matches whichever org child_comp actually resolved to above
		  ON   sugar_item.inventory_item_id = TO_NUMBER(child_comp.pk1_value)
		 AND   sugar_item.organization_id   = TO_NUMBER(child_comp.pk2_value)
	),
	/*==========================================================
	  Formula Sugar = (Powdered Sugar Qty * Nested Sugar Qty) + Direct Sugar Qty
	==========================================================*/
	formula_sugar AS (
		SELECT
			fc.fg_item_id, fc.fg_org_id, fc.cu_item_id, fc.cu_org_id, fc.cu_qty,
			fc.formula_item_id, fc.formula_qty, fc.component_org_id,
			SUM(CASE WHEN EXISTS (
					SELECT 1 FROM powdered_sugar_items psi
					WHERE psi.inventory_item_id = fc.component_item_id
					AND   psi.organization_id   = fc.component_org_id
				 ) THEN fc.component_quantity ELSE 0 END)      AS powdered_sugar_qty,
			NVL((SELECT SUM(pss.nested_sugar_qty)
				 FROM   powdered_sugar_to_sugar pss
				 WHERE  pss.fg_item_id      = fc.fg_item_id
				 AND    pss.cu_item_id      = fc.cu_item_id
				 AND    pss.formula_item_id = fc.formula_item_id), 0) AS nested_sugar_qty,
			SUM(CASE WHEN EXISTS (
					SELECT 1 FROM sugar_ingredients si
					WHERE si.inventory_item_id = fc.component_item_id
					AND   si.organization_id   = fc.component_org_id
				 ) THEN fc.component_quantity ELSE 0 END)      AS direct_sugar_qty
		FROM   formula_components fc
		GROUP BY fc.fg_item_id, fc.fg_org_id, fc.cu_item_id, fc.cu_org_id, fc.cu_qty,
				 fc.formula_item_id, fc.formula_qty, fc.component_org_id
	),
	/*==========================================================
	  Final BOM factor per FG:
		  CU level:  Formula Sugar * formula_qty
		  FG level:  CU Sugar * cu_qty
	==========================================================*/
	item_sugar_factor AS (
		SELECT
			fg_item_id,
			fg_org_id,
			component_org_id,
			SUM(cu_qty * formula_qty * ((nested_sugar_qty * powdered_sugar_qty) + direct_sugar_qty)) AS sugar_qty_per_unit,
			(cu_qty)             AS cu_qty,
			(formula_qty)        AS formula_qty,
			(powdered_sugar_qty) AS powdered_sugar_qty,
			(nested_sugar_qty)   AS nested_sugar_qty,
			(direct_sugar_qty)   AS direct_sugar_qty
		FROM   formula_sugar
		GROUP BY fg_item_id, fg_org_id, component_org_id,
			(cu_qty),
			(formula_qty),
			(powdered_sugar_qty),
			(nested_sugar_qty),
			(direct_sugar_qty)
	)
	,detail_data AS (
		SELECT
			ol.ship_from,
			ol.order_number,
			ol.date_shipped,
			ol.customer_name,
			ol.country,
			ol.shipped_qty,
			ol.shipped_uom,
			ol.UOM,
			ol.item_number,
			ol.shipped_qty_uom,
			isf.nested_sugar_qty                                                   AS ing_comp,
			isf.formula_qty                                                        AS frm_comp,
			isf.cu_qty                                                             AS cu_comp,
			isf.powdered_sugar_qty                                                 AS powdered_sugar_comp,
			isf.direct_sugar_qty                                                   AS direct_sugar_comp,
			(isf.nested_sugar_qty * isf.powdered_sugar_qty)+ isf.direct_sugar_qty                                        AS sugar_per_formula,
			isf.formula_qty *((isf.nested_sugar_qty * isf.powdered_sugar_qty) + isf.direct_sugar_qty)                    AS sugar_per_cu,
			CASE
				WHEN isf.sugar_qty_per_unit IS NOT NULL THEN isf.sugar_qty_per_unit * ol.shipped_qty_uom
				WHEN dsr.direct_sugar_ratio IS NOT NULL THEN dsr.direct_sugar_ratio * ol.shipped_qty_uom   -- shipped item is itself sugar/powdered sugar
				ELSE 0
			END                                                             AS sum_of_total_sugar
		FROM order_lines ol
		CROSS JOIN master mas
		LEFT JOIN item_sugar_factor isf                        -- was JOIN: keep the order line even if no BOM/sugar path was found for it
		  ON isf.fg_item_id = ol.inventory_item_id
		 AND isf.fg_org_id  = ol.fulfill_org_id
		 AND isf.component_org_id = (
				CASE WHEN EXISTS (
						 SELECT 1 FROM item_sugar_factor isf2
						 WHERE isf2.fg_item_id      = ol.inventory_item_id
						 AND   isf2.fg_org_id       = ol.fulfill_org_id
						 AND   isf2.component_org_id = ol.fulfill_org_id
					 ) THEN ol.fulfill_org_id ELSE mas.master_organization_id END
			 )
		LEFT JOIN direct_item_sugar_ratio dsr
		  ON dsr.fg_item_id = ol.inventory_item_id
		 AND dsr.fg_org_id  = ol.fulfill_org_id
		 -- direct_item_sugar_ratio resolves to a single org already (via item_struct_org's fulfill-org/master fallback),
		 -- so it never has multiple component_org_id candidates to choose between here.
	)
	SELECT
		(ship_from)                                                   AS ship_from,
		order_number,
		TO_CHAR((date_shipped), 'MM/DD/YYYY')                         AS date_shipped,
		SUM(sum_of_total_sugar)                                       AS sum_of_total_sugar,
		(customer_name)                                               AS customer_name,
		(country)                                                     AS country
		--item_number
	FROM detail_data
	GROUP BY 
		ship_from,
		date_shipped,
		order_number,
		customer_name,
		country
		--item_number,
	--	shipped_qty_uom
	HAVING SUM(sum_of_total_sugar) > 0        -- drop shipments whose BOM genuinely contains no sugar/powdered sugar
	ORDER BY order_number