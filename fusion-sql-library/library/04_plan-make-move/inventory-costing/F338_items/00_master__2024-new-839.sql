-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_VL, CST_COST_ELEMENTS_VL, CST_COST_ORGS_V, CST_LAYER_COSTS, CST_TRANSACTIONS, CST_VAL_UNITS_VL, EGP_SYSTEM_ITEMS_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 839.sql (last saved 2025-07-28)
-- FAMILY  : F338 (master)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
      CCOV.COST_ORG_NAME
	  ,CCEV.COST_ELEMENT_CODE
      , CCBV.COST_BOOK_CODE
      , CLC.TRANSACTION_ID
      , CVUV.VAL_UNIT_CODE
      , ESI.ITEM_NUMBER
      , CLC.QUANTITY
      , CT.TXN_SOURCE_DOC_NUMBER
      /* , SUM(
        CASE
        WHEN
          CCEV.COST_ELEMENT_TYPE = 'MATERIAL'
        THEN
          ROUND(UNIT_COST,6)
        else
          0
        end) FOB_Cost
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_TYPE = 'PROFIT_IN_INVENTORY'
        THEN
          ROUND(UNIT_COST,6)*-1
        else
          0
        end) Markup */
      , ct.TXN_SOURCE_DOC_TYPE
      , ct.TXN_SOURCE_REF_DOC_TYPE
      , ct.TXN_SOURCE_REF_DOC_NUMBER
      , CT.INVENTORY_ITEM_ID
      , CT.INVENTORY_ORG_ID
    FROM
      CST_LAYER_COSTS CLC
      ,CST_COST_BOOKS_vl CCBV
      ,CST_COST_ORGS_V CCOV
      ,CST_COST_ELEMENTS_VL CCEV
      ,CST_VAL_UNITS_VL CVUV
      ,CST_TRANSACTIONS CT
      ,EGP_SYSTEM_ITEMS_VL ESI
    WHERE
      1                                =1
    AND CLC.COST_BOOK_ID               = CCBV.COST_BOOK_ID
    AND CLC.COST_ORG_ID                = CCOV.COST_ORG_ID
    AND CLC.COST_ELEMENT_ID            = CCEV.COST_ELEMENT_ID
    AND CLC.VAL_UNIT_ID                = CVUV.VAL_UNIT_ID
    AND CLC.TRANSACTION_ID             = CT.TRANSACTION_ID
    AND CT.INVENTORY_ITEM_ID           = ESI.INVENTORY_ITEM_ID
    AND CT.INVENTORY_ORG_ID            = ESI.ORGANIZATION_ID
    AND UPPER(CCOV.COST_ORG_NAME)      = 'SN US OPS COST ORG'
    AND UPPER(CCBV.COST_BOOK_CODE)     = 'SN US OPS COST BOOK'
    AND CT.TXN_SOURCE_REF_DOC_TYPE     = 'TO'
    AND CLC.COST_TRANSACTION_TYPE      <> 'ISSUE'
    AND UPPER(CVUV.VAL_UNIT_CODE) not  like '%SHIPPING%'
	AND ct.TXN_SOURCE_REF_DOC_NUMBER = '791117'
  /*   AND CLC.TRANSACTION_ID NOT IN
      (
        SELECT
          CLC1.TRANSACTION_ID
        FROM
          CST_LAYER_COSTS CLC1
          ,CST_COST_ELEMENTS_VL CCEV1
          ,CST_TRANSACTIONS CT1
          ,CST_COST_BOOKS_vl CCBV1
          ,CST_COST_ORGS_V CCOV1
        WHERE
          1 =1
          -- AND CLC.LAYER_COST_ID= CLC1.LAYER_COST_ID
        AND CCEV1.COST_ELEMENT_CODE     = 'Mark-up'
        AND CLC1.TRANSACTION_ID         = CT1.TRANSACTION_ID
        AND CLC1.COST_ELEMENT_ID        = CCEV1.COST_ELEMENT_ID
        AND CLC1.COST_TRANSACTION_TYPE  <> 'ISSUE'
        AND CT1.TXN_SOURCE_REF_DOC_TYPE = 'TO'
        AND UPPER(CCOV1.COST_ORG_NAME)  = 'SN US OPS COST ORG'
        AND UPPER(CCBV1.COST_BOOK_CODE) = 'SN US OPS COST BOOK'
        AND CLC1.COST_BOOK_ID           = CCBV1.COST_BOOK_ID
        AND CLC1.COST_ORG_ID            = CCOV1.COST_ORG_ID ) */
   /*  GROUP BY
      CCOV.COST_ORG_NAME
      , CCBV.COST_BOOK_CODE
      , CLC.TRANSACTION_ID
      , CVUV.VAL_UNIT_CODE
      , CLC.QUANTITY
      , ESI.ITEM_NUMBER
      , CT.TXN_SOURCE_DOC_NUMBER
      , CT.TXN_SOURCE_DOC_TYPE
      , CT.TXN_SOURCE_REF_DOC_TYPE
      , CT.TXN_SOURCE_REF_DOC_NUMBER
      ,CT.INVENTORY_ITEM_ID
      ,CT.INVENTORY_ORG_ID
	  ,CCEV.COST_ELEMENT_CODE */