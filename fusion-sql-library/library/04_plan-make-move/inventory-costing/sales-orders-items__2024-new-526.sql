-- ============================================================
-- REPORT  : Sales Orders Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS, INV_ORGANIZATION_DEFINITIONS_V, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 526.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
      COST.COST_ORG_NAME                     Cost_Organization
	 ,COST.COST_BOOK_CODE                    Cost_Book
	 ,NULL Transfer_Order_Receipt_Number
	 ,ITOH.HEADER_NUMBER                     Transfer_Order_number
	 ,ITOL.LINE_NUMBER                       Line
	 ,IOD.ORGANIZATION_NAME                  Transfer_Order_from_Org
	 ,IODV.ORGANIZATION_NAME                 Transfer_Order_to_Org
	 ,ITOL.REQUESTED_QTY                     Transfer_Order_Line_Quantity
	 ,ESI.ITEM_NUMBER                        Transfer_Order_Line_Item
	 ,NULL Freight_Terms
	 ,CVUV.VAL_UNIT_CODE                     Valuation_Unit
	 ,NULL FOB_Cost
	 ,NULL Markup
FROM
      INV_TRANSFER_ORDER_HEADERS     ITOH
     ,INV_TRANSFER_ORDER_LINES       ITOL
	 ,INV_ORGANIZATION_DEFINITIONS_V IOD
	 ,INV_ORGANIZATION_DEFINITIONS_V IODV
	 ,EGP_SYSTEM_ITEMS               ESI
	 ,COST

 
WHERE 1=1
      AND ITOH.HEADER_ID                    =    ITOL.HEADER_ID
	  AND ITOL.SOURCE_ORGANIZATION_ID       =    IOD.ORGANIZATION_ID
	  AND ITOL.DESTINATION_ORGANIZATION_ID  =    IODV.ORGANIZATION_ID
	  AND ITOL.INVENTORY_ITEM_ID            =    ESI.INVENTORY_ITEM_ID
	  AND COST. TRANSACTION_ID              =    ITOH.HEADER_ID
      AND COST. TRANSACTION_ID              =    ITOL.HEADER_ID  