-- ============================================================
-- REPORT  : Invoices Suppliers (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, CST_COST_BOOKS_B, CST_SCENARIOS, CST_STD_COSTS, CST_VAL_UNIT_COMBINATIONS, CST_VAL_UNITS_B, EGP_CATEGORIES_TL, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, FND_FLEX_VALUES_VL, FND_ID_FLEX_SEGMENTS, FND_LOOKUP_VALUES, GL_CODE_COMBINATIONS, HR_LOCATIONS_ALL, INV_CHARGE, INV_DIST, INV_ITEM, INV_ORG_PARAMETERS, INV_QTY, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIERS_V, RCV_TRANSACTIONS
-- PARAMS  : :P_ACCT_NUMBER, :P_CATEGORY, :P_DESTINATION_TYPE, :P_FISCAL_MONTH, :P_FISCAL_YEAR, :P_ITEM_NUMBER, :P_PO_NUMBER, :P_SUPPLIER_NAME, :P_WAREHOUSE_CODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1222.sql (last saved 2026-11-25)
-- FAMILY  : F366 (master)
-- TAGS    : invoices, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===================================================================================================*
|                         Total Purchase spend Report                                                |
|--------------------------------------------------------------------------------------------------- |
|                               MODIFICATION LOG                                                     |
|--------------------------------------------------------------------------------------------------- |
|   Date             |   Author          |   Description                                            |
|--------------------|-------------------|--------------------------------------------------------- |
|  01 Jun 2026       | Samuel V          | Creation of the report as per the spec document          |
|  17 Jul 2026       | Satyanarayana     | Modified and fixed the query based on functional feedback|
|  20 Jul 2026       | Vidyasagar        | Modified and fixed the query based on functional feedback|
|  27 Jul 2026       | Satyanarayana     | Fixed Item cost, order by issue,line with no recepit     |
|  07 Aug 2026       | Satyanarayana     | changes as per functional feedback                       |
|  11 Aug 2026       | Satyanarayana     | changes as per functional feedback                       |
|  08 Oct 2026       |                   | Rework per spec review:                                  |
|                    |                   |  - one row per PO distribution (split by charge account) |
|                    |                   |  - received qty from receipts incl. returns+corrections  |
|                    |                   |  - invoiced amount from validated AP invoice dists       |
|                    |                   |  - actual cost = invoice price, else PO price (numeric)  |
|                    |                   |  - category from PO line; no ingredient-only restriction |
|                    |                   |  - GL date fields returned as DATE / NUMBER              |
|  09 Oct 2026       |                   | Freight and tariff charges allocated by invoiced qty; |
|                    |                   |  Total Invoiced Amount and Item Total Actual Cost now    |
|                    |                   |  include them; added Destination Type, PO/Invoice Line   |
|                    |                   |  Price, Total Spend @ Total Actual Cost                  |
|  13 Oct 2026       |                   | Columns renamed and ordered per spec; ID columns removed |
|  19 Oct 2026       |                   | lookup_type  = 'CUST_FREIGHT_TARIFF_ACCOUNT'				|
*===================================================================================================*
*/
WITH item_cost AS
     (
            SELECT
                   esi.inventory_item_id
                 , cvuc.inv_org_code
                 , ROUND(csc.total_cost, 5)  AS total_cost
            FROM   cst_cost_books_b          ccbb
                 , cst_val_unit_combinations cvuc
                 , cst_val_units_b           cvub
                 , cst_std_costs             csc
                 , egp_system_items_b        esi
                 , cst_scenarios             cs
            WHERE  cvub.cost_book_id     = ccbb.cost_book_id
            AND    csc.val_unit_id       = cvub.val_unit_id
            AND    csc.cost_book_id      = ccbb.cost_book_id
            AND    esi.inventory_item_id = csc.inventory_item_id
            AND    esi.organization_id   = csc.inventory_org_id
            AND    csc.scenario_id       = cs.scenario_id
            AND    cs.state_code         = 'PUBLISH'
            AND    ccbb.cost_book_code   = 'KCO Primary Cost Book'
            AND    cvub.val_unit_code    = 'KCO_CST_ORG_'
                   ||cvuc.inv_org_code
                   ||'_INV'
            AND    csc.status_code                          = 'PUBLISHED'
            AND    csc.effective_start_date                 <= SYSDATE
            AND    NVL(csc.effective_end_date, SYSDATE + 1) > SYSDATE )
   , account AS
     (
            SELECT
                   gcc.code_combination_id
                 , gcc.segment3         AS natural_account_code
                 , ffv.description      AS natural_account_description
            FROM   gl_code_combinations gcc
            JOIN   fnd_id_flex_segments fifs
            ON     fifs.id_flex_code   = 'GL#'
            AND    fifs.application_id = 101
            AND    fifs.id_flex_num    = gcc.chart_of_accounts_id
            AND    fifs.segment_num    = 3
            JOIN   fnd_flex_values_vl ffv
            ON     ffv.flex_value_set_id = fifs.flex_value_set_id
            AND    ffv.flex_value        = gcc.segment3 )
   , account_lookup AS
     (
       -- Fusion account in DESCRIPTION, JDE account(s) in LOOKUP_CODE (comma separated if many)
       SELECT
                flv.description                                                        AS segment3_value
              , LISTAGG(flv.lookup_code, ', ') WITHIN GROUP (ORDER BY flv.lookup_code) AS jde_account
       FROM     fnd_lookup_values                                                      flv
       WHERE    flv.lookup_type  = 'JDE_ACCT_SUBACCT_ERP_ACCT_MAP'
       AND      flv.language     = USERENV('LANG')
       AND      flv.enabled_flag = 'Y'
       AND      TRUNC(SYSDATE) BETWEEN NVL(flv.start_date_active, TRUNC(SYSDATE)) AND NVL(flv.end_date_active, TRUNC(SYSDATE))
       GROUP BY flv.description )
   , rct AS
     (
       -- Net received per PO distribution: receipts - returns, +/- corrections to either.
       -- source_doc_quantity is in the PO UOM (rt.quantity is in the receiving UOM).
       SELECT
                 rt.po_distribution_id
               , SUM(
                   CASE
                   WHEN
                     rt.transaction_type = 'RECEIVE'
                   THEN
                     rt.source_doc_quantity
                   WHEN
                     rt.transaction_type = 'RETURN TO VENDOR'
                   THEN
                     -rt.source_doc_quantity
                   WHEN
                     rt.transaction_type      = 'CORRECT'
                     AND prt.transaction_type = 'RECEIVE'
                   THEN
                     rt.source_doc_quantity
                   WHEN
                     rt.transaction_type      = 'CORRECT'
                     AND prt.transaction_type = 'RETURN TO VENDOR'
                   THEN
                     -rt.source_doc_quantity
                   ELSE
                     0
                   END ) AS received_quantity
               , SUM(
                   CASE
                   WHEN
                     rt.transaction_type = 'RECEIVE'
                   THEN
                     rt.amount
                   WHEN
                     rt.transaction_type = 'RETURN TO VENDOR'
                   THEN
                     -rt.amount
                   WHEN
                     rt.transaction_type      = 'CORRECT'
                     AND prt.transaction_type = 'RECEIVE'
                   THEN
                     rt.amount
                   WHEN
                     rt.transaction_type      = 'CORRECT'
                     AND prt.transaction_type = 'RETURN TO VENDOR'
                   THEN
                     -rt.amount
                   ELSE
                     0
                   END )          AS received_amount_basis -- used only for amount-based (service) schedules
       FROM      rcv_transactions rt
       LEFT JOIN rcv_transactions prt
       ON        prt.transaction_id = rt.parent_transaction_id
       WHERE     rt.transaction_type IN ('RECEIVE'
                                       , 'RETURN TO VENDOR'
                                       , 'CORRECT')
       AND       rt.po_distribution_id IS NOT NULL
       GROUP BY  rt.po_distribution_id
       HAVING    SUM(
                   CASE
                   WHEN
                     rt.transaction_type = 'RECEIVE'
                   THEN
                     NVL(rt.source_doc_quantity, rt.amount)
                   WHEN
                     rt.transaction_type = 'RETURN TO VENDOR'
                   THEN
                     -NVL(rt.source_doc_quantity, rt.amount)
                   WHEN
                     rt.transaction_type      = 'CORRECT'
                     AND prt.transaction_type = 'RECEIVE'
                   THEN
                     NVL(rt.source_doc_quantity, rt.amount)
                   WHEN
                     rt.transaction_type      = 'CORRECT'
                     AND prt.transaction_type = 'RETURN TO VENDOR'
                   THEN
                     -NVL(rt.source_doc_quantity, rt.amount)
                   ELSE
                     0
                   END ) <> 0 )
   , charge_accounts AS
     (
       -- Natural account (segment3) values used in AP for freight and tariffs.
       -- Add a row per extra account if more are used later.
     /*   SELECT
              'FREIGHT' AS charge_type
            , '53310'   AS natural_account
       FROM   dual -- e.g. 10-1905-53310-105-...
       
       UNION ALL
       
       SELECT
              'TARIFF' AS charge_type
            , '52927'  AS natural_account
       FROM   dual -- e.g. 10-1905-52927-105-...  */
	   SELECT
       UPPER(TRIM(flv.lookup_code)) AS charge_type
     , TRIM(flv.meaning)            AS natural_account
			FROM   fnd_lookup_values            flv
				WHERE  1                =1
				AND    flv.lookup_type  = 'CUST_FREIGHT_TARIFF_ACCOUNT'
				AND    flv.language     = USERENV('LANG')
				AND    flv.enabled_flag = 'Y'
AND TRUNC(SYSDATE) BETWEEN NVL(flv.start_date_active, TRUNC(SYSDATE))
                          AND NVL(flv.end_date_active, TRUNC(SYSDATE))
	   )
   , inv_dist AS
     (
       -- Every validated, non-reversed distribution on a non-cancelled invoice
       SELECT
              aia.invoice_id
            , aia.invoice_num
            , aila.line_type_lookup_code AS line_type
            , aida.line_type_lookup_code AS dist_type
            , aida.po_distribution_id
            , aida.quantity_invoiced
            , aida.amount
            , aida.accounting_date
            , dgcc.segment3   AS dist_account
       FROM   ap_invoices_all aia
       JOIN   ap_invoice_lines_all aila
       ON     aila.invoice_id = aia.invoice_id
       JOIN   ap_invoice_distributions_all aida
       ON     aida.invoice_id          = aila.invoice_id
       AND    aida.invoice_line_number = aila.line_number
       JOIN   gl_code_combinations dgcc
       ON     dgcc.code_combination_id = aida.dist_code_combination_id
       WHERE  aia.cancelled_date IS NULL
       AND    aida.match_status_flag       = 'A'  -- validated distributions only
       AND    NVL(aida.reversal_flag, 'N') <> 'Y' -- drop reversed/cancelled dists
       -- AND aia.approval_status = 'APPROVED'             -- original filter; confirm whether still needed
     )
   , inv_item AS
     (
       -- PO-matched item amounts per invoice and PO distribution.
       -- Amount includes ITEM/ACCRUAL plus IPV, so it is the full invoice-price amount.
       SELECT
                invoice_id
              , invoice_num
              , po_distribution_id
              , SUM(
                  CASE
                  WHEN
                    dist_type IN ('ITEM'
                                , 'ACCRUAL')
                  THEN
                    quantity_invoiced
                  END)               AS qty
              , SUM(amount)          AS amt
              , MAX(accounting_date) AS gl_date
       FROM     inv_dist
       WHERE    line_type = 'ITEM'
       AND      dist_type IN ('ITEM'
                            , 'ACCRUAL'
                            , 'IPV')
       AND      po_distribution_id IS NOT NULL
       GROUP BY invoice_id
              , invoice_num
              , po_distribution_id )
   , inv_qty AS
     (
       -- Total PO-matched quantity on each invoice = allocation base for charges
       SELECT
                invoice_id
              , SUM(qty) AS total_qty
       FROM     inv_item
       GROUP BY invoice_id )
   , inv_charge AS
     (
       -- Freight / tariff amounts per invoice, identified by the AP distribution account
       SELECT
                d.invoice_id
              , SUM(
                  CASE
                  WHEN
                    ca.charge_type = 'FREIGHT'
                  THEN
                    d.amount
                  ELSE
                    0
                  END) AS freight_amt
              , SUM(
                  CASE
                  WHEN
                    ca.charge_type = 'TARIFF'
                  THEN
                    d.amount
                  ELSE
                    0
                  END)   AS tariff_amt
       FROM     inv_dist d
       JOIN     charge_accounts ca
       ON       ca.natural_account = d.dist_account
       WHERE    NOT (
                  d.line_type = 'ITEM'
                  AND d.po_distribution_id IS NOT NULL) -- not the PO item itself
       AND      d.line_type <> 'TAX'
       GROUP BY d.invoice_id )
   , invoice AS
     (
       -- One row per PO distribution; charges allocated by this distribution's share
       -- of the invoice's PO-matched quantity, then summed across invoices.
       SELECT
                 ii.po_distribution_id
               , LISTAGG(DISTINCT ii.invoice_num, ', ') WITHIN GROUP (ORDER BY ii.invoice_num) AS invoice_num
               , SUM(ii.qty)                                                                   AS quantity_invoiced
               , SUM(ii.amt)                                                                   AS invoice_line_amount
               , ROUND(SUM(NVL(ic.freight_amt, 0) * ii.qty / NULLIF(iq.total_qty, 0)), 2)      AS freight_amount
               , ROUND(SUM(NVL(ic.tariff_amt, 0)  * ii.qty / NULLIF(iq.total_qty, 0)), 2)      AS tariff_amount
               , MAX(ii.gl_date)                                                               AS gl_date -- latest GL date
			   -----
       FROM      inv_item  ii
       JOIN      inv_qty iq
       ON        iq.invoice_id = ii.invoice_id
       LEFT JOIN inv_charge ic
       ON        ic.invoice_id = ii.invoice_id
       GROUP BY  ii.po_distribution_id )
   , base AS
     (
               SELECT
                         pha.po_header_id
                       , pla.po_line_id
                       , plla.line_location_id
                       , pda.po_distribution_id
                       , pha.segment1         AS po_number
                       , pla.line_num         AS po_line_number
                       , plla.shipment_num    AS po_schedule
                       , pda.distribution_num AS po_distribution
                       , gcc.segment3         AS natural_account_code
                       , acct.natural_account_description
                       , acctlp.jde_account
                       , iop.organization_code AS ship_to_location_code
                       , hla.location_name     AS ship_to_location_name
                       , ect.category_name     AS po_line_category
                       , esiv.item_number
                       , pla.item_description
                       , pla.uom_code    AS po_line_uom
                       , psv.vendor_name AS po_supplier_name
                       , psv.segment1    AS supplier_number
                       , pla.unit_price  AS po_unit_price
                       , ic.total_cost   AS item_standard_cost
                       , rct.received_quantity
					   , plla.matching_basis
                       ,
                         CASE
                         WHEN
                           plla.matching_basis = 'AMOUNT'
                         THEN
                           rct.received_amount_basis
                         ELSE
                           ROUND(rct.received_quantity * pla.unit_price, 2)
                         END                        AS received_amount
                       , plla.destination_type_code AS destination_type
                       , inv.invoice_num
                       , inv.quantity_invoiced
                       , inv.invoice_line_amount
                       , inv.freight_amount
                       , inv.tariff_amount
                       , inv.invoice_line_amount + NVL(inv.freight_amount, 0) + NVL(inv.tariff_amount, 0) AS total_invoiced_amount
                       , -- null when not invoiced
                         inv.gl_date
						 , TO_CHAR(gl_date, 'YYYY') GL_YEAR
						 , TO_CHAR(gl_date, 'MON', 'NLS_DATE_LANGUAGE = ENGLISH') GL_MONTH
               FROM      po_headers_all pha
               JOIN      po_lines_all pla
               ON        pla.po_header_id = pha.po_header_id
               JOIN      po_line_locations_all plla
               ON        plla.po_line_id = pla.po_line_id
               JOIN      po_distributions_all pda
               ON        pda.line_location_id = plla.line_location_id
               JOIN      rct
               ON        rct.po_distribution_id = pda.po_distribution_id -- received lines only
               JOIN      poz_suppliers_v psv
               ON        psv.vendor_id = pha.vendor_id
               JOIN      gl_code_combinations gcc
               ON        gcc.code_combination_id = pda.code_combination_id
               JOIN      inv_org_parameters iop
               ON        iop.organization_id = plla.ship_to_organization_id
               LEFT JOIN hr_locations_all hla
               ON        hla.location_id = plla.ship_to_location_id
               LEFT JOIN egp_system_items_vl esiv
               ON        esiv.inventory_item_id = pla.item_id
               AND       esiv.organization_id   = plla.ship_to_organization_id
               LEFT JOIN egp_categories_tl ect
               ON        ect.category_id = pla.category_id
               AND       ect.language    = USERENV('LANG')
               LEFT JOIN account acct
               ON        acct.code_combination_id = gcc.code_combination_id
               LEFT JOIN account_lookup acctlp
               ON        acctlp.segment3_value = gcc.segment3
               LEFT JOIN item_cost ic
               ON        ic.inventory_item_id = pla.item_id
               AND       ic.inv_org_code      = iop.organization_code
               LEFT JOIN invoice inv
               ON        inv.po_distribution_id = pda.po_distribution_id )
-----Main Select---------------------
-- Columns in spec order. Aliases are XML-safe (BI Publisher uses them as XML tags);
-- the exact report header for each column is in the comment beside it.
SELECT
         invoice_line_amount AS invoice_line_amount
       , -- Invoiced Amount
         total_invoiced_amount AS PO_RCVD_AMOUNT
       , -- Total Invoiced Amount
         natural_account_code AS natural_account_code
       , -- Account Number
         natural_account_description AS natural_account_description
       , -- Account Description
         jde_account AS jde_account
       , -- JDE Account
         ship_to_location_code AS ship_to_location_code
       , -- Business Unit
         ship_to_location_name AS ship_to_location_name
       , -- Business Unit Description
         po_line_category AS po_line_category
       , -- Category
         gl_date AS GL_POST_DATE
       , -- GL Date (format MM/DD/YYYY in layout)
         TO_CHAR(gl_date, 'MON', 'NLS_DATE_LANGUAGE = ENGLISH') AS GL_POST_DATE_MONTH
       , -- GL Date (Month)
         TO_NUMBER(TO_CHAR(gl_date, 'Q')) AS GL_POST_DATE_QUARTER
       , -- GL Date (Quarter)
         TO_NUMBER(TO_CHAR(gl_date, 'YYYY')) AS GL_POST_DATE_YEAR
       , -- GL Date (Year)
         item_description AS item_description
       , -- Item Description
         item_number AS item_number
       , -- Item Number
         po_number AS po_number
       , -- PO#
         po_line_number AS po_line_number
       , -- PO Line#
         po_schedule AS po_schedule
       , -- PO Schedule#
         destination_type AS destination_type
       , -- Destination Type
         received_quantity AS received_quantity
       , -- Received Units
         received_amount AS received_amount
       , -- Received Amount
         po_line_uom AS po_line_uom
       , -- UOM
         po_supplier_name AS po_supplier_name
       , -- Vendor Name
         supplier_number AS supplier_number
       , -- Vendor Number
         invoice_num AS invoice_num
       , -- Vendor Invoice
         TO_NUMBER(TO_CHAR(gl_date, 'MM')) AS GL_POST_DATE_MONTH_INDEX
       , -- GL Date (Month Index)
         -- Invoice line unit price (item only) if invoiced, else PO line unit price
         ROUND(NVL(invoice_line_amount / NULLIF(quantity_invoiced, 0), po_unit_price), 5) AS item_actual_cost
       , -- Item Actual Cost
         po_unit_price AS po_unit_price
       , -- PO Line Price
         ROUND(invoice_line_amount / NULLIF(quantity_invoiced, 0), 5) AS invoice_line_price
       , -- Invoice Line Price
         freight_amount AS freight_amount
       , -- Freight Charges
         tariff_amount AS tariff_amount
       , -- Miscellaneous(Tariffs) Charges
         -- (item + freight + tariff) / invoiced qty if invoiced, else PO line unit price
         ROUND(NVL(total_invoiced_amount / NULLIF(quantity_invoiced, 0), po_unit_price), 5) AS item_total_actual_cost
       , -- Item Total Actual Cost
         item_standard_cost AS total_item_cost
       , -- Item Standard Cost
         ROUND(NVL(total_invoiced_amount / NULLIF(quantity_invoiced, 0), po_unit_price) * received_quantity, 2) AS total_spend_total_actual_cost
       ,-- Total Spend @Total Actual Cost
         item_standard_cost * received_quantity AS total_spend_standard_cost
       , -- Total Spend @Standard Cost
         -- PPV blank when the item has no standard cost
         CASE
         WHEN
           item_standard_cost IS NULL
         THEN
           NULL
         ELSE
           received_quantity * (NVL(po_unit_price, 0) - item_standard_cost)
         END AS PURCHASE_PRICE_VARIANCE
       , -- PPV
         -- Total Invoiced Amount - Received Amount (uninvoiced => -received amount)
         NVL(total_invoiced_amount, 0) - received_amount AS INVOICE_PRICE_VARIANCE
       , -- IPV
         NVL(
           CASE
           WHEN
             item_standard_cost IS NULL
           THEN
             NULL
           ELSE
             received_quantity                      * (NVL(po_unit_price, 0) - item_standard_cost)
           END, 0) + (NVL(total_invoiced_amount, 0) - received_amount) AS VARIANCE_PRICE -- Variance
		   , quantity_invoiced PO_INV_QUANTITY
		   , matching_basis
FROM     base
WHERE    1 = 1
AND      (
           COALESCE(NULL, :p_fiscal_year) IS NULL
           OR GL_YEAR IN ( :p_fiscal_year ) )
AND      (
           COALESCE(NULL, :p_fiscal_month) IS NULL
           OR TO_CHAR(gl_date, 'Mon', 'NLS_DATE_LANGUAGE = ENGLISH') IN ( :p_fiscal_month ) )
AND      (
           COALESCE(NULL, :p_supplier_name) IS NULL
           OR po_supplier_name IN ( :p_supplier_name ) )
AND      (
           COALESCE(NULL, :p_warehouse_code) IS NULL
           OR ship_to_location_code IN ( :p_warehouse_code ) )
AND      (
           COALESCE(NULL, :p_item_number) IS NULL
           OR item_number IN ( :p_item_number ) )
AND      (
           COALESCE(NULL, :p_acct_number) IS NULL
           OR natural_account_code IN ( :p_acct_number ) )
AND      (
           COALESCE(NULL, :p_po_number) IS NULL
           OR po_number IN ( :p_po_number ) )
AND      (
           COALESCE(NULL, :p_category) IS NULL
           OR po_line_category IN ( :p_category ) )
AND      (
           COALESCE(NULL, :p_destination_type) IS NULL
           OR destination_type IN ( :p_destination_type ) )
ORDER BY po_number
       , po_line_number
       , po_schedule
       , po_distribution