-- ============================================================
-- REPORT  : Onhand Assets (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COSTED_INTR_BIP_V, CST_PERIOD_STATUSES
-- PARAMS  : :P_AS_OF_DATE, :P_CATEGORY_FROM, :P_CATEGORY_TO, :P_COST_BOOK_ID, :P_COST_ORG_ID, :P_ITEM_FROM, :P_ITEM_TO, :P_SOURCE_DOC_NUMBER, :P_TXN_FLOW_TYPE, :P_TXN_OP, :P_VALUATION_TYPE, :P_VALUE_BASIS
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 215.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand, assets
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  v.ledger_name                                                  AS ledger_name
, v.cost_org_name                                                AS cost_org_name
, v.cost_book_code                                               AS cost_book_code
, v.transaction_flow_type                                           transaction_flow_type
, v.txn_source_doc_type                                          AS txn_source_doc_type
, v.txn_source_doc_number                                        AS txn_source_doc_number
, v.inv_org_name                                                 AS inv_org_name
, v.transfer_org_name                                            AS transfer_org_name
, v.item_number                                                  AS item_number
, concat(v.txn_source_ref_doc_type, v.txn_source_ref_doc_number) AS shipment_info
, NULL                                                           as event_type_code
, v.ONHAND_QUANTITY                                              AS QUANTITY
, v.onhand_value/DECODE(nvl(v.onhand_quantity, 0)
                        , 0, 1
                        , v.onhand_quantity)    unit_cost
, v.ONHAND_VALUE                             AS value
, v.functional_currency
, v.cost_element_id
, v.cost_element_code
, v.cost_element_type
, cp.period_name AS accounting_period
, v.inventory_item_id
, v.description
, v.category_code
, v.category_name
, v.category_set_name
, v.uom_code
, DECODE(v.expense_transaction_flag
         ,'Y','EXPENSE'
         ,'N','ASSET'
         ,'CONSIGNED')    expense_transaction_flag
, v.COST_METHOD_CODE   AS cost_method
, v.accounted_flag
from
  CST_COSTED_INTR_BIP_V v
, cst_period_statuses   cp
where
  NVL(:p_as_of_date, sysdate) BETWEEN cp.start_date AND cp.end_date
  AND v.cost_org_id  = :p_cost_org_id
  AND v.cost_book_id = :p_cost_book_id
  AND v.cost_org_id  = cp.cost_org_id
  AND v.cost_book_id = cp.cost_book_id
  AND NVL(:p_as_of_date, sysdate) BETWEEN v.snapshot_date AND v.eff_to_date
  AND v.item_number BETWEEN NVL(:p_item_from, v.item_number) AND NVL(:p_item_to, v.item_number)
  AND NVL(v.category_name,' ') BETWEEN NVL(:p_category_from, NVL(v.category_name,' ')) AND NVL(:p_category_to, NVL(v.category_name,'~'))
  and
  (
    :p_source_doc_number is null
    or v.txn_source_doc_number = :p_source_doc_number
  )
  AND
  (
    (
      :p_txn_flow_type IS NULL
    )
    OR
    (
      (
        :p_txn_flow_type = 'All'
      )
      OR
      (
        v.transaction_flow_type = :p_txn_flow_type
      )
    )
  )
  AND
  (
    (
      :p_valuation_type IS NULL
    )
    OR
    (
      :p_valuation_type IS NOT NULL
      AND
      (
        (
          :p_valuation_type    ='CONSIGNED'
          AND v.consigned_flag ='Y'
        )
        OR
        (
          v.expense_transaction_flag=DECODE(:p_valuation_type
                                            ,'EXPENSE','Y'
                                            ,'ASSET','N')
        )
      )
    )
  )
  AND
  (
    (
      (
        :p_value_basis ='Accounted'
      )
      AND
      (
        v.accounted_flag = 'F'
      )
    )
    OR
    (
      :p_value_basis = 'Costed'
    )
  )
  AND DECODE(:p_txn_op
             , 'N', DECODE(SIGN(ABS(v.onhand_value/DECODE(nvl(v.onhand_quantity, 0)
                                                          , 0, 1
                                                          , v.onhand_quantity))), 1, 1, 0)
             , 1) = 1