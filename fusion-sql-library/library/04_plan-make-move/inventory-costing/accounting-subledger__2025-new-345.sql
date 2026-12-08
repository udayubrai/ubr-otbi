-- ============================================================
-- REPORT  : Accounting Subledger (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_ALL_COST_TRANSACTIONS_V, CST_COST_DISTRIBUTION_LINES, CST_COST_DISTRIBUTIONS, CST_COST_ORG_BOOKS, CST_COST_ORGS_V, GL_CODE_COMBINATIONS, GL_LEDGERS, XLA_EVENT_TYPES_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 345@2025-02-19_211033 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
  EventTypeTranslationPEO.APPLICATION_ID     AS APPLICATION_ID1
  , EventTypeTranslationPEO.LANGUAGE         AS LANGUAGE1
  , EventTypeTranslationPEO.ENTITY_CODE      AS ENTITY_CODE1
  , EventTypeTranslationPEO.EVENT_CLASS_CODE AS EVENT_CLASS_CODE1
  , EventTypeTranslationPEO.EVENT_TYPE_CODE
  -- , CostDistributionLinesPEO.DISTRIBUTION_LINE_ID AS DISTRIBUTION_LINE_ID1
  , CostDistributionLinesPEO.ACCOUNTING_LINE_TYPE
  , CostDistributionLinesPEO.SLA_CODE_COMBINATION_ID
  -- , CostAllTransactionsVPEO.TRANSACTION_ID    AS TRANSACTION_ID1
  , CostAllTransactionsVPEO.COST_ORG_ID       AS COST_ORG_ID2
  , CostAllTransactionsVPEO.COST_BOOK_ID      AS COST_BOOK_ID2
  , CostAllTransactionsVPEO.INVENTORY_ITEM_ID AS INVENTORY_ITEM_ID1
  , CostAllTransactionsVPEO.ITEM_ORGANIZATION_ID
  , GlLedgers.CHART_OF_ACCOUNTS_ID
  ,gcc.SEGMENT1
  ,gcc.SEGMENT2
  ,gcc.SEGMENT4
FROM
  CST_ALL_COST_TRANSACTIONS_V CostAllTransactionsVPEO
  , CST_COST_DISTRIBUTIONS CostDistributionsPEO
  , CST_COST_DISTRIBUTION_LINES CostDistributionLinesPEO
  , CST_COST_ORG_BOOKS CostOrgBookPEO
  , CST_COST_ORGS_V CostOrganizationVPEO
  , XLA_EVENT_TYPES_TL EventTypeTranslationPEO
  , GL_LEDGERS GlLedgers
  ,GL_code_combinations GCC
WHERE
  (
    CostAllTransactionsVPEO.TRANSACTION_ID = CostDistributionsPEO.TRANSACTION_ID(+)
  AND (
      DECODE(CostAllTransactionsVPEO.source_table
        , 'CST_ACCTG_ONLY_TXNS','INVOICE_PRICE_CLEARING'
          , 'Z')) = (DECODE(costdistributionspeo.event_class_Code
      , 'INVOICE_PRICE_CLEARING','INVOICE_PRICE_CLEARING'
        , 'Z'))
  AND CostDistributionsPEO.DISTRIBUTION_ID  = CostDistributionLinesPEO.DISTRIBUTION_ID(+)
  AND CostAllTransactionsVPEO.COST_ORG_ID   = CostOrgBookPEO.COST_ORG_ID(              +)
  AND CostAllTransactionsVPEO.COST_BOOK_ID  = CostOrgBookPEO.COST_BOOK_ID(             +)
  AND CostOrgBookPEO.COST_ORG_ID            = CostOrganizationVPEO.COST_ORG_ID
  AND CostDistributionsPEO.EVENT_TYPE_CODE  = EventTypeTranslationPEO.EVENT_TYPE_CODE( +)
  AND CostDistributionsPEO.ENTITY_CODE      = EventTypeTranslationPEO.ENTITY_CODE(     +)
  AND CostDistributionsPEO.EVENT_CLASS_CODE = EventTypeTranslationPEO.EVENT_CLASS_CODE(+)
  AND CostOrgBookPEO.LEDGER_ID              = GlLedgers.LEDGER_ID(                     +)
  AND (
      SYSDATE BETWEEN CostOrganizationVPEO.EFFECTIVE_START_DATE AND CostOrganizationVPEO.EFFECTIVE_END_DATE)
  AND CostDistributionLinesPEO.ACCOUNTING_LINE_TYPE='INVENTORY_VALUATION'
  -- AND EventTypeTranslationPEO.EVENT_TYPE_CODE IN ('ACCOUNT_ALIAS_RECEIPT'
                                                 -- , 'WORK_IN_PROCESS_PICK')
  AND GlLedgers.CHART_OF_ACCOUNTS_ID                   = GCC.CHART_OF_ACCOUNTS_ID( +)
  AND CostDistributionLinesPEO.SLA_CODE_COMBINATION_ID = GCC.CODE_COMBINATION_ID(  +)
  AND EventTypeTranslationPEO.LANGUAGE                 ='US'
    -- AND GlLedgers.CHART_OF_ACCOUNTS_ID=5001
  AND CostAllTransactionsVPEO.COST_ORG_ID      = 300000004636555
  AND CostAllTransactionsVPEO.COST_BOOK_ID     = 300000004694518
  AND CostAllTransactionsVPEO.INVENTORY_ITEM_ID=100000005611583 )