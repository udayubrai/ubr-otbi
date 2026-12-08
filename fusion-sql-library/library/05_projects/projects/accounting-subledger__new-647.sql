-- ============================================================
-- REPORT  : Accounting Subledger (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : AP_INVOICES_ALL, CMR_R_ACTIVE_PURCHASE_ORDDTL_V, CMR_RCV_DISTRIBUTIONS, CMR_RCV_EVENT_COSTS, CMR_RCV_EVENTS, FND_VS_TYPED_VALUES_VL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE, GL_CODE_COMBINATIONS, GL_LEDGERS, HR_ALL_ORGANIZATION_UNITS_F, HR_ALL_ORGANIZATION_UNITS_X, PJC_EXP_ITEMS_ALL, PJF_EXP_CATEGORIES_VL, PJF_EXP_TYPES_VL, PJF_PROJECTS_ALL_B, PJF_TASKS_V, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_NUM, XLA_AE_HEADERS, XLA_AE_LINES, XLA_GL_LEDGERS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_EXPENDITURE_BU, :P_NATURAL_ACCOUNT, :P_PERIOD_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 647.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH gl_code AS
  (
    SELECT
      BIFlexfieldEO.CODE_COMBINATION_ID  AS s_g_0
    , BIFlexfieldEO.CHART_OF_ACCOUNTS_ID AS s_g_1
    , (DECODE(BIFlexfieldEO.CHART_OF_ACCOUNTS_ID
              , 2001, BIFlexfieldEO.SEGMENT4
              , NULL)) AS GL_ACCOUNT_
    , (DECODE(BIFlexfieldEO.CHART_OF_ACCOUNTS_ID
              , 2001,'UTAC_COA_IFRS_Account'
              , NULL)) AS GL_ACCOUNT_c
    , (DECODE(BIFlexfieldEO.CHART_OF_ACCOUNTS_ID
              , 2001, BIFlexfieldEO.SEGMENT1
              , NULL)) AS GL_BALANCING_
    , (DECODE(BIFlexfieldEO.CHART_OF_ACCOUNTS_ID
              , 2001,'UTAC_COA_Company'
              , NULL))       AS GL_BALANCING_c
    , BIFlexfieldEO.SEGMENT1    segment1
    , BIFlexfieldEO.SEGMENT2    segment2
    , BIFlexfieldEO.SEGMENT3    segment3
    , BIFlexfieldEO.SEGMENT4    segment4
    , BIFlexfieldEO.SEGMENT5    segment5
    , BIFlexfieldEO.SEGMENT6    segment6
    , BIFlexfieldEO.SEGMENT7    segment7
    FROM
      GL_CODE_COMBINATIONS BIFlexfieldEO
  )
, TransactionEntity AS
  (
    select
      XLA.ENTITY_CODE           ENTITY_CODE
    , XLA.ENTITY_ID             ENTITY_ID
    , XLA.SOURCE_APPLICATION_ID SOURCE_APPLICATION_ID
    , XLA.SECURITY_ID_INT_1     SECURITY_ID_INT_1
    , XLA.SOURCE_ID_INT_1       SOURCE_ID_INT_1
    ,
      (
        CASE
          WHEN XLA.SOURCE_APPLICATION_ID = 200
            AND XLA.ENTITY_CODE          = 'AP_INVOICES'
            THEN XLA.SOURCE_ID_INT_1
            ELSE NULL
        END
      )
      AS AP_INVOICE_ID
    ,
      (
        CASE
          WHEN XLA.SOURCE_APPLICATION_ID = 10036
            AND XLA.ENTITY_CODE          = 'EXPENDITURES'
            THEN XLA.SOURCE_ID_INT_1
            ELSE NULL
        END
      )
      AS PRJ_EXPENDITURE_ITEM_ID
    ,
      (
        CASE
          WHEN XLA.SOURCE_APPLICATION_ID = 222
            AND XLA.ENTITY_CODE          = 'TRANSACTIONS'
            THEN XLA.SOURCE_ID_INT_1
            ELSE NULL
        END
      )
      AS AR_CUSTOMER_TRX_ID
    ,
      (
        CASE
          WHEN XLA.SOURCE_APPLICATION_ID = 10096
            AND XLA.ENTITY_CODE in ('TRADE_RECEIPT_ACCOUNTING'
                                  ,'TRADE_ACCRUALS'
                                  ,'CS_RECEIPT_ACCRUAL'
                                  ,'LOGICAL_RECEIVING'
                                  ,'ACCRUAL_CLEARING'
                                  ,'CS_TRADE_ACCRUAL'
                                  ,'RETRO_PRICE_ADJUSTMENT'
                                  ,'DELIVER'
                                  ,'CS_INTER_ORG_RECEIPT'
                                  ,'PERIOD_END_ACCRUAL'
                                  ,'RECEIVING'
                                  ,'INVOICE_PRICE_ADJUSTMENT')
            THEN XLA.SOURCE_ID_INT_1
            ELSE NULL
        END
      )
      AS CMR_ACCOUNTING_EVENT_ID
    FROM
      XLA_TRANSACTION_ENTITIES XLA
  )
, po_num AS
  (
    SELECT
      CMRCV.ACCOUNTING_EVENT_ID
    , CMRCV.ACCOUNTING_LINE_TYPE
    , CMRCV.CMR_SUB_LEDGER_ID
    , EventEO.EVENT_ID        AS EventId
    , EventEO.LEDGER_ID       AS LedgerId
    , EventEO.LEGAL_ENTITY_ID AS LegalEntityId
    , PH.SEGMENT1                po_number
    , PH.PO_HEADER_ID
    FROM
      CMR_RCV_DISTRIBUTIONS          CMRCV
    , CMR_RCV_EVENT_COSTS            CostPEO
    , CMR_RCV_EVENTS                 EventEO
    , FUN_ALL_BUSINESS_UNITS_V       BusinessUnit
    , CMR_R_ACTIVE_PURCHASE_ORDDTL_V DtlPEO
    , PO_DISTRIBUTIONS_ALL           PEO
    , PO_HEADERS_ALL                 PH
    WHERE
      CostPEO.ACCOUNTING_EVENT_ID        = EventEO.ACCOUNTING_EVENT_ID
      AND EventEO.BUSINESS_UNIT_ID       = BusinessUnit.BU_ID
      AND EventEO.CMR_PO_DISTRIBUTION_ID = DtlPEO.CMR_PO_DISTRIBUTION_ID
      AND CMRCV.ACCOUNTING_EVENT_ID      = CostPEO.ACCOUNTING_EVENT_ID
      AND CMRCV.EVENT_COST_ID            = CostPEO.EVENT_COST_ID
      AND DtlPEO.EXTERNAL_SYSTEM_REF_ID  = PEO.PO_DISTRIBUTION_ID
      AND PH.PO_HEADER_ID                = PH.PO_HEADER_ID
  )
, Find AS
  (
    SELECT
      VVL.VALUE
    , VVL.VALUE_SET_CODE
    , VVL.DESCRIPTION Natural_account_description
    from
      FND_VS_TYPED_VALUES_VL VVL
      -- where
      -- VVL.VALUE_SET_CODE in ('UTAC_COA_IFRS_Account')
  )
-- , Ledger_main AS
SELECT
  sum( Accounted_cr)        ACCOUNTED_CREDIT
, sum(ACCOUNTED_DR)         ACCOUNTED_DEBIT
, sum(unrounded_entered_cr) ENTERED_CREDIT
, sum(unrounded_entered_dr) ENTERED_DEBIT
  -- , CHART_OF_ACCOUNTS_ID
, segment1                    BALANCING_SEGMENT
, segment4                    NATURAL_ACCOUNT
, currency_code               CURRENCY
, JE_CATEGORY_NAME            CATEGORY
, Period_name                 PERIOD
, BU_NAME                     EXPENDITURE_BU
, TRX_DATE                    TRANSACTION_DATE
, description                 BALANCING_SEGMENT_DESCRIPTION
, PRJ_EXPENDITURE_ITEM_ID     TRANSACTION_NUMBER
, INVOICE_NUM                 INVOICE_NUMBER
, po_number                   PO_NUMBER
, Natural_account_description NATURAL_ACCOUNT_DESCRIPTION
, ACCOUNTING_DATE
, Project_number                PROJECT_NUMBER
, EXPENDITURE_ORGANIZATION_NAME PROJECT_ORGANISATION
, TASK_NUMBER
, EXPENDITURE_CATEGORY_NAME    EXPENDITURE_CATEGORY
, EXPENDITURE_TYPE_NAME        EXPENDITURE_TYPE
, null                      as NET_BALANCE
, null                      as ACCOUNTING_STRING
FROM
  (
    SELECT
      Xlalines.ACCOUNTED_CR
    , Xlalines.ACCOUNTED_DR
    , TO_CHAR( Xlalines.ACCOUNTING_DATE, 'DD-MON-YYYY' , 'nls_date_language=American') ACCOUNTING_DATE
    , Xlalines.UNROUNDED_ENTERED_CR
    , Xlalines.UNROUNDED_ENTERED_DR
    , Xlalines.AE_HEADER_ID
    , Xlalines.AE_LINE_NUM
    , Xlalines.LEDGER_ID
    , Xlalines.ACCOUNTING_CLASS_CODE
    , Xlahdr.PERIOD_NAME
    , Xlahdr.JE_CATEGORY_NAME
    , Ledgers.NAME ledger_name
    , Ledgers.CHART_OF_ACCOUNTS_ID
    , Ledgers.CURRENCY_CODE
    , gl_code.segment1
    , gl_code.segment4
    , gl_code.s_g_0
    , gl_code.s_g_1
    , gl_code.GL_ACCOUNT_
    , gl_code.GL_ACCOUNT_c
    , gl_code.GL_BALANCING_
    , gl_code.GL_BALANCING_c
    , gl_code.segment2
    , gl_code.segment3
    , gl_code.segment5
    , gl_code.segment6
    , gl_code.segment7
      -- , RCTL.CUSTOMER_TRX_ID
      -- , PEI.EXPENDITURE_ITEM_DATE TRX_DATE
    , TO_CHAR( PEI.EXPENDITURE_ITEM_DATE, 'DD-MON-YYYY' , 'nls_date_language=American') TRX_DATE
    , HRO.BU_NAME
      -- , HRO.ORGANIZATION_ID
    , TransactionEntity.ENTITY_CODE
    , TransactionEntity.SOURCE_APPLICATION_ID
    , TransactionEntity.SOURCE_ID_INT_1
    , TransactionEntity.SECURITY_ID_INT_1
    , TransactionEntity.ENTITY_ID
    , TransactionEntity.AP_INVOICE_ID
    , TransactionEntity.AR_CUSTOMER_TRX_ID
    , TransactionEntity.CMR_ACCOUNTING_EVENT_ID
    , ValueSetTypedValuePEO.DESCRIPTION
    , TransactionEntity.PRJ_EXPENDITURE_ITEM_ID
    , XlaGlLedgers.LEDGER_ID AS LEDGER_ID4
    , AP.INVOICE_NUM
    , po_num.ACCOUNTING_EVENT_ID
    , po_num.ACCOUNTING_LINE_TYPE
    , po_num.CMR_SUB_LEDGER_ID
    , po_num.EventId
    , po_num.LedgerId
    , po_num.LegalEntityId
    , po_num.po_number
    , po_num.PO_HEADER_ID
    , Find .VALUE
    , Find .VALUE_SET_CODE
    , Find .Natural_account_description
    , pjb.Segment1 Project_number
    , PEI.EXPENDITURE_ITEM_ID
    , HOU.NAME EXPENDITURE_ORGANIZATION_NAME
    , PT.TASK_NUMBER
    , PECV.EXPENDITURE_CATEGORY_NAME
    , PETV.EXPENDITURE_TYPE_NAME
    FROM
      XLA_AE_LINES   Xlalines
    , XLA_AE_HEADERS Xlahdr
    , XLA_GL_LEDGERS XlaGlLedgers
    , GL_LEDGERS     Ledgers
    , gl_code
    , TransactionEntity
    , FND_VS_TYPED_VALUES_VL ValueSetTypedValuePEO
      -- , HR_ORGANIZATION_UNITS_F_TL  HRO
    , fun_all_business_units_v    HRO
    , HR_ALL_ORGANIZATION_UNITS_F OrganizationUnit
    , AP_INVOICES_ALL             AP
      -- , RA_CUSTOMER_TRX_ALL         RCTL
    , po_num
    , Find
    , pjf_projects_all_b          pjb
    , PJC_EXP_ITEMS_ALL           PEI
    , HR_ALL_ORGANIZATION_UNITS_X HOU
    , pjf_tasks_v                 PT
    , PJF_EXP_CATEGORIES_VL       PECV
    , PJF_EXP_TYPES_VL            PETV
    WHERE
      Xlalines.AE_HEADER_ID            = Xlahdr.AE_HEADER_ID(+)
      AND Xlahdr.ENTITY_ID             = TransactionEntity.ENTITY_ID(+)
      AND Xlalines.LEDGER_ID           = Ledgers.LEDGER_ID(+)
      AND Xlalines.LEDGER_ID           = XlaGlLedgers.LEDGER_ID(+)
      AND Xlalines.CODE_COMBINATION_ID = gl_code.s_g_0(+)
      AND Ledgers.CHART_OF_ACCOUNTS_ID = gl_code.s_g_1
      -- AND TransactionEntity.PRJ_EXPENDITURE_ITEM_ID =PJC.EXPENDITURE_ITEM_ID(+)
      -- AND  Ledgers.OBJECT_TYPE_CODE = 'L'
      AND gl_code.GL_BALANCING_               = ValueSetTypedValuePEO.VALUE(+)
      AND gl_code.GL_BALANCING_c              = ValueSetTypedValuePEO.VALUE_SET_CODE(+)
      AND TransactionEntity.SECURITY_ID_INT_1 = OrganizationUnit.ORGANIZATION_ID
      -- AND OrganizationUnit.ORGANIZATION_ID          = HRO.ORGANIZATION_ID(+)
      AND OrganizationUnit.ORGANIZATION_ID = HRO.BU_ID(+)
      AND TransactionEntity.AP_INVOICE_ID  = AP.INVOICE_ID(+)
      -- AND TransactionEntity.AR_CUSTOMER_TRX_ID      =RCTL.CUSTOMER_TRX_ID(+)
      AND TransactionEntity.CMR_ACCOUNTING_EVENT_ID =po_num.ACCOUNTING_EVENT_ID(+)
      AND Xlalines.ACCOUNTING_CLASS_CODE            = po_num.ACCOUNTING_LINE_TYPE(+)
      AND gl_code.GL_ACCOUNT_                       = Find .VALUE
      AND gl_code.GL_ACCOUNT_c                      = Find .VALUE_SET_CODE
      AND Find.VALUE_SET_CODE in ('UTAC_COA_IFRS_Account')
      AND PEI.EXPENDITURE_ORGANIZATION_ID           = HOU.ORGANIZATION_ID
      AND TransactionEntity.PRJ_EXPENDITURE_ITEM_ID = PEI.EXPENDITURE_ITEM_ID(+)
      AND PEI.PROJECT_ID                            = PJB.PROJECT_ID
      AND PEI.TASK_ID                               = PT.TASK_ID
      AND PEI.EXPENDITURE_TYPE_ID                   = PETV.EXPENDITURE_TYPE_ID
      AND PETV.EXPENDITURE_CATEGORY_ID              = PECV.EXPENDITURE_CATEGORY_ID
      -- AND
      -- (
      -- USERENV('LANG')
      -- )
      -- = HRO.LANGUAGE
  )
WHERE
  1 =1
  AND
  (
    BU_Name IN (:P_EXPENDITURE_BU)
    OR COALESCE(:P_EXPENDITURE_BU, NULL) IS NULL
  )
  AND
  (
    Period_name IN (:P_PERIOD_NAME)
    OR COALESCE(:P_PERIOD_NAME, NULL) IS NULL
  )
  AND
  (
    segment4 IN (:P_NATURAL_ACCOUNT)
    OR COALESCE(:P_NATURAL_ACCOUNT, NULL) IS NULL
  )
  -- and segment4               =530003
  -- and PRJ_EXPENDITURE_ITEM_ID=14029
group by
  Accounted_cr
, Accounted_dr
, JE_CATEGORY_NAME
, segment1
, segment4
, currency_code
  -- , ledger_name
, Period_name
, BU_NAME
, TRX_DATE
, description
, PRJ_EXPENDITURE_ITEM_ID
, INVOICE_NUM
, po_number
, Natural_account_description
, ACCOUNTING_DATE
, Project_number
, EXPENDITURE_ORGANIZATION_NAME
, TASK_NUMBER
, EXPENDITURE_CATEGORY_NAME
, EXPENDITURE_TYPE_NAME
, unrounded_entered_cr
, unrounded_entered_dr
order by
  ACCOUNTING_DATE
, segment4
, TRX_DATE