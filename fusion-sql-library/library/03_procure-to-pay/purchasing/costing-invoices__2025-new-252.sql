-- ============================================================
-- REPORT  : Costing Invoices (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, CST_COST_BOOKS_B, CST_COST_ELEMENTS_B, CST_COST_ORGS_V, CST_STD_COST_VARIANCES, CST_TRANSACTIONS, CST_VAL_UNITS_B, CST_VARIANCE_COSTS, EGP_CATEGORY_SETS_TL, EGP_ITEM_CAT_ASSIGNMENTS, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, FUN_ALL_BUSINESS_UNITS_V, HZ_PARTIES, PO_AMOUNT, PO_CREATION_DATE, PO_DETAILS, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINES_ALL, PO_NUMBER, PO_PRICE, PO_QUANTITY, POZ_SUPPLIERS
-- PARAMS  : :P_BUSINESS_UNIT, :P_END_DATE, :P_START_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 252@2025-01-07_194928 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : costing, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH PO_DETAILS AS
  (
    SELECT
      pla.po_line_id
      , pha.creation_date po_creation_date
      , pha.segment1 po_number
      , pla.unit_price po_price
      , pla.quantity po_quantity
      , pla.uom_code uom_for_po
      , pha.currency_code
      , (pla.unit_price * pla.quantity) po_amount
    FROM
      po_headers_all pha
      , po_lines_all pla
    WHERE
      pha.po_header_id = pla.po_header_id)
  , VENDOR_DETAILS AS
  (
    SELECT
      ps.segment1 vendor_number
      , ps.vendor_id
      , hp.party_name vendor_name
    FROM
      poz_suppliers ps
      , hz_parties hp
    WHERE
      ps.party_id = hp.party_id)
  , ITEM_DETAILS AS
  (
    SELECT
      esib.inventory_item_id
      , esib.organization_id
      , esib.item_number
      , esit.description
    FROM
      egp_system_items_b esib
      , egp_system_items_tl esit
    WHERE
      esib.inventory_item_id = esit.inventory_item_id
    AND esib.organization_id = esit.organization_id
    AND esit.language        = 'US')
  , INVOICE_DETAILS AS
  (
    SELECT
      ai.invoice_id
      , ai.invoice_num
      , ai.voucher_num
      , ai.invoice_currency_code
      , ail.quantity_invoiced
      , ail.unit_price
      , (ail.quantity_invoiced * ail.unit_price) invoice_total_cost
      , aid.po_distribution_id
    FROM
      ap_invoices_all ai
      , ap_invoice_lines_all ail
      , ap_invoice_distributions_all aid
    WHERE
      ai.invoice_id             = ail.invoice_id
    AND aid.invoice_id          = ail.invoice_id
    AND aid.invoice_line_number = ail.line_number)
SELECT DISTINCT
  :p_business_unit business_unit
  , cost_organization
  , cost_book
  , :p_start_date start_date
  , :p_end_date end_date
  , cst_creation_date
  , valuation_unit
  , po_creation_date
  , po_number
  , po_price
  , po_quantity
  , po_amount
  , uom_for_po
  , item_name
  , item_description
  , inventory_item_id
  , inventory_org_id
  -- , vendor_number
  -- , vendor_name
  , budgeted_material_cost
  , budgeted_material_cost_uom
  , item_class
  , receipt_quantity
  , receipt_value
  , receipt_value_bmc
  , currency_code
  , invoice_number
  , invoiced_qty
  , invoice_price
  , invoice_currency_code
  , invoice_total_cost
  , voucher_number
  , bu_name
  , Oracle_PPV
  , NVL(Oracle_IPV,0) oracle_IPV
  , (Oracle_PPV  + NVL(Oracle_IPV,0)) Total_cost
  , ((Oracle_PPV + NVL(Oracle_IPV,0))/ (budgeted_material_cost * receipt_quantity))PPV_percent
  , transaction_type
FROM
  (
    SELECT
      fuv.bu_name
      , ct.inventory_item_id
      , ct.inventory_org_id
      -- , rt.vendor_id
      , ct.business_unit_id
      , ct.creation_date cst_creation_date
      , cco.cost_org_name cost_organization
      , ccb.cost_book_code cost_book
      , cvu.val_unit_code valuation_unit
      , pd.po_creation_date
      , pd.po_number
      , pd.po_price
      , pd.po_quantity
      , pd.uom_for_po
      , pd.po_amount
      , id.item_number item_name
      , id.description item_description
      -- , vd.vendor_number
      -- , vd.vendor_name
      , cscv.total_std_cost budgeted_material_cost
      , cscv.uom_code budgeted_material_cost_uom
      ,
      --(SELECT DISTINCT item_class_name FROM egp_system_items_interface WHERE inventory_item_id = ct.inventory_item_id) item_class,
      (
        SELECT DISTINCT
          ect.description
        FROM
          egp_categories_tl ect
          , egp_item_cat_assignments eict
        WHERE
          eict.inventory_item_id = ct.inventory_item_id
          --AND eict.organization_id = ct.inventory_org_id
        AND ect.category_id      = eict.category_id
        AND eict.category_set_id =
          (
            SELECT DISTINCT
              category_set_id
            FROM
              egp_category_sets_tl
            WHERE
              UPPER(category_set_name) = 'INVENTORY CATALOG')) item_class
      -- , rt.quantity receipt_quantity
      -- , (pd.po_price         * rt.quantity) receipt_value
      -- , (cscv.total_std_cost * rt.quantity) receipt_value_bmc
      , pd.currency_code
      , ivd.invoice_num invoice_number
      , ivd.quantity_invoiced invoiced_qty
      , ivd.unit_price invoice_price
      , ivd.invoice_currency_code
      , ivd.invoice_total_cost
      , ivd.voucher_num voucher_number
      -- , ((pd.po_price - cscv.total_std_cost)* rt.quantity) Oracle_PPV
      , ((pd.po_price - NVL(ivd.unit_price, 0))* ivd.quantity_invoiced) Oracle_IPV
	  -- , rt.transaction_type
    FROM
      cst_variance_costs cvc
      , cst_transactions ct
      , cst_cost_orgs_v cco
      , cst_val_units_b cvu
      -- , rcv_transactions rt
      , po_distributions_all pod
      , cst_std_cost_variances cscv
      , cst_cost_books_b ccb
      , cst_cost_elements_b ceb
      , PO_DETAILS pd
      , ITEM_DETAILS id
      -- , VENDOR_DETAILS vd
      , INVOICE_DETAILS ivd
      , fun_all_business_units_v fuv
    WHERE
      cvc.transaction_id         = ct.transaction_id
    AND ct.cost_org_id           = cco.cost_org_id
    AND ct.val_unit_id           = cvu.val_unit_id
    AND ct.cost_book_id          = ccb.cost_book_id
    -- AND ct.rcv_transaction_id    = rt.transaction_id
    -- AND rt.destination_type_code = 'INVENTORY'
    -- AND rt.po_distribution_id    = pod.po_distribution_id
    AND cscv.rcv_transaction_id  = rt.transaction_id
	-- AND rt.transaction_type    = 'RECEIVE'
    AND ceb.cost_element_id      = cvc.cost_element_id
    AND ceb.cost_element_type    = 'MATERIAL'
    AND pd.po_line_id (                                +)       = pod.po_line_id
    AND id.inventory_item_id (                         +)       = ct.inventory_item_id
    AND id.organization_id (                           +)       = ct.inventory_org_id
    -- AND rt.vendor_id                    = vd.vendor_id(+)
      --AND ivd.invoice_id (+) = rt.invoice_id
    AND ivd.po_distribution_id(+) = pod.po_distribution_id
    AND ct.business_unit_id       = fuv.bu_id
	AND po_number='NPO100087'
	)
WHERE
  (
    (
      bu_name) IN (:P_BUSINESS_UNIT)
  OR COALESCE(:P_BUSINESS_UNIT, NULL) IS NULL )
AND (
    trunc(po_creation_date) BETWEEN NVL (:p_start_date,TRUNC (po_creation_date))
  AND NVL(:p_end_date, TRUNC (po_creation_date)) )
  AND po_number='NPO100087'