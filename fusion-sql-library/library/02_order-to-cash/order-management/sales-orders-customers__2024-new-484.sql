-- ============================================================
-- REPORT  : Sales Orders Customers (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, EGP_SYSTEM_ITEMS_VL, FND_LOOKUPS, HR_ORGANIZATION_UNITS, HZ_PARTIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 484.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- Sales Revenue Reconciliation DM
WITH SALES_ORDER_DETAILS AS
  (
    SELECT
      DHA.ORDER_NUMBER       AS ORDER_NUMBER
      , LPS.MEANING          AS ORDER_TYPE
      , ESIV.ITEM_NUMBER     AS ITEM_NUMBER
      , ESIV.DESCRIPTION     AS ITEM_DESCRIPTION
      , HP_BILL.PARTY_NUMBER AS CUSTOMER_NUMBER
      , HP_BILL.PARTY_NAME   AS CUSTOMER_NAME
      , HRU.NAME
    FROM
      DOO_HEADERS_ALL DHA
      , DOO_LINES_ALL DLA
      , DOO_FULFILL_LINES_ALL DFLA
      , FND_LOOKUPS LPS
      , EGP_SYSTEM_ITEMS_VL ESIV
      , HR_ORGANIZATION_UNITS HRU
	    , HZ_PARTIES HP_BILL
    WHERE
      1                               =1
    AND DHA.SUBMITTED_FLAG            = 'Y'
    AND DHA.SOLD_TO_PARTY_ID          = HP_BILL.PARTY_ID(+)
    AND DHA.HEADER_ID                 = DLA.HEADER_ID
    AND DLA.LINE_ID                   = DFLA.LINE_ID
    AND DLA.INVENTORY_ITEM_ID         = ESIV.INVENTORY_ITEM_ID
    AND DLA.INVENTORY_ORGANIZATION_ID = ESIV.ORGANIZATION_ID
    AND DHA.order_type_code           = lps.lookup_code
    AND UPPER(LPS.LOOKUP_TYPE)        = 'ORA_DOO_ORDER_TYPES'
    AND DHA.ORG_ID                    = HRU.ORGANIZATION_ID (+) )
Select
  NULL  AS Order_Region_Code
  ,NULL AS Order_Region
  ,NULL AS Order_Country
  ,NULL AS Order_Business_Unit
  ,NULL AS Order_Number
  ,NULL AS Order_Type
  ,NULL AS Invoice_Type
  ,NULL AS Invoice_Number
  ,NULL AS Invoice_Date
  ,NULL AS Item_Principle
  ,NULL AS Item_Type
  ,NULL AS Item_Number
  ,NULL AS Item_Description
  ,NULL AS Customer_Number
  ,NULL AS Customer_Name
  ,NULL AS Customer_Channel
  ,NULL AS Customer_Sub_Channel
  ,NULL AS Customer_Region
  ,NULL AS Customer_City
  ,NULL AS Invoice_Line_Uom
  ,NULL AS Invoiced_Quantity
  ,NULL AS Qty_Ctn
  ,NULL AS Qty_Mt
  ,NULL AS Invoice_Line_Discount_Amount
  ,NULL AS Amount_SAR
  ,NULL AS Shipment_Inventory
  ,NULL AS Org_Name
  ,NULL AS Order_Line_Status
FROM
  DUAL
WHERE
  1=1