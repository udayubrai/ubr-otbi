-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_VL, CST_COST_ELEMENTS_VL, CST_COST_ORGS_V, CST_LAYER_COSTS, CST_TRANSACTIONS, CST_VAL_UNITS_VL, EGP_SYSTEM_ITEMS_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 670.sql (last saved 2025-07-28)
-- FAMILY  : F338 (variant)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Previous_Trx AS
  (
    SELECt
      *
    from
      (
        SELECT
          TXN_SOURCE_DOC_NUMBER
          ,TRANSACTION_ID
          ,TRANSACTION_DATE
          ,ROW_NUMBER() over
                             (
                               PARTITION BY INVENTORY_ITEM_ID
                                 , COST_ORG_ID
                               ORDER BY TRANSACTION_DATE DESC
                             )
          ROWNUMBER
          , INVENTORY_ITEM_ID
          , COST_ORG_ID
        FROM
          (
            SELECT
              -- COUNT(CT.TXN_SOURCE_DOC_NUMBER )
              CT.TXN_SOURCE_DOC_NUMBER
              ,CT.TRANSACTION_DATE
              ,CT.TRANSACTION_ID
              -- , CCBV.COST_BOOK_CODE
              , sum(CLC.Unit_Cost) over
                                        (
                                          partition by CLC.TRANSACTION_ID
                                        )
              Unit_Cost
              , ct.INVENTORY_ITEM_ID
              , clc.COST_ORG_ID
            FROM
              CST_LAYER_COSTS CLC
              ,CST_TRANSACTIONS CT
              ,EGP_SYSTEM_ITEMS_VL ESI
              ,CST_COST_BOOKS_vl CCBV
              ,CST_COST_ORGS_V CCOV
              -- ,Transaction_NUM TN
            WHERE
              CLC.TRANSACTION_ID     = CT.TRANSACTION_ID
            AND CT.INVENTORY_ITEM_ID = ESI.INVENTORY_ITEM_ID
            AND CT.INVENTORY_ORG_ID  = ESI.ORGANIZATION_ID
            AND CLC.COST_BOOK_ID     = CCBV.COST_BOOK_ID
            AND CLC.COST_ORG_ID      = CCOV.COST_ORG_ID
              -- AND CLC.Unit_Cost = 0
            AND ESI.ITEM_NUMBER in ('AG301'
                                   , 'XSKOP1SP')
              -- AND ESI.ITEM_NUMBER          in  ('AG301')
              -- AND ESI.ITEM_NUMBER          in  ( 'XSKOP1SP')
            AND UPPER(CCOV.COST_ORG_NAME)  = 'SN US OPS COST ORG'
            AND UPPER(CCBV.COST_BOOK_CODE) = 'SN US OPS COST BOOK'
            and CLC.Unit_Cost              != 0 )
        WHERE
          1=1
          -- AND   ROWNUMBER =1
        AND Unit_Cost <>0 )
    WHERE
      1           =1
    AND ROWNUMBER =1) Cost_Element_Details
  (
    SELECT DISTINCT
      CCEV.COST_ELEMENT_CODE Cost_Element
      -- , CLC.Unit_Cost
      , sum(CLC.Unit_Cost) over
                                (
                                  partition by CLC.TRANSACTION_ID
                                    , CCEV.COST_ELEMENT_ID
                                )
      NEW_Unit_Cost
    FROM
      CST_LAYER_COSTS CLC
      ,CST_COST_ORGS_V CCOV
      ,CST_COST_ELEMENTS_VL CCEV
      ,CST_VAL_UNITS_VL CVUV
      ,CST_TRANSACTIONS CT
      , Previous_Trx PT
    WHERE
      1                     =1
    AND CLC.COST_ORG_ID     = CCOV.COST_ORG_ID
    AND CLC.COST_ELEMENT_ID = CCEV.COST_ELEMENT_ID
    AND CLC.VAL_UNIT_ID     = CVUV.VAL_UNIT_ID
    AND CLC.TRANSACTION_ID  = CT.TRANSACTION_ID
    AND CT.TRANSACTION_ID   = PT.TRANSACTION_ID )