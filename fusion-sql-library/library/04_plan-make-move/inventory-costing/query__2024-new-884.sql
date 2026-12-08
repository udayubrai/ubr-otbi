-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_VL, CST_COST_ELEMENTS_B, CST_COST_ORGS_V, CST_LAYER_COSTS, CST_TRANSACTIONS
-- PARAMS  : :P_TRANSFER_ORDER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 884.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
      /*+ MATERIALIZE FULL PARALLEL(35) */
      clc.transaction_id
      , SUM(
        CASE
        WHEN
          CCEV.COST_ELEMENT_TYPE = 'MATERIAL'
        THEN
          ROUND(clc.UNIT_COST,6)
        else
          0
        end) FOB_Cost
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_TYPE = 'PROFIT_IN_INVENTORY'
        THEN
          ROUND(clc.UNIT_COST,6)*-1
        else
          0
        end) Markup
    from
      CST_LAYER_COSTS clc
      , CST_COST_ELEMENTS_B CCEV
      , CST_COST_BOOKS_vl CCBV
      , CST_COST_ORGS_V CCOV
      , CST_TRANSACTIONS CT
    where
      1                     =1
    AND CLC.COST_ELEMENT_ID = CCEV.COST_ELEMENT_ID
    and CCEV.COST_ELEMENT_TYPE in ( 'PROFIT_IN_INVENTORY'
                                  , 'MATERIAL')
    and CLC.COST_TRANSACTION_TYPE  <> 'ISSUE'
    AND UPPER(CCOV.COST_ORG_NAME)  = 'SN US OPS COST ORG'
    AND UPPER(CCBV.COST_BOOK_CODE) = 'SN US OPS COST BOOK'
    AND CLC.COST_BOOK_ID           = CCBV.COST_BOOK_ID
    AND CLC.COST_ORG_ID            = CCOV.COST_ORG_ID
    AND CLC.TRANSACTION_ID         = CT.TRANSACTION_ID(+)
    AND CT.TXN_SOURCE_REF_DOC_TYPE = 'TO'
    and CT.TXN_SOURCE_DOC_TYPE     = 'RCV'
    AND (
        CT.TXN_SOURCE_REF_DOC_NUMBER IN (:P_Transfer_ORDER )
      OR COALESCE(:P_Transfer_ORDER, NULL) IS NULL 
	  )
    group by
      CLC.transaction_id