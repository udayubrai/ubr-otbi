-- ============================================================
-- REPORT  : Costing Shipments (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, CST_COST_BOOKS_B, CST_SCENARIOS, CST_STD_COSTS, CST_VAL_UNIT_COMBINATIONS, CST_VAL_UNITS_B, EGP_CATEGORIES_TL, EGP_CATEGORY_SETS_TL, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, FND_FLEX_VALUES_VL, FND_ID_FLEX_SEGMENTS, FND_LOOKUP_VALUES, GL_CODE_COMBINATIONS, HR_LOCATIONS_ALL, INV_ORG_PARAMETERS, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIERS_V, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : :P_ACCT_NUMBER, :P_CATEGORY, :P_FISCAL_MONTH, :P_FISCAL_YEAR, :P_ITEM_NUMBER, :P_PO_NUMBER, :P_SUPPLIER_NAME, :P_WAREHOUSE_CODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1196.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : costing, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===================================================================================================*
|                   	  Total Purchase spend Report                	                     |
|--------------------------------------------------------------------------------------------------- |
|                           		MODIFICATION LOG                                         		 |
|--------------------------------------------------------------------------------------------------- |
|   Date         		|   Author          |   Description                    						 |
|--------------------- |------------------ |-------------------------------------------------------- |
|  01 Jun 2026    		| Samuel V         | Creation of the report as per the   spec document	 |   |
|  17 Jul 2026    		| Satyanarayana    | Modified and fixed the query based on functional feedback |
|  20 Jul 2026    		| Vidyasagar       | Modified and fixed the query based on functional feedback |
|  27 Jul 2026    		| Satyanarayana    | Fixed Item cost, order by issue,line with no recepit|
|  07 Aug 2026    		| Satyanarayana           | changes as per functional feedback |
|  11 Aug 2026    		| Satyanarayana           | changes as per functional feedback |
*===================================================================================================*
*/
WITH item_cost AS
     (
            SELECT
                   esi.inventory_item_id
                 , cvuc.inv_org_code
                 , round(csc.total_cost, 5) AS total_cost
            FROM   cst_cost_books_b ccbb
                 , cst_val_unit_combinations cvuc
                 , cst_val_units_b cvub
                 , cst_std_costs csc
                 , egp_system_items_b esi
                 , cst_scenarios cs
            WHERE  cvub.cost_book_id = ccbb.cost_book_id
            AND    csc.val_unit_id = cvub.val_unit_id
            AND    csc.cost_book_id = ccbb.cost_book_id
            AND    esi.inventory_item_id = csc.inventory_item_id
            AND    esi.organization_id = csc.inventory_org_id
            AND    csc.scenario_id = cs.scenario_id
            AND    cs.state_code = 'PUBLISH'
            AND    ccbb.cost_book_code = 'KCO Primary Cost Book'
            AND    cvub.val_unit_code = 'KCO_CST_ORG_'
                   ||cvuc.inv_org_code
                   ||'_INV'
            AND    csc.status_code = 'PUBLISHED'
            AND    csc.effective_start_date <= sysdate
            AND    nvl(csc.effective_end_date, sysdate + 1) > sysdate )
   , account AS
     (
            SELECT
                   gcc.code_combination_id
                 , gcc.segment3 AS natural_account_code
                 , ffv.description AS natural_account_description
            FROM   gl_code_combinations gcc
            JOIN   fnd_id_flex_segments fifs
            ON     fifs.id_flex_code = 'GL#'
            AND    fifs.application_id = 101
            AND    fifs.id_flex_num = gcc.chart_of_accounts_id
            AND    fifs.segment_num = 3
            JOIN   fnd_flex_values_vl ffv
            ON     ffv.flex_value_set_id = fifs.flex_value_set_id
            AND    ffv.flex_value = gcc.segment3 )
   , invoice AS
     (
              SELECT
                       LISTAGG(DISTINCT aia.invoice_num, ', ') WITHIN GROUP( ORDER BY aia.invoice_num ) AS invoice_num
                     , aida.po_distribution_id
                     , LISTAGG(DISTINCT aida.accounting_date, ', ') WITHIN GROUP( ORDER BY aida.accounting_date ) accounting_date
                     , LISTAGG(DISTINCT to_char(aida.accounting_date, 'MON', 'NLS_DATE_LANGUAGE = ENGLISH'), ', ') WITHIN GROUP( ORDER BY aida.accounting_date ) gl_post_date_month
                     , LISTAGG(DISTINCT to_char(aida.accounting_date, 'MM', 'NLS_DATE_LANGUAGE = ENGLISH'), ', ') WITHIN GROUP( ORDER BY aida.accounting_date ) gl_post_date_month_index
                     , LISTAGG(DISTINCT to_char(aida.accounting_date, 'Q', 'NLS_DATE_LANGUAGE = ENGLISH'), ', ') WITHIN GROUP( ORDER BY aida.accounting_date ) gl_post_date_quarter
                     , LISTAGG(DISTINCT to_char(aida.accounting_date, 'YYYY', 'NLS_DATE_LANGUAGE = ENGLISH'), ', ') WITHIN GROUP( ORDER BY aida.accounting_date ) gl_post_date_year
                     ,
                       -- aida.unit_price                               inv_usp,
                       LISTAGG(DISTINCT aida.unit_price, ', ') WITHIN GROUP( ORDER BY aia.invoice_num ) inv_usp
                     , SUM(aida.quantity_invoiced) quantity_invoiced
                     , SUM(aida.quantity_invoiced * aida.unit_price) invoiced_amount
              FROM     ap_invoices_all aia
                     , ap_invoice_lines_all aila
                     , ap_invoice_distributions_all aida
              WHERE    1 = 1
              AND      aila.invoice_id = aia.invoice_id
              AND      aida.invoice_id = aila.invoice_id
              AND      aida.invoice_line_number = aila.line_number
              AND      aia.cancelled_date IS NULL
              AND      aia.approval_status = 'APPROVED'
              GROUP BY aida.po_distribution_id--,
              --        aida.accounting_date,
              --        aida.unit_price
     )
   , account_lookup AS
     (
              SELECT
                       flv.description AS segment3_value
                     , LISTAGG(flv.lookup_code, ', ') WITHIN GROUP( ORDER BY flv.lookup_code ) AS natural_account_code
                     , flv.description AS natural_account_description
              FROM     fnd_lookup_values flv
              WHERE    flv.lookup_type = 'JDE_ACCT_SUBACCT_ERP_ACCT_MAP'
              AND      flv.language = userenv('LANG')
              AND      flv.enabled_flag = 'Y'
              AND      trunc(sysdate) BETWEEN nvl(flv.start_date_active, trunc(sysdate)) AND nvl(flv.end_date_active, trunc(sysdate))
              GROUP BY flv.description )
   , rct AS
     (
              SELECT
                       rt.po_distribution_id
                     , rt.po_line_location_id
                     , rt.po_line_id
                     , rt.po_header_id
                     , SUM(
                         CASE
                         WHEN
                           rt.transaction_type = 'RETURN TO VENDOR'
                         THEN
                           - 1 * rt.quantity
                         ELSE
                           rt.quantity
                         END ) AS received_quantity
              FROM     rcv_shipment_lines rsl
                     , rcv_shipment_headers rsh
                     , rcv_transactions rt
              WHERE    1 = 1
              AND      rsh.shipment_header_id = rsl.shipment_header_id
              AND      rt.shipment_line_id = rsl.shipment_line_id
              AND      rt.transaction_type IN ( 'RECEIVE'
                                              , 'RETURN TO VENDOR' )
              GROUP BY rt.po_distribution_id
                     , rt.po_line_location_id
                     , rt.po_line_id
                     , rt.po_header_id
              having   SUM(
                         CASE
                         WHEN
                           rt.transaction_type = 'RETURN TO VENDOR'
                         THEN
                           - 1 * rt.quantity
                         ELSE
                           rt.quantity
                         END )<>0 )
-----Main Select---------------------
SELECT
         -- ===== Attributes =====
         pha.po_header_id
       , pla.po_line_id
       , plla.line_location_id
       , acct.natural_account_code
       , acct.natural_account_description
       , acctlp.natural_account_code AS jde_account
       , iop.organization_code AS ship_to_location_code
       , hla.location_name AS ship_to_location_name
       , ect.category_name AS po_line_category
       , inv.accounting_date gl_post_date
       , gl_post_date_month
       , gl_post_date_month_index
       , gl_post_date_quarter
       , gl_post_date_year
       , esiv.item_number AS item_number
       , esiv.description AS item_description
       , pha.segment1 AS po_number
       , pla.line_num AS po_line_number
       , plla.shipment_num AS po_schedule
       , pla.uom_code AS po_line_uom
       , psv.vendor_name AS po_supplier_name
       , psv.segment1 AS supplier_number
       , gcc.segment3 AS account_description
       , nvl(inv.inv_usp ,pla.unit_price) item_actual_cost
       , ic.total_cost AS total_item_cost
       , inv.invoice_num
       ,
         -- ===== Aggregations =====
         case
         when
           SUM(plla.quantity_billed * pla.unit_price) = 0
         then
           null
         else
           SUM(plla.quantity_billed * pla.unit_price)
         end AS po_inv_amount
       ,
         case
         when
           SUM(plla.quantity_billed) = 0
         then
           null
         else
           SUM(plla.quantity_billed )
         end AS po_inv_quantity
       , SUM(plla.quantity_received) AS po_rcvd_quantity
       , SUM(plla.quantity_received * pla.unit_price) AS po_rcvd_amount
       , SUM(ic.total_cost * plla.quantity_received) AS total_spend_standard_cost
       , SUM(plla.quantity_received *(nvl(pla.unit_price, 0) - nvl(ic.total_cost, 0))) purchase_price_variance
       , SUM((plla.quantity_billed * pla.unit_price) -(plla.quantity_received * pla.unit_price)) invoice_price_variance
       , ( SUM(plla.quantity_received *(nvl(pla.unit_price, 0) - nvl(ic.total_cost, 0))) + SUM((plla.quantity_billed * pla.unit_price) -(plla.quantity_received * pla.unit_price )) ) variance_price
FROM     po_headers_all pha
       , po_lines_all pla
       , po_line_locations_all plla
       , egp_system_items_vl esiv
       , poz_suppliers_v psv
       , po_distributions_all pda
       , gl_code_combinations gcc
       , hr_locations_all hla
       , egp_item_categories eic
       , egp_category_sets_tl ecst
       , egp_categories_tl ect
       , rct rt
       , account acct
       , invoice inv
       , inv_org_parameters iop
       , account_lookup acctlp
       , item_cost ic
WHERE    1 = 1
AND      pla.po_header_id = pha.po_header_id
AND      pla.po_line_id = plla.po_line_id
AND      esiv.inventory_item_id = pla.item_id
AND      esiv.organization_id = plla.ship_to_organization_id
AND      esiv.item_type = 'ING'
AND      esiv.item_class_code = 'Ingredient'
AND      psv.vendor_id = pha.vendor_id
AND      pda.line_location_id = plla.line_location_id
AND      gcc.code_combination_id = pda.code_combination_id
AND      hla.ship_to_location_id = plla.ship_to_location_id
AND      eic.inventory_item_id = esiv.inventory_item_id
AND      eic.organization_id = esiv.organization_id
AND      ecst.category_set_id = eic.category_set_id
AND      ecst.language = userenv('LANG')
AND      ect.category_id = eic.category_id
AND      ect.language = userenv('LANG')
AND      ecst.category_set_name = 'Enterprise Product Catalog'
AND      rt.po_header_id = pla.po_header_id
AND      rt.po_line_id = pla.po_line_id
AND      rt.po_line_location_id = plla.line_location_id
AND      rt.po_distribution_id = pda.po_distribution_id
AND      acct.code_combination_id (+) = gcc.code_combination_id
AND      inv.po_distribution_id (+) = pda.po_distribution_id
AND      iop.organization_id = esiv.organization_id
AND      iop.organization_id = plla.ship_to_organization_id
         --account_lookup keyed by value
AND      acctlp.segment3_value (+) = gcc.segment3
         --item_cost outer-joined (some items may have no cost row)
AND      ic.inventory_item_id (+) = esiv.inventory_item_id
AND      ic.inv_org_code (+) = esiv.organization_code
AND      (
           coalesce(:p_fiscal_year, NULL) IS NULL
           OR to_char(accounting_date, 'YYYY') IN ( :p_fiscal_year ) )
AND      (
           coalesce(:p_fiscal_month, NULL) IS NULL
           OR to_char(accounting_date, 'Mon', 'NLS_DATE_LANGUAGE = ENGLISH') IN ( :p_fiscal_month ) )
         --AND to_char(accounting_date,'Mon','NLS_DATE_LANGUAGE = ENGLISH') = 'Jun'
         --AND to_number(to_char(accounting_date,'YYYY')) = '2026'
AND      (
           coalesce(NULL, :p_supplier_name) IS NULL
           OR psv.vendor_name IN ( :p_supplier_name ) )
AND      (
           coalesce(NULL, :p_warehouse_code) IS NULL
           OR iop.organization_code IN ( :p_warehouse_code ) )
AND      (
           coalesce(NULL, :p_item_number) IS NULL
           OR esiv.item_number IN ( :p_item_number ) )
AND      (
           coalesce(NULL, :p_acct_number) IS NULL
           OR acct.natural_account_code IN ( :p_acct_number ) )
AND      (
           coalesce(NULL, :p_po_number) IS NULL
           OR pha.segment1 IN ( :p_po_number ) )
AND      (
           coalesce(NULL, :p_category) IS NULL
           OR ect.category_name IN ( :p_category ) )
GROUP BY pha.po_header_id
       , pla.po_line_id
       , plla.line_location_id
       , acct.natural_account_code
       , acct.natural_account_description
       , acctlp.natural_account_code
       , iop.organization_code
       , hla.location_name
       , ect.category_name
       , inv.accounting_date
       , gl_post_date_month
       , gl_post_date_month_index
       , gl_post_date_quarter
       , gl_post_date_year
       , esiv.item_number
       , esiv.description
       , pha.segment1
       , pla.line_num
       , plla.shipment_num
       , pla.uom_code
       , psv.vendor_name
       , psv.segment1
       , gcc.segment3
       , nvl(inv.inv_usp,pla.unit_price)
       , ic.total_cost
       , inv.invoice_num
ORDER BY pha.segment1
       , pla.line_num
       , plla.shipment_num ASC