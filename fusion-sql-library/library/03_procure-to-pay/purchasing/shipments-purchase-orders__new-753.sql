-- ============================================================
-- REPORT  : Shipments Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : CMR_ALL_TRANSACTIONS_V, CMR_PURCHASE_ORDER_INFO_V, CMR_RCV_DISTRIBUTIONS, CMR_RCV_EVENT_COSTS, CMR_RCV_EVENTS, EGP_SYSTEM_ITEMS_VL, FND_TERRITORIES_VL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_LEDGERS, INV_ORG_PARAMETERS, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS_V, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS, XLA_CMR_RCV_EVNT_DSTRBNS_V
-- PARAMS  : :P_AS_OF_DATE, :P_LEDGER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 753.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--Receiving Inspection Inventory Report--

with vend_infor as
  (
    select distinct
      psv.SEGMENT1
    , psv.VENDOR_ID
    , vsite.VENDOR_SITE_ID
    , psv.VENDOR_NAME
    , vsite.vendor_site_code SUPPLIER_SITE
    , coun.TERRITORY_SHORT_NAME
    from
      POZ_SUPPLIERS_V          psv
    , POZ_SUPPLIER_SITES_ALL_M vsite
    , POZ_SUPPLIER_SITES_V     addr
    , fnd_territories_vl       coun
    where
      1                          =1
      AND vsite.VENDOR_ID        = PSV.VENDOR_ID
      AND vsite.vendor_site_code = addr.vendor_site_code
      AND addr.country           = coun.TERRITORY_CODE
  )

, receipt_cost_dist as 
(select
  CmrAllTransactionsPEO.RECEIPT_NUMBER
, PurchaseOrderInfoPEO.SOURCE_DOCUMENT_NUMBER
, ItemBasePEO.item_number
, CmrAllTransactionsPEO.INVENTORY_ITEM_ID
, ReceivingDistributionsPEO.ACCOUNTING_LINE_TYPE
, CmrRcvEventCostsPEO.EVENT_COST_SOURCE
, BIFlexfieldEO.SEGMENT1
, BIFlexfieldEO.SEGMENT2
, BIFlexfieldEO.SEGMENT3
, BIFlexfieldEO.SEGMENT5
, BIFlexfieldEO.CODE_COMBINATION_ID  
, BIFlexfieldEO.CHART_OF_ACCOUNTS_ID 
, CmrAllTransactionsPEO.TRANSACTION_DATE
, GlLedgers.Name
, ReceivingDistributionsPEO.LEDGER_AMOUNT
, ReceivingDistributionsPEO.LEDGER_CURRENCY_CODE
from
  CMR_ALL_TRANSACTIONS_V     CmrAllTransactionsPEO
, CMR_PURCHASE_ORDER_INFO_V  PurchaseOrderInfoPEO
, EGP_SYSTEM_ITEMS_VL        ItemBasePEO
, CMR_RCV_DISTRIBUTIONS      ReceivingDistributionsPEO
, CMR_RCV_EVENT_COSTS        CmrRcvEventCostsPEO
, CMR_RCV_EVENTS             ReceivingAccountingEventsPEO
, GL_CODE_COMBINATIONS       BIFlexfieldEO
, GL_LEDGERS                 GlLedgers
, XLA_CMR_RCV_EVNT_DSTRBNS_V XlaCmrRcvEventDistributionsP1
where
  CmrAllTransactionsPEO.PO_LINE_LOCATION_ID             = PurchaseOrderInfoPEO.PO_LINE_LOCATION_ID(+)
  AND CmrAllTransactionsPEO.INVENTORY_ITEM_ID           = ItemBasePEO.INVENTORY_ITEM_ID(+)
  AND CmrAllTransactionsPEO.ITEM_ORGANIZATION_ID        = ItemBasePEO.ORGANIZATION_ID(+)
  AND CmrRcvEventCostsPEO.ACCOUNTING_EVENT_ID           = ReceivingDistributionsPEO.ACCOUNTING_EVENT_ID(+)
  AND CmrRcvEventCostsPEO.EVENT_COST_ID                 = ReceivingDistributionsPEO.EVENT_COST_ID(+)
  AND ReceivingAccountingEventsPEO.ACCOUNTING_EVENT_ID  = CmrRcvEventCostsPEO.ACCOUNTING_EVENT_ID(+)
  AND CmrAllTransactionsPEO.SOURCE_TABLE                = ReceivingAccountingEventsPEO.EVENT_TXN_TABLE_NAME(+)
  AND CmrAllTransactionsPEO.TRANSACTION_ID              = ReceivingAccountingEventsPEO.EVENT_TRANSACTION_ID(+)
  AND ReceivingAccountingEventsPEO.LEDGER_ID            = GlLedgers.LEDGER_ID(+)
  AND GlLedgers.CHART_OF_ACCOUNTS_ID                    = BIFlexfieldEO.CHART_OF_ACCOUNTS_ID(+)
  and ReceivingDistributionsPEO.ACCOUNTING_EVENT_ID     = XlaCmrRcvEventDistributionsP1.ACCOUNTING_EVENT_ID(+)
  AND ReceivingDistributionsPEO.CMR_SUB_LEDGER_ID       = XlaCmrRcvEventDistributionsP1.CMR_SUB_LEDGER_ID(+)
  AND XlaCmrRcvEventDistributionsP1.CODE_COMBINATION_ID = BIFlexfieldEO.CODE_COMBINATION_ID(+)
  -- and CmrAllTransactionsPEO.RECEIPT_NUMBER              = '24728'
  -- and PurchaseOrderInfoPEO.SOURCE_DOCUMENT_NUMBER       ='PUS11931'
  -- and ItemBasePEO.item_number                           ='1973973003'
  and ReceivingDistributionsPEO.ACCOUNTING_LINE_TYPE    = 'RECEIVING_INSPECTION'
  and CmrRcvEventCostsPEO.EVENT_COST_SOURCE             ='PO_PRICE'
  and BIFlexfieldEO.SEGMENT1 ='200'
  and BIFlexfieldEO.SEGMENT2 ='131040'
  and BIFlexfieldEO.SEGMENT3 ='0000'
  and BIFlexfieldEO.SEGMENT5 ='000'
  and TRUNC(:p_as_of_date)>=TRUNC(CmrAllTransactionsPEO.TRANSACTION_DATE)
  AND GlLedgers.Name IN (:p_ledger)
  )
  -- )
select
qry.LEDGER
, qry.ENTITY
, qry.ACCOUNT
, qry.COST_CENTER
, qry.INTERCOMPANY
, sum(qry.Committed) amount
, qry.LEDGER_CURRENCY_CODE CURRENCY
, qry.PurchaseOr
 
FROM
(
SELECT
  BUS.BU_NAME
, PO.SEGMENT1     PurchaseOr
, psv.SEGMENT1    Supplier
, RSH.RECEIPT_NUM Grn
, (
    SELECT
      Item.ITEM_NUMBER
    FROM
      EGP_SYSTEM_ITEMS_B Item
    , inv_org_parameters inv_org
    WHERE
      1                             =1
      and inv_org.organization_code = 'GIM'
      and PL.ITEM_ID                = Item.INVENTORY_ITEM_ID
      and inv_org.organization_id   = Item.organization_id
  )
                       AS StockCode
, RSL.ITEM_DESCRIPTION AS StockDescr
, (
    SELECT
      subinventory_code
    FROM
      (
        SELECT
          subinventory_code
        FROM
          inv_item_loc_defaults ild
        WHERE
          ild.inventory_item_id        = pl.item_id
          AND ild.organization_id      = PLL.ship_to_organization_id
          AND ild.locator_id IS NOT NULL
        ORDER BY
          creation_date DESC
      )
    WHERE
      ROWNUM = 1
  )
                           WH
, PL.QUANTITY              OrigPurchV
, RSL.QUANTITY_RECEIVED    QtyReceive
, RT.CREATION_DATE      AS OrigReceipD
,'Inspection required'     Status
, PL.UOM_CODE              UOM
, PL.UNIT_PRICE
  -- ,(PL.UNIT_PRICE * RSL.QUANTITY_RECEIVED) Committed
  , gl.LEDGER_AMOUNT Committed
  , GL.SEGMENT1 ENTITY
  , GL.SEGMENT2 ACCOUNT
  , GL.SEGMENT3 COST_CENTER
  , GL.SEGMENT5 INTERCOMPANY
  ,'Purchase Order'  OrderType
  , GL.Name LEDGER
  , GL.LEDGER_CURRENCY_CODE LEDGER_CURRENCY_CODE
  --------------------
  --------------------
FROM
  ------Reciepts
  RCV_SHIPMENT_HEADERS RSH
, RCV_SHIPMENT_LINES   RSL
  ---,INV_MATERIAL_TXNS x
, RCV_TRANSACTIONS RT
  ----------Supplier
, vend_infor psv
  ---,HZ_PARTIES HZ
  ------Purchase order
, PO_HEADERS_ALL           PO
, PO_LINES_all             PL
, po_line_locations_all    PLL
, FUN_ALL_BUSINESS_UNITS_V BUS
  -------------------------
  , receipt_cost_dist GL
  ----------------
  -------------------------
WHERE
  1=1
  -------------------------
  and RSH.RECEIPT_NUM       = gl.RECEIPT_NUMBER
  and PO.SEGMENT1           = gl.SOURCE_DOCUMENT_NUMBER
  and pl.item_id = gl.INVENTORY_ITEM_ID
  AND RSL.QUANTITY_REJECTED = 0
  AND
  (
    RSL.QUANTITY_ACCEPTED     = 0
    or RSL.QUANTITY_DELIVERED = 0
  )
  ---AND PL.ITEM_ID =  100000015913039
  ---AND PLL.QUANTITY_RECEIVED = RSL.QUANTITY_RECEIVED
  ---AND RSH.RECEIPT_NUM = 36
  AND RSL.ROUTING_HEADER_ID = 2 -- Inspection Required
  AND RT.TRANSACTION_TYPE   = 'RECEIVE'
  AND RSH.SHIPMENT_HEADER_ID= RSL.SHIPMENT_HEADER_ID
  AND RT.shipment_header_id = RSH.SHIPMENT_HEADER_ID
  AND RT.SHIPMENT_LINE_ID   = RSL.SHIPMENT_LINE_ID
  AND RT.PO_HEADER_ID       = PO.po_header_id
  and RT.PO_HEADER_ID       = PL.po_header_id
  and RT.PO_LINE_ID         = PL.po_line_id
  AND PO.PRC_BU_ID          = BUS.BU_ID
  ---AND rsh.vendor_id = supplier.vendor_id
  AND PO.VENDOR_ID              = PSV.VENDOR_ID
  AND PO.VENDOR_SITE_ID         = PSV.VENDOR_SITE_ID
  AND PO.PO_HEADER_ID           = RSL.PO_HEADER_ID
  AND PL.PO_LINE_ID             = RSL.PO_LINE_ID
  AND PO.PO_HEADER_ID           = PL.PO_HEADER_ID
  AND PL.po_line_id             = PLL.po_line_id
  AND PL.po_header_id           = PLL.po_header_id
  AND RT.PO_LINE_LOCATION_ID    = PLL.LINE_LOCATION_ID
  AND RSH.RECEIPT_NUM IS NOT NULL
  and BUS.BU_NAME='Cohu US Delta'
  -- and PO.SEGMENT1 like '%PUS1262%'
  -- and
  -- (
  -- GL.NAME in(:p_ledger)
  -- or coalesce(:p_ledger,null)is NULL
  -- )
  and TRUNC(:p_as_of_date)>=TRUNC(RT.TRANSACTION_DATE)
         -- and gl.ENTITY            ='200'
  -- and gl.ACCOUNT           ='131040'
  )
  qry
  where qry.Committed>0
  group by
    qry.ENTITY
  , qry.ACCOUNT
  , qry.COST_CENTER
  , qry.INTERCOMPANY
  , qry.LEDGER_CURRENCY_CODE
  , qry.LEDGER
  , qry.PurchaseOr
  