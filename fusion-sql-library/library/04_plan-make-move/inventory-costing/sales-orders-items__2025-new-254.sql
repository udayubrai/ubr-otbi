-- ============================================================
-- REPORT  : Sales Orders Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS, EGP_SYSTEM_ITEMS_VL, INV_ITEM_LOCATIONS, INV_LOT_NUMBERS, INV_MATERIAL_STATUSES_TL, INV_MATERIAL_TXNS, INV_ORG_PARAMETERS, INV_TRANSACTION_LOT_NUMBERS, INV_TRANSACTION_TYPES_VL, INV_UNITS_OF_MEASURE_ALL_VL
-- PARAMS  : :P_FG_ITEM, :P_FROM_DATE, :P_ORG, :P_QC_CATEGORY_CODE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 254@2025-01-13_193008 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH WO_LOT AS
  (
    SELECT
      WorkOrderPEO.REJECTED_QUANTITY
      , WorkOrderPEO.WORK_ORDER_ID
      , WorkOrderProductLotPEO.INVENTORY_ITEM_ID
      , WorkOrderProductLotPEO.LOT_NUMBER
      , WorkOrderProductLotPEO.ORGANIZATION_ID
    FROM
      WIE_WORK_ORDERS_B WorkOrderPEO
      , WIS_WORK_METHODS_VL WorkMethodPEO
      , WIE_WO_PRODUCT_LOTS WorkOrderProductLotPEO
    WHERE
      (
        WorkOrderPEO.WORK_METHOD_ID    = WorkMethodPEO.WORK_METHOD_ID
      AND WorkOrderPEO.WORK_ORDER_ID   = WorkOrderProductLotPEO.WORK_ORDER_ID(+))
    AND WorkMethodPEO.WORK_METHOD_CODE <> 'MAINTENANCE')
  ,PRODUCT_CHARACTERISTICS as
  (
    SELECT
      e.inventory_item_id
      , e.organization_id
      , e.ATTRIBUTE_CHAR12 as QC_CATEGORY_CODE
    FROM
      EGO_ITEM_EFF_B e
    where
      UPPER(e.context_code) IN ('CMB_PRODUCT_CHARACTERISTICS' ))
  ,LOT_DETAILS AS
  (
    SELECT
      InvLotPEO.INVENTORY_ITEM_ID
      , InvLotPEO.ORGANIZATION_ID
      , InvLotPEO.LOT_NUMBER
      , InvLotPEO.PARENT_LOT_NUMBER
    FROM
      INV_LOT_NUMBERS InvLotPEO
    WHERE
      1=1 )
  ,WO_DETAILS AS
  (
    SELECT
      ORG.ORGANIZATION_CODE INVENTORY_ORG
      , WWOB.WORK_ORDER_NUMBER WORK_ORDER_NUMBER
      , WWOB.PLANNED_START_DATE PLANNED_START_DATE
      , WWOB.PLANNED_COMPLETION_DATE PLANNED_COMPLETION_DATE
      , ESIT.ITEM_NUMBER ITEM_NUMBER
      , REPLACE(REPLACE(ESIT.DESCRIPTION,CHR(13),''),CHR(10),'') ITEM_DESCRIPTION
      , WWOB.WORK_ORDER_ID
      , WWOV.WO_OPERATION_ID
      , ORG.ORGANIZATION_ID
      , wwob.CLOSED_DATE FG_CLOSED_DATE
      , NVL(wwob.PLANNED_START_QUANTITY,0)PLANNED_START_QUANTITY
      ,WO_LOT.LOT_NUMBER
      ,PC.QC_CATEGORY_CODE
      ,LOT.PARENT_LOT_NUMBER AS Parent_Lot
    FROM
      wie_work_orders_b wwob
      , inv_org_parameters org
      , egp_system_items esit
      , wie_wo_operations_vl wwov
      ,WO_LOT
      ,LOT_DETAILS LOT
      ,PRODUCT_CHARACTERISTICS PC
    WHERE
      1 = 1
      --WORKORDER JOINS
    AND WWOB.ORGANIZATION_ID = ORG.ORGANIZATION_ID
      --WOOPERATION JOINS
    AND WWOB.WORK_ORDER_ID = WWOV.WORK_ORDER_ID
      --ITEM JOINS
    AND ESIT.INVENTORY_ITEM_ID   = WWOB.INVENTORY_ITEM_ID
    AND ESIT.ORGANIZATION_ID     = WWOB.ORGANIZATION_ID
    AND wwob.WORK_ORDER_ID       = WO_LOT.WORK_ORDER_ID( +)
    AND ESIT.INVENTORY_ITEM_ID   = PC.INVENTORY_ITEM_ID( +)
    AND WO_LOT.INVENTORY_ITEM_ID = LOT.INVENTORY_ITEM_ID(+)
    AND WO_LOT.ORGANIZATION_ID   = LOT.ORGANIZATION_ID(  +)
    AND WO_LOT.LOT_NUMBER        = LOT.LOT_NUMBER(       +)
      -- Hardcoded Conditions--
      -------------------------
    AND nvl(wwob.order_less_flag,'N') != 'Y' )
  , materials_data as
  (
    SELECT DISTINCT
      To_char(From_tz(Cast (itrx.transaction_date AS TIMESTAMP), 'UTC' ) AT TIME zone fnd_profile.Value('FND_TIMEZONE'), 'MM/DD/YY HH:MI AM') AS material_Transaction_Date
      ,(
        CASE
        WHEN
          Replace(ttype.transaction_type_name, 'Work in Process ', '') IN ( 'Negative Material Issue' )
        THEN
          ( ' Material Negative Issue' )
        WHEN
          Replace(ttype.transaction_type_name, 'Work in Process ', '') IN ( 'Negative Material Return' )
        THEN
          ( ' Material Negative Return' )
        ELSE
          Replace(ttype.transaction_type_name, 'Work in Process ', '')
        END ) material_Transaction_Type
      ,(
        CASE
        WHEN
          ttype.transaction_type_name IN( 'Work in Process Product Return'
                                         , 'Work in Process Product Completion' )
        THEN
          NULL
        ELSE
          component.item_number
        END ) AS material_Component
      ,(
        CASE
        WHEN
          ttype.transaction_type_name IN( 'Work in Process Product Return'
                                         , 'Work in Process Product Completion' )
        THEN
          NULL
        ELSE
          component.DESCRIPTION
        END ) AS material_Component_DESCRIPTION
      -- ,( CASE
      -- WHEN ttype.transaction_type_name IN(
      -- 'Work in Process Negative Material Issue',
      -- 'Work in Process Negative Material Return'
      -- ) THEN Abs(itrx.transaction_quantity) *- 1
      -- ELSE Abs(itrx.transaction_quantity)
      -- END )                              AS material_Quantity
      ,
      CASE
      WHEN
        ttype.transaction_type_name ='Work in Process Material Issue'
      THEN
        ((itrx.transaction_quantity) *- 1)
      WHEN
        ttype.transaction_type_name ='Work in Process Material Return'
      THEN
        ((itrx.transaction_quantity) *- 1)
      END AS material_Quantity
      -- ,itrx.transaction_quantity  AS material_Quantity
      ,uom.unit_of_measure                                                                                   AS material_UOM
      ,itrx.subinventory_code                                                                                AS material_Subinventory
      , replace(invloc.segment1 ||'.'||invloc.segment2||'.'||invloc.segment3||'.'||invloc.segment4,'...','') as material_Locator
      -- ,Replace(invloc.segment1
      -- ||'-'
      -- ||invloc.segment2
      -- ||'-'
      -- ||invloc.segment3, '--', '') AS material_Locator
      ,itrx.created_by AS material_created_by
      ,wot.work_order_id
      ,wot.organization_id
      ,wwp.wo_operation_id
      ,itrx.operation_seq_num
      ,ITL.lot_number
      ,ITL.parent_lot_number
      ,LOT.EXPIRATION_DATE
      ,LOT.GRADE_CODE
      ,LOT.RETEST_DATE
      ,IMT.STATUS_CODE                AS MATERIAL_STATUS
      , LOT.ATTRIBUTE2                AS REASON
      ,LOT.SUPPLIER_LOT_NUMBER        AS SUPPLIER_LOT_NUMBER
      , itrx.operation_transaction_id as Operation_Transaction_Reference
      , null                          as Resource_Transaction_Reference
      , itrx.transaction_id           as Inventory_Transaction_Reference
      ,ttype.transaction_type_name NEW_TYPE
      ,itm_cls.ITEM_CLASS_NAME
    FROM
      wie_operation_transactions wot
      ,wie_wo_operations_b wwp
      ,inv_units_of_measure_all_vl uom
      ,inv_material_txns itrx
      ,egp_system_items_vl component
      ,inv_transaction_types_vl ttype
      ,inv_item_locations invloc
      ,inv_transaction_lot_numbers itl
      ,INV_LOT_NUMBERS LOT
      ,INV_MATERIAL_STATUSES_TL IMT
      , EGP_ITEM_CLASSES_VL itm_cls
    WHERE
      1                              = 1
    AND itrx.transaction_uom         = uom.uom_code
    AND itrx.operation_seq_number_id = wot.wo_operation_id
      --AND itrx.operation_transaction_id IS NULL
    AND itrx.transaction_type_id IN ( 35
                                    , 43 )
    AND itrx.inventory_item_id          = component.inventory_item_id(+)
    AND itrx.organization_id            = component.organization_id(  +)
    AND itrx.transaction_type_id        = ttype.transaction_type_id
    AND itrx.locator_id                 = invloc.inventory_location_id(+)
    AND wwp.wo_operation_id             = wot.wo_operation_id
    AND wwp.work_order_id               = wot.work_order_id
    AND wwp.organization_id             = wot.organization_id
    AND itrx.transaction_id             = itl.transaction_id
    and itl.inventory_item_id           = LOT.inventory_item_id
    and itl.organization_id             = LOT.organization_id
    AND itl.LOT_NUMBER                  =LOT.LOT_NUMBER
    AND IMT.LANGUAGE (                           +)                = 'US'
    AND LOT.STATUS_ID                   = IMT.STATUS_ID(+)
    AND component.item_catalog_group_id = itm_cls.item_class_id
      -- and itm_cls.ITEM_CLASS_NAME in('WIP','Formula')
      -- and wot.work_order_id=300000019895475
    AND ttype.transaction_type_name IN('Work in Process Material Return'
                                       ,'Work in Process Material Issue') )
                                       ,FG_WO_PRODUCTION_COMPLETION AS
  (
    select DISTINCT
      wot.work_order_id
      -- ,ITL.lot_number
      ,ITL.parent_lot_number
      ,wo.work_order_number
    from
      wie_operation_transactions wot
      , wie_wo_operations_b wwp
      , inv_units_of_measure_all_vl uom
      , inv_material_txns itrx
      , egp_system_items_vl component
      , inv_transaction_types_vl ttype
      , inv_item_locations invloc
      ,inv_transaction_lot_numbers itl
      ,INV_LOT_NUMBERS LOT
      ,INV_MATERIAL_STATUSES_TL IMT
      ,wie_work_orders_b wo
    where
      1                               =1
    and itrx.transaction_uom          =uom.uom_code
    and itrx.operation_transaction_id = wot.wo_operation_transaction_id(+)
    and itrx.inventory_item_id        = component.inventory_item_id(    +)
    and itrx.organization_id          = component.organization_id(      +)
    and itrx.transaction_type_id      = ttype.transaction_type_id
    and itrx.locator_id               = invloc.inventory_location_id(+)
    and wwp.WO_OPERATION_ID           = wot.WO_OPERATION_ID
    and wwp.WORK_ORDER_ID             = wot.WORK_ORDER_ID
    and wwp.ORGANIZATION_ID           = wot.ORGANIZATION_ID
    AND itrx.transaction_id           = itl.transaction_id
    and itl.inventory_item_id         = LOT.inventory_item_id
    and itl.organization_id           = LOT.organization_id
    AND itl.LOT_NUMBER                =LOT.LOT_NUMBER
    AND IMT.LANGUAGE (                                +)             = 'US'
    AND LOT.STATUS_ID                 = IMT.STATUS_ID(+)
    and wot.work_order_id             =wo.work_order_id
      -- and itrx.TRANSACTION_TYPE_ID in (44)
    and ttype.transaction_type_name in( 'Work in Process Product Return'
                                       ,'Work in Process Product Completion')
    -- and wot.work_order_id IN (300000006548881)
  )
  ,FG_WORK_ORDER AS
  (
    SELECT
      wode.work_order_number  AS Work_Order
      , wode.item_number      AS ITEM_NUMBER
      , wode.ITEM_DESCRIPTION AS ITEM_DESCRIPTION
      -- ,wode.Parent_Lot as Parent_Lot
      ,FGPC.parent_lot_number as Parent_Lot
      -- , wode.LOT_NUMBER           AS wode_LOT_NUMBER
      -- , wode.FG_CLOSED_DATE           AS FG_CLOSED_DATE
      , wode.QC_CATEGORY_CODE        AS QC_CATEGORY_CODE
      , wode.PLANNED_START_DATE      AS PLANNED_START_DATE
      , wode.PLANNED_COMPLETION_DATE AS PLANNED_COMPLETION_DATE
      , wode.INVENTORY_ORG           AS INVENTORY_ORG
      , manda.material_Component     AS material_Component
      , manda.LOT_NUMBER             As LOT_NUMBER
      , manda.parent_lot_number      As parent_lot_number
      -- , manda.BUILD_IN_WIP_FLAG                As BUILD_IN_WIP_FLAG
    from
      WO_DETAILS wode
      , materials_data manda
      ,FG_WO_PRODUCTION_COMPLETION FGPC
    where
      1                       =1
    and manda.work_order_id   = wode.work_order_id
    and manda.organization_id = wode.organization_id
    and manda.WO_OPERATION_ID = wode.WO_OPERATION_ID
    and manda.ITEM_CLASS_NAME in('WIP'
                                 ,'Formula')
    AND wode.work_order_id=FGPC.work_order_id(+)
    -- and wode.work_order_number ='MFG002-100072'
  )
  , Production_Completion as
  (
    select DISTINCT
      To_char(From_tz(Cast (wot.transaction_date AS TIMESTAMP),'UTC') AT TIME zone fnd_profile.Value('FND_TIMEZONE'), 'MM/DD/YY HH:MI AM') As material_Transaction_Date
      , (
        case
        when
          REPLACE(ttype.transaction_type_name,'Work in Process ','') in ('Negative Material Issue')
        then
          (' Material Negative Issue')
        when
          REPLACE(ttype.transaction_type_name,'Work in Process ','') in ('Negative Material Return')
        then
          (' Material Negative Return')
        else
          REPLACE(ttype.transaction_type_name,'Work in Process ','')
        end ) material_Transaction_Type
      , (
        case
        when
          ttype.transaction_type_name in( 'Work in Process Product Return'
                                         ,'Work in Process Product Completion')
        then
          null
        else
          component.item_number
        end ) as material_Component
      -- ,
      -- (
      -- case
      -- when ttype.transaction_type_name      in( 'Work in Process Negative Material Issue','Work in Process Negative Material Return')
      -- then abs(itrx.transaction_quantity)*-1
      -- else abs(itrx.transaction_quantity)
      -- end
      -- )
      -- as material_Quantity
      -- ,itrx.transaction_quantity as material_Quantity
      ,Sum(itrx.transaction_quantity)over
                                          (
                                            PARTITION BY ITL.parent_lot_number
                                          )
                                                                                                             as material_Quantity
      , uom.unit_of_measure                                                                                  as material_UOM
      , itrx.subinventory_code                                                                               as material_Subinventory
      , replace(invloc.segment1 ||'.'||invloc.segment2||'.'||invloc.segment3||'.'||invloc.segment4,'...','') as material_Locator
      -- , replace(invloc.segment1 ||'-'||invloc.segment2||'-'||invloc.segment3,'--','') as material_Locator
      , itrx.created_by as material_created_by
      , wot.work_order_id
      , wot.organization_id
      , wwp.WO_OPERATION_ID
      , itrx.OPERATION_SEQ_NUM
      ,ITL.lot_number
      ,ITL.parent_lot_number
      ,LOT.EXPIRATION_DATE
      ,LOT.GRADE_CODE
      ,LOT.RETEST_DATE
      ,IMT.STATUS_CODE                AS MATERIAL_STATUS
      , LOT.ATTRIBUTE2                AS REASON
      ,LOT.SUPPLIER_LOT_NUMBER        AS SUPPLIER_LOT_NUMBER
      , itrx.operation_transaction_id as Operation_Transaction_Reference
      , null                          as Resource_Transaction_Reference
      , itrx.transaction_id           as Inventory_Transaction_Reference
      ,itrx.OPERATION_TRANSACTION_ID
      ,itrx.TRANSACTION_TYPE_ID
      ,wo.work_order_number
      ,wo.PLANNED_COMPLETION_DATE
    from
      wie_operation_transactions wot
      , wie_wo_operations_b wwp
      , inv_units_of_measure_all_vl uom
      , inv_material_txns itrx
      , egp_system_items_vl component
      , inv_transaction_types_vl ttype
      , inv_item_locations invloc
      ,inv_transaction_lot_numbers itl
      ,INV_LOT_NUMBERS LOT
      ,INV_MATERIAL_STATUSES_TL IMT
      ,wie_work_orders_b wo
    where
      1                               =1
    and itrx.transaction_uom          =uom.uom_code
    and itrx.operation_transaction_id = wot.wo_operation_transaction_id(+)
    and itrx.inventory_item_id        = component.inventory_item_id(    +)
    and itrx.organization_id          = component.organization_id(      +)
    and itrx.transaction_type_id      = ttype.transaction_type_id
    and itrx.locator_id               = invloc.inventory_location_id(+)
    and wwp.WO_OPERATION_ID           = wot.WO_OPERATION_ID
    and wwp.WORK_ORDER_ID             = wot.WORK_ORDER_ID
    and wwp.ORGANIZATION_ID           = wot.ORGANIZATION_ID
    AND itrx.transaction_id           = itl.transaction_id
    and itl.inventory_item_id         = LOT.inventory_item_id
    and itl.organization_id           = LOT.organization_id
    AND itl.LOT_NUMBER                =LOT.LOT_NUMBER
    AND IMT.LANGUAGE (                                +)              = 'US'
    AND LOT.STATUS_ID                 = IMT.STATUS_ID(+)
    and wot.work_order_id             =wo.work_order_id
      -- and itrx.TRANSACTION_TYPE_ID in (44)
    and ttype.transaction_type_name in( 'Work in Process Product Return'
                                       ,'Work in Process Product Completion')
    -- and wot.work_order_id IN (300000004662687)
  )
select DISTINCT
  PWO.work_order_number        AS COMPONENT_WORK_ORDER
  ,PWO.PLANNED_COMPLETION_DATE AS COMPONENT_CLOSED_DATE
  ,PWO.material_Quantity       AS COMP_LOT_SIZE
  -- ,SUM(PWO.material_Quantity)  AS COMP_LOT_SIZE
  ,FWO.material_Component AS COMPONENT_ITEM
  ,FWO.parent_lot_number  AS Component_Lot
  -- ,FWO.LOT_NUMBER         AS Component_Lot
  ,FWO.Work_Order       AS FG_WORK_ORDER
  ,FWO.ITEM_NUMBER      AS FG_ITEM_NUMBER
  ,FWO.ITEM_DESCRIPTION AS FG_ITEM_DESCRIPTION
  -- ,FWO.wode_LOT_NUMBER    AS FG_LOT_NUMBER
  ,FWO.Parent_Lot              AS FG_LOT_NUMBER
  ,FWO.PLANNED_COMPLETION_DATE AS FG_CLOSED_DATE
  -- ,FWO.FG_CLOSED_DATE     AS FG_CLOSED_DATE
  ,FWO.INVENTORY_ORG      AS FG_INVENTORY_ORG
  ,FWO.QC_CATEGORY_CODE   as QC_CATEGORY_CODE
  ,FWO.PLANNED_START_DATE as PLANNED_START_DATE
from
  FG_WORK_ORDER FWO
  ,Production_Completion PWO
WHERE
  FWO.LOT_NUMBER =PWO.LOT_NUMBER(+)
  -- AND FWO.BUILD_IN_WIP_FLAG='Y'
  -- AND PWO.material_Component      =FWO.material_Component
  -- AND FWO.Work_Order ='MFG002-100072'
AND (
    FWO.INVENTORY_ORG IN (:P_ORG)
  OR Coalesce(:P_ORG, NULL) IS NULL )
AND (
    FWO.QC_CATEGORY_CODE IN (:P_QC_CATEGORY_CODE)
  OR Coalesce(:P_QC_CATEGORY_CODE, NULL) IS NULL )
  AND (
    FWO.ITEM_NUMBER IN (:P_FG_Item)
  OR Coalesce(:P_FG_Item, NULL) IS NULL )
AND (
    (
      trunc(FWO.PLANNED_COMPLETION_DATE)) BETWEEN nvl(:P_FROM_DATE, trunc(FWO.PLANNED_COMPLETION_DATE))
  AND nvl(:P_TO_DATE, trunc(FWO.PLANNED_COMPLETION_DATE))
  OR FWO.PLANNED_COMPLETION_DATE IS NULL )
order BY
  FWO.ITEM_NUMBER
  ,FWO.PLANNED_COMPLETION_DATE