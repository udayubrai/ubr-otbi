-- ============================================================
-- REPORT  : Sales Orders Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_VL, CST_COST_ORGS_V, CST_TRANSACTIONS, CST_VAL_UNITS_VL, EGP_SYSTEM_ITEMS_B, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES
-- PARAMS  : :P_TRANSFER_ORDER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 893.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  CT_2.TXN_SOURCE_DOC_NUMBER AS Transfer_Order_Receipt_Number_2
  , ITOH_2.HEADER_NUMBER     AS Transfer_Order_number_2
  , ITOL_2.LINE_NUMBER       AS Line_2
  -- , IOPS_2.ORGANIZATION_CODE AS Transfer_Order_from_Org_2
  -- , IOPD_2.ORGANIZATION_CODE AS Transfer_Order_to_Org_2
  , ESI_2.ITEM_NUMBER        AS Transfer_Order_Line_Item_2
  , CVUV_2.VAL_UNIT_CODE     AS Valuation_Unit_2
  , CT_2.TRANSACTION_ID      AS TRANSACTION_ID_2
  -- , cost2.FOB_Cost           AS FOB_Cost_2
  -- , cost2.Markup             AS Markup_2 
  
  -- CT_2.*
FROM
  CST_TRANSACTIONS CT_2
  , INV_TRANSFER_ORDER_HEADERS ITOH_2
  , INV_TRANSFER_ORDER_LINES ITOL_2
  -- , INV_ORG_PARAMETERS IOPS_2
  -- , INV_ORG_PARAMETERS IOPD_2
  , EGP_SYSTEM_ITEMS_B ESI_2
  , CST_VAL_UNITS_VL CVUV_2
  , CST_COST_BOOKS_vl CCBV
  , CST_COST_ORGS_V CCOV
where
  1                                    =1

AND CT_2.COST_BOOK_ID                  = CCBV.COST_BOOK_ID
AND CT_2.COST_ORG_ID                   = CCOV.COST_ORG_ID
AND CT_2.TXN_SOURCE_REF_DOC_NUMBER     = ITOH_2.HEADER_NUMBER
AND ITOH_2.HEADER_ID                   = ITOL_2.HEADER_ID
-- AND ITOL_2.SOURCE_ORGANIZATION_ID      = IOPS_2.ORGANIZATION_ID
-- AND ITOL_2.DESTINATION_ORGANIZATION_ID = IOPD_2.ORGANIZATION_ID
AND CT_2.INVENTORY_ITEM_ID             = ESI_2.INVENTORY_ITEM_ID
AND CT_2.INVENTORY_ORG_ID              = ESI_2.ORGANIZATION_ID
AND CT_2.INVENTORY_ITEM_ID             = ITOL_2.INVENTORY_ITEM_ID
AND CT_2.VAL_UNIT_ID                   = CVUV_2.VAL_UNIT_ID
AND CT_2.TXN_SOURCE_REF_DOC_TYPE       = 'TO'
and CT_2.TXN_SOURCE_DOC_TYPE           = 'RCV'
AND CT_2.COST_TRANSACTION_TYPE         <> 'ISSUE'
AND (
    CT_2.TXN_SOURCE_REF_DOC_NUMBER IN (:P_Transfer_ORDER )
  OR COALESCE(:P_Transfer_ORDER, NULL) IS NULL )