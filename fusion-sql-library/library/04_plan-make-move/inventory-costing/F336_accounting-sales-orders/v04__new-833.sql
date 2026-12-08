-- ============================================================
-- REPORT  : Accounting Sales Orders (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_B, CST_COST_DISTRIBUTION_LINES, CST_COST_DISTRIBUTIONS, CST_COST_ELEMENTS_B, CST_COST_ORG_BOOKS, CST_COST_ORGS_V, CST_LAYER_COSTS, CST_OPERATION_TXN_COSTS, CST_RESOURCE_COSTS, CST_WO_COST_VARIANCES, CST_WO_OSP_COSTS, CST_WORK_ORDER_COSTS, CST_WORK_ORDERS, CST_WRITEOFF_COSTS, EGP_SYSTEM_ITEMS_B_V, FND_CURRENCIES, GL_CODE, GL_CODE_COMBINATIONS, GL_LEDGERS, HR_ORGANIZATION_UNITS_F_TL
-- PARAMS  : :P_AS_OF_DATE, :P_GL_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 833.sql (last saved 2025-07-28)
-- FAMILY  : F336 (variant)
-- TAGS    : accounting, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With GL_Code AS
  (
    select distinct
      segment1
    , segment2
    , segment3
    , segment5
    , distribution_id
    from
      CST_COST_DISTRIBUTION_LINES CCDL
    , GL_code_combinations        GCC
    where
      1                               =1
      and ccdl.ACCOUNTING_LINE_TYPE   ='WIP_VALUATION'
      AND ccdl.SLA_CODE_COMBINATION_ID=gcc.code_combination_id
      and gcc.segment1                ='200'
      and gcc.segment2 IN ('132080' )
  )
SELECT
  LEDGER_NAME   Ledger
-- , segment1      ENTITY
-- , segment2      ACCOUNT
-- , segment3      COST_CENTER
-- , segment5      INTERCOMPANY
, Sum(Value)    Functional_Amount
, CURRENCY_CODE Functional_Currency
-- , Value
, WORK_ORDER_NUMBER
, PRIMARY_OUTPUT_ITEM
from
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
    , CWO.INVENTORY_ITEM_ID         AS PRIMARY_OUTPUT_ITEM_ID
    , CWO.INVENTORY_ORGANIZATION_ID AS PLANT_ID
      -- , CODV.NAME                     AS PLANT
      -- , EC.CATEGORY_ID
      -- , EC.CATEGORY_NAME
      -- , EC.CATEGORY_CODE
    , CCOB.LEDGER_ID
    , GL.NAME                                                                                                                    AS LEDGER_NAME
    , SUM(round(cwoc.quantity * round(cwoc.unit_cost, nvl(fc.extended_precision, 5)) * cwoc.wip_txn_sign, nvl(fc.precision, 2))) AS value
      -- ,
       -- (
      -- CASE
      -- WHEN CWO.RELEASED_DATE IS NOT NULL
      -- THEN EXTRACT(DAY FROM (CURRENT_TIMESTAMP - CWO.RELEASED_DATE))
      -- ELSE NULL
      -- END
      -- )
      -- AS WO_AGE
      -- , FLWOT.MEANING  AS WORK_ORDER_TYPE
      -- , FLWOST.MEANING AS WORK_ORDER_SUB_TYPE
    , WWMV.WORK_METHOD_NAME
    , gcc.segment1
    , gcc.segment2
    , gcc.segment3
    , gcc.segment5
    FROM
      CST_WORK_ORDERS            CWO
    , CST_WORK_ORDER_COSTS       CWOC
    , CST_COST_ORGS_V            CCOV
    , CST_COST_BOOKS_B           CCBB
    , CST_COST_ELEMENTS_B        CCEB
    , EGP_SYSTEM_ITEMS_B_V       ESIB
    , HR_ORGANIZATION_UNITS_F_TL CODV
      -- , EC
    , CST_COST_ORG_BOOKS CCOB
    , GL_LEDGERS         GL
      -- , FND_LOOKUPS             FLWOT
      -- , FND_LOOKUPS             FLWOST
    , WIS_WORK_METHODS_VL     WWMV
    , CST_COST_DISTRIBUTIONS  CCD
    , CST_LAYER_COSTS         CLC
    , CST_WRITEOFF_COSTS      CWC
    , CST_RESOURCE_COSTS      CRC
    , CST_OPERATION_TXN_COSTS COTC
    , cst_wo_cost_variances   cwcv
    , CST_WO_OSP_COSTS        CWOSP
    , FND_CURRENCIES          FC
    , GL_Code                 GCC
    WHERE
      CWO.CST_WORK_ORDER_ID    = CWOC.CST_WORK_ORDER_ID
      AND CWOC.COST_BOOK_ID    = CCBB.COST_BOOK_ID
      AND CWOC.COST_ORG_ID     = CCOV.COST_ORG_ID
      AND CWOC.COST_ELEMENT_ID = CCEB.COST_ELEMENT_ID
      AND CWOC.CURRENCY_CODE   = FC.CURRENCY_CODE
      AND NOT
      (
        CWOC.WIP_COST_TYPE       = 'SCRAP'
        AND CWOC.ABSORPTION_TYPE = 1
      )
      AND CWO.INVENTORY_ITEM_ID         = ESIB.INVENTORY_ITEM_ID
      AND CWO.INVENTORY_ORGANIZATION_ID = ESIB.ORGANIZATION_ID
      AND CWO.INVENTORY_ORGANIZATION_ID = CODV.ORGANIZATION_ID
      AND CODV.LANGUAGE                 = USERENV('LANG')
      AND
      (
        CWOC.TRANSACTION_ID     = CLC.TRANSACTION_ID(+)
        AND CWOC.COST_ID        = CLC.LAYER_COST_ID(+)
        AND CWOC.TRANSACTION_ID = CWC.TRANSACTION_ID(+)
        AND CWOC.COST_ID        = CWC.WRITEOFF_COST_ID(+)
        AND CWOC.TRANSACTION_ID = CRC.RESOURCE_TRANSACTION_ID(+)
        AND CWOC.COST_ID        = CRC.RESOURCE_COST_ID(+)
        AND CWOC.TRANSACTION_ID = COTC.OPERATION_TRANSACTION_ID(+)
        AND CWOC.COST_ID        = COTC.OPERATION_TXN_COST_ID(+)
        AND CWOC.TRANSACTION_ID = CWCV.WO_UPDATE_EVENT_TXN_ID(+)
        AND CWOC.COST_ID        = CWCV.WO_COST_VARIANCE_ID(+)
        AND CWOC.TRANSACTION_ID = CWOSP.TRANSACTION_ID (+)
        AND CWOC.COST_ID        = CWOSP.WO_OSP_COST_ID (+)
        AND ccd.distribution_id = coalesce(clc.distribution_id, cwc.distribution_id, crc.distribution_id, cotc.distribution_id, cwcv.distribution_id, cwosp.distribution_id)
        AND CCD.distribution_id = GCC.distribution_id
        AND CCD.ACCOUNTED_FLAG  = 'F'
        AND TRUNC(CCD.GL_DATE) <= NVL(:P_AS_OF_DATE, TRUNC(SYSDATE))
      )
      AND CWOC.COST_BOOK_ID = CCOB.COST_BOOK_ID
      AND CWOC.COST_ORG_ID  = CCOB.COST_ORG_ID
      and CCOV.COST_ORG_NAME IN ('Cohu US Delta RMA')
      and CCBB.COST_BOOK_CODE IN ('Cohu US Delta RMA')
      AND CCOB.LEDGER_ID = GL.LEDGER_ID(+)
      AND
      (
        GL.NAME IS NULL
        OR GL.NAME    = :P_GL_NAME
      )
      -- AND CWO.WORK_ORDER_TYPE     = FLWOT.LOOKUP_CODE
      -- AND FLWOT.LOOKUP_TYPE       = 'ORA_WIE_WO_TYPE'
      -- AND CWO.WORK_ORDER_SUB_TYPE = FLWOST.LOOKUP_CODE(+)
      -- AND FLWOST.LOOKUP_TYPE(+)   = 'ORA_WIE_WO_SUB_TYPE'
      AND CWO.WORK_METHOD_ID = WWMV.WORK_METHOD_ID
      AND WWMV.WORK_METHOD_CODE IN ('DISCRETE_MANUFACTURING'
                                  , 'PROCESS_MANUFACTURING')
      AND
      (
        CWOC.QUANTITY         <> 0
        AND CWOC.UNIT_COST    <> 0
        AND CWOC.WIP_TXN_SIGN <> 0
      )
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
    , CWO.INVENTORY_ITEM_ID
    , CWO.INVENTORY_ORGANIZATION_ID
      -- , CODV.NAME
    , CCOB.LEDGER_ID
    , GL.NAME
    , CWO.RELEASED_DATE
      -- , FLWOT.MEANING
      -- , FLWOST.MEANING
    , WWMV.WORK_METHOD_NAME
    , gcc.segment1
    , gcc.segment2
    , gcc.segment3
    , gcc.segment5
    HAVING
      ABS(SUM(CWOC.QUANTITY * CWOC.UNIT_COST * CWOC.WIP_TXN_SIGN)) >= 0.0000000000000001
  )
group by
  LEDGER_NAME
-- , segment1
-- , segment2
-- , segment3
-- , segment5
, CURRENCY_CODE
, WORK_ORDER_NUMBER
, PRIMARY_OUTPUT_ITEM