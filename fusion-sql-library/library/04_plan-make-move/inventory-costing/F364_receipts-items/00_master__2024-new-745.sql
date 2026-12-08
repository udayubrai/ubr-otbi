-- ============================================================
-- REPORT  : Receipts Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_VL, CST_COST_ELEMENTS_VL, CST_COST_ORGS_V, CST_INV_TRANSACTIONS, CST_LAYER_COSTS, CST_TRANSACTIONS, CST_VAL_UNITS_VL, EGP_SYSTEM_ITEMS_B, INV_MATERIAL_TXNS, INV_ORG_PARAMETERS, INV_TRANSACTION_TYPES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 745.sql (last saved 2025-07-28)
-- FAMILY  : F364 (master)
-- TAGS    : receipts, items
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
              ,EGP_SYSTEM_ITEMS_B ESI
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
              -- AND ESI.ITEM_NUMBER in ('AG301'
              -- , 'XSKOP1SP')
              -- AND ESI.ITEM_NUMBER          in  ('AG301')
              -- AND ESI.ITEM_NUMBER          in  ( 'XSKOP1SP')
            AND UPPER(CCOV.COST_ORG_NAME)  = 'SN US OPS COST ORG'
            AND UPPER(CCBV.COST_BOOK_CODE) = 'SN US OPS COST BOOK' )
        WHERE
          1=1
          -- AND   ROWNUMBER =1
        AND Unit_Cost <>0 )
    WHERE
      1           =1
    AND ROWNUMBER =1)
  , Cost_Element_Details AS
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
      ,PT.TXN_SOURCE_DOC_NUMBER
      ,PT.TRANSACTION_ID
      ,PT.TRANSACTION_DATE
      , PT.INVENTORY_ITEM_ID
      , PT.COST_ORG_ID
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
  ,TRANSACTION_TYPE AS
  (
    SELECT
      TRANSACTION_TYPE_NAME
      ,DESCRIPTION
      ,TRANSACTION_TYPE_ID
    FROM
      INV_TRANSACTION_TYPES_VL
    WHERE
      1 =1
    AND upper(TRANSACTION_TYPE_NAME) IN ('D2C RETURN'
                                        , 'ACCOUNT ALIAS RECEIPT')----
  )---
  , Main_Base AS
  (
    SELECT
      *
    FROM
      (
        SELECT
          CCOV.COST_ORG_NAME Cost_Organization
          ,iop.organization_code Organization
          ,CT.TXN_SOURCE_DOC_NUMBER Transaction_Number
          ,CLC.TRANSACTION_ID Transaction_ID
          ,TT.TRANSACTION_TYPE_NAME Transaction_Type
          ,ESI.ITEM_NUMBER Item
          ,imt.TRANSACTION_QUANTITY Quantity
          ,imt.SUBINVENTORY_CODE Sub_Inventory
          ,CCEV.COST_ELEMENT_CODE Item_Cost_Element
          -- ,SUM(Unit_Cost) Item_Cost
          ,CT.TRANSACTION_DATE Transaction_Date
          ,CVUV.VAL_UNIT_CODE Valuation_Unit
          ,CCEV.COST_ELEMENT_CODE Cost_Element
          , sum(CLC.Unit_Cost) over
                                    (
                                      partition by CLC.TRANSACTION_ID
                                        , CCEV.COST_ELEMENT_ID
                                    )
          Item_Cost
          ,CT.INVENTORY_ITEM_ID
          ,CLC.COST_ORG_ID
        FROM
          CST_LAYER_COSTS CLC
          ,CST_COST_ORGS_V CCOV
          ,CST_COST_ELEMENTS_VL CCEV
          ,CST_VAL_UNITS_VL CVUV
          ,CST_TRANSACTIONS CT
          ,EGP_SYSTEM_ITEMS_B ESI
          , TRANSACTION_TYPE TT
          ,CST_COST_BOOKS_vl CCBV
          , cst_inv_transactions cit
          , inv_material_txns imt
          , Inv_org_parameters iop
        WHERE
          1                               =1
		  AND UPPER(CLC.COST_TRANSACTION_TYPE)='RECEIPT'
        AND CLC.COST_ORG_ID               = CCOV.COST_ORG_ID
        AND CLC.COST_ELEMENT_ID           = CCEV.COST_ELEMENT_ID
        AND CLC.VAL_UNIT_ID               = CVUV.VAL_UNIT_ID
        AND CLC.TRANSACTION_ID            = CT.TRANSACTION_ID
        AND CT.INVENTORY_ITEM_ID          = ESI.INVENTORY_ITEM_ID
        AND CT.INVENTORY_ORG_ID           = ESI.ORGANIZATION_ID
        AND cit.external_system_ref_id    = imt.transaction_id
        AND cit.EXTERNAL_SYSTEM_REFERENCE = 'FUSION'
        AND ct.cst_inv_transaction_id     = cit.cst_inv_transaction_id
        AND UPPER(CCOV.COST_ORG_NAME)     = 'SN US OPS COST ORG'
        AND UPPER(CCBV.COST_BOOK_CODE)    = 'SN US OPS COST BOOK'
        AND CLC.COST_BOOK_ID              = CCBV.COST_BOOK_ID
        AND TT.TRANSACTION_TYPE_ID        = IMT.TRANSACTION_TYPE_ID
        and ESI.ORGANIZATION_ID           = iop.organization_id
        /* GROUP BY
        CCOV.COST_ORG_NAME
        ,ESI.ORGANIZATION_CODE
        ,CT.TXN_SOURCE_DOC_NUMBER
        ,CLC.TRANSACTION_ID
        ,TT.TRANSACTION_TYPE_NAME
        ,ESI.ITEM_NUMBER
        ,imt.TRANSACTION_QUANTITY
        ,imt.SUBINVENTORY_CODE
        ,CCEV.COST_ELEMENT_CODE
        ,CT.TRANSACTION_DATE
        ,CVUV.VAL_UNIT_CODE
        ,CCEV.COST_ELEMENT_CODE
        ,CT.INVENTORY_ITEM_ID
        ,CLC.COST_ORG_ID  */
      )
    where
      Item_Cost=0 )
SELECT
  MB.Cost_Organization
  , MB.Organization
  , MB.Transaction_Type
  , MB.Transaction_ID
  , MB.Item
  , MB.Quantity
  , MB.Sub_Inventory
  , MB.Item_Cost
  , MB.Valuation_Unit
  , MB.Transaction_Number
  , MB.Item_Cost_Element
  , MB.TRANSACTION_DATE
  , CED.NEW_Unit_Cost Unit_Cost
  , CED.Cost_Element
FROM
  Main_Base MB
  , Cost_Element_Details CED
WHERE
  1                      =1
AND MB.INVENTORY_ITEM_ID = CED.INVENTORY_ITEM_ID
AND MB.COST_ORG_ID       = CED.COST_ORG_ID
order by
  MB.Transaction_Number