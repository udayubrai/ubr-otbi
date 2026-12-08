-- ============================================================
-- REPORT  : Purchase Orders Receiving (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : CMR_ALL_TRANSACTIONS_V, CMR_PURCHASE_ORDER_INFO_V, CMR_RCV_DISTRIBUTIONS, CMR_RCV_EVENT_COSTS, CMR_RCV_EVENTS, PJF_PROJECTS_ALL_B, PO_LINE_LOCATION_ID1, XLA_CMR_RCV_EVNT_DSTRBNS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 451.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      distinct T4556536.C10378082 as c2
      , T4556536.C25937351        as c3
    from
      (
        SELECT
          V225332622.SEGMENT2                  AS C10378082
          , V443674706.SOURCE_DOCUMENT_NUMBER1 AS C25937351
          , V170614900.EXPENDITURE_ITEM_ID     AS C195472121
          , V225332622.PROJECT_ID              AS PKA_ProjectId0
          , V443674706.PO_LINE_LOCATION_ID1    AS PKA_PurchaseOrderInfoPEOPoLin0
        FROM
          (
            SELECT
              ExpenditureItemPEO.EXPENDITURE_ITEM_ID
              , ExpenditureItemPEO.ORIGINAL_DIST_ID
              , ExpenditureItemPEO.PROJECT_ID
            FROM
              PJC_EXP_ITEMS_ALL ExpenditureItemPEO
            WHERE
              1=1) V170614900
          , (
            SELECT
              ProjectBasePEO.PROJECT_ID
              , ProjectBasePEO.SEGMENT1 AS SEGMENT2
            FROM
              PJF_PROJECTS_ALL_B ProjectBasePEO) V225332622
          , (
            SELECT
              CmrAllTransactionsPEO.SOURCE_TABLE
              , CmrAllTransactionsPEO.TRANSACTION_ID
              , XlaCmrRcvEventDistributionsP1.CMR_SUB_LEDGER_ID
              , PurchaseOrderInfoPEO.PO_LINE_LOCATION_ID    AS PO_LINE_LOCATION_ID1
              , PurchaseOrderInfoPEO.SOURCE_DOCUMENT_NUMBER AS SOURCE_DOCUMENT_NUMBER1
            FROM
              CMR_ALL_TRANSACTIONS_V CmrAllTransactionsPEO
              , CMR_RCV_EVENTS ReceivingAccountingEventsPEO
              , CMR_RCV_EVENT_COSTS CmrRcvEventCostsPEO
              , CMR_RCV_DISTRIBUTIONS ReceivingDistributionsPEO
              , XLA_CMR_RCV_EVNT_DSTRBNS_V XlaCmrRcvEventDistributionsP1
              , CMR_PURCHASE_ORDER_INFO_V PurchaseOrderInfoPEO
            WHERE
              ReceivingDistributionsPEO.ACCOUNTING_EVENT_ID      = XlaCmrRcvEventDistributionsP1.ACCOUNTING_EVENT_ID(+)
            AND ReceivingDistributionsPEO.CMR_SUB_LEDGER_ID      = XlaCmrRcvEventDistributionsP1.CMR_SUB_LEDGER_ID(  +)
            AND ReceivingAccountingEventsPEO.ACCOUNTING_EVENT_ID = CmrRcvEventCostsPEO.ACCOUNTING_EVENT_ID(          +)
            AND CmrRcvEventCostsPEO.ACCOUNTING_EVENT_ID          = ReceivingDistributionsPEO.ACCOUNTING_EVENT_ID(    +)
            AND CmrRcvEventCostsPEO.EVENT_COST_ID                = ReceivingDistributionsPEO.EVENT_COST_ID(          +)
            AND CmrAllTransactionsPEO.PO_LINE_LOCATION_ID        = PurchaseOrderInfoPEO.PO_LINE_LOCATION_ID(         +)
            AND CmrAllTransactionsPEO.SOURCE_TABLE               = ReceivingAccountingEventsPEO.EVENT_TXN_TABLE_NAME(+)
            AND CmrAllTransactionsPEO.TRANSACTION_ID             = ReceivingAccountingEventsPEO.EVENT_TRANSACTION_ID(+)) V443674706
        WHERE
          (
            V170614900.PROJECT_ID         = V225332622.PROJECT_ID
          AND V170614900.ORIGINAL_DIST_ID = V443674706.CMR_SUB_LEDGER_ID(+))
        AND (
            (
              (
                V225332622.SEGMENT2 = 'IFI-Planned-HR-1' ) ) )) T4556536)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
from
  (
    select
      0       as c1
      , D1.c2 as c2
      , D1.c3 as c3
    from
      SAWITH0 D1
    order by
      c2
      , c3 ) D1
where
  rownum <= 75001