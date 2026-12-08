-- ============================================================
-- REPORT  : Items Receipts (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_VL, CST_COST_ELEMENTS_VL, CST_COST_ORGS_V, CST_INV_TRANSACTIONS, CST_LAYER_COSTS, CST_TRANSACTIONS, CST_VAL_UNITS_VL, EGP_SYSTEM_ITEMS_VL, INV_MATERIAL_TXNS, INV_TRANSACTION_TYPES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 678.sql (last saved 2025-07-28)
-- FAMILY  : F340 (variant)
-- TAGS    : items, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with TRANSACTION_TYPE AS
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
                                        , 'ACCOUNT ALIAS RECEIPT') )
                                        , Main_Base AS
  (
    SELECT
      *
    FROM
      (
        SELECT
          CCOV.COST_ORG_NAME Cost_Organization
          ,ESI.ORGANIZATION_CODE Organization
          ,CT.TXN_SOURCE_DOC_NUMBER Transaction_Number
          ,CLC.TRANSACTION_ID Transaction_ID
          ,TT.TRANSACTION_TYPE_NAME Transaction_Type
          ,ESI.ITEM_NUMBER Item
          ,imt.TRANSACTION_QUANTITY Quantity
          ,imt.SUBINVENTORY_CODE Sub_Inventory
          ,CCEV.COST_ELEMENT_CODE Item_Cost_Element
          ,SUM(Unit_Cost) Item_Cost
          ,CT.TRANSACTION_DATE Transaction_Date
          ,CVUV.VAL_UNIT_CODE Valuation_Unit
          ,CCEV.COST_ELEMENT_CODE Cost_Element
          ,CT.INVENTORY_ITEM_ID
          ,CLC.COST_ORG_ID
        FROM
          CST_LAYER_COSTS CLC
          ,CST_COST_ORGS_V CCOV
          ,CST_COST_ELEMENTS_VL CCEV
          ,CST_VAL_UNITS_VL CVUV
          ,CST_TRANSACTIONS CT
          ,EGP_SYSTEM_ITEMS_VL ESI
          , TRANSACTION_TYPE TT
          ,CST_COST_BOOKS_vl CCBV
          , cst_inv_transactions cit
          , inv_material_txns imt
        WHERE
          1                               =1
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
          -- and CT.TXN_SOURCE_DOC_NUMBER  = '27256151'
          -- and CT.TXN_SOURCE_DOC_NUMBER  = '1006'
        AND TT.TRANSACTION_TYPE_ID = IMT.TRANSACTION_TYPE_ID -- 300000481703155
          -- AND CLC.Unit_Cost          = 0
          -- AND CLC.Unit_Cost         = 0
          -- AND ESI.ITEM_NUMBER in ('AG301'
          -- ,'XSKOP1SP')
        AND ESI.ITEM_NUMBER in ('AG301' )
          -- AND ESI.ITEM_NUMBER in ( 'XSKOP1SP')--
        GROUP BY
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
          ,CLC.COST_ORG_ID ) )
select
  *
from
  Main_Base