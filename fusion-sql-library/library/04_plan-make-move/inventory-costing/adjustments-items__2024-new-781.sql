-- ============================================================
-- REPORT  : Adjustments Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_ELEMENTS_B, CST_TRANSACTIONS, CST_USER_ADJUSTMENTS, CST_VAL_UNITS_VL, EGP_SYSTEM_ITEMS_B, INV_ORGANIZATION_DEFINITIONS_V, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, PO_HEADERS_ALL
-- PARAMS  : :P_FROM_DATE, :P_ITEM_NUMBER, :P_REASON_CODE, :P_RECEIPT_NO, :P_TO_DATE, :P_TRANSFER_FROM_ORG, :P_TRANSFER_ORDER, :P_TRANSFER_TO_ORG
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 781.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : adjustments, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- 81067, 83001, 85001
WITH FREIGHT_TERMS AS
  (
    SELECT
      FREIGHT_TERMS_LOOKUP_CODE AS FREIGHT_TERMS_LOOKUP_CODE
      , Segment1                AS PO_Number
    FROM
      PO_HEADERS_ALL
    where
      TYPE_LOOKUP_CODE= 'STANDARD' )
  , TRANSFER_ORDER AS
  (
    SELECT
      ITOH.HEADER_NUMBER
      , ITOL.LINE_NUMBER
      , IOD.ORGANIZATION_CODE Source_Org
      , IOD.BUSINESS_UNIT_NAME Transfer_Order_from_BU
      , IODV.ORGANIZATION_CODE Destination_Org
      , FT.FREIGHT_TERMS_LOOKUP_CODE
      , ITOL.ATTRIBUTE_CHAR5
      , ITOL.DESTINATION_ORGANIZATION_ID
      , ITOL.INVENTORY_ITEM_ID
    FROM
      INV_TRANSFER_ORDER_HEADERS ITOH
      , INV_TRANSFER_ORDER_LINES ITOL
      , INV_ORGANIZATION_DEFINITIONS_V IOD
      , INV_ORGANIZATION_DEFINITIONS_V IODV
      , FREIGHT_TERMS FT
    WHERE
      1                                  =1
    AND ITOH.HEADER_ID                   = ITOL.HEADER_ID
    AND ITOL.SOURCE_ORGANIZATION_ID      = IOD.ORGANIZATION_ID
    AND ITOL.DESTINATION_ORGANIZATION_ID = IODV.ORGANIZATION_ID
    AND ITOL.ATTRIBUTE_CHAR5             = FT.PO_Number(+) )
SELECT
  Adjustment_Number
  ,Adjustment_Date
  ,Reason_Code
  ,Source_Org
  ,Destination_Org
  ,Receipt_No
  ,Transfer_Order
  ,Line
  ,PO_Number
  ,Freight_Terms
  ,Item_Number
  ,Item_Valuation_Unit
  ,Quantity
  ,Material
  ,PROFIT_IN_INVENTORY
  ,Mark_up
  ,Ocean
  ,Drayage
  ,Detention
  ,Demurrage
  ,Forward
  ,Port
  ,Inland
  ,Duty
  ,Warehouse_Charge
  ,Entry_Fee
  ,User_Fee
  ,HMF
  ,Overhead
  ,Labor
  ,Royalty
  ,PROFIT_IN_INVENTORY + Material+ Mark_up + Ocean + Drayage + Detention + Demurrage + Forward + Port + Inland + Duty + Warehouse_Charge + Entry_Fee + User_Fee + HMF + Overhead + Labor + Royalty TOTAL_UNIT_COST
FROM
  (
    SELECT
      CUA.ADJUSTMENT_NUMBER Adjustment_Number
      ,TO_CHAR(CUA.ADJUSTMENT_DATE,'DD-MON-YY HH:MM:SS') Adjustment_Date
      ,CUA.REASON_CODE Reason_Code
      ,TOR.Source_Org Source_Org
      ,TOR.Destination_Org Destination_Org
      ,CT.TXN_SOURCE_DOC_NUMBER Receipt_No
      ,TOR.HEADER_NUMBER Transfer_Order
      ,TOR.LINE_NUMBER Line
      ,TOR.ATTRIBUTE_CHAR5 PO_Number
      ,TOR.FREIGHT_TERMS_LOOKUP_CODE Freight_Terms
      ,ESI.ITEM_NUMBER Item_Number
      ,CVUV.VAL_UNIT_CODE Item_Valuation_Unit
      ,CT.QUANTITY Quantity
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_TYPE = 'PROFIT_IN_INVENTORY'
        THEN
          ROUND(CUA.NEW_COST,6)
        else
          0
        end) PROFIT_IN_INVENTORY
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_CODE = 'Material'
        THEN
          ROUND(CUA.NEW_COST,6)
        else
          0
        end) Material
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_CODE = 'Mark-up'
        THEN
          ROUND(CUA.NEW_COST,6)
        else
          0
        end) Mark_up
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_CODE = 'Ocean'
        THEN
          ROUND(CUA.NEW_COST,6)
        else
          0
        end) Ocean
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_CODE = 'Drayage'
        THEN
          ROUND(CUA.NEW_COST,6)
        else
          0
        end) Drayage
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_CODE = 'Detention'
        THEN
          ROUND(CUA.NEW_COST,6)
        else
          0
        end) Detention
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_CODE = 'Demurrage'
        THEN
          ROUND(CUA.NEW_COST,6)
        else
          0
        end) Demurrage
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_CODE = 'Forward'
        THEN
          ROUND(CUA.NEW_COST,6)
        else
          0
        end) Forward
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_CODE = 'Port'
        THEN
          ROUND(CUA.NEW_COST,6)
        else
          0
        end) Port
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_CODE = 'Inland'
        THEN
          ROUND(CUA.NEW_COST,6)
        else
          0
        end) Inland
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_CODE = 'Duty'
        THEN
          ROUND(CUA.NEW_COST,6)
        else
          0
        end) Duty
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_CODE = 'Warehouse Charge'
        THEN
          ROUND(CUA.NEW_COST,6)
        else
          0
        end) Warehouse_Charge
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_CODE = 'Entry Fee'
        THEN
          ROUND(CUA.NEW_COST,6)
        else
          0
        end) Entry_Fee
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_CODE = 'User Fee'
        THEN
          ROUND(CUA.NEW_COST,6)
        else
          0
        end) User_Fee
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_CODE = 'HMF'
        THEN
          ROUND(CUA.NEW_COST,6)
        else
          0
        end) HMF
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_CODE = 'Overhead'
        THEN
          ROUND(CUA.NEW_COST,6)
        else
          0
        end) Overhead
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_CODE = 'Labor'
        THEN
          ROUND(CUA.NEW_COST,6)
        else
          0
        end) Labor
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_CODE = 'Royalty'
        THEN
          ROUND(CUA.NEW_COST,6)
        else
          0
        end) Royalty
    FROM
      CST_USER_ADJUSTMENTS CUA
      -- ,CST_LAYER_COSTS        CLC
      ,CST_TRANSACTIONS CT
      ,CST_VAL_UNITS_VL CVUV
      ,CST_COST_ELEMENTS_B CCEV
      ,EGP_SYSTEM_ITEMS_B ESI
      ,TRANSFER_ORDER TOR
    WHERE
      1=1
      -- AND CUA.TRANSACTION_ID        =   CLC.TRANSACTION_ID
    AND CUA.SOURCE_TRANSACTION_ID    = CT.TRANSACTION_ID
    AND CUA.VAL_UNIT_ID              = CVUV.VAL_UNIT_ID
    AND CUA.COST_ELEMENT_ID          = CCEV.COST_ELEMENT_ID
    AND CT.INVENTORY_ITEM_ID         = ESI.INVENTORY_ITEM_ID
    AND CUA.INVENTORY_ITEM_ID        = ESI.INVENTORY_ITEM_ID
    AND CT.INVENTORY_ORG_ID          = ESI.ORGANIZATION_ID
    AND CT.TXN_SOURCE_REF_DOC_NUMBER = TOR.HEADER_NUMBER(              +)
    AND CT.INVENTORY_ITEM_ID         = TOR.INVENTORY_ITEM_ID(          +)
    AND CT.INVENTORY_ORG_ID          = TOR.DESTINATION_ORGANIZATION_ID(+)
    AND (
        TOR.Source_Org IN (:P_Transfer_From_Org )
      OR COALESCE(:P_Transfer_From_Org, NULL) IS NULL )
    AND (
        TOR.Destination_Org IN (:P_Transfer_To_Org )
      OR COALESCE(:P_Transfer_To_Org, NULL) IS NULL )
    AND (
        TOR.HEADER_NUMBER IN (:P_Transfer_Order )
      OR COALESCE(:P_Transfer_Order, NULL) IS NULL )
    AND (
        CT.TXN_SOURCE_DOC_NUMBER IN (:P_Receipt_No )
      OR COALESCE(:P_Receipt_No, NULL) IS NULL )
    AND (
        ESI.ITEM_NUMBER IN (:P_Item_Number )
      OR COALESCE(:P_Item_Number, NULL) IS NULL )
    AND (
        CUA.REASON_CODE IN (:P_Reason_Code )
      OR COALESCE(:P_Reason_Code, NULL) IS NULL )
    AND (
        CUA.ADJUSTMENT_DATE BETWEEN nvl(:P_FROM_DATE,CUA.ADJUSTMENT_DATE)
      AND NVL(:P_TO_DATE, CUA.ADJUSTMENT_DATE)
      OR (:P_FROM_DATE is null
      AND :P_TO_DATE is null
      AND CUA.ADJUSTMENT_DATE is null) )
      -- CUA.ADJUSTMENT_DATE
      -- AND CUA.ADJUSTMENT_NUMBER = '81079'	
    GROUP BY
      CUA.ADJUSTMENT_NUMBER
      ,CUA.ADJUSTMENT_DATE
      ,CUA.REASON_CODE
      ,TOR.Source_Org
      ,TOR.Destination_Org
      ,CT.TXN_SOURCE_DOC_NUMBER
      ,TOR.HEADER_NUMBER
      ,TOR.LINE_NUMBER
      ,TOR.ATTRIBUTE_CHAR5
      ,TOR.FREIGHT_TERMS_LOOKUP_CODE
      ,ESI.ITEM_NUMBER
      ,CVUV.VAL_UNIT_CODE
      ,CT.QUANTITY
    order by
      CT.TXN_SOURCE_DOC_NUMBER
      ,CUA.ADJUSTMENT_NUMBER DESC
      ,CUA.ADJUSTMENT_DATE DESC )