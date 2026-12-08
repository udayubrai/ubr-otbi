-- ============================================================
-- REPORT  : Shipments Items (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_ORGANIZATION_CODE, :P_PRODUCT_CODE, :P_QC_CATEGORY_CODE, :P_YEAR
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 263@2025-01-15_185314 (last saved 2025-07-28)
-- FAMILY  : F084 (master)
-- TAGS    : shipments, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH PRODUCT_IDENTIFIERS as
  (
    SELECT
      e.inventory_item_id
      , e.organization_id
      , e.attribute_char6 as NDC_Code
    FROM
      EGO_ITEM_EFF_B e
    where
      UPPER(e.context_code) IN ('CMB_PRODUCT_IDENTIFIERS' ))
  ,PRODUCT_CHARACTERISTICS as
  (
    SELECT
      e.inventory_item_id
      , e.organization_id
      , e.attribute_char9  as Innermost_Package
      , e.ATTRIBUTE_CHAR12 as QC_CATEGORY_CODE
    FROM
      EGO_ITEM_EFF_B e
    where
      UPPER(e.context_code) IN ('CMB_PRODUCT_CHARACTERISTICS'))
  ,PRODUCT_CODE as
  (
    SELECT
      e.inventory_item_id
      , e.organization_id
      , e.attribute_char1 as UPC_5
      ,esiv.DESCRIPTION pcd_desc
      ,PCH.Innermost_Package
      ,PCH.QC_CATEGORY_CODE
      -- ,pcd.Segment_Value_Description pcd_desc
    FROM
      EGO_ITEM_EFF_B e
      ,egp_system_items_vl esiv
      ,PRODUCT_CHARACTERISTICS PCH
      -- ,PRODUCT_CODE_DESC pcd
    where
      UPPER(e.context_code)                         IN ('CMB_PRODUCT_CODE' )
    AND esiv.INVENTORY_ITEM_ID = PCH.INVENTORY_ITEM_ID(+)
    AND e.ATTRIBUTE_CHAR1   =esiv.ITEM_NUMBER(      +)
    -- AND e.ATTRIBUTE_CHAR1=pcd.Segment_Value(+)
  )
  ,CASE_QUANTITY as
  (
    SELECT
      attribute_number1 case_qty
      ,e.inventory_item_id
    FROM
      EGO_ITEM_EFF_B e
    WHERE
      UPPER(e.context_code) = 'CMB_CASE_DIMENSIONS'
    and E.ACD_TYPE          ='PROD'
    -- AND pc.inventory_item_id = e.inventory_item_id
  )
  ,SHIP_QTY_MONTH AS
  (
    SELECT
      wdd.inventory_item_id
	  ,TOL.source_organization_id
      -- ,wdd.shipped_quantity
      ,SUM(wdd.shipped_quantity)shipped_quantity
      ,TO_CHAR(wnd.ACTUAL_SHIP_DATE,'YYYYMM','NLS_DATE_LANGUAGE =ENGLISH')ACTUAL_SHIP_DATE
    FROM
      wsh_new_deliveries wnd
      , wsh_delivery_details wdd
      , wsh_delivery_assignments wda
      ,inv_transfer_order_headers toh
      ,inv_transfer_order_lines tol
    WHERE
      1                        =1
    AND wnd.delivery_id        = wda.delivery_id
    AND wdd.delivery_detail_id = wda.delivery_detail_id
    and wdd.SOURCE_LINE_TYPE IN ('TRANSFER_ORDER'
                                ,'TRANSFER_ORDER_RETURN')
    AND toh.header_id     = tol.header_id
    AND TOH.header_number = wdd.sales_order_number
    AND TOL.line_number   = wdd.sales_order_line_number
    AND TOL.STATUS_LOOKUP ='CLOSED'
    GROUP BY
      wdd.inventory_item_id
      ,TO_CHAR(wnd.ACTUAL_SHIP_DATE,'YYYYMM','NLS_DATE_LANGUAGE =ENGLISH') 
	  ,TOL.source_organization_id)
SELECT
  *
FROM
  (
    SELECT DISTINCT
      Org
      ,Year_YY
      ,UPC_5
      ,Item_Name
      ,YYYYMM
      ,DUNS
      ,NDC_Code
      ,Month_Name
      ,NVL((Innermost_Released   /case_qty),0)Outermost_Released
      ,NVL((Innermost_Distributed/case_qty),0)Outermost_Distributed
      ,Outermost_Package
      ,NVL(Innermost_Released,0)Innermost_Released
      ,NVL(Innermost_Distributed,0)Innermost_Distributed
      ,Innermost_Packaging
      -- ,WORK_ORDER_NUMBER
      ,ITEM_NUMBER
      ,case_qty
      ,INVENTORY_ITEM_ID
      ,QC_CATEGORY_CODE
    FROM
      (
        SELECT
          iop.ORGANIZATION_CODE                                                        AS Org
          ,TO_CHAR(WWOB.PLANNED_COMPLETION_DATE,'YYYY','NLS_DATE_LANGUAGE =ENGLISH')   AS Year_YY
          ,PC.UPC_5                                                                    AS UPC_5
          ,PC.pcd_desc                                                                 AS Item_Name
          ,TO_CHAR(WWOB.PLANNED_COMPLETION_DATE,'YYYYMM','NLS_DATE_LANGUAGE =ENGLISH') AS YYYYMM
          ,'808100197'                                                                 AS DUNS
          ,PID.NDC_Code                                                                AS NDC_Code
          ,TO_CHAR(WWOB.PLANNED_COMPLETION_DATE,'MONTH','NLS_DATE_LANGUAGE =ENGLISH')  AS Month_Name
          ,NULL                                                                        AS Outermost_Released
          ,NULL                                                                        AS Outermost_Distributed
          ,'CASE'                                                                      AS Outermost_Package
          ,SUM(distinct NVL(WWOB.COMPLETED_QUANTITY,0) ) OVER
                                                              (
                                                                PARTITION BY PC.UPC_5
                                                                  ,TO_CHAR(WWOB.PLANNED_COMPLETION_DATE,'YYYYMM','NLS_DATE_LANGUAGE =ENGLISH')
                                                              )
                                            AS Innermost_Released
          ,NVL(SHIP_QTY.shipped_quantity,0) AS Innermost_Distributed
          ,PC.Innermost_Package             AS Innermost_Packaging
          -- , WWOB.WORK_ORDER_NUMBER WORK_ORDER_NUMBER
          , I.ITEM_NUMBER ITEM_NUMBER
          , CS_QTY.case_qty
          ,PC.INVENTORY_ITEM_ID
          ,PC.QC_CATEGORY_CODE
        FROM
          egp_system_items_vl i
          , inv_org_parameters iop
          ,wie_work_orders_b WWOB
          ,PRODUCT_IDENTIFIERS PID
          ,PRODUCT_CODE PC
          ,CASE_QUANTITY CS_QTY
          ,SHIP_QTY_MONTH SHIP_QTY
        WHERE
          1                        =1
        AND i.INVENTORY_ITEM_ID    = WWOB.INVENTORY_ITEM_ID
        AND i.ORGANIZATION_ID      = WWOB.ORGANIZATION_ID
        AND WWOB.ORGANIZATION_ID   = iop.ORGANIZATION_ID
        AND WWOB.inventory_item_id = pc.inventory_item_id
          -- AND iop.organization_id = i.organization_id
        AND i.INVENTORY_ITEM_ID                                                         = PID.INVENTORY_ITEM_ID(+)
        AND i.INVENTORY_ITEM_ID                                                         = PC.INVENTORY_ITEM_ID
        AND pc.inventory_item_id                                                        = CS_QTY.inventory_item_id(  +)
        AND pc.inventory_item_id                                                        = SHIP_QTY.inventory_item_id(+)
        AND iop.ORGANIZATION_ID                                                        = SHIP_QTY.source_organization_id(+)
        AND TO_CHAR(WWOB.PLANNED_COMPLETION_DATE,'YYYYMM','NLS_DATE_LANGUAGE =ENGLISH') = SHIP_QTY.ACTUAL_SHIP_DATE( +)
        -- and PC.UPC_5            ='PC100085'
      )
    WHERE
      1=1
    AND (
        Org IN (:P_ORGANIZATION_CODE )
      OR COALESCE(:P_ORGANIZATION_CODE, NULL) IS NULL )
    AND (
        UPC_5 IN (:P_PRODUCT_CODE )
      OR COALESCE(:P_PRODUCT_CODE, NULL) IS NULL )
    AND (
        QC_CATEGORY_CODE IN (:P_QC_CATEGORY_CODE )
      OR COALESCE(:P_QC_CATEGORY_CODE, NULL) IS NULL )
    AND (
        Year_YY IN (:P_YEAR )
      OR COALESCE(:P_YEAR, NULL) IS NULL )
    ORDER BY
      YYYYMM
      ,UPC_5 )
where
  (
    Outermost_Released     <> 0
  or Outermost_Distributed <> 0
  or Outermost_Distributed <> 0
  or Innermost_Released    <> 0
  or Innermost_Distributed <> 0)