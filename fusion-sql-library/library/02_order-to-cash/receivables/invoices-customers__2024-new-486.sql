-- ============================================================
-- REPORT  : Invoices Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, EGP_SYSTEM_ITEMS_VL, FND_LOOKUPS, HR_ORGANIZATION_UNITS, HZ_CUST_ACCOUNTS, HZ_PARTIES, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 486.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : invoices, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- Sales Revenue Reconciliation DM
WITH 
INVOICE_DETAILS AS
  (
    SELECT
      RCT.TRX_NUMBER                   AS Invoice_Number
      , HP.PARTY_NAME                  AS CUSTOMER_NAME
      , HC.ACCOUNT_NUMBER              AS CUSTOMER_NUMBER
      , RT.NAME                        AS ORDER_TYPE
      , RCT.TRX_DATE                   AS INVOICE_DATE
      , RCTL.QUANTITY_INVOICED         AS INVOICED_QUANTITY
      , RCTL.UOM_CODE                  AS INVOICE_LINE_UOM
      , RCTL.INTERFACE_LINE_ATTRIBUTE7 AS SHIPMENT_INVENTORY
	  , RCTL.INTERFACE_LINE_ATTRIBUTE5 
    FROM
      RA_CUSTOMER_TRX_ALL RCT
      , RA_CUSTOMER_TRX_LINES_ALL RCTL
      , RA_CUST_TRX_TYPES_ALL RT
      , HZ_CUST_ACCOUNTS HC
      , HZ_PARTIES HP
    WHERE
      1                          = 1
    AND RCT.BILL_TO_CUSTOMER_ID  = HC.CUST_ACCOUNT_ID(+)
    AND HC.STATUS                = 'A'
    AND HP.PARTY_ID              = HC.PARTY_ID
    AND RCT.CUST_TRX_TYPE_SEQ_ID = RT.CUST_TRX_TYPE_SEQ_ID 
	)

, SALES_ORDER_DETAILS AS
  (
    SELECT
      DHA.ORDER_NUMBER       AS SO_ORDER_NUMBER
      , LPS.MEANING          AS SO_ORDER_TYPE
      , ESIV.ITEM_NUMBER     AS SO_ITEM_NUMBER
      , ESIV.DESCRIPTION     AS SO_ITEM_DESCRIPTION
      , HP_BILL.PARTY_NUMBER AS SO_CUSTOMER_NUMBER
      , HP_BILL.PARTY_NAME   AS SO_CUSTOMER_NAME
      , DFLA.STATUS_CODE     AS SO_LINE_STATUS_CODE
      , HRU.NAME             AS SO_Order_Business_Unit
      , DFLA.fulfill_line_id
	  , ID.Invoice_Number
	  , ID.CUSTOMER_NAME
	  , ID.CUSTOMER_NUMBER
	  , ID.ORDER_TYPE
	  , ID.Invoice_Date
	  , ID.Invoiced_Quantity
	  , ID.Invoice_Line_Uom
	  , ID.Shipment_Inventory
	  
	  
    FROM
      DOO_HEADERS_ALL DHA
      , DOO_LINES_ALL DLA
      , DOO_FULFILL_LINES_ALL DFLA
      , FND_LOOKUPS LPS
      , EGP_SYSTEM_ITEMS_VL ESIV
      , HR_ORGANIZATION_UNITS HRU
      , HZ_PARTIES HP_BILL
	  , INVOICE_DETAILS ID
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
    AND DHA.ORG_ID                    = HRU.ORGANIZATION_ID (+)
    AND ID.interface_line_attribute5= DFLA.fulfill_line_id 


	)
  
SELECT
  *
FROM
  SALES_ORDER_DETAILS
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