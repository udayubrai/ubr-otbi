-- ============================================================
-- REPORT  : Onhand Receiving (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_VL, CST_COST_ELEMENTS_B, CST_COST_ORG_BOOKS, CST_COST_ORGS_V, CST_INTR_ONHAND_DETAILS, CST_INTR_ONHAND_VALUATIONS, EGP_CATEGORIES_VL, EGP_DEFAULT_CATEGORY_SETS, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, GL_LEDGERS, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL
-- PARAMS  : :P_CATEGORY_FROM, :P_CATEGORY_TO, :P_COST_BOOK_ID, :P_COST_ORG_ID, :P_COST_SUMMARIZATION, :P_FROM_ORGANIZATION_CODE, :P_INCLUDE_ZERO_COST, :P_ITEM_FROM, :P_ITEM_TO, :P_ITEM_TYPE, :P_PERIOD_NAME, :P_TO_ORGANIZATION_CODE, :P_TRANSACTION_FLOW_TYPE, :P_VALUATION_BASIS, :P_VALUATION_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 30@2024-11-18_143059 (last saved 2025-07-28)
-- FAMILY  : F353 (master)
-- TAGS    : onhand, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  *
FROM
  (
    WITH iod AS
      (
        SELECT
          p.organization_id
          , p.legal_entity_id legal_entity
          , hou.name organization_name
          , p.organization_code
        FROM
          hr_all_organization_units_x hou
          , inv_org_parameters p
        WHERE
          p.organization_id = hou.organization_id )
      , flv AS
      (
        SELECT
          lookup_type
          , lookup_code
          , meaning
        FROM
          fnd_lookup_values_vl )
      , a AS
      (
        SELECT
          cost_org_id
            , cost_book_id
            , period_name
            , inventory_org_id
            , inventory_item_id
            , - 1 cost_element_id
            , 'All' cost_element_code
            , 'All' cost_element_type
            , decode(cmr_rcv_quantity
            , 0, onhand_value
              , decode(quantity_onhand
                  , 0, onhand_value
                    ,(onhand_value / quantity_onhand )) *(quantity_onhand + cmr_rcv_quantity)) onhand_value
            , decode(acctd_cmr_rcv_quantity
            , 0, acctd_onhand_value
              , decode(nvl(acctd_quantity_onhand, 0)
                  , 0, acctd_onhand_value
                    ,(acctd_onhand_value / acctd_quantity_onhand)) *(acctd_quantity_onhand + nvl(acctd_cmr_rcv_quantity, 0))) acctd_onhand_value
                         , uom_code
                         , currency_code
                         , quantity_onhand + nvl(cmr_rcv_quantity, 0) quantity_onhand
                         , 0 summary_qty_onhand
                         , acctd_quantity_onhand + nvl(acctd_cmr_rcv_quantity, 0) acctd_quantity_onhand
                         , ship_from_inv_org_id
                         , ship_to_inv_org_id
                         , transaction_flow_type
                         , expense_transaction_flag
                         , accounted_flag
                         , txn_source_ref_doc_number
                         , txn_source_doc_number
                         , txn_source_doc_type
                         , txn_source_ref_doc_type
                         , consigned_flag
                         , decode(consigned_flag
                         , 'Y', 'CONSIGNED'
              , 'N'      , decode(expense_transaction_flag
                  , 'Y'  , 'EXPENSE'
                    , 'N', 'ASSET')) valuation_type
        FROM
          cst_intr_onhand_valuations caod
        WHERE
          nvl(:p_cost_summarization, 'Y') = 'Y'
        AND caod.period_name              = :p_period_name
        AND caod.cost_org_id              = :p_cost_org_id
        AND caod.cost_book_id             = :p_cost_book_id
        AND (
            :p_valuation_type IS NULL
          OR (
              (
                :p_valuation_type          = 'ORA_ASSET'
              AND expense_transaction_flag = 'N'
              AND consigned_flag           = 'N' )
            OR (
                :p_valuation_type          = 'ORA_EXPENSE'
              AND expense_transaction_flag = 'Y'
              AND consigned_flag           = 'N' )
            OR (
                :p_valuation_type = 'ORA_CONSIGNED'
              AND consigned_flag  = 'Y' )
            OR (
                :p_valuation_type = 'ORA_ASSETANDEXPENSE'
              AND consigned_flag  = 'N' ) ) )
        AND (
            :p_transaction_flow_type IS NULL
          OR :p_transaction_flow_type = 'All'
          OR (
              :p_transaction_flow_type <> 'All'
            AND transaction_flow_type  = :p_transaction_flow_type ) )
        AND (
            (
              nvl(:p_include_zero_cost, 'Y') = 'Y' )
          OR (
              :p_include_zero_cost = 'N'
            AND onhand_value       <> 0 ) )
        
        UNION ALL
        
        SELECT
          caod.cost_org_id
            , caod.cost_book_id
            , caod.period_name
            , caod.inventory_org_id
            , caod.inventory_item_id
            , caod.cost_element_id
            , ce.cost_element_code
            , ce.cost_element_type
            , decode(cmr_rcv_quantity
            , 0, onhand_value
              , decode(quantity_onhand
                  , 0, onhand_value
                    ,(onhand_value / quantity_onhand )) *(quantity_onhand + cmr_rcv_quantity)) onhand_value
            , decode(acctd_cmr_rcv_quantity
            , 0, acctd_onhand_value
              , decode(nvl(acctd_quantity_onhand, 0)
                  , 0, acctd_onhand_value
                    ,(acctd_onhand_value / acctd_quantity_onhand)) *(acctd_quantity_onhand + nvl(acctd_cmr_rcv_quantity, 0))) acctd_onhand_value
                         , uom_code
                         , currency_code
                         , quantity_onhand + nvl(cmr_rcv_quantity, 0) quantity_onhand
                         , m.summary_qty_onhand
                         , acctd_quantity_onhand + nvl(acctd_cmr_rcv_quantity, 0) acctd_quantity_onhand
                         , ship_from_inv_org_id
                         , ship_to_inv_org_id
                         , transaction_flow_type
                         , expense_transaction_flag
                         , accounted_flag
                         , txn_source_ref_doc_number
                         , txn_source_doc_number
                         , txn_source_doc_type
                         , txn_source_ref_doc_type
                         , caod.consigned_flag
                         , decode(caod.consigned_flag
                         , 'Y', 'CONSIGNED'
              , 'N'      , decode(expense_transaction_flag
                  , 'Y'  , 'EXPENSE'
                    , 'N', 'ASSET')) valuation_type
        FROM
          cst_intr_onhand_details caod
          , cst_cost_elements_b ce
          , (
            SELECT
              m.cost_org_id
                               , m.cost_book_id
                               , m.period_name
                               , m.inventory_org_id
                               , m.inventory_item_id
                               , m.consigned_flag
                               , decode(:p_valuation_basis
                               , 'Costed', SUM(quantity_onhand + nvl(cmr_rcv_quantity, 0))
                  , 'Accounted', SUM(acctd_quantity_onhand     + nvl(acctd_cmr_rcv_quantity, 0))) summary_qty_onhand
            FROM
              cst_intr_onhand_valuations m
            WHERE
              m.period_name    = :p_period_name
            AND m.cost_org_id  = :p_cost_org_id
            AND m.cost_book_id = :p_cost_book_id
            GROUP BY
              m.cost_org_id
              , m.cost_book_id
              , m.period_name
              , m.inventory_org_id
              , m.inventory_item_id
              , m.consigned_flag ) m
        WHERE
          nvl(:p_cost_summarization, 'Y') = 'N'
        AND caod.cost_element_id          = ce.cost_element_id
        AND caod.period_name              = :p_period_name
        AND caod.cost_org_id              = :p_cost_org_id
        AND caod.cost_book_id             = :p_cost_book_id
        AND m.period_name                 = caod.period_name
        AND m.cost_org_id                 = caod.cost_org_id
        AND m.cost_book_id                = caod.cost_book_id
        AND m.inventory_org_id            = caod.inventory_org_id
        AND m.inventory_item_id           = caod.inventory_item_id
        AND m.consigned_flag              = caod.consigned_flag
        AND (
            :p_valuation_type IS NULL
          OR (
              (
                :p_valuation_type          = 'ORA_ASSET'
              AND expense_transaction_flag = 'N'
              AND caod.consigned_flag      = 'N' )
            OR (
                :p_valuation_type          = 'ORA_EXPENSE'
              AND expense_transaction_flag = 'Y'
              AND caod.consigned_flag      = 'N' )
            OR (
                :p_valuation_type     = 'ORA_CONSIGNED'
              AND caod.consigned_flag = 'Y' )
            OR (
                :p_valuation_type     = 'ORA_ASSETANDEXPENSE'
              AND caod.consigned_flag = 'N' ) ) )
        AND (
            :p_transaction_flow_type IS NULL
          OR :p_transaction_flow_type = 'All'
          OR (
              :p_transaction_flow_type <> 'All'
            AND transaction_flow_type  = :p_transaction_flow_type ) )
        AND (
            (
              nvl(:p_include_zero_cost, 'Y') = 'Y' )
          OR (
              :p_include_zero_cost = 'N'
            AND onhand_value       <> 0 ) ) )
      , ec AS
      (
        SELECT
          eic.inventory_item_id
          , eic.category_id
          , eic.organization_id
          , ecv.category_name
          , ecv.category_code
        FROM
          egp_item_categories eic
          , egp_default_category_sets edc
          , egp_categories_vl ecv
        WHERE
          eic.category_set_id      = edc.category_set_id
        AND edc.functional_area_id = 5
        AND eic.category_id        = ecv.category_id )
    SELECT
      co.cost_org_name
                       , a.cost_org_id
                       , cb.cost_book_code
                       , a.cost_book_id
                       , flsrcdoctype.meaning txn_source_doc_type
                       , txn_source_doc_number
                       , flsrcrefdoctype.meaning txn_source_ref_doc_type
                       , txn_source_ref_doc_number
                       , from_iod.organization_name ship_from_org_name
                       , from_iod.organization_code ship_from_org_code
                       , a.ship_from_inv_org_id
                       , to_iod.organization_name ship_to_org_name
                       , to_iod.organization_code ship_to_org_code
                       , a.ship_to_inv_org_id
                       , fltxnflowtype.meaning transaction_flow_type
                       , iod.organization_name AS inv_org_name
                       , iod.organization_code AS inv_org_code
                       , a.inventory_org_id
                       , ec.category_code
                       , ec.category_name
                       , ec.category_id
                       , et.item_number AS item_code
                       , et.description AS item_description
                       , a.inventory_item_id
                       , decode(:p_valuation_basis
                       , 'Costed',(a.quantity_onhand)
          , 'Accounted',(a.acctd_quantity_onhand)) quantity_onhand
      , a.summary_qty_onhand summary_quantity_onhand
                       , decode(:p_valuation_basis
                       , 'Costed',(a.onhand_value)
          , 'Accounted',(a.acctd_onhand_value)) intransit_amount
      , a.currency_code AS functional_currency
              , uom.unit_of_measure uom_code
              , a.expense_transaction_flag
              , a.cost_element_id
              , a.cost_element_code
              , a.cost_element_type
              , a.period_name
              , flvitemtype.meaning item_type
              , gl.name AS ledger_name
              , ccob.ledger_id
              , iod.legal_entity
              , flvalstrtype.meaning valuation_type
              , a.quantity_onhand costed_quantity_onhand
              , a.acctd_quantity_onhand accounted_quantity_onhand
              , a.onhand_value costed_intransit_amount
              , a.acctd_onhand_value accounted_intransit_amount
              , DECODE( :p_valuation_basis
              ,'Costed', DECODE(quantity_onhand
            ,0,'Y'
              ,'N')
                 , 'Accounted', DECODE(acctd_quantity_onhand
              , 0,'Y'
                ,'N') ) ignore_row
				, a.onhand_value/a.quantity_onhand costed_unit_price
    FROM
      a
      , cst_cost_books_vl cb
      , cst_cost_orgs_v co
      , egp_system_items_vl et
      , ec
      , cst_cost_org_books ccob
      , gl_ledgers gl
      , iod
      , inv_units_of_measure_vl uom
      , iod from_iod
      , iod to_iod
      , flv flsrcdoctype
      , flv flsrcrefdoctype
      , flv flvalstrtype
      , flv fltxnflowtype
      , flv flvitemtype
    WHERE
      a.cost_book_id = cb.cost_book_id
    AND et.item_number BETWEEN nvl(:p_item_from, et.item_number)
    AND nvl(:p_item_to, et.item_number)
    AND (
        (
          :p_category_from IS NULL )
      OR ec.category_name BETWEEN nvl(:p_category_from, ec.category_name)
      AND nvl(:p_category_to, ec.category_name) )
    AND (
        (
          :p_item_type IS NULL )
      OR et.item_type          = :p_item_type )
    AND a.cost_org_id          = co.cost_org_id
    AND a.cost_org_id          = ccob.cost_org_id
    AND a.cost_book_id         = ccob.cost_book_id
    AND ccob.ledger_id         = gl.ledger_id (+)
    AND a.inventory_item_id    = et.inventory_item_id
    AND a.inventory_org_id     = et.organization_id
    AND a.inventory_item_id    = ec.inventory_item_id (+)
    AND a.inventory_org_id     = ec.organization_id (  +)
    AND a.inventory_org_id     = iod.organization_id
    AND a.ship_from_inv_org_id = from_iod.organization_id
    AND a.ship_to_inv_org_id   = to_iod.organization_id
    AND (
        :p_from_organization_code IS NULL
      OR from_iod.organization_code = :p_from_organization_code )
    AND (
        :p_to_organization_code IS NULL
      OR to_iod.organization_code   = :p_to_organization_code )
    AND a.uom_code                  = uom.uom_code (+)
    AND flsrcdoctype.lookup_type    = 'ORA_CST_DOC_FLOW_TYPES'
    AND flsrcdoctype.lookup_code    = a.txn_source_doc_type
    AND flsrcrefdoctype.lookup_type = 'ORA_CST_DOC_FLOW_TYPES'
    AND flsrcrefdoctype.lookup_code = a.txn_source_ref_doc_type
    AND flvalstrtype.lookup_type    = 'CST_VALUATION_STRUCTURE_TYPES'
    AND flvalstrtype.lookup_code    = a.valuation_type
    AND flvitemtype.lookup_type (+) = 'EGP_ITEM_TYPE'
    AND flvitemtype.lookup_code (+) = et.item_type
    AND fltxnflowtype.lookup_type   = 'ORA_CST_TRANSACTION_FLOW_TYPES'
    AND fltxnflowtype.lookup_code IN (4,7
                                     ,13,14)
    AND fltxnflowtype.lookup_code                               = a.transaction_flow_type
    AND NVL(a.quantity_onhand,0)+NVL(a.acctd_quantity_onhand,0) <> 0 ) fq