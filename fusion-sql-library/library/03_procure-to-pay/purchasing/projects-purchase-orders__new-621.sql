-- ============================================================
-- REPORT  : Projects Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : CMR_ALL_TRANSACTIONS_V, CMR_AP_INVOICE_INFO_V, CMR_PURCHASE_ORDER_INFO_V, CMR_RCV_DISTRIBUTIONS, CMR_RCV_EVENT_COSTS, CMR_RCV_EVENTS, CMR_RCV_TRANSACTIONS, EGP_SYSTEM_ITEMS_VL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_LEDGERS, GL_SEGMENT, HZ_PARTIES, PER_PERSON_NAMES_F_V, PJF_EXP_TYPES_VL, PJF_LATESTPROJECTMANAGER_V, PJF_PROJ_ELEMENTS_VL, PO_HEADER_ID, PO_HEADERS_ALL, PO_LINE_ID, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIERS, XLA_CMR_RCV_EVNT_DSTRBNS_V
-- PARAMS  : :P_AS_OF_DATE, :P_BU_NAME, :P_ITEM_NUMBER, :P_LIST_NAME, :P_RECEIPT_NUMBER, :P_SEGMENT1
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 621.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : projects, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select count(*) from (
With project as
  (
    SELECT
      ProjectPEO.DESCRIPTION AS DESCRIPTION0
    , ProjectPEO.NAME
    , ProjectPEO.PROJECT_ID
    , ProjectPEO.SEGMENT1
    , PersonNameDPEO.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE1
    , PersonNameDPEO.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE1
    , PersonNameDPEO.PERSON_NAME_ID
    , PersonNameDPEO.LIST_NAME
    FROM
      PJF_PROJECTS_ALL_VL        ProjectPEO
    , PJF_LATESTPROJECTMANAGER_V LatesProjectManagerPEO
    , PER_PERSON_NAMES_F_V       PersonNameDPEO
    WHERE
      ProjectPEO.PROJECT_ID                         = LatesProjectManagerPEO.PROJECT_ID(+)
      AND LatesProjectManagerPEO.RESOURCE_SOURCE_ID = PersonNameDPEO.PERSON_ID(+)
      AND trunc (sysdate) BETWEEN trunc (PersonNameDPEO.EFFECTIVE_START_DATE)AND trunc (PersonNameDPEO.EFFECTIVE_END_DATE)
  )
, Supplier as
  (
    SELECT
      Supplier.VENDOR_ID
    , Party.PARTY_ID
    , Party.PARTY_NAME
    FROM
      POZ_SUPPLIERS Supplier
    , HZ_PARTIES    Party
    WHERE
      Supplier.PARTY_ID = Party.PARTY_ID
  )
, GL_Segment AS
  (
    SELECT
      /*+ qb_name(AccountBIVO) */
      BIFlexfieldEO.CODE_COMBINATION_ID  AS s_g_0
    , BIFlexfieldEO.CHART_OF_ACCOUNTS_ID AS s_g_1
    , (decode(BIFlexfieldEO.CHART_OF_ACCOUNTS_ID, 9002, BIFlexfieldEO.SEGMENT1||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT2                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT3                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT4                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT5                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT6                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT7                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT8, 8002, BIFlexfieldEO.SEGMENT1        ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT2                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT3                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT4                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT5, 2001, BIFlexfieldEO.SEGMENT1        ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT2                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT3                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT4                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT5                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT6                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT7
                      , null)) AS CONCAT_VALUES
    , BIFlexfieldEO.SEGMENT1
    , BIFlexfieldEO.SEGMENT2
    , BIFlexfieldEO.SEGMENT3
    , BIFlexfieldEO.SEGMENT4
    , BIFlexfieldEO.SEGMENT5
    , BIFlexfieldEO.SEGMENT6
    , BIFlexfieldEO.SEGMENT7
    , BIFlexfieldEO.SEGMENT8
    FROM
      GL_CODE_COMBINATIONS BIFlexfieldEO
  )
select distinct 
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
, NVL(tab.TOTAL_INVOICE_QTY,0)
, tab.purchase_order
, tab.QUANTITY_RECEIVED
  -- , tab.item_number
, NVL(tab.item_number, (
    select distinct
      Item_number
    from
      (
        SELECT
          PurchasingDocumentShipment.LINE_LOCATION_ID
        , PurchasingDocumentLine.ITEM_DESCRIPTION AS ITEM_DESCRIPTION224
        , PurchasingDocumentLine.ITEM_ID          AS ITEM_ID225
          -- , PurchasingDocumentLine.LINE_NUM           AS LINE_NUM232
        , PurchasingDocumentLine.PO_LINE_ID AS PO_LINE_ID250
          -- , PurchasingDocumentLine.VENDOR_PRODUCT_NUM AS VENDOR_PRODUCT_NUM283
        , PurchasingDocumentHeader.PO_HEADER_ID AS PO_HEADER_ID350
          -- , PurchasingDocumentHeader.SEGMENT1         AS SEGMENT1365
          -- , PurchasingDocumentHeader.VENDOR_ID        AS VENDOR_ID383
        , POSystemParameters.INVENTORY_ORGANIZATION_ID
          -- , Category.CATEGORY_ID   AS C_CATEGORY_ID
          -- , Category.CATEGORY_NAME AS C_CATEGORY_NAME
        , ItemBasePEO.ITEM_NUMBER
          -- , PurchasingDocumentShipment.LINE_LOCATION_ID
        FROM
          PO_LINE_LOCATIONS_ALL    PurchasingDocumentShipment
        , PO_LINES_ALL             PurchasingDocumentLine
        , PO_HEADERS_ALL           PurchasingDocumentHeader
        , PO_SYSTEM_PARAMETERS_ALL POSystemParameters
        , EGP_SYSTEM_ITEMS_VL      ItemBasePEO
        WHERE
          (
            PurchasingDocumentShipment.PO_LINE_ID   = PurchasingDocumentLine.PO_LINE_ID
            AND PurchasingDocumentLine.PO_HEADER_ID = PurchasingDocumentHeader.PO_HEADER_ID
            AND PurchasingDocumentHeader.PRC_BU_ID  = POSystemParameters.PRC_BU_ID
          )
          AND PurchasingDocumentHeader.TYPE_LOOKUP_CODE   = 'STANDARD'
          AND PurchasingDocumentLine.ITEM_ID              = ItemBasePEO.INVENTORY_ITEM_ID
          AND POSystemParameters.INVENTORY_ORGANIZATION_ID= ItemBasePEO.ORGANIZATION_ID
          AND PurchasingDocumentShipment.LINE_LOCATION_ID = tab.PO_LINE_LOCATION_ID
      )
  )
  ) item_number
, tab.item_description
, tab.project_number
, tab.project_name
, tab.project_DESCRIPTION
, tab.EXPENDITURE_TYPE
, tab.Business_unit
, tab.task_name
, tab.task_number
, tab.project_manager
, tab.qty
, tab.total_uninvoiced_quantity
  -- ,  sum(tab.SOURCE_DOC_QTY)  Qty
  -- ,sum(total_uninvoiced_quantity) uty
  -- ,
   -- (tab.SOURCE_DOC_QTY-nvl(tab.TOTAL_INVOICE_QTY,0))                                  total_uninvoiced_quantity
, tab.PRICE *(tab.qty-nvl(tab.TOTAL_INVOICE_QTY,0)) total_uninvoiced_value
, tab.PARTY_NAME
, NVL(TAB.price,0)*NVL(TAb.QUANTITY_ORDERED,0)   PO_Line_value
, tab.PRICE       * nvl(tab.TOTAL_INVOICE_QTY,0) Invoice_value
-- , CONCAT_VALUES
FROM
  (
    SELECT distinct 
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
      -- , InvoiceInfoPEO.CMR_PO_DISTRIBUTION_ID AS CMR_PO_DISTRIBUTION_ID2
      -- , InvoiceInfoPEO.CMR_RCV_TRANSACTION_ID AS CMR_RCV_TRANSACTION_ID1
    , InvoiceInfoPEO.INVOICE_NUMBER AS INVOICE_NUMBER1
    , InvoiceInfoPEO.TOTAL_INVOICE_QTY
      -- , PoHeadersAll.PO_HEADER_ID AS PO_HEADER_ID2
      -- , PoHeadersAll.SEGMENT1 purchase_order
      -- , PoLineLocationsAll.LINE_LOCATION_ID AS LINE_LOCATION_ID1
      -- , PoLineLocationsAll.QUANTITY_RECEIVED
      -- , ItemBasePEO.BASE_ITEM_ID
      -- , CmrAllTransactionsPEO.ITEM_ORGANIZATION_ID
      -- , CmrRcvTransactionsDffPEO.PJC_PROJECT_ID
      -- , CmrRcvTransactionsDffPEO.PJC_EXPENDITURE_TYPE_ID
      -- , CmrRcvTransactionsDffPEO.PJC_TASK_ID
    , ItemBasePEO.item_number                                                                                            item_number
    , REPLACE(REPLACE(TO_CHAR(NVL(ItemBasePEO.description,PurchaseOrderInfoPEO.ITEM_DESCRIPTION)), CHR(13)), CHR(10))    item_description
    , project.segment1                                                                                                   project_number
    , project.name                                                                                                       project_name
    , project.DESCRIPTION0                                                                                               project_description
    , ExpenditureType.EXPENDITURE_TYPE_NAME                                                                              expenditure_type
    , BusinessUnitPEO.bu_name                                                                                            Business_unit
    , TaskStructurePEO.name                                                                                              task_name
    , TaskStructurePEO.element_number                                                                                    task_number
    , project.LIST_NAME                                                                                                  project_manager
    , PurchaseOrderInfoPEO.SOURCE_DOCUMENT_NUMBER                                                                     AS purchase_order
    , (CmrAllTransactionsPEO.SOURCE_DOC_QTY)                                                                             Qty
    , (CmrAllTransactionsPEO.SOURCE_DOC_QTY-nvl(InvoiceInfoPEO.TOTAL_INVOICE_QTY,0))                                     total_uninvoiced_quantity
      -- , sum(CmrAllTransactionsPEO.SOURCE_DOC_QTY)   Qty
    , ItemBasePEO.INVENTORY_ITEM_ID
    , ItemBasePEO.ORGANIZATION_ID
    , TaskStructurePEO.PROJ_ELEMENT_ID
    , ExpenditureType.EXPENDITURE_TYPE_ID
    , supplier.PARTY_NAME
    , GL_Segment.CONCAT_VALUES
    FROM
      CMR_ALL_TRANSACTIONS_V    CmrAllTransactionsPEO
    , CMR_PURCHASE_ORDER_INFO_V PurchaseOrderInfoPEO
    , CMR_AP_INVOICE_INFO_V     InvoiceInfoPEO
    , FUN_ALL_BUSINESS_UNITS_V  BusinessUnitPEO
    , EGP_SYSTEM_ITEMS_VL       ItemBasePEO
    , CMR_RCV_TRANSACTIONS      CmrRcvTransactionsDffPEO
    , project                   project
    , PJF_EXP_TYPES_VL          ExpenditureType
    , PJF_PROJ_ELEMENTS_VL      TaskStructurePEO
    , PO_HEADERS_ALL            PoHeadersAll
    , PO_LINE_LOCATIONS_ALL     PoLineLocationsAll
      ----
    , XLA_CMR_RCV_EVNT_DSTRBNS_V XlaCmrRcvEventDistributionsP1
    , CMR_RCV_DISTRIBUTIONS      ReceivingDistributionsPEO
    , GL_LEDGERS                 GlLedgers
    , CMR_RCV_EVENTS             ReceivingAccountingEventsPEO
    , CMR_RCV_EVENT_COSTS        CmrRcvEventCostsPEO
    , GL_Segment
    , Supplier
    WHERE
      CmrAllTransactionsPEO.PO_LINE_LOCATION_ID                = PurchaseOrderInfoPEO.PO_LINE_LOCATION_ID(+)
      AND CmrAllTransactionsPEO.CMR_PO_DISTRIBUTION_ID         = InvoiceInfoPEO.CMR_PO_DISTRIBUTION_ID(+)
      AND CmrAllTransactionsPEO.CMR_RCV_TRANSACTION_ID_DERIVED = InvoiceInfoPEO.CMR_RCV_TRANSACTION_ID_EA(+)
      AND CmrAllTransactionsPEO.PROFIT_CENTER_BUSINESS_UNIT_ID = BusinessUnitPEO.BU_ID
      AND CmrAllTransactionsPEO.INVENTORY_ITEM_ID              = ItemBasePEO.INVENTORY_ITEM_ID(+)
      AND CmrAllTransactionsPEO.ITEM_ORGANIZATION_ID           = ItemBasePEO.ORGANIZATION_ID(+)
      AND CmrAllTransactionsPEO.CMR_RCV_TRANSACTION_ID         = CmrRcvTransactionsDffPEO.CMR_RCV_TRANSACTION_ID(+)
      and CmrRcvTransactionsDffPEO.PJC_PROJECT_ID              = project.PROJECT_ID(+)
      AND CmrRcvTransactionsDffPEO.PJC_EXPENDITURE_TYPE_ID     = ExpenditureType.EXPENDITURE_TYPE_ID(+)
      AND CmrRcvTransactionsDffPEO.PJC_TASK_ID                 = TaskStructurePEO.PROJ_ELEMENT_ID(+)
      and CmrAllTransactionsPEO.TRANSACTION_TYPE              != 'Invoice Price Adjustment'
      AND CmrAllTransactionsPEO.PO_LINE_LOCATION_ID            = PoLineLocationsAll.LINE_LOCATION_ID(+)
      and PoHeadersAll.VENDOR_ID                               = Supplier.VENDOR_ID(+)
      AND PoLineLocationsAll.PO_HEADER_ID                      = PoHeadersAll.PO_HEADER_ID
	  --------------
      AND CmrAllTransactionsPEO.SOURCE_TABLE                   = ReceivingAccountingEventsPEO.EVENT_TXN_TABLE_NAME(+)
      AND CmrAllTransactionsPEO.TRANSACTION_ID                 = ReceivingAccountingEventsPEO.EVENT_TRANSACTION_ID(+)
      AND ReceivingDistributionsPEO.ACCOUNTING_EVENT_ID        = XlaCmrRcvEventDistributionsP1.ACCOUNTING_EVENT_ID(+)
      AND ReceivingDistributionsPEO.CMR_SUB_LEDGER_ID          = XlaCmrRcvEventDistributionsP1.CMR_SUB_LEDGER_ID(+)
      AND ReceivingAccountingEventsPEO.ACCOUNTING_EVENT_ID     = CmrRcvEventCostsPEO.ACCOUNTING_EVENT_ID(+)
      AND CmrRcvEventCostsPEO.ACCOUNTING_EVENT_ID              = ReceivingDistributionsPEO.ACCOUNTING_EVENT_ID(+)
      AND CmrRcvEventCostsPEO.EVENT_COST_ID                    = ReceivingDistributionsPEO.EVENT_COST_ID(+)
      AND ReceivingAccountingEventsPEO.LEDGER_ID               = GlLedgers.LEDGER_ID(+)
      AND GlLedgers.CHART_OF_ACCOUNTS_ID                       = GL_Segment.s_g_1(+)
      AND XlaCmrRcvEventDistributionsP1.CODE_COMBINATION_ID    = GL_Segment.s_g_0(+)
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
      AND
      (
        project.LIST_NAME IN (:P_LIST_NAME)
        OR COALESCE(:P_LIST_NAME,NULL)IS NULL
      )
      AND CmrAllTransactionsPEO.TRANSACTION_DATE <=:p_as_of_date
    group BY
      CmrAllTransactionsPEO.RECEIPT_LINE_NUMBER
    , CmrAllTransactionsPEO.RECEIPT_NUMBER
    , CmrAllTransactionsPEO.SOURCE_DOC_QTY
      -- ,CmrAllTransactionsPEO.TRANSACTION_DATE
    , PurchaseOrderInfoPEO.CURRENCY_CODE
    , PurchaseOrderInfoPEO.PRICE
    , PurchaseOrderInfoPEO.QUANTITY_ORDERED
    , PurchaseOrderInfoPEO.SOURCE_DOCUMENT_LINE_NUMBER
    , PurchaseOrderInfoPEO.UOM_CODE
    , InvoiceInfoPEO.INVOICE_NUMBER
    , InvoiceInfoPEO.TOTAL_INVOICE_QTY
    , PurchaseOrderInfoPEO.SOURCE_DOCUMENT_NUMBER
    , PurchaseOrderInfoPEO.PO_LINE_LOCATION_ID
      -- , PoLineLocationsAll.QUANTITY_RECEIVED
    , ItemBasePEO.item_number
    , NVL(ItemBasePEO.description,PurchaseOrderInfoPEO.ITEM_DESCRIPTION)
    , project.segment1
    , project.name
    , project.DESCRIPTION0
    , ExpenditureType.EXPENDITURE_TYPE_NAME
    , BusinessUnitPEO.bu_name
    , TaskStructurePEO.name
    , TaskStructurePEO.element_number
    , project.LIST_NAME
    , (CmrAllTransactionsPEO.SOURCE_DOC_QTY-nvl(InvoiceInfoPEO.TOTAL_INVOICE_QTY,0))
    , ItemBasePEO.INVENTORY_ITEM_ID
    , ItemBasePEO.ORGANIZATION_ID
    , TaskStructurePEO.PROJ_ELEMENT_ID
    , ExpenditureType.EXPENDITURE_TYPE_ID
    , supplier.PARTY_NAME
    , GL_Segment.CONCAT_VALUES
  )
  tab
WHERE
  1                                                    =1
  and tab.PRICE *(tab.qty-nvl(tab.TOTAL_INVOICE_QTY,0))>0
  -- )
  )