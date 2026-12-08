-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_V, INV_LOT_NUMBERS, INV_MATERIAL_STATUSES_TL, INV_MATERIAL_TXNS, INV_TRANSACTION_LOT_NUMBERS, INV_TRANSACTION_TYPES_VL, INV_TXN_SOURCE_TYPES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Aug 2024/new 3.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--*-----------------------------------------------------------------------------------------------------------------------*
--*$*$ M O D I F I C A T I O N   L O G
--*-----------------------------------------------------------------------------------------------------------------------*
--* Date             Programmer    Change Req#  Description
--* --------------  ------------   ------------ --------------------------------------------------------------------------*
--*
--* 13 Aug 2024   Uday Bhaskar
--* --------------  ------------   ------------ --------------------------------------------------------------------------*
SELECT
  ittv.transaction_type_name       AS Group_AS
  , esiv.item_number               AS Item
  , NULL                           AS Lot_ID
  , imt.transaction_source_name    AS Prdn_ID
  , esiv.item_number               AS Item_ID
  -- , SUM(IMT.TRANSACTION_QUANTITY)  AS Sum_Qty
  , NULL  AS Sum_Qty
  , TRANSACTION_UOM                AS UOM
  , 'Review Completed Transaction' AS Type
  , 'Review Completed Transaction' AS Document
  , ILN.EXPIRATION_DATE            AS Expire_Date
  , ILN.RETEST_DATE                AS Retest_Date
  , NULL                           AS Pur_Lot_ID
  , NULL                           AS PO_No
  , status.STATUS_CODE             AS Status
  , NULL                           AS Reason
FROM
  INV_MATERIAL_TXNS IMT
  , INV_TRANSACTION_TYPES_VL ITTV
  -- , WIE_WORK_ORDERS_B wwob
  , EGP_SYSTEM_ITEMS_V esiv
  , inv_txn_source_types_vl ITSV
  , INV_TRANSACTION_LOT_NUMBERS ITLN
  , INV_LOT_NUMBERS ILN
  , inv_material_statuses_tl status
WHERE
  1                                          =1
AND ITTV.TRANSACTION_SOURCE_TYPE_ID          = imt.TRANSACTION_SOURCE_TYPE_ID
AND IMT.inventory_item_id                    = esiv.inventory_item_id
AND IMT.organization_id                      = esiv.organization_id
AND UPPER(ITSV.transaction_source_type_name) = 'WORK ORDER'
AND IMT.TRANSACTION_ID                       = ITLN.TRANSACTION_ID(   +)
AND ITLN.ORGANIZATION_ID                     = ILN.ORGANIZATION_ID(   +)
AND ITLN.INVENTORY_ITEM_ID                   = ILN.INVENTORY_ITEM_ID( +)
AND ITLN.LOT_NUMBER                          = ILN.LOT_NUMBER(        +)
AND ILN.status_id                            = status.status_id
AND ittv.transaction_source_type_id          = ITSV.transaction_source_type_id
AND UPPER(ittv.transaction_type_name) IN ('WORK IN PROCESS MATERIAL ISSUE'
                                         , 'WORK IN PROCESS PRODUCT COMPLETION')
										 
										 -- group by 
										 
										  -- ittv.transaction_type_name      
                                          -- , esiv.item_number              
                                          -- , NULL                          
                                          -- , imt.transaction_source_name   
                                          -- , esiv.item_number              
                                          -- , SUM(IMT.TRANSACTION_QUANTITY) 
                                          -- , TRANSACTION_UOM               
                                          -- , 'Review Completed Transaction'
                                          -- , 'Review Completed Transaction'
                                          -- , ILN.EXPIRATION_DATE           
                                          -- , ILN.RETEST_DATE               
                                          -- , NULL                          
                                          -- , NULL                          
                                          -- , status.STATUS_CODE            
                                          -- , NULL                          