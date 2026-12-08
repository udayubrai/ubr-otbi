-- ============================================================
-- REPORT  : Shipments Sales Orders (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_ELEMENTS_VL, CST_COST_ORG_BOOKS, CST_COST_ORG_PARAMETERS, CST_COST_ORGS_V, CST_COST_PROFILES_B, CST_SCENARIOS, CST_STD_COST_DETAILS, CST_STD_COSTS, CST_VAL_STRUCTURES_VL, CST_VAL_UNIT_COMBINATIONS, CST_VAL_UNIT_DETAILS, CST_VAL_UNITS_VL, EGP_SYSTEM_ITEMS, FND_FLEX_VALUE_SETS, FND_FLEX_VALUES_VL, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCT_SITES_ALL, HZ_ORG_CONTACTS, HZ_PARTIES, HZ_PARTY_SITE_USES, HZ_PARTY_SITES, HZ_RELATIONSHIPS, INV_MATERIAL_TXNS, INV_ORG_PARAMETERS, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUSTOMER_TRX_LINES_ALL, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS
-- PARAMS  : :P_BU, :P_CUSTOMER, :P_DATE_TYP, :P_FROM_DATE, :P_ITEM, :P_MORG_ID, :P_SALESREG, :P_SOURCE, :P_TO_DATE, :P_TRX_CLASS, :P_TRX_TYPE, :PL0_CAT_SET_ID, :PL1_CAT_SET_ID, :PL2_CAT_SET_ID, :PL3_CAT_SET_ID, :PL4_CAT_SET_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 284.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
ReportName/DataModelName:MT Current Sales DM
DataSetName: SO_DM
Purpose: MT Current Sales Report
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              Description
** --   --------       -------           -------------------------------
** 1    18-Sep-22      Ramesh T         Initial Version 1.0
** 1.1 18-Dec-23      Rajasekhar K      INC0432887- Order type return then qty need to print
** 1.2 26-MAY-25     Rajsekhar Kora     RKORA Duplicate Data issue
**************************************************************************
*/
WITH salesrep
     AS (SELECT Listagg(sr.party_name, ', ')
                  within GROUP (ORDER BY relationship.start_date) SName,
                hpu.party_site_id,
                hpu.party_site_use_id
         FROM   hz_cust_account_roles customeraccountcontact,
                hz_relationships relationship,
                hz_org_contacts organizationcontact,
                hz_parties sr,
                hz_cust_acct_sites_all hcas,
                hz_party_sites hps,
                hz_party_site_uses hpu
         WHERE  customeraccountcontact.relationship_id =
                relationship.relationship_id (+)
                AND relationship.relationship_id =
                    organizationcontact.party_relationship_id (+)
                AND relationship.direction_code = 'P'
                AND relationship.end_date >= Trunc(SYSDATE)
                AND relationship.start_date <= Trunc(SYSDATE)
                AND customeraccountcontact.status = 'A'
                AND organizationcontact.job_title_code = 'MX SALES REP'
                AND sr.party_id = relationship.subject_id
                AND
        customeraccountcontact.cust_acct_site_id = hcas.cust_acct_site_id
                AND hcas.party_site_id = hps.party_site_id
                AND hps.party_site_id = hpu.party_site_id
                AND hpu.site_use_type = 'SHIP_TO'
         GROUP  BY hpu.party_site_id,
                   hpu.party_site_use_id),
     std_cost
     AS (SELECT csc.inventory_item_id,
                esi.item_number,
                com.inv_org_code         organization_code,
                iop.organization_id,
                csob.cost_book_id,
                csc.cost_org_id,
                csto.cost_org_code,
                csc.effective_start_date snapshot_date,
                csc.effective_end_date   eff_to_date,
                csc.scenario_id,
                cs.scenario_number,
                SUM(unit_cost)           unit_cost
         FROM   cst_std_costs csc,
                cst_std_cost_details csd,
                cst_cost_org_parameters corg,
                cst_cost_elements_vl cel,
                cst_val_units_vl val,
                cst_val_unit_details det,
                cst_val_structures_vl st,
                cst_val_unit_combinations com,
                cst_cost_org_books csob,
                cst_cost_orgs_v csto,
                egp_system_items esi,
                inv_org_parameters iop,
                cst_scenarios cs,
                cst_cost_profiles_b cp
         WHERE  1 = 1
                AND csc.std_cost_id = csd.std_cost_id
                AND csc.cost_org_id = corg.cost_org_id
                AND csc.cost_org_id = csto.cost_org_id
                AND csto.cost_org_id = csob.cost_org_id
                AND csto.cost_org_code = com.cost_org_code
                AND csd.cost_element_id = cel.cost_element_id
                AND csc.val_unit_id = val.val_unit_id
                AND csc.val_unit_id = det.val_unit_id
                AND det.val_unit_combination_id = com.val_unit_combination_id
                AND csc.val_structure_id = st.val_structure_id
                AND det.val_structure_id = st.val_structure_id
                AND csob.primary_book_flag = 'Y'
                AND csc.cost_book_id = csob.cost_book_id
                AND csob.cost_org_id = val.cost_org_id
                AND csob.cost_book_id = val.cost_book_id
                AND csc.inventory_item_id = esi.inventory_item_id
                AND corg.validation_organization_id = esi.organization_id
                AND com.inv_org_code = iop.organization_code
                AND csc.scenario_id = cs.scenario_id
                AND st.val_structure_type_code = 'ASSET'
                AND csc.cost_profile_id = cp.cost_profile_id
                AND csc.val_structure_id = cp.val_structure_id
                AND csc.status_code = 'PUBLISHED'
                AND cp.cost_method_code = 'STANDARD'
         GROUP  BY csc.inventory_item_id,
                   esi.item_number,
                   com.inv_org_code,
                   iop.organization_id,
                   csob.cost_book_id,
                   csc.cost_org_id,
                   csto.cost_org_code,
                   csc.effective_start_date,
                   csc.effective_end_date,
                   csc.scenario_id,
                   cs.scenario_number),
     sales_region
     AS (SELECT ffv.flex_value,
                ffv.description
         FROM   fnd_flex_values_vl ffv,
                fnd_flex_value_sets fvs
         WHERE  fvs.flex_value_set_name = 'MT_AR_Sales_Region'
                AND fvs.flex_value_set_id = ffv.flex_value_set_id)
SELECT hou.name
       BU_Name
       ,
       hca.account_number customer_number,
       hp.party_name customer_name,
       hps.party_site_number Site_Number,
       hps.party_site_name Site_Name,
       sreg.description region,
       Nvl(hop.attribute2, hpp.attribute2) Sales_division,
       rct.trx_number invoice_number,
       rct.trx_date invoice_date,
       rctt.name trx_type,
       rbsa.name invoice_source,
       rctl.line_number line_no,
       rctl.description line_description,
       msi.item_number item,
       msi.description item_description,
       ec_pl0.category_name item_category_pl0,
       ec_pl0.description item_category_pl0_desc,
       ec_pl1.category_name item_category_pl1,
       ec_pl1.description item_category_pl1_desc,
       ec_pl2.category_name item_category_pl2,
       ec_pl2.description item_category_pl2_desc,
       ec_pl3.category_name item_category_pl3,
       ec_pl3.description item_category_pl3_desc,
       ec_pl4.category_name item_category_pl4,
       ec_pl4.description item_category_pl4_desc,
	   /*RKORA Added- INC0432887 */	   
      --  rctl.quantity_ordered,
	   CASE 
	     WHEN dha.order_type_code='Return' THEN
		 dfl.ordered_qty
       ELSE rctl.quantity_ordered  
	   ---NVL(rctl.quantity_ordered,rctl.quantity_invoiced)
	   END quantity_ordered,
        /* RKORA Ended -INC0432887 */
       rctl.unit_selling_price price,
       rctl.extended_amount amount,
       Nvl(rct.exchange_rate, 1) * rctl.unit_selling_price Accounted_Price,
       Nvl(rctl.extended_acctd_amount, rctl.extended_amount) Accounted_Amount,
       Nvl(rctlgda.acctd_amount, rctlgda.amount) Inv_Acctd_Amt,
       rctlgda.amount Invoice_Amount,
       tax.extended_amount Inv_Tax_Amt,
       rct.invoice_currency_code invoicecurrency,
       cst.unit_cost std_cost,
       Decode(rctt.name, 'MT Credit Memo', (
       Nvl(rctl.quantity_ordered, 0) * Nvl(cst.unit_cost, 0) *- 1 ),
                         Nvl(rctl.quantity_ordered, 0) * Nvl(cst.unit_cost, 0)) cogs,
       Nvl(rctl.extended_acctd_amount, rctl.extended_amount) -
       ( Nvl(rctl.quantity_ordered, 0) * Nvl(cst.unit_cost, 0) ) Std_Margin_Amt,
       Round(( ( Nvl(rctl.extended_acctd_amount, rctl.extended_amount) -
                         Nvl(rctl.quantity_ordered, 0) * Nvl(cst.unit_cost, 0) )
               /
Nullif(Nvl(rctl.extended_acctd_amount, rctl.extended_amount), 0) ) * 100, 2) Std_Margin_Percent,
fub.default_currency_code BU_Default_Currency,
rctlgda.gl_date                      gl_date,
flv_itt.meaning item_type,
dha.customer_po_number,
-- dha.order_number,
dla.line_number,
rctl.attribute1 lmf_pce_code,
-- 
dleb.attribute_char4 lmfproject_code,
NULL salesrep_number,
sr.sname salesperson_name,
flv_cmr.meaning Credit_Memo_Reason,
rct.global_attribute1  UUID,
hcas_ship.attribute10 Price_Schedule_ID,
CASE
  WHEN rctl.interface_line_context = 'AR INVOICE' THEN
  rctl.interface_line_attribute1
  ELSE NULL
END
       Legacy_Invoice_Number,
CASE
  WHEN rctt.TYPE = 'CM' THEN rct.attribute1
  ELSE NULL
END
       Invoice_Ref_Num,
gp.period_name,
wdd.pick_slip_number,
hca_ship.account_number Shipto_Customer_Number,
rctt.TYPE trx_class,
iop.organization_code,
cst.cost_org_code,
dfl.inventory_organization_id,
dfl.fulfill_line_id,
dfl.ship_to_party_site_id,
dha.order_number,					--Added by Ramesh T As Per the INC0405651
ddr.doc_id reference_order_number,  --Added by Ramesh T As Per the INC0405651
dha.order_type_code,				--Added by Ramesh T As Per the INC0405651
dfl.return_reason_code 				--Added by Ramesh T As Per the INC0405651
FROM   ra_cust_trx_line_gl_dist_all rctlgda,
       ra_customer_trx_lines_all rctl,
	   /* RKORA 26MAY2025 */
     --  ra_customer_trx_lines_all tax,
	   ( SELECT distinct  link_to_cust_trx_line_id,extended_amount,
			   customer_trx_id,
			   line_type
	    FROM ra_customer_trx_lines_all tx
		WHERE tx.LINE_TYPE ='TAX'
		) tax,
		/* Ended RKORA 26MAY2025 */
       ra_customer_trx_all rct,
       ra_cust_trx_types_all rctt,
       hz_cust_accounts hca,
       hz_cust_accounts hca_ship,
       hz_cust_acct_sites_all hcas,
       hz_cust_acct_sites_all hcas_ship,
       hz_cust_site_uses_all hcu,
       hz_parties hp,
       hz_party_sites hps,
       hz_party_sites hps_ship,
       hz_party_site_uses hpu_ship,
       hz_organization_profiles hop,
       hz_person_profiles hpp,
       hr_all_organization_units_vl hou,
       ra_batch_sources_all rbsa,
       doo_fulfill_lines_all dfl,
       doo_lines_all dla,
	   doo_document_references ddr,       --Added for Reference_Order_Number As per INC0405651
       doo_headers_all dha,
       doo_fulfill_lines_eff_b dleb,
       egp_system_items msi,
       inv_org_parameters iop,
       egp_item_categories eic_PL0,
       egp_categories_vl ec_PL0,
       egp_item_categories eic_PL1,
       egp_categories_vl ec_PL1,
       egp_item_categories eic_PL2,
       egp_categories_vl ec_PL2,
       egp_item_categories eic_PL3,
       egp_categories_vl ec_PL3,
       egp_item_categories eic_PL4,
       egp_categories_vl ec_PL4,
       fun_all_business_units_v fub,
       fnd_lookup_values_vl flv_itt,
       fnd_lookup_values_vl flv_ccl,
       fnd_lookup_values_vl flv_cmr,
       gl_periods gp,
       gl_ledgers gl,
       salesrep sr,
       std_cost cst,
       sales_region sreg,
       (SELECT wda.delivery_id,
               wdd.sales_order_number,
               wdd.source_shipment_id,
               Listagg(mmt.pick_slip_number, ',')
                 within GROUP( ORDER BY mmt.pick_slip_number) pick_slip_number
        FROM   wsh_delivery_details wdd,
               wsh_delivery_assignments wda,
               inv_material_txns mmt
        WHERE  1 = 1
               AND wdd.delivery_detail_id = wda.delivery_detail_id
               AND wdd.move_order_line_id = mmt.move_order_line_id
               AND mmt.transaction_quantity < 0
               AND mmt.transaction_type_id = 52
        GROUP  BY wda.delivery_id,
                  wdd.sales_order_number,
                  wdd.source_shipment_id) wdd
WHERE  1 = 1
       AND rctlgda.account_class = 'REC'
       AND rctlgda.customer_trx_id = rct.customer_trx_id
       AND rctl.customer_trx_id = rct.customer_trx_id
       AND rct.complete_flag = 'Y'
       AND rctlgda.latest_rec_flag = 'Y'
       AND rctl.line_type <> 'TAX'
       AND rct.org_id = hou.organization_id
       AND rctl.customer_trx_line_id = tax.link_to_cust_trx_line_id(+)
       AND rct.cust_trx_type_seq_id = rctt.cust_trx_type_seq_id
       AND rct.bill_to_customer_id = hca.cust_account_id
       AND hca.party_id = hp.party_id
       AND hcas.cust_account_id = hca.cust_account_id
       AND hcas.party_site_id = hps.party_site_id
       AND hps.party_id = hp.party_id
       AND hcu.site_use_id = rct.bill_to_site_use_id
       AND hcu.cust_acct_site_id = hcas.cust_acct_site_id
       AND rct.batch_source_seq_id = rbsa.batch_source_seq_id
       AND rctl.interface_line_attribute5 = dfl.fulfill_line_id (+)
       AND dfl.line_id = dla.line_id (+)
	   AND dla.header_id = ddr.header_id (+)
       AND dla.line_id = ddr.line_id (+)
       AND ddr.doc_ref_type(+) = 'ORIGINAL_SALES_ORDER'
       AND dla.header_id = dha.header_id (+)
       AND dfl.fulfill_line_id = dleb.fulfill_line_id (+)
       AND dleb.context_code (+) = 'Price and Discount'
       AND dfl.ship_to_party_site_id = hcas_ship.party_site_id(+)
       AND hcas_ship.cust_account_id = hca_ship.cust_account_id(+)
       AND rct.ship_to_party_site_use_id = hpu_ship.party_site_use_id(+)
       AND Nvl(hpu_ship.party_site_id, dfl.ship_to_party_site_id) =
           hps_ship.party_site_id (+)
       AND hps_ship.party_site_id = sr.party_site_id(+)
       AND Nvl(dfl.fulfillment_split_ref_id, dfl.fulfill_line_id) =
           wdd.source_shipment_id(+)
       AND wdd.sales_order_number(+) = dha.order_number
       --AND rctl.interface_line_attribute7 = wdd.delivery_id(+)         --Commented on 17APR25 to fix the Invalid Number Issue
       AND fub.primary_ledger_id = gl.ledger_id
       AND gp.adjustment_period_flag = 'N'
       AND gl.period_set_name = gp.period_set_name
       AND rctlgda.gl_date BETWEEN gp.start_date AND gp.end_date
       AND rctl.inventory_item_id = msi.inventory_item_id(+)
       AND Decode(rctl.interface_line_context, 'DOO',
           Nvl(dfl.fulfill_org_id, :p_morg_id),
                                               :p_morg_id) =
           msi.organization_id(+)
       AND Decode(rctl.interface_line_context, 'DOO',
           Nvl(dfl.fulfill_org_id, :p_morg_id),
                                               :p_morg_id) =
           iop.organization_id(+)
       AND msi.inventory_item_id = eic_PL0.inventory_item_id (+)
       AND msi.organization_id = eic_PL0.organization_id (+)
       AND :pl0_cat_set_id = eic_PL0.category_set_id (+)
       AND eic_PL0.category_id = ec_PL0.category_id (+)
       AND msi.inventory_item_id = eic_PL1.inventory_item_id (+)
       AND msi.organization_id = eic_PL1.organization_id (+)
       AND :pl1_cat_set_id = eic_PL1.category_set_id (+)
       AND eic_PL1.category_id = ec_PL1.category_id (+)
       AND msi.inventory_item_id = eic_PL2.inventory_item_id (+)
       AND msi.organization_id = eic_PL2.organization_id (+)
       AND :pl2_cat_set_id = eic_PL2.category_set_id (+)
       AND eic_PL2.category_id = ec_PL2.category_id (+)
       AND msi.inventory_item_id = eic_PL3.inventory_item_id (+)
       AND msi.organization_id = eic_PL3.organization_id (+)
       AND :pl3_cat_set_id = eic_PL3.category_set_id (+)
       AND eic_PL3.category_id = ec_PL3.category_id (+)
       AND msi.inventory_item_id = eic_PL4.inventory_item_id (+)
       AND msi.organization_id = eic_PL4.organization_id (+)
       AND :pl4_cat_set_id = eic_PL4.category_set_id (+)
       AND eic_PL4.category_id = ec_PL4.category_id (+)
       AND fub.bu_id = rctlgda.org_id
       AND msi.item_type = flv_itt.lookup_code (+)
       AND flv_itt.lookup_type (+) = 'EGP_ITEM_TYPE'
       AND hca.customer_class_code = flv_ccl.lookup_code (+)
       AND flv_ccl.lookup_type (+) = 'CUSTOMER CLASS'
       AND rctl.reason_code = flv_cmr.lookup_code (+)
       AND flv_cmr.lookup_type (+) = 'CREDIT_MEMO_REASON'
       AND msi.inventory_item_id = cst.inventory_item_id (+)
       AND msi.organization_id = cst.organization_id (+)
       AND Trunc(rctlgda.gl_date) BETWEEN
           Nvl(cst.snapshot_date, Trunc(rctlgda.gl_date))
           AND
               Nvl(cst.eff_to_date,
               Trunc(rctlgda.gl_date) + 1)
       AND hp.party_id = hop.party_id(+)
       AND SYSDATE BETWEEN Nvl(hop.effective_start_date, SYSDATE) AND
                           Nvl(hop.effective_end_date,
                               SYSDATE + 1)
       AND hp.party_id = hpp.party_id(+)
       AND SYSDATE BETWEEN Nvl(hpp.effective_start_date, SYSDATE) AND
                           Nvl(hpp.effective_end_date,
                               SYSDATE + 1)
       AND Nvl(hop.attribute3, hpp.attribute3) = sreg.flex_value(+)
       AND rctlgda.org_id IN ( :p_bu )
       AND ( rbsa.name IN ( :p_source )
              OR Coalesce(:p_source, NULL) IS NULL )
       AND ( rctt.TYPE IN ( :p_trx_class )
              OR Coalesce(:p_trx_class, NULL) IS NULL )
       AND ( rctt.name IN ( :p_trx_type )
              OR Coalesce(:p_trx_type, NULL) IS NULL )
       AND ( rct.bill_to_customer_id IN ( :p_customer )
              OR Coalesce(:p_customer, NULL) IS NULL )
       AND ( msi.item_number LIKE :p_item
                                  ||'%'
              OR Coalesce(:p_item, NULL) IS NULL )
       AND ( Nvl(hop.attribute3, hpp.attribute3) IN ( :p_salesreg )
              OR Coalesce(:p_salesreg, NULL) IS NULL )
       AND ( ( :p_date_typ = 'GL'
               AND rctlgda.gl_date BETWEEN :p_from_date AND :p_to_date )
              OR ( :p_date_typ = 'AR'
                   AND rct.trx_date BETWEEN :p_from_date AND :p_to_date ) )
ORDER  BY hca.account_number,
          rct.trx_number,
          rctl.line_number