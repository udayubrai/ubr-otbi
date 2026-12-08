-- ============================================================
-- REPORT  : Purchase Orders Receipts (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : CMR_ALL_TRANSACTIONS_V, CMR_AP_INVOICE_INFO_V, CMR_PURCHASE_ORDER_INFO_V, CMR_RCV_TRANSACTIONS, EGP_SYSTEM_ITEMS_VL, FUN_ALL_BUSINESS_UNITS_V
-- PARAMS  : :P_AS_OF_DATE, :P_BU_NAME, :P_ITEM_NUMBER, :P_RECEIPT_NUMBER, :P_SEGMENT1
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 298.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================

select
  tab.RECEIPT_LINE_NUMBER
, tab.RECEIPT_NUMBER
  -- ,tab.SOURCE_DOC_QTY
, tab.TRANSACTION_DATE
, tab.CURRENCY_CODE
, tab.PRICE
, tab.QUANTITY_ORDERED
, tab.SOURCE_DOCUMENT_LINE_NUMBER
, tab.UOM_CODE
, tab.INVOICE_NUMBER1
, tab.TOTAL_INVOICE_QTY
, tab.purchase_order
, tab.QUANTITY_RECEIVED
, tab.Business_unit
, tab.qty
, tab.total_uninvoiced_quantity

   -- ,(tab.SOURCE_DOC_QTY-nvl(tab.TOTAL_INVOICE_QTY,0))                                  total_uninvoiced_quantity
, tab.PRICE *(tab.qty-nvl(tab.TOTAL_INVOICE_QTY,0)) total_uninvoiced_value
, tab.INVENTORY_ITEM_ID
, tab.ORGANIZATION_ID
FROM
  (
    SELECT
      -- CmrAllTransactionsPEO.PROFIT_CENTER_BUSINESS_UNIT_ID
      CmrAllTransactionsPEO.RECEIPT_LINE_NUMBER
    , CmrAllTransactionsPEO.RECEIPT_NUMBER
    , CmrAllTransactionsPEO.SOURCE_DOC_QTY quantity_received
      -- , CmrAllTransactionsPEO.SOURCE_TABLE
    , max(CmrAllTransactionsPEO.TRANSACTION_DATE) TRANSACTION_DATE
      -- , CmrAllTransactionsPEO.TRANSACTION_ID
    , PurchaseOrderInfoPEO.CURRENCY_CODE       AS CURRENCY_CODE
    , PurchaseOrderInfoPEO.PO_LINE_LOCATION_ID AS PO_LINE_LOCATION_ID
    , PurchaseOrderInfoPEO.PRICE
    , PurchaseOrderInfoPEO.QUANTITY_ORDERED
    , PurchaseOrderInfoPEO.SOURCE_DOCUMENT_LINE_NUMBER
    , PurchaseOrderInfoPEO.UOM_CODE
    , InvoiceInfoPEO.INVOICE_NUMBER AS INVOICE_NUMBER1
    , InvoiceInfoPEO.TOTAL_INVOICE_QTY
    , BusinessUnitPEO.bu_name  Business_unit
    , PurchaseOrderInfoPEO.SOURCE_DOCUMENT_NUMBER                                                                     AS purchase_order
    -- , (CmrAllTransactionsPEO.SOURCE_DOC_QTY)                                                                              Qty
    -- , (CmrAllTransactionsPEO.SOURCE_DOC_QTY-nvl(InvoiceInfoPEO.TOTAL_INVOICE_QTY,0))                                     total_uninvoiced_quantity
      , sum(CmrAllTransactionsPEO.SOURCE_DOC_QTY)   Qty
    , ItemBasePEO.INVENTORY_ITEM_ID
    , ItemBasePEO.ORGANIZATION_ID
    FROM
      CMR_ALL_TRANSACTIONS_V    CmrAllTransactionsPEO
    , CMR_PURCHASE_ORDER_INFO_V PurchaseOrderInfoPEO
    , CMR_AP_INVOICE_INFO_V     InvoiceInfoPEO
    , FUN_ALL_BUSINESS_UNITS_V  BusinessUnitPEO
    , EGP_SYSTEM_ITEMS_VL       ItemBasePEO
    , CMR_RCV_TRANSACTIONS      CmrRcvTransactionsDffPEO
    -- , project                   project
    -- , PJF_EXP_TYPES_VL          ExpenditureType
    -- , PJF_PROJ_ELEMENTS_VL      TaskStructurePEO
    WHERE
      CmrAllTransactionsPEO.PO_LINE_LOCATION_ID                = PurchaseOrderInfoPEO.PO_LINE_LOCATION_ID(+)
      AND CmrAllTransactionsPEO.CMR_PO_DISTRIBUTION_ID         = InvoiceInfoPEO.CMR_PO_DISTRIBUTION_ID(+)
      AND CmrAllTransactionsPEO.CMR_RCV_TRANSACTION_ID_DERIVED = InvoiceInfoPEO.CMR_RCV_TRANSACTION_ID_EA(+)
      AND CmrAllTransactionsPEO.PROFIT_CENTER_BUSINESS_UNIT_ID = BusinessUnitPEO.BU_ID
      AND CmrAllTransactionsPEO.INVENTORY_ITEM_ID              = ItemBasePEO.INVENTORY_ITEM_ID(+)
      AND CmrAllTransactionsPEO.ITEM_ORGANIZATION_ID           = ItemBasePEO.ORGANIZATION_ID(+)
      AND CmrAllTransactionsPEO.CMR_RCV_TRANSACTION_ID         = CmrRcvTransactionsDffPEO.CMR_RCV_TRANSACTION_ID(+)
      and CmrAllTransactionsPEO.TRANSACTION_TYPE              != 'Invoice Price Adjustment'
      -- and PurchaseOrderInfoPEO.SOURCE_DOCUMENT_NUMBER='SVPO000158'
      AND
      (
        BusinessUnitPEO.BU_NAME IN (:P_BU_NAME)
        OR COALESCE(:P_BU_NAME,NULL)IS NULL
      )
      AND
      (
        PurchaseOrderInfoPEO.SOURCE_DOCUMENT_NUMBER IN (:P_segment1)
        OR COALESCE(:P_segment1,NULL)IS NULL
      )
      AND
      (
        CmrAllTransactionsPEO.RECEIPT_NUMBER IN (:P_RECEIPT_NUMBER)
        OR COALESCE(:P_RECEIPT_NUMBER,NULL)IS NULL
      )
      AND
      (
        ItemBasePEO.item_number IN (:P_item_number)
        OR COALESCE(:P_item_number,NULL)IS NULL
      )
      -- AND
      -- (
        -- project.LIST_NAME IN (:P_LIST_NAME)
        -- OR COALESCE(:P_LIST_NAME,NULL)IS NULL
      -- )
      AND CmrAllTransactionsPEO.TRANSACTION_DATE <=:p_as_of_date
    group BY
      CmrAllTransactionsPEO.RECEIPT_LINE_NUMBER
    , CmrAllTransactionsPEO.RECEIPT_NUMBER
    -- , CmrAllTransactionsPEO.SOURCE_DOC_QTY
    , PurchaseOrderInfoPEO.CURRENCY_CODE
    , PurchaseOrderInfoPEO.PRICE
    , PurchaseOrderInfoPEO.QUANTITY_ORDERED
    , PurchaseOrderInfoPEO.SOURCE_DOCUMENT_LINE_NUMBER
    , PurchaseOrderInfoPEO.UOM_CODE
    , InvoiceInfoPEO.INVOICE_NUMBER
    , InvoiceInfoPEO.TOTAL_INVOICE_QTY
    , PurchaseOrderInfoPEO.SOURCE_DOCUMENT_NUMBER
    , PurchaseOrderInfoPEO.PO_LINE_LOCATION_ID
    , BusinessUnitPEO.bu_name
    -- , (CmrAllTransactionsPEO.SOURCE_DOC_QTY-nvl(InvoiceInfoPEO.TOTAL_INVOICE_QTY,0))
    , ItemBasePEO.INVENTORY_ITEM_ID
    , ItemBasePEO.ORGANIZATION_ID
  )
  tab
WHERE
  1                                                    =1
  -- and tab.PRICE *(tab.qty-nvl(tab.TOTAL_INVOICE_QTY,0))>0
  -- )