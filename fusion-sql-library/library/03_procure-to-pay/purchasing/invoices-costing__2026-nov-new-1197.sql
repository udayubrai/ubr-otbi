-- ============================================================
-- REPORT  : Invoices Costing (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, CST_COST_BOOKS_B, CST_SCENARIOS, CST_STD_COSTS, CST_VAL_UNIT_COMBINATIONS, CST_VAL_UNITS_B, EGP_CATEGORIES_TL, EGP_CATEGORY_SETS_TL, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, FND_FLEX_VALUES_VL, FND_ID_FLEX_SEGMENTS, FND_LOOKUP_VALUES, GL_CODE_COMBINATIONS, HR_LOCATIONS_ALL, INV_CHARGE, INV_CHG, INV_ITEM_DIST, INV_ITEM_QTY, INV_ORG_PARAMETERS, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIERS_V, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : :P_ACCT_NUMBER, :P_CATEGORY, :P_FISCAL_MONTH, :P_FISCAL_YEAR, :P_ITEM_NUMBER, :P_PO_NUMBER, :P_SUPPLIER_NAME, :P_WAREHOUSE_CODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1197.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : invoices, costing
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===================================================================================================*
|  Total Purchase Spend Report  -  v2 (retest 10/14)  -  AI-Generated draft, validate before use     |
|  Changes vs 11 Aug 2026 version:                                                                   |
|   1. Added missing sample columns: INVOICED_AMOUNT, TOTAL_INVOICED_AMOUNT, DESTINATION_TYPE,       |
|      PO_LINE_PRICE, INVOICE_LINE_PRICE, FREIGHT_CHARGES, MISC_TARIFF_CHARGES, ADDITIONAL_COST,     |
|      ADDITIONAL_COST_DETAIL, ITEM_TOTAL_ACTUAL_COST, TOTAL_SPEND_TOTAL_ACTUAL_COST                 |
|   2. Non-linked charges (freight / misc) allocated by invoice qty to PO distribution               |
|   3. IPV redefined = (invoiced + charges) - received amount (reconciles to Shiv's sample)          |
|   4. Removed ING / Ingredient item filter (sample includes indirect, pallet, CoMan items)          |
|   5. Period parameters now use pre-computed gl_post_date_* columns (accounting_date is a LISTAGG)  |
|  OPEN: see "VALIDATE" tags - unverified against Oracle Fusion Tables and Views documentation.      |
*===================================================================================================*
*/
WITH item_cost AS (
    SELECT
        esi.inventory_item_id,
        cvuc.inv_org_code,
        round(csc.total_cost, 5) AS total_cost
    FROM
        cst_cost_books_b          ccbb,
        cst_val_unit_combinations cvuc,
        cst_val_units_b           cvub,
        cst_std_costs             csc,
        egp_system_items_b        esi,
        cst_scenarios             cs
    WHERE
            cvub.cost_book_id = ccbb.cost_book_id
        AND csc.val_unit_id = cvub.val_unit_id
        AND csc.cost_book_id = ccbb.cost_book_id
        AND esi.inventory_item_id = csc.inventory_item_id
        AND esi.organization_id = csc.inventory_org_id
        AND csc.scenario_id = cs.scenario_id
        AND cs.state_code = 'PUBLISH'
        AND ccbb.cost_book_code = 'KCO Primary Cost Book'
        AND cvub.val_unit_code = 'KCO_CST_ORG_' || cvuc.inv_org_code || '_INV'
        AND csc.status_code = 'PUBLISHED'
        AND csc.effective_start_date <= sysdate
        AND nvl(csc.effective_end_date, sysdate + 1) > sysdate
), account AS (
    SELECT
        gcc.code_combination_id,
        gcc.segment3    AS natural_account_code,
        ffv.description AS natural_account_description
    FROM
             gl_code_combinations gcc
        JOIN fnd_id_flex_segments fifs ON fifs.id_flex_code = 'GL#'
                                          AND fifs.application_id = 101
                                          AND fifs.id_flex_num = gcc.chart_of_accounts_id
                                          AND fifs.segment_num = 3
        JOIN fnd_flex_values_vl   ffv ON ffv.flex_value_set_id = fifs.flex_value_set_id
                                       AND ffv.flex_value = gcc.segment3
), invoice AS (
    SELECT
        LISTAGG(DISTINCT aia.invoice_num, ', ') WITHIN GROUP(ORDER BY aia.invoice_num)   AS invoice_num,
        aida.po_distribution_id,
        LISTAGG(DISTINCT aida.accounting_date, ', ') WITHIN GROUP(ORDER BY aida.accounting_date) accounting_date,
        LISTAGG(DISTINCT to_char(aida.accounting_date, 'MON', 'NLS_DATE_LANGUAGE = ENGLISH'), ', ')
            WITHIN GROUP(ORDER BY aida.accounting_date) gl_post_date_month,
        LISTAGG(DISTINCT to_char(aida.accounting_date, 'MM', 'NLS_DATE_LANGUAGE = ENGLISH'), ', ')
            WITHIN GROUP(ORDER BY aida.accounting_date) gl_post_date_month_index,
        LISTAGG(DISTINCT to_char(aida.accounting_date, 'Q', 'NLS_DATE_LANGUAGE = ENGLISH'), ', ')
            WITHIN GROUP(ORDER BY aida.accounting_date) gl_post_date_quarter,
        LISTAGG(DISTINCT to_char(aida.accounting_date, 'YYYY', 'NLS_DATE_LANGUAGE = ENGLISH'), ', ')
            WITHIN GROUP(ORDER BY aida.accounting_date) gl_post_date_year,
        LISTAGG(DISTINCT aida.unit_price, ', ') WITHIN GROUP(ORDER BY aia.invoice_num)   inv_usp,
        SUM(aida.quantity_invoiced)                   quantity_invoiced,
        SUM(aida.quantity_invoiced * aida.unit_price) invoiced_amount
    FROM
        ap_invoices_all              aia,
        ap_invoice_lines_all         aila,
        ap_invoice_distributions_all aida
    WHERE
            1 = 1
        AND aila.invoice_id = aia.invoice_id
        AND aida.invoice_id = aila.invoice_id
        AND aida.invoice_line_number = aila.line_number
        AND aia.cancelled_date IS NULL
        AND aia.approval_status = 'APPROVED'          -- VALIDATE: column/availability on AP_INVOICES_ALL in 26B
    GROUP BY
        aida.po_distribution_id
),
/* ---------------------------------------------------------------------------------------------
   NEW - Charge allocation (spec: charges not linked 1:1 to schedules)
   Step 1: item qty per invoice / per PO distribution
   Step 2: non-item invoice charges (FREIGHT / MISCELLANEOUS) per invoice and charge account
   Step 3: allocate charge = charge amount * (distribution qty / total invoice item qty)
   VALIDATE: line_type_lookup_code values, DISCARDED_FLAG / CANCELLED_FLAG on AP_INVOICE_LINES_ALL,
             DIST_CODE_COMBINATION_ID and AMOUNT on AP_INVOICE_DISTRIBUTIONS_ALL.
   ASSUMPTION: freight vs misc/tariff split is by invoice line type. Spec says "landed accounts" -
             if the split must be driven by charge natural account, replace the CASE in inv_charge.
   --------------------------------------------------------------------------------------------- */
inv_item_dist AS (
    SELECT
        aida.invoice_id,
        aida.po_distribution_id,
        SUM(aida.quantity_invoiced) AS qty
    FROM
        ap_invoice_distributions_all aida
    WHERE
        aida.po_distribution_id IS NOT NULL
    GROUP BY
        aida.invoice_id,
        aida.po_distribution_id
), inv_item_qty AS (
    SELECT invoice_id, SUM(qty) AS total_qty
    FROM   inv_item_dist
    GROUP BY invoice_id
), inv_chg AS (
    SELECT
        aila.invoice_id,
        aila.line_type_lookup_code,
        gcc.segment3          AS charge_account,
        SUM(aida.amount)      AS charge_amount
    FROM
        ap_invoice_lines_all         aila,
        ap_invoice_distributions_all aida,
        gl_code_combinations         gcc
    WHERE
            aida.invoice_id = aila.invoice_id
        AND aida.invoice_line_number = aila.line_number
        AND gcc.code_combination_id = aida.dist_code_combination_id
        AND aila.line_type_lookup_code IN ( 'FREIGHT', 'MISCELLANEOUS' )
        AND nvl(aila.discarded_flag, 'N') = 'N'
        AND nvl(aila.cancelled_flag, 'N') = 'N'
    GROUP BY
        aila.invoice_id,
        aila.line_type_lookup_code,
        gcc.segment3
), inv_charge AS (
    SELECT
        d.po_distribution_id,
        SUM(CASE WHEN c.line_type_lookup_code = 'FREIGHT'
                 THEN c.charge_amount * d.qty / q.total_qty END)       AS freight_charges,
        SUM(CASE WHEN c.line_type_lookup_code = 'MISCELLANEOUS'
                 THEN c.charge_amount * d.qty / q.total_qty END)       AS misc_tariff_charges,
        SUM(c.charge_amount * d.qty / q.total_qty)                     AS additional_cost,
        LISTAGG(c.charge_account || ':' || round(c.charge_amount * d.qty / q.total_qty, 5), ';')
            WITHIN GROUP(ORDER BY c.charge_account)                    AS additional_cost_detail
    FROM
        inv_item_dist d,
        inv_item_qty  q,
        inv_chg       c
    WHERE
            q.invoice_id = d.invoice_id
        AND c.invoice_id = d.invoice_id
        AND q.total_qty <> 0
    GROUP BY
        d.po_distribution_id
),
/* TODO (no-invoice path): spec says charges are spread over PO units when no invoice exists.
   Source of PO-level charges is NOT confirmed (PO charge lines? landed cost estimates?).
   Needs validation against Tables and Views docs before adding a po_charge CTE and joining it
   in the main query (outer join on pda.po_distribution_id). Until then no-invoice rows show NULL charges. */
account_lookup AS (
    SELECT
        flv.description AS segment3_value,
        LISTAGG(flv.lookup_code, ', ') WITHIN GROUP(ORDER BY flv.lookup_code) AS natural_account_code,
        flv.description AS natural_account_description
    FROM
        fnd_lookup_values flv
    WHERE
            flv.lookup_type = 'JDE_ACCT_SUBACCT_ERP_ACCT_MAP'
        AND flv.language = userenv('LANG')
        AND flv.enabled_flag = 'Y'
        AND trunc(sysdate) BETWEEN nvl(flv.start_date_active, trunc(sysdate))
                               AND nvl(flv.end_date_active, trunc(sysdate))
    GROUP BY
        flv.description
), rct AS (
    SELECT
        rt.po_distribution_id,
        rt.po_line_location_id,
        rt.po_line_id,
        rt.po_header_id,
        SUM(CASE WHEN rt.transaction_type = 'RETURN TO VENDOR' THEN -1 * rt.quantity ELSE rt.quantity END) AS received_quantity
    FROM
        rcv_shipment_lines   rsl,
        rcv_shipment_headers rsh,
        rcv_transactions     rt
    WHERE
            1 = 1
        AND rsh.shipment_header_id = rsl.shipment_header_id
        AND rt.shipment_line_id = rsl.shipment_line_id
        AND rt.transaction_type IN ( 'RECEIVE', 'RETURN TO VENDOR' )
    GROUP BY
        rt.po_distribution_id, rt.po_line_location_id, rt.po_line_id, rt.po_header_id
    HAVING SUM(CASE WHEN rt.transaction_type = 'RETURN TO VENDOR' THEN -1 * rt.quantity ELSE rt.quantity END) <> 0
),
/* ===== Base: same grain as v1 plus new attributes ===== */
base AS (
    SELECT
        pha.po_header_id,
        pla.po_line_id,
        plla.line_location_id,
        acct.natural_account_code,
        acct.natural_account_description,
        acctlp.natural_account_code        AS jde_account,
        iop.organization_code              AS ship_to_location_code,
        hla.location_name                  AS ship_to_location_name,
        ect.category_name                  AS po_line_category,
        inv.accounting_date                AS gl_post_date,
        inv.gl_post_date_month,
        inv.gl_post_date_month_index,
        inv.gl_post_date_quarter,
        inv.gl_post_date_year,
        esiv.item_number                   AS item_number,
        esiv.description                   AS item_description,
        pha.segment1                       AS po_number,
        pla.line_num                       AS po_line_number,
        plla.shipment_num                  AS po_schedule,
        pla.uom_code                       AS po_line_uom,
        psv.vendor_name                    AS po_supplier_name,
        psv.segment1                       AS supplier_number,
        gcc.segment3                       AS account_description,
        pda.destination_type_code          AS destination_type,          -- VALIDATE: column name on PO_DISTRIBUTIONS_ALL
        pla.unit_price                     AS po_line_price,
        inv.inv_usp                        AS invoice_line_price,
        nvl(inv.inv_usp, pla.unit_price)   AS item_actual_cost,
        ic.total_cost                      AS total_item_cost,
        inv.invoice_num,
        inv.quantity_invoiced,
        inv.invoiced_amount,
        chg.freight_charges,
        chg.misc_tariff_charges,
        chg.additional_cost,
        chg.additional_cost_detail,
        -- ===== Aggregations (unchanged from v1) =====
        CASE WHEN SUM(plla.quantity_billed * pla.unit_price) = 0 THEN NULL ELSE SUM(plla.quantity_billed * pla.unit_price) END AS po_inv_amount,
        CASE WHEN SUM(plla.quantity_billed) = 0 THEN NULL ELSE SUM(plla.quantity_billed) END                                   AS po_inv_quantity,
        SUM(plla.quantity_received)                                    AS po_rcvd_quantity,
        SUM(plla.quantity_received * pla.unit_price)                   AS po_rcvd_amount,
        SUM(ic.total_cost * plla.quantity_received)                    AS total_spend_standard_cost,
        SUM(plla.quantity_received * (nvl(pla.unit_price, 0) - nvl(ic.total_cost, 0))) AS purchase_price_variance
    FROM
        po_headers_all        pha,
        po_lines_all          pla,
        po_line_locations_all plla,
        egp_system_items_vl   esiv,
        poz_suppliers_v       psv,
        po_distributions_all  pda,
        gl_code_combinations  gcc,
        hr_locations_all      hla,
        egp_item_categories   eic,
        egp_category_sets_tl  ecst,
        egp_categories_tl     ect,
        rct                   rt,
        account               acct,
        invoice               inv,
        inv_charge            chg,
        inv_org_parameters    iop,
        account_lookup        acctlp,
        item_cost             ic
    WHERE
            1 = 1
        AND pla.po_header_id = pha.po_header_id
        AND pla.po_line_id = plla.po_line_id
        AND esiv.inventory_item_id = pla.item_id
        AND esiv.organization_id = plla.ship_to_organization_id
        -- v2: item_type = 'ING' / item_class_code = 'Ingredient' removed (sample file includes indirect/pallet/CoMan items)
        --     CONFIRM with functional team; re-add as a parameter if ingredient-only is still wanted.
        AND psv.vendor_id = pha.vendor_id
        AND pda.line_location_id = plla.line_location_id
        AND gcc.code_combination_id = pda.code_combination_id
        AND hla.ship_to_location_id = plla.ship_to_location_id
        AND eic.inventory_item_id = esiv.inventory_item_id
        AND eic.organization_id = esiv.organization_id
        AND ecst.category_set_id = eic.category_set_id
        AND ecst.language = userenv('LANG')
        AND ect.category_id = eic.category_id
        AND ect.language = userenv('LANG')
        AND ecst.category_set_name = 'Enterprise Product Catalog'
        AND rt.po_header_id = pla.po_header_id
        AND rt.po_line_id = pla.po_line_id
        AND rt.po_line_location_id = plla.line_location_id
        AND rt.po_distribution_id = pda.po_distribution_id
        AND acct.code_combination_id (+) = gcc.code_combination_id
        AND inv.po_distribution_id (+) = pda.po_distribution_id
        AND chg.po_distribution_id (+) = pda.po_distribution_id
        AND iop.organization_id = esiv.organization_id
        AND iop.organization_id = plla.ship_to_organization_id
        AND acctlp.segment3_value (+) = gcc.segment3
        AND ic.inventory_item_id (+) = esiv.inventory_item_id
        AND ic.inv_org_code (+) = esiv.organization_code
        -- v2: period filters use the pre-computed columns (accounting_date is a LISTAGG string, not a DATE)
        AND ( coalesce(:p_fiscal_year, NULL) IS NULL OR inv.gl_post_date_year IN ( :p_fiscal_year ) )
        AND ( coalesce(:p_fiscal_month, NULL) IS NULL OR inv.gl_post_date_month IN ( :p_fiscal_month ) ) -- VALIDATE: LOV case (JUN vs Jun)
        AND ( coalesce(NULL, :p_supplier_name) IS NULL OR psv.vendor_name IN ( :p_supplier_name ) )
        AND ( coalesce(NULL, :p_warehouse_code) IS NULL OR iop.organization_code IN ( :p_warehouse_code ) )
        AND ( coalesce(NULL, :p_item_number) IS NULL OR esiv.item_number IN ( :p_item_number ) )
        AND ( coalesce(NULL, :p_acct_number) IS NULL OR acct.natural_account_code IN ( :p_acct_number ) )
        AND ( coalesce(NULL, :p_po_number) IS NULL OR pha.segment1 IN ( :p_po_number ) )
        AND ( coalesce(NULL, :p_category) IS NULL OR ect.category_name IN ( :p_category ) )
    GROUP BY
        pha.po_header_id, pla.po_line_id, plla.line_location_id,
        acct.natural_account_code, acct.natural_account_description, acctlp.natural_account_code,
        iop.organization_code, hla.location_name, ect.category_name,
        inv.accounting_date, inv.gl_post_date_month, inv.gl_post_date_month_index,
        inv.gl_post_date_quarter, inv.gl_post_date_year,
        esiv.item_number, esiv.description,
        pha.segment1, pla.line_num, plla.shipment_num, pla.uom_code,
        psv.vendor_name, psv.segment1, gcc.segment3,
        pda.destination_type_code, pla.unit_price, inv.inv_usp, ic.total_cost, inv.invoice_num,
        inv.quantity_invoiced, inv.invoiced_amount,
        chg.freight_charges, chg.misc_tariff_charges, chg.additional_cost, chg.additional_cost_detail
),
/* ===== Derived columns (sample logic) =====
   ITEM_TOTAL_ACTUAL_COST = (invoiced amount + charges) / invoiced qty   [no invoice -> PO price]
   TOTAL_SPEND_TOTAL_ACTUAL_COST = received qty * ITEM_TOTAL_ACTUAL_COST
   IPV = (invoiced + charges) - received amount   [no invoice -> -received amount, as in sample rows 75-77]
   VARIANCE = PPV + IPV                                                                                  */
calc AS (
    SELECT
        b.*,
        CASE WHEN b.invoiced_amount IS NULL AND b.additional_cost IS NULL THEN NULL
             ELSE nvl(b.invoiced_amount, 0) + nvl(b.additional_cost, 0) END                  AS total_invoiced_amount,
        round(CASE WHEN nvl(b.quantity_invoiced, 0) <> 0
                   THEN (b.invoiced_amount + nvl(b.additional_cost, 0)) / b.quantity_invoiced
                   ELSE b.po_line_price END, 5)                                              AS item_total_actual_cost
    FROM base b
)
SELECT
    c.po_header_id, c.po_line_id, c.line_location_id,
    c.natural_account_code, c.natural_account_description, c.jde_account,
    c.ship_to_location_code, c.ship_to_location_name, c.po_line_category,
    c.gl_post_date, c.gl_post_date_month, c.gl_post_date_month_index, c.gl_post_date_quarter, c.gl_post_date_year,
    c.item_number, c.item_description, c.po_number, c.po_line_number, c.po_schedule, c.po_line_uom,
    c.po_supplier_name, c.supplier_number, c.account_description, c.destination_type,
    c.invoice_num,
    c.po_line_price, c.invoice_line_price, c.item_actual_cost,
    c.freight_charges, c.misc_tariff_charges, c.additional_cost, c.additional_cost_detail,
    c.invoiced_amount, c.total_invoiced_amount,
    c.total_item_cost,
    c.item_total_actual_cost,
    c.po_inv_amount, c.po_inv_quantity, c.po_rcvd_quantity, c.po_rcvd_amount,
    c.po_rcvd_quantity * c.item_total_actual_cost                                            AS total_spend_total_actual_cost,
    c.total_spend_standard_cost,
    c.purchase_price_variance,
    nvl(c.total_invoiced_amount, 0) - c.po_rcvd_amount                                       AS invoice_price_variance,
    c.purchase_price_variance + (nvl(c.total_invoiced_amount, 0) - c.po_rcvd_amount)         AS variance_price
FROM
    calc c
ORDER BY
    c.po_number,
    c.po_line_number,
    c.po_schedule ASC