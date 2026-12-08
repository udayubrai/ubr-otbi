-- ============================================================
-- REPORT  : Purchase Orders Receipts (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_MATERIAL_TXNS, INV_TRANSACTION_TYPES_TL, INV_TXN_SOURCE_TYPES_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 22.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       NULL                             AS Organization
     , ESV.ITEM_NUMBER                  AS Item
     , ESv.DESCRIPTION                  AS Item_Description
     , TXN.SUBINVENTORY_CODE            AS Subinventory
     , TXN.TRANSACTION_QUANTITY                             AS Transaction_Quantity
     , TXN.TRANSACTION_UOM                             AS Transaction_UOM
     , TXN.TRANSACTION_DATE                             AS Transaction_Date
     , TYP.transaction_type_name        AS Transaction_Type
     , SRC.TRANSACTION_SOURCE_TYPE_NAME AS Transaction_Source_Type
     , NULL                             AS Source_Reference
     , NULL                             AS Transfer_Order
     , NULL                             AS Transfer_Order_Line
     , NULL                             AS Purchase_Order
     , NULL                             AS Purchase_Order_Line
     , NULL                             AS Receipt
     , NULL                             AS Receipt_Line
     , NULL                             AS Reference
     , NULL                             AS Created_By
     , NULL                             AS Source_Organization
     , NULL                             AS Container_Number
     , NULL                             AS PDC_code
     , NULL                             AS Expected_Qty
     , NULL                             AS Received_Qty
     , NULL                             AS Supplier_Packing_List
     , NULL                             AS iLpn
FROM
       INV_MATERIAL_TXNS        TXN
     , INV_TXN_SOURCE_TYPES_TL  SRC
     , INV_TRANSACTION_TYPES_TL TYP
     , EGP_SYSTEM_ITEMS_vl      ESV
where
       1                                  =1
       AND TXN.TRANSACTION_SOURCE_TYPE_ID = SRC.TRANSACTION_SOURCE_TYPE_ID
       AND SRC.LANGUAGE                   = USERENV('LANG')
       AND TXN.TRANSACTION_TYPE_ID        = TYP.TRANSACTION_TYPE_ID
       AND TYP.LANGUAGE                   = USERENV('LANG')
       AND TXN.ORGANIZATION_ID            = ESV.ORGANIZATION_ID
       AND TXN.INVENTORY_ITEM_ID          = ESV.INVENTORY_ITEM_ID