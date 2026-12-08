-- ============================================================
-- REPORT  : Shipments Costing (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, CST_COST_BOOKS_B, CST_COST_ELEMENTS_B, CST_COST_ORG_BOOKS, CST_COST_ORG_PARAMETERS, CST_COST_ORGS_V, CST_STD_COST_DETAILS, CST_STD_COSTS, CST_VAL_UNITS_B, EGP_CATEGORIES_TL, EGP_CATEGORY_SETS_TL, EGP_ITEM_CAT_ASSIGNMENTS, EGP_SYSTEM_ITEMS_VL, FUN_FIN_BUSINESS_UNITS_V, PO_AMOUNT, PO_DETAILS, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, PO_NUMBER, PO_PRICE, PO_QUANTITY, POZ_SUPPLIERS_V, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : :P_BUSINESS_UNIT, :P_END_DATE, :P_START_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 331@2025-02-17_201049 (last saved 2025-07-28)
-- FAMILY  : F292 (master)
-- TAGS    : shipments, costing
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
    AND ect.LANGUAGE             = 'US'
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
      ,PLA.ITEM_ID
      ,PLA.LINE_NUM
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
      ai.invoice_id              = ail.invoice_id
    AND aid.invoice_id           = ail.invoice_id
    AND aid.invoice_line_number  = ail.line_number
    AND ail.LINE_TYPE_LOOKUP_CODE='ITEM')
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
                                    , rt.currency_code currency_code
                                    , rt.po_unit_price unit_price
                                    , rsh.receipt_num receipt_number
                                    , rsh.shipment_num shipment_number
                                    , rt.amount
    FROM
      rcv_shipment_headers rsh
      , rcv_shipment_lines rsl
      , rcv_transactions rt
    WHERE
      1                        = 1
    AND rt.transaction_type    = 'RECEIVE'
    AND rsh.shipment_header_id = rsl.shipment_header_id
    AND rsl.shipment_header_id = rt.shipment_header_id(+)
    AND rsl.shipment_line_id   = rt.shipment_line_id(  +) )
  ,COST_DETAILS AS
  (
    SELECT
      CostOrganizationVPEO.COST_ORG_NAME
      , CostBookBPEO.COST_BOOK_CODE
      , CstStandardCostDetailsPEO.UNIT_COST
      , CostElementBPEO.COST_ELEMENT_TYPE
      ,ValuationUnitBPEO.VAL_UNIT_CODE
      ,CstStandardCostPEO.UOM_CODE
      ,CstStandardCostPEO.INVENTORY_ITEM_ID
    FROM
      CST_STD_COSTS CstStandardCostPEO
      , CST_STD_COST_DETAILS CstStandardCostDetailsPEO
      , CST_COST_ELEMENTS_B CostElementBPEO
      , CST_COST_ORG_PARAMETERS CostOrgParametersPEO
      ,CST_COST_ORG_BOOKS CostOrgBookPEO
      , CST_COST_BOOKS_B CostBookBPEO
      , CST_COST_ORGS_V CostOrganizationVPEO
      ,CST_VAL_UNITS_B ValuationUnitBPEO
    WHERE
      CstStandardCostPEO.STD_COST_ID              = CstStandardCostDetailsPEO.STD_COST_ID(+)
    AND CstStandardCostDetailsPEO.COST_ELEMENT_ID = CostElementBPEO.COST_ELEMENT_ID(      +)
    AND CstStandardCostPEO.COST_ORG_ID            = CostOrgParametersPEO.COST_ORG_ID(     +)
    AND CostOrgBookPEO.COST_BOOK_ID               = CostBookBPEO.COST_BOOK_ID
    AND CostOrgBookPEO.COST_ORG_ID                = CostOrganizationVPEO.COST_ORG_ID
    AND CstStandardCostPEO.COST_ORG_ID            = CostOrgBookPEO.COST_ORG_ID(  +)
    AND CstStandardCostPEO.COST_BOOK_ID           = CostOrgBookPEO.COST_BOOK_ID( +)
    AND CstStandardCostPEO.VAL_UNIT_ID            =ValuationUnitBPEO.VAL_UNIT_ID(+)
      -- AND  CstStandardCostPEO.INVENTORY_ITEM_ID = 100000003206779.000000
      -- AND CostOrgParametersPEO.VALIDATION_ORGANIZATION_ID= 300000002649432
    AND CostElementBPEO.cost_element_type = 'MATERIAL' )
select
  main.*
  ,(nvl(main.Oracle_PPV,0)+nvl(Oracle_IPV,0))Total_cost
  ,(main.Oracle_PPV       /100) PPV_percent
from
  (
    SELECT
      pd.po_creation_date
      , pd.po_number
      , pd.LINE_NUM PO_Line_Number
      , pd.po_price
      , pd.po_quantity
      , pd.uom_for_po
      , pd.po_amount
      , PD.item_number item_name
      , PD.description item_description
      , PD.vendor_number
      , PD.vendor_name
      , PD.item_class
      , PD.CURRENCY_CODE
      , PD.Procurement_BU
      , ivd.invoice_num invoice_number
      , ivd.quantity_invoiced invoiced_qty
      , ivd.unit_price invoice_price
      , ivd.invoice_currency_code
      , ivd.invoice_total_cost
      , ivd.voucher_num voucher_number
      , rd.rec_quantity               AS receipt_quantity
      , rd.rec_quantity * pd.po_price  AS receipt_value
      , rd.rec_quantity*CD.UNIT_COST AS receipt_value_bmc
      , rd.receipt_number
      , rd.shipment_number
      , rd.rec_primary_quantity
      , CD.COST_ORG_NAME   AS cost_organization
      , CD.COST_BOOK_CODE AS cost_book
      , CD.UNIT_COST      AS budgeted_material_cost
      , CD.COST_ELEMENT_TYPE
      , CD.VAL_UNIT_CODE AS valuation_unit
      ,CD.UOM_CODE      AS budgeted_material_cost_uom
      ,((pd.po_price- NVL(CD.UNIT_COST,0))*rec_quantity)Oracle_PPV
      ,((pd.po_price-NVL(ivd.unit_price,0))* ivd.quantity_invoiced)Oracle_IPV
    FROM
      PO_DETAILS pd
      , receipt_details RD
      , INVOICE_DETAILS ivd
      ,COST_DETAILS CD
    WHERE
      1                       =1
    AND PD.po_distribution_id = ivd.po_distribution_id(+)
    and PD.line_location_id   =rd.po_line_location_id( +)
    AND PD.ITEM_ID            =CD.INVENTORY_ITEM_ID(   +)
    --AND PD.PO_NUMBER          ='RPO100017'
  )main
WHERE
  1=1
AND (
    cost_organization IN (:p_business_unit )
  OR COALESCE(:p_business_unit, NULL) IS NULL )
AND (
    (
      trunc(po_creation_date)) BETWEEN nvl(:p_start_date, trunc(po_creation_date))
  AND nvl(:p_end_date, trunc(po_creation_date)) )