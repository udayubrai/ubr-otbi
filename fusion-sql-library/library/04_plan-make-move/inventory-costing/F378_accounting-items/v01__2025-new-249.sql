-- ============================================================
-- REPORT  : Sales Orders Accounting (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_B, CST_COST_DISTRIBUTION_LINES, CST_COST_DISTRIBUTIONS, CST_COST_ELEMENTS_B, CST_COST_ORG_BOOKS, CST_COST_ORGS_V, CST_LAYER_COSTS, CST_OPERATION_TXN_COSTS, CST_RESOURCE_COSTS, CST_TRANSACTIONS, CST_VARIANCE_COSTS, CST_WO_COST_VARIANCES, CST_WO_OSP_COSTS, CST_WORK_ORDER_COSTS, CST_WORK_ORDER_OPERATIONS, CST_WORK_ORDERS, CST_WRITEOFF_COSTS, EGP_CATEGORIES_VL, EGP_DEFAULT_CATEGORY_SETS, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_VL, FND_CURRENCIES, FND_LOOKUPS, GL_CODE, GL_CODE_COMBINATIONS, GL_LEDGERS, HR_ORGANIZATION_UNITS_F_TL
-- PARAMS  : :P_AS_OF_DATE, :P_CATEGORY_FROM, :P_CATEGORY_TO, :P_COST_BOOK_ID, :P_COST_ORG_ID, :P_ITEM_FROM, :P_ITEM_TO, :P_PLANT_ID, :P_SCOPE_CODE, :P_VALUATION_BASIS, :P_WO_SUB_TYPE_CODE, :P_WO_TYPE_CODE, :P_WORK_METH_CODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 249@2025-01-03_165800 (last saved 2025-07-28)
-- FAMILY  : F378 (variant)
-- TAGS    : sales-orders, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH ec AS
  (
    SELECT
      /*+NO_EXPAND MATERIALIZE */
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
  , GL_Code AS
  (
    select distinct
      segment1
      , segment2
      , segment3
      , distribution_id
    from
      CST_COST_DISTRIBUTION_LINES CCDL
      , GL_code_combinations GCC
    where
      1                             =1
    and ccdl.ACCOUNTING_LINE_TYPE   ='WIP_VALUATION'
    AND ccdl.SLA_CODE_COMBINATION_ID=gcc.code_combination_id )
  , COMPONENT as
  (
    SELECT
      esib.item_number
      , ct.transaction_id
      , esib.description comp_desc
    FROM
      cst_transactions ct
      , EGP_SYSTEM_ITEMS_VL esib
    WHERE
      ct.inventory_item_id  = esib.INVENTORY_ITEM_ID
    AND ct.inventory_org_id = esib.organization_id )
SELECT * FROM(
SELECT
  A.*
  , SUM(Value)OVER
                   (
                     PARTITION BY WORK_ORDER_NUMBER
                   )
  Wo_Sum
FROM
  (
    SELECT
      /*+ LEADING(CWOC CCOB CWO ESIB) */
      CWO.CST_WORK_ORDER_ID
      , CWO.WORK_ORDER_NUMBER
      , CWOC.COST_ORG_ID
      , CCOV.COST_ORG_NAME
      , CWOC.COST_BOOK_ID
      , CCBB.COST_BOOK_CODE
      , CWO.CONTRACT_MFG_FLAG
      , CWOC.COST_ELEMENT_ID
      , CCEB.COST_ELEMENT_CODE
      , CWOC.CURRENCY_CODE
      , ESIB.ITEM_NUMBER              AS PRIMARY_OUTPUT_ITEM
      , ESIB.DESCRIPTION              AS PRIMARY_OUTPUT_ITEM_DESC
      , CWO.INVENTORY_ITEM_ID         AS PRIMARY_OUTPUT_ITEM_ID
      , CWO.INVENTORY_ORGANIZATION_ID AS PLANT_ID
      , CODV.NAME                     AS PLANT
      , EC.CATEGORY_ID
      , EC.CATEGORY_NAME
      , EC.CATEGORY_CODE
      , CCOB.LEDGER_ID
      , GL.NAME                                                                                                                    AS LEDGER_NAME
      , SUM(round(cwoc.quantity * round(cwoc.unit_cost, nvl(fc.extended_precision, 5)) * cwoc.wip_txn_sign, nvl(fc.precision, 2))) AS value
      -- , SUM(ROUND(cwoc.quantity * round(cwoc.unit_cost, nvl(fc.extended_precision, 5)) ,2)) AS value
      -- , SUM((cwoc.quantity * ROUND(cwoc.unit_cost, nvl(fc.extended_precision, 5)))) AS value
      , (
        CASE
        WHEN
          CWO.RELEASED_DATE IS NOT NULL
        THEN
          EXTRACT(DAY FROM (CURRENT_TIMESTAMP - CWO.RELEASED_DATE))
        ELSE
          NULL
        END )          AS WO_AGE
      , FLWOT.MEANING  AS WORK_ORDER_TYPE
      , FLWOST.MEANING AS WORK_ORDER_SUB_TYPE
      , WWMV.WORK_METHOD_NAME
      , gcc.segment1
      , gcc.segment2
      , gcc.segment3
      ,cwoc.quantity
      ,round(cwoc.unit_cost, nvl(fc.extended_precision, 5)) unit_cost
      ,WWCV.WORK_CENTER_NAME        as work_centre
      ,WWCV.WORK_CENTER_DESCRIPTION as work_centre_desc
      , (
        CASE
        WHEN
          cceb.cost_element_code = 'Resource-Operator'
        THEN
          'PRODUCT'
        WHEN
          cwoc.wip_cost_type = 'COMPONENT'
        THEN
          c.item_number
        WHEN
          wip_cost_type = 'PRODUCT'
        THEN
          'PRODUCT'
        END ) AS cost_element_or_component
      , c.comp_desc
      , cwoc.WIP_COST_TYPE
    FROM
      CST_WORK_ORDERS CWO
      , CST_WORK_ORDER_COSTS CWOC
      , CST_COST_ORGS_V CCOV
      , CST_COST_BOOKS_B CCBB
      , CST_COST_ELEMENTS_B CCEB
      , EGP_SYSTEM_ITEMS_VL ESIB
      , HR_ORGANIZATION_UNITS_F_TL CODV
      , EC
      , CST_COST_ORG_BOOKS CCOB
      , GL_LEDGERS GL
      , FND_LOOKUPS FLWOT
      , FND_LOOKUPS FLWOST
      , WIS_WORK_METHODS_VL WWMV
      , CST_COST_DISTRIBUTIONS CCD
      , CST_LAYER_COSTS CLC
      , CST_WRITEOFF_COSTS CWC
      , CST_VARIANCE_COSTS CVC
      , CST_RESOURCE_COSTS CRC
      , CST_OPERATION_TXN_COSTS COTC
      , cst_wo_cost_variances cwcv
      , CST_WO_OSP_COSTS CWOSP
      , FND_CURRENCIES FC
      , GL_Code GCC
      ,CST_WORK_ORDER_OPERATIONS CWOP
      ,WIS_WORK_CENTERS_VL WWCV
      ,COMPONENT c
    WHERE
      CWO.CST_WORK_ORDER_ID  = CWOC.CST_WORK_ORDER_ID
    AND CWOC.COST_ORG_ID     = :P_COST_ORG_ID
    AND CWOC.COST_BOOK_ID    = :P_COST_BOOK_ID
    AND CWOC.COST_BOOK_ID    = CCBB.COST_BOOK_ID
    AND CWOC.COST_ORG_ID     = CCOV.COST_ORG_ID
    AND CWOC.COST_ELEMENT_ID = CCEB.COST_ELEMENT_ID
    AND CWOC.CURRENCY_CODE   = FC.CURRENCY_CODE
    AND NOT (
        CWOC.WIP_COST_TYPE            = 'SCRAP'
      AND CWOC.ABSORPTION_TYPE        = 1 )
    AND CWO.INVENTORY_ITEM_ID         = ESIB.INVENTORY_ITEM_ID
    AND CWO.INVENTORY_ORGANIZATION_ID = ESIB.ORGANIZATION_ID
    AND (
        :P_PLANT_ID IS NULL
      OR CWO.INVENTORY_ORGANIZATION_ID = :P_PLANT_ID )
    AND ESIB.ITEM_NUMBER BETWEEN NVL(:P_ITEM_FROM, ESIB.ITEM_NUMBER)
    AND NVL(:P_ITEM_TO, ESIB.ITEM_NUMBER)
    AND CWO.INVENTORY_ORGANIZATION_ID = CODV.ORGANIZATION_ID
    AND CODV.LANGUAGE                 = USERENV('LANG')
    AND CWO.INVENTORY_ITEM_ID         = EC.INVENTORY_ITEM_ID(+)
    AND CWO.INVENTORY_ORGANIZATION_ID = EC.ORGANIZATION_ID(  +)
    AND (
        (
          :P_CATEGORY_FROM IS NULL
        AND :P_CATEGORY_TO IS NULL)
      OR (
          EC.CATEGORY_NAME BETWEEN NVL(:P_CATEGORY_FROM, EC.CATEGORY_NAME)
        AND NVL(:P_CATEGORY_TO, EC.CATEGORY_NAME) ))
    AND c.transaction_id(+) = cwoc.transaction_id
    AND (
        :P_VALUATION_BASIS               = 'Accounted'
      AND CWOC.TRANSACTION_ID            = CLC.TRANSACTION_ID(           +)
      AND CWOC.COST_ID                   = CLC.LAYER_COST_ID(            +)
      AND CWOC.TRANSACTION_ID            = CWC.TRANSACTION_ID(           +)
      AND CWOC.COST_ID                   = CWC.WRITEOFF_COST_ID(         +)
      AND CWOC.TRANSACTION_ID            = CVC.TRANSACTION_ID(           +)
      AND CWOC.COST_ID                   = CVC.VARIANCE_COST_ID(         +)
      AND CWOC.TRANSACTION_ID            = CRC.RESOURCE_TRANSACTION_ID(  +)
      AND CWOC.COST_ID                   = CRC.RESOURCE_COST_ID(         +)
      AND CWOC.TRANSACTION_ID            = COTC.OPERATION_TRANSACTION_ID(+)
      AND CWOC.COST_ID                   = COTC.OPERATION_TXN_COST_ID(   +)
      AND CWOC.TRANSACTION_ID            = CWCV.WO_UPDATE_EVENT_TXN_ID(  +)
      AND CWOC.COST_ID                   = CWCV.WO_COST_VARIANCE_ID(     +)
      AND CWOC.TRANSACTION_ID            = CWOSP.TRANSACTION_ID (        +)
      AND CWOC.COST_ID                   = CWOSP.WO_OSP_COST_ID (        +)
      AND ccd.distribution_id            = coalesce(clc.distribution_id, cwc.distribution_id, crc.distribution_id, cotc.distribution_id, cwcv.distribution_id, cwosp.distribution_id, cvc.distribution_id)
      AND CCD.ACCOUNTED_FLAG             = 'F'
      AND CCD.distribution_id            = GCC.distribution_id
      AND TRUNC(CCD.GL_DATE)             <= NVL(:P_AS_OF_DATE, TRUNC(SYSDATE)) )
    AND CWOC.COST_BOOK_ID                = CCOB.COST_BOOK_ID
    AND CWOC.COST_ORG_ID                 = CCOB.COST_ORG_ID
    AND CCOB.LEDGER_ID                   = GL.LEDGER_ID(                    +)
    AND CWOC.CST_WORK_ORDER_OPERATION_ID = CWOP.CST_WORK_ORDER_OPERATION_ID(+)
    AND CWOP.WORK_CENTER_ID              = WWCV.WORK_CENTER_ID(             +)
    AND (
        :P_WO_TYPE_CODE IS NULL
      OR CWO.WORK_ORDER_TYPE = :P_WO_TYPE_CODE )
    AND CWO.WORK_ORDER_TYPE  = FLWOT.LOOKUP_CODE
    AND FLWOT.LOOKUP_TYPE    = 'ORA_WIE_WO_TYPE'
    AND (
        (
          :P_SCOPE_CODE IS NULL)
      OR (
          CWO.CONTRACT_MFG_FLAG = DECODE(:P_SCOPE_CODE
                                            , 'CONTRACT_MANUFACTURING', 'Y'
              , 'NON_CONTRACT_MANUFACTURING', 'N')) )
    AND (
        (
          :P_WO_SUB_TYPE_CODE IS NULL)
      OR (
          CWO.WORK_ORDER_SUB_TYPE                         = :P_WO_SUB_TYPE_CODE) )
    AND CWO.WORK_ORDER_SUB_TYPE                           = FLWOST.LOOKUP_CODE(+)
    AND FLWOST.LOOKUP_TYPE(                            +) = 'ORA_WIE_WO_SUB_TYPE'
    AND CWO.WORK_METHOD_ID                                = WWMV.WORK_METHOD_ID
    AND (
        :P_WORK_METH_CODE IS NULL
      OR WWMV.WORK_METHOD_CODE = :P_WORK_METH_CODE )
    AND WWMV.WORK_METHOD_CODE IN ('DISCRETE_MANUFACTURING'
                                 , 'PROCESS_MANUFACTURING')
    AND (
        CWOC.QUANTITY        <> 0
      AND CWOC.UNIT_COST     <> 0
      AND CWOC.WIP_TXN_SIGN  <> 0)
    AND CWO.WORK_ORDER_NUMBER='MFG002-1000031'
    GROUP BY
      CWO.CST_WORK_ORDER_ID
      , CWO.WORK_ORDER_NUMBER
      , CWOC.COST_ORG_ID
      , CCOV.COST_ORG_NAME
      , CWOC.COST_BOOK_ID
      , CCBB.COST_BOOK_CODE
      , CWO.CONTRACT_MFG_FLAG
      , CWOC.COST_ELEMENT_ID
      , CCEB.COST_ELEMENT_CODE
      , CWOC.CURRENCY_CODE
      , ESIB.ITEM_NUMBER
      , ESIB.DESCRIPTION
      , CWO.INVENTORY_ITEM_ID
      , CWO.INVENTORY_ORGANIZATION_ID
      , CODV.NAME
      , EC.CATEGORY_ID
      , EC.CATEGORY_NAME
      , EC.CATEGORY_CODE
      , CCOB.LEDGER_ID
      , GL.NAME
      , CWO.RELEASED_DATE
      , FLWOT.MEANING
      , FLWOST.MEANING
      , WWMV.WORK_METHOD_NAME
      , gcc.segment1
      , gcc.segment2
      , gcc.segment3
      ,cwoc.quantity
      ,round(cwoc.unit_cost, nvl(fc.extended_precision, 5))
      ,WWCV.WORK_CENTER_NAME
      ,WWCV.WORK_CENTER_DESCRIPTION
      ,CWOC.wip_cost_type
      , c.item_number
      , c.comp_desc
    HAVING
      ABS(SUM(CWOC.QUANTITY * CWOC.UNIT_COST * CWOC.WIP_TXN_SIGN)) >= 0.0000000000000001 ) A)
where
  WO_SUM<>0