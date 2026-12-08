-- ============================================================
-- REPORT  : Receipts Invoices (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : AP_INVOICE_LINES_ALL, CMR_ACCR_RECONC_DTLS, CMR_ACCR_RECONC_HEADERS, CMR_AP_INVOICE_DTLS, CMR_AUTO_ACCRUAL_CLR_DTLS, CMR_PURCHASE_ORDER_DTLS, CMR_RCV_TRANSACTIONS, CST_COST_BOOKS_B, CST_COST_ELEMENTS_B, CST_COST_ORG_BOOKS, CST_COST_ORG_PARAMETERS, CST_COST_ORGS_V, CST_STD_COST_DETAILS, CST_STD_COSTS, CST_VAL_UNITS_B, FUN_ALL_BUSINESS_UNITS_V, PO_NUMBER, POZ_SUPPLIERS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 317@2025-02-12_110614 (last saved 2026-11-25)
-- FAMILY  : F356 (master)
-- TAGS    : receipts, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH RECEIPT_DETAILS AS
  (
    SELECT
      card.cmr_accr_reconc_header_id
      , crt.receipt_number
      , SUM(crt.TRANSACTION_QUANTITY)TRANSACTION_QUANTITY
      , TRUNC(crt.TRANSACTION_DATE)TRANSACTION_DATE
      --crt.rcv_parent_transaction_id
    from
      cmr_rcv_transactions crt
      , cmr_accr_reconc_dtls card
    WHERE
      card.cmr_rcv_transaction_id =crt.cmr_rcv_transaction_id
    AND CRT.INVENTORY_ITEM_ID IS NOT NULL
    GROUP BY
      card.cmr_accr_reconc_header_id
      , crt.receipt_number
      , TRUNC(crt.TRANSACTION_DATE) )   ----
  ---
  , INVOICE_DETAILS AS
  (
    SELECT
      card.cmr_accr_reconc_header_id
      , caid.invoice_number
      , caid.invoice_qty
      , caid.invoice_amt
      , caid.invoice_line_number
      , caid.invoice_id
    from
      cmr_accr_reconc_dtls card
      , cmr_ap_invoice_dtls caid
    WHERE
      card.invoice_distribution_id =caid.external_system_ref_id )
select DISTINCT
  esiv.item_number
  ,esiv.description
  ,esiv.inventory_item_id
  ,b.inventory_item_id po_inv_id
  ,b.bu_name
  ,b.po_number
  ,b.line_number
  ,to_date(b.Need_by_Date, 'DD/MM/YYYY HH24:MI:SS') need_by_date
  ,b.po_quantity
  ,b.Po_Amount
  ,b.po_price
  ,b.receipt_number
  ,b.Receipt_Qyt
  ,b.Receipt_Date
  ,Receipt_Amount
  ,b.supplier
  ,b.Supplier_ID
  ,b.invoice_number
  ,b.invoice_qty
  ,b.invoice_amt
  ,b.item_cost
  ,b.amounts_cleared
  ,b.invoice_price
  ,b.accr_reconc_header_creation_date
  ,b.cmr_po_distribution_id
  , b.schedule_status
  ,b.cmr_accr_reconc_header_id
  ,b.legal_entity_id
  , (b.Receipt_Qyt       * b.item_cost) receipt_amt_unit_cost
  ,NVL(NVL(b.po_price,0) - NVL((NVL(b.item_cost,0) * NVL(b.Receipt_Qyt,0)),0),0) AS PPV
  --,NVL((NVL(Po_Amount,0)) - (NVL(c.item_cost,0) * NVL(Po_QUANTITY,0),0)), 0) AS PPV
  ,
  CASE
  WHEN
    b.invoice_number IS NOT NULL
  THEN
    NVL(NVL(invoice_amt,0) - NVL(Po_Amount,0), 0)
  ELSE
    NULL
  END                                                                          AS IPV
  ,NVL(NVL(Receipt_Qyt,0) - NVL(invoice_qty,0), 0)                             AS APL_QTY
  ,NVL(NVL(po_price,0)    * NVL(NVL(Receipt_Qyt,0) - NVL(invoice_qty,0), 0),0) AS APL_Amt
from
  (
    SELECT
      crs.cmr_accr_reconc_header_id
      , fabuv.bu_name
      , cpod.po_number
      , cpod.line_number
      , cpod.quantity_ordered-cpod.quantity_cancelled po_quantity
      , TO_CHAR(cpod.need_by_date,'DD-MM-YYYY') Need_by_Date
      ,
      --cpod.AMOUNT_ORDERED Po_Amount,
      ( (cpod.quantity_ordered-cpod.quantity_cancelled) * cpod.price) Po_Amount
      , cpod.price po_price
      , crs.INVENTORY_ORGANIZATION_ID deliver_to_inventory_org_id
      , cpod.vendor_id
      , cpod.vendor_site_id
      , cpod.inventory_item_id
      , cpod.category_id
      , crs.accrual_account_id
      , crs.sold_to_business_unit_id
      , crs.cmr_po_distribution_id
      ,
      --  card.cmr_rcv_transaction_id receiving_transaction_id,
      -- card.invoice_distribution_id,
      caid.invoice_number
      , caid.invoice_qty
      , caid.invoice_amt
      , crt.receipt_number
      , crt.TRANSACTION_QUANTITY Receipt_Qyt
      , crt.TRANSACTION_DATE Receipt_Date
      , (crt.TRANSACTION_QUANTITY * cpod.price) Receipt_Amount
      , psv.vendor_name supplier
      , psv.SEGMENT1 Supplier_ID
      , crs.creation_date accr_reconc_header_creation_date
      , cpod.schedule_status
      , (
        SELECT
          unit_price
        FROM
          ap_invoice_lines_all
        WHERE
          invoice_id    = caid.invoice_id
        AND line_number = caid.invoice_line_number) invoice_price
      , NVl((
        SELECT
          accrual_clr_amt
        FROM
          cmr_auto_accrual_clr_dtls
        WHERE
          cmr_po_distribution_id = cpod.cmr_po_distribution_id
        and active_flag          = 'Y'),0) amounts_cleared
      , fabuv.legal_entity_id
      /*(SELECT DISTINCT csc.total_cost
      FROM
      cst_std_costs csc,
      cst_cost_orgs_v cco
      WHERE csc.cost_org_id = cco.cost_org_id
      AND   TRUNC(SYSDATE) BETWEEN csc.EFFECTIVE_START_DATE AND csc.EFFECTIVE_END_DATE
      AND csc.status_code = 'PUBLISHED'
      AND cco.legal_entity_id = fabuv.legal_entity_id
      AND csc.inventory_item_id  = crs.inventory_item_id) item_cost*/
      /* (
      SELECT DISTINCT
      cich.material_cost
      FROM
      cst_item_cost_history_v cich
      WHERE
      reference_type      = 'PO'
      AND reference_number  = cpod.po_number
      AND inventory_item_id = cpod.inventory_item_id
      AND cost_date         =
      (
      SELECT
      MAX(cost_date)
      FROM
      cst_item_cost_history_v cich
      WHERE
      reference_type      = 'PO'
      AND reference_number  = cpod.po_number
      AND inventory_item_id = cpod.inventory_item_id)) item_cost */
      , (
        SELECT
          CstStandardCostDetailsPEO.UNIT_COST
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
        AND CstStandardCostPEO.COST_ORG_ID            = CostOrgBookPEO.COST_ORG_ID(   +)
        AND CstStandardCostPEO.COST_BOOK_ID           = CostOrgBookPEO.COST_BOOK_ID(  +)
        AND CstStandardCostPEO.VAL_UNIT_ID            = ValuationUnitBPEO.VAL_UNIT_ID(+)
        AND CstStandardCostPEO.INVENTORY_ITEM_ID      = cpod.inventory_item_id
        AND ROWNUM                                    = 1
          -- AND  CstStandardCostPEO.INVENTORY_ITEM_ID = 100000003206779.000000
          -- AND CostOrgParametersPEO.VALIDATION_ORGANIZATION_ID= 300000002649432
        AND CostElementBPEO.cost_element_type = 'MATERIAL' )item_cost
    FROM
      cmr_purchase_order_dtls cpod
      , poz_suppliers_v psv
      ,
      -- cmr_rcv_transactions crt,
      -- cmr_ap_invoice_dtls caid,
      RECEIPT_DETAILS crt
      , INVOICE_DETAILS caid
      , fun_all_business_units_v fabuv
      , cmr_accr_reconc_headers crs
    WHERE
      cpod.active_flag ='Y'
      /* Removed condition - cpod.accrue_on_receipt_flag ='Y' bug#25577752  */
    AND cpod.cmr_po_distribution_id =crs.cmr_po_distribution_id
    AND cpod.active_flag            = 'Y'
      -- AND card.cmr_rcv_transaction_id   =crt.cmr_rcv_transaction_id(+)
      -- AND card.invoice_distribution_id  =caid.external_system_ref_id(+)
      -- AND crs.cmr_accr_reconc_header_id =card.cmr_accr_reconc_header_id
    AND crt.cmr_accr_reconc_header_id( +) = crs.cmr_accr_reconc_header_id
    AND caid.cmr_accr_reconc_header_id(+) = crs.cmr_accr_reconc_header_id
    and cpod.vendor_id                    = psv.vendor_id
    AND fabuv.bu_id                       =crs.sold_to_business_unit_id
    -- AND crs.sold_to_business_unit_id =:p_business_unit_id
    --and cpod.po_number = 'NPO100019'
  ) b
  /*,
  ( SELECT
  DISTINCT  ROUND(csc.total_cost, 2) Item_Cost,
  csc.inventory_item_id
  FROM
  cst_std_costs csc
  ,CST_VAL_UNITS_VL val
  ,cst_cost_books_vl book
  WHERE 1=1
  AND book.cost_book_id = val.cost_book_id
  AND val.cost_book_id = csc.cost_book_id(+)
  AND val.VAL_UNIT_ID = csc.VAL_UNIT_ID(+)
  AND TRUNC(SYSDATE) BETWEEN EFFECTIVE_START_DATE AND EFFECTIVE_END_DATE
  AND csc.status_code = 'PUBLISHED'
  ) c*/
  ,egp_system_items_vl esiv
WHERE
  b.inventory_item_id             = esiv.inventory_item_id(+)
AND b.deliver_to_inventory_org_id = esiv.organization_id(  +)
  --AND c.inventory_item_id = esiv.inventory_item_id
-- AND b.schedule_status NOT IN ('CLOSED'
                             -- , 'CLOSED FOR INVOICING'
                             -- , 'CANCELED')
AND NVL(NVL(po_price,0)*NVL(NVL(Receipt_Qyt,0) - NVL(invoice_qty,0), 0),0) <> b.amounts_cleared
and b.po_number                                                            = 'RPO100053'
-- AND (
    -- (
      -- b.bu_name) IN (:P_BUSINESS_UNIT)
  -- OR COALESCE(:P_BUSINESS_UNIT, NULL) IS NULL )
-- AND (
    -- (
      -- b.supplier) IN (:P_SUPPLIER)
  -- OR COALESCE(:P_SUPPLIER, NULL) IS NULL )
-- AND (
    -- (
      -- b.po_number) IN (:P_PO_NUMBER)
  -- OR COALESCE(:P_PO_NUMBER, NULL) IS NULL )
-- AND (
    -- (
      -- esiv.item_number ) IN (:P_ITEM )
  -- OR COALESCE(:P_ITEM, NULL) IS NULL )
-- AND (
    -- (
      -- esiv.description ) IN (:P_DESCRIPTION )
  -- OR COALESCE(:P_DESCRIPTION, NULL) IS NULL )
-- AND TRUNC(accr_reconc_header_creation_date) BETWEEN :P_START_DATE AND :P_END_DATE