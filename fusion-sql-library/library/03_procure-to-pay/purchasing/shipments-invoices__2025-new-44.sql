-- ============================================================
-- REPORT  : Shipments Invoices (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, CST_COST_BOOKS_B, CST_COST_ELEMENTS_B, CST_COST_ORGS_V, CST_TRANSACTIONS, CST_VAL_UNITS_B, CST_VARIANCE_COSTS, EGP_CATEGORIES_TL, EGP_CATEGORY_SETS_TL, EGP_ITEM_CAT_ASSIGNMENTS, EGP_SYSTEM_ITEMS_VL, FUN_FIN_BUSINESS_UNITS_V, PER_PERSON_NAMES_F, PO_DETAILS, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIERS_V, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 44@2025-01-08_133534 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Item_Class AS
  (
    SELECT
      ect.description
      , eict.inventory_item_id
    FROM
      egp_categories_tl ect
      , egp_item_cat_assignments eict
      , egp_category_sets_tl ECST
    WHERE
      1                          =1
    AND ect.category_id          = eict.category_id
    AND ECST.LANGUAGE            = 'US'
    AND UPPER(category_set_name) = 'INVENTORY CATALOG'
    AND eict.category_set_id     = ECST.category_set_id)
  ,PO_DETAILS AS
  (
    SELECT
      PLA.PO_LINE_ID
      , PHA.CREATION_DATE PO_CREATION_DATE
      , PHA.SEGMENT1 PO_NUMBER
      , PLA.UNIT_PRICE PO_PRICE
      , PLA.QUANTITY PO_QUANTITY
      , PLA.UOM_CODE UOM_FOR_PO
      , PHA.CURRENCY_CODE
      , (PLA.UNIT_PRICE * PLA.QUANTITY) PO_AMOUNT
      , POZV.VENDOR_NAME
      , POZV.SEGMENT1 VENDOR_NUMBER
      , itm.item_number
      , itm.DESCRIPTION
      , bu_Prc.bu_name Procurement_BU
      , IC.description Item_class
      , PDA.po_distribution_id
	  , LOC.line_location_id
    FROM
      PO_HEADERS_ALL PHA
      , PO_LINES_ALL PLA
      , PO_LINE_LOCATIONS_ALL LOC
      , PO_DISTRIBUTIONS_ALL PDA
      , POZ_SUPPLIERS_V POZV
      , egp_system_items_vl itm
      , fun_fin_business_units_v bu_Prc
      , Item_Class IC
    WHERE
      PHA.PO_HEADER_ID              = PLA.PO_HEADER_ID
    AND PHA.VENDOR_ID               = POZV.VENDOR_ID
    AND LOC.SHIP_TO_ORGANIZATION_ID = ITM.ORGANIZATION_ID (  +)
    AND PLA.ITEM_ID                 = ITM.INVENTORY_ITEM_ID (+)
    AND PLA.PO_LINE_ID              = LOC.PO_LINE_ID
    AND LOC.prc_bu_id               = bu_Prc.bu_id
    AND ITM.INVENTORY_ITEM_ID       = IC.INVENTORY_ITEM_ID
    and PDA.LINE_LOCATION_ID        =LOC.LINE_LOCATION_ID )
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
  , receipt_details AS
  (
    SELECT
      rsl.po_header_id
      , rsl.po_line_id
      , rsl.po_line_location_id
      , rt.primary_quantity rec_primary_quantity
      --, rt.quantity         rec_quantity
      ,(rt.primary_quantity-
      (
        SELECT
          nvl(abs(sum(rt1.primary_quantity)),0)
        FROM
          rcv_transactions rt1
        WHERE
          rt1.po_header_id            =rsl.po_header_id
        AND rt1.po_line_id            =rsl.po_line_id
        AND rt1.destination_type_code = 'RECEIVING'
        AND rt1.parent_transaction_id = rt.transaction_id
        AND rt1.transaction_type IN ('RETURN TO VENDOR'
                                    ,'CORRECT'))) rec_quantity
                                    , rt.uom_code rec_uom
                                    , rt.currency_conversion_rate rec_conv_rate
                                    , rt.transaction_type transaction_type
                                    , rt.transaction_date transaction_date
                                    , ppnf.full_name Receiving_user
                                    , rt.currency_code currency_code
                                    , rt.po_unit_price unit_price
                                    , rsh.receipt_num receipt_number
                                    , rsh.shipment_num shipment_number
    FROM
      rcv_shipment_headers rsh
      , rcv_shipment_lines rsl
      , rcv_transactions rt
      , per_person_names_f ppnf
    WHERE
      1                        = 1
    AND rt.transaction_type    = 'RECEIVE'
    AND rsh.shipment_header_id = rsl.shipment_header_id
    AND rsl.shipment_header_id = rt.shipment_header_id(+)
    AND rsl.shipment_line_id   = rt.shipment_line_id(  +) )
SELECT  distinct
  PD.bu_name
  , ct.inventory_item_id
  , ct.inventory_org_id
  -- , rt.vendor_id
  -- , ct.business_unit_id
  -- , ct.creation_date cst_creation_date
  , cco.cost_org_name cost_organization
  , ccb.cost_book_code cost_book
  , cvu.val_unit_code valuation_unit
  , pd.po_creation_date
  , pd.po_number
  , pd.po_price
  , pd.po_quantity
  , pd.uom_for_po
  , pd.po_amount
  , PD.item_number item_name
  , PD.description item_description
  , PD.vendor_number
  , PD.vendor_name
  -- , cscv.total_std_cost budgeted_material_cost
  -- , cscv.uom_code budgeted_material_cost_uom
  ,
  --(SELECT DISTINCT item_class_name FROM egp_system_items_interface WHERE inventory_item_id = ct.inventory_item_id) item_class,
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
  PO_DETAILS pd
  , receipt_details RD
  , INVOICE_DETAILS ivd
  , cst_variance_costs cvc
  , cst_transactions ct
  , cst_cost_orgs_v cco
  , cst_val_units_b cvu
  -- , rcv_transactions rt
  -- , po_distributions_all pod
  -- , cst_std_cost_variances cscv
  , cst_cost_books_b ccb
  , cst_cost_elements_b ceb
WHERE
AND PD.po_distribution_id = ivd.po_distribution_id(+)
and PD.line_location_id=rd.po_line_location_id(+)
AND cvc.transaction_id    = ct.transaction_id
AND ct.cost_org_id        = cco.cost_org_id
AND ct.val_unit_id        = cvu.val_unit_id
AND ct.cost_book_id       = ccb.cost_book_id
  -- AND ct.rcv_transaction_id    = rt.transaction_id
  -- AND rt.destination_type_code = 'INVENTORY'
  -- AND rt.po_distribution_id    = pod.po_distribution_id
  -- AND cscv.rcv_transaction_id  = rt.transaction_id
  -- AND rt.transaction_type    = 'RECEIVE'
AND ceb.cost_element_id   = cvc.cost_element_id
AND ceb.cost_element_type = 'MATERIAL'
  -- AND pd.po_line_id (        +)    = pod.po_line_id
  -- AND id.inventory_item_id ( +)    = ct.inventory_item_id
  -- AND id.organization_id (   +)    = ct.inventory_org_id
  --AND ivd.invoice_id (+) = rt.invoice_id
AND po_number ='NPO100087'
AND