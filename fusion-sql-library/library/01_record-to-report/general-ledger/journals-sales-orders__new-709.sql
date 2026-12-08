-- ============================================================
-- REPORT  : Journals Sales Orders (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : CST_COST_DISTRIBUTION_LINES, CST_COST_DISTRIBUTIONS, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES, FND_LOOKUP_VALUES_VL, GL_CODE_COMBINATIONS, GL_JE_HEADERS, GL_JE_LINES, GL_LEDGERS, GL_PERIODS, INV_ORG_PARAMETERS, XLA_FSN_MAP_SET_VAL_VIEW
-- PARAMS  : :LEDGER_ID, :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 709.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : journals, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH WO_SUBTYPE AS
  (
    SELECT
      WOB.WORK_ORDER_ID
    , WOB.WORK_ORDER_NUMBER
    , ff.LOOKUP_CODE
    , ff.LOOKUP_TYPE
    , ff.MEANING
    FROM
      FND_LOOKUP_VALUES_VL ff
    , WIE_WORK_ORDERS_B    WOB
    WHERE
      1                           = 1
      AND WOB.WORK_ORDER_SUB_TYPE = ff.LOOKUP_CODE
      AND ff.LOOKUP_TYPE          = 'ORA_WIE_WO_SUB_TYPE'
  )
SELECT
  QRY.LEDGER_NAME
, QRY.ENTITY
, QRY.WIP_Valuation_account ACCOUNT
, QRY.COST_CENTER
, QRY.INTERCOMPANY
, Round(SUM(QRY.WIP_BALANCE_COST),2) Functional_Amount
, QRY.CURRENCY_CODE                  FUNCTIONAL_CURRENCY
FROM
  (
    select
      GL.NAME                            Ledger_name
    , IOP.ORGANIZATION_CODE              AS "Manufacturing Org code"
    , WOB.WORK_ORDER_NUMBER              AS "Work order Number"
    , INITCAP(WOB.WORK_ORDER_TYPE)       AS "Work Order Type"
    , INITCAP(WSB.WO_SYSTEM_STATUS_CODE) AS "Work Order Status"
    , S.MEANING                          AS "Work Order Subtype"
    , ESIB.ITEM_NUMBER                   AS "Item Number"
    , ESIB.inventory_item_id
    , ESIB.DESCRIPTION AS "Item Description"
    , (
        SELECT
          fn.MEANING
        FROM
          FND_LOOKUP_VALUES fn
        WHERE
          1                  = 1
          AND fn.lookup_type = 'EGP_ITEM_TYPE'
          AND fn.LANGUAGE    = 'US'
          AND fn.lookup_code = ESIB.ITEM_TYPE
      )
                            AS "Item Type"
    , WOB.ATTRIBUTE_CHAR3   AS "Project Number"
    , WOB.ATTRIBUTE_CHAR1   AS "Customer SO Number"
    , WOB.ATTRIBUTE_NUMBER1 AS "SO Line Number"
    , WOB.COMPL_SUBINVENTORY_CODE
    , WOB.ATTRIBUTE_CHAR2 AS "Master Work Order"
    , GCC.SEGMENT2        WIP_Valuation_account
    , GCC.SEGMENT4        Product_Class_Code
    , GCC.SEGMENT1        ENTITY
    , GCC.SEGMENT3        COST_CENTER
    , GCC.SEGMENT5        INTERCOMPANY
    , GJL.PERIOD_NAME
    , GJL.ENTERED_DR
    , GJL.ENTERED_CR
    , CCDL.LEDGER_AMOUNT         AS "WIP_BALANCE_COST"
    , CCDL.ENTERED_CURRENCY_CODE AS "CURRENCY_CODE"
    , ESIB.attribute1            AS "Product Class Name"
    , (
        SELECT
          xla.VALUE_CONSTANT
        FROM
          XLA_FSN_MAP_SET_VAL_VIEW xla
        WHERE
          xla.INPUT_VALUE_CONSTANT1 = ESIB.attribute1
          AND rownum                = 1
      )
      AS "Product Class"
    , CCD.GL_DATE
    , GJL.REFERENCE_7
    , CCDL.AE_HEADER_ID
    , CCDL.AE_LINE_NUM
    from
      GL_LEDGERS                  GL
    , GL_JE_HEADERS               GJH
    , GL_JE_LINES                 GJL
    , gl_CODE_COMBINATIONs        GCC
    , CST_COST_DISTRIBUTION_LINES CCDL
    , CST_COST_DISTRIBUTIONS      CCD
    , WIE_WORK_ORDERS_B           WOB
    , WIE_WO_STATUSES_B           WSB
    , egp_system_items_vl         ESIB
    , WO_SUBTYPE                  S
    , INV_ORG_PARAMETERS          IOP
    where
      1 =1
      AND GCC.segment2 in (132050
                         , 132052
                         , 132055
                         , 132080
                         , 132087)
      ---AND WOB.WORK_ORDER_NUMBER = '57THASET20A'
      -- AND GL.LEDGER_ID = :LEDGER_ID
      AND GL.Name = :LEDGER_ID
      AND GJL.PERIOD_NAME in 
      (
        select
          Period_name
        from
          gl_periods
        where
          1=1
          AND
          (
            (
              TRUNC(:p_as_of_date)>=TRUNC(GL_PERIODS.END_DATE)
            )
			and PERIOD_SET_NAME='COHU GLOBAL CAL'
			and UPPER(gl_periods.PERIOD_NAME)   not like '%ADJ%'
            -- BETWEEN TRUNC(GL_PERIODS.START_DATE) AND TRUNC(GL_PERIODS.END_DATE)
			)
			)
            AND CCDL.ACCOUNTING_LINE_TYPE = 'WIP_VALUATION'
            AND GL.LEDGER_ID              = GJH.LEDGER_ID
            AND GJH.LEDGER_ID             = GJL.LEDGER_ID
            AND GJH.JE_HEADER_ID          = GJL.JE_HEADER_ID
            AND GJL.CODE_COMBINATION_ID   = GCC.CODE_COMBINATION_ID
            AND GJL.REFERENCE_7           = CCDL.AE_HEADER_ID
            AND GJL.REFERENCE_8           = CCDL.AE_LINE_NUM
            AND CCD.DISTRIBUTION_ID       = CCDL.DISTRIBUTION_ID
            AND CCD.TRANSACTION_NUMBER    = WOB.WORK_ORDER_NUMBER
            AND WOB.WORK_ORDER_STATUS_ID  = WSB.WO_STATUS_ID
            AND IOP.ORGANIZATION_ID       = WOB.ORGANIZATION_ID
            AND WOB.ORGANIZATION_ID       = ESIB.ORGANIZATION_ID
            AND WOB.INVENTORY_ITEM_ID     = ESIB.INVENTORY_ITEM_ID
            AND WOB.WORK_ORDER_ID         = S.WORK_ORDER_ID(+)
          )
          QRY
        GROUP BY
          QRY.Ledger_name
        , QRY.ENTITY
        , QRY.WIP_Valuation_account
        , QRY.COST_CENTER
        , QRY.INTERCOMPANY
        , QRY.CURRENCY_CODE