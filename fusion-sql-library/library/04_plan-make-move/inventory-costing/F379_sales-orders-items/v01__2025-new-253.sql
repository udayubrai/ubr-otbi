-- ============================================================
-- REPORT  : Sales Orders Onhand (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGO_CHANGE_EFF_B, EGO_CHANGE_STATUSES_VL, EGO_CHANGE_TYPES_VL, EGO_ENGINEERING_CHANGES_VL, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS, EGP_SYSTEM_ITEMS_V, EGP_SYSTEM_ITEMS_VL, INV_ITEM_LOCATIONS, INV_LOT_NUMBERS, INV_MATERIAL_STATUSES_TL, INV_MATERIAL_TXNS, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_TRANSACTION_LOT_NUMBERS, INV_TRANSACTION_TYPES_VL, INV_UNITS_OF_MEASURE_ALL_VL, ZMM_SR_PATTERN_DTLS, ZMM_SR_PATTERNS_VL, ZMM_SR_SCHEDULE_PATTERNS, ZMM_SR_SCHEDULES_VL, ZMM_SR_SHIFTS_VL
-- PARAMS  : :P_ITEM_CLASS, :P_ITEM_NUMBER, :P_LOT_NUMBER, :P_MATERIAL_STATUS, :P_ORG
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 253@2025-01-07_213857 (last saved 2025-07-28)
-- FAMILY  : F379 (variant)
-- TAGS    : sales-orders, onhand
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH
Inspection_Manufacturing as
  (
    Select
      CHANGE_TYPE.TYPE_NAME
      ,CHANGE.CHANGE_NOTICE
      ,CHANGE.STATUS_CODE
      ,STATUS.STATUS_NAME
      ,EFF_IM_DETAILS.ATTRIBUTE_CHAR3 PARENT_LOT
      ,EFF_IM_DETAILS.ATTRIBUTE_CHAR4 LOT
    FROM
      EGO_ENGINEERING_CHANGES_VL
    Change LEFT JOIN EGO_CHANGE_TYPES_VL CHANGE_TYPE ON Change.CHANGE_TYPE_ID = CHANGE_TYPE.CHANGE_TYPE_ID LEFT JOIN EGO_CHANGE_EFF_B EFF_IM_DETAILS ON 1=1
    AND Change.CHANGE_ID                                                      = EFF_IM_DETAILS.CHANGE_ID
    AND EFF_IM_DETAILS.CONTEXT_CODE                                           = 'CMB_QUAL_IM_DETAILS' LEFT JOIN EGO_CHANGE_STATUSES_VL STATUS ON STATUS.STATUS_CODE=Change.STATUS_CODE WHERE 1=1
    AND CHANGE_TYPE.TYPE_NAME                                                 = 'Inspection Manufacturing')
	,SHIFT_DURATION AS(SELECT
  ZSHIFT.SHIFT_NAME
  ,ZSCHEDULE.SCHEDULE_ID
  ,ZSCHEDULE.SCHEDULE_NAME
  ,ZSHIFT.DURATION_MS_NUM
  ,round((ZSHIFT.DURATION_MS_NUM/86400000),2) WORKING_DAYS
FROM
  ZMM_SR_SCHEDULES_vl ZSCHEDULE
  ,ZMM_SR_SCHEDULE_PATTERNS ZSCHEDULE_P
  ,ZMM_SR_SHIFTS_vl ZSHIFT
  ,ZMM_SR_PATTERNS_VL ZPATTERN
  ,ZMM_SR_PATTERN_DTLS ZPATTERN_D
WHERE
  1                           =1
AND ZSCHEDULE.SCHEDULE_ID     =ZSCHEDULE_P.SCHEDULE_ID
And ZSCHEDULE_P.PATTERN_ID    =ZPATTERN.PATTERN_ID
And ZPATTERN.PATTERN_ID       =ZPATTERN_D.PATTERN_ID
AND ZPATTERN_D.CHILD_SHIFT_ID = ZSHIFT.SHIFT_ID
AND ZSHIFT.SHIFT_NAME        LIKE '%Shift 1%'
-- AND ZSCHEDULE.schedule_name   ='Combe Rantoul-Manufacturing'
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
      ,itrx.transaction_quantity as material_Quantity
      -- ,Sum(itrx.transaction_quantity)over(PARTITION BY ITL.parent_lot_number,IMT.STATUS_CODE  )as material_Quantity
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
      , LOT.ORIGINATION_DATE          AS ORIGINATION_DATE
      ,LOT.SUPPLIER_LOT_NUMBER        AS SUPPLIER_LOT_NUMBER
      , itrx.operation_transaction_id as Operation_Transaction_Reference
      , null                          as Resource_Transaction_Reference
      , itrx.transaction_id           as Inventory_Transaction_Reference
      ,itrx.OPERATION_TRANSACTION_ID
      ,itrx.TRANSACTION_TYPE_ID
     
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
    AND IMT.LANGUAGE (                                 +)             = 'US'
    AND LOT.STATUS_ID                 = IMT.STATUS_ID( +)

 
      -- and itrx.TRANSACTION_TYPE_ID in (44)
    and ttype.transaction_type_name in( 'Work in Process Product Return'
                                       ,'Work in Process Product Completion')
    -- and wot.work_order_id IN (300000004662687)
  )
 ,WO_DETAILS AS
  (
    SELECT
      ORG.ORGANIZATION_CODE INVENTORY_ORG
      , WWOB.WORK_ORDER_NUMBER WORK_ORDER_NUMBER
      , WWOB.PLANNED_COMPLETION_DATE PLANNED_COMPLETION_DATE
      , ESIT.ITEM_NUMBER ITEM_NUMBER
      , REPLACE(REPLACE(ESIT.DESCRIPTION,CHR(13),''),CHR(10),'') ITEM_DESCRIPTION
      , WWOB.WORK_ORDER_ID
      , WWOV.WO_OPERATION_ID
      , ORG.ORGANIZATION_ID
  
    FROM
      wie_work_orders_b wwob
      , inv_org_parameters org
      , egp_system_items esit
      , wie_wo_operations_vl wwov
 
    WHERE
      1 = 1
      --WORKORDER JOINS
    AND WWOB.ORGANIZATION_ID = ORG.ORGANIZATION_ID
      --WOOPERATION JOINS
    AND WWOB.WORK_ORDER_ID = WWOV.WORK_ORDER_ID
      --ITEM JOINS
    AND ESIT.INVENTORY_ITEM_ID     = WWOB.INVENTORY_ITEM_ID
    AND ESIT.ORGANIZATION_ID       = WWOB.ORGANIZATION_ID
 )
 ,WO_PRODUCTION_COMPLETION AS(SELECT 
    wode.INVENTORY_ORG            as WO_Production_Org
    ,wode.ITEM_NUMBER             as Part_number
    ,wode.ITEM_DESCRIPTION        as Part_Description
  
    ,wode.WORK_ORDER_NUMBER       AS Work_Order_Number
   
    ,wode.PLANNED_COMPLETION_DATE as Work_Order_Completion_Date
    ,SUM(PC.material_Quantity)OVER
                                   (
                                     PARTITION BY wode.work_order_number,PC.parent_lot_number 
                                   )AS Work_Order_Quantity_Produced
								   -- ,PC.material_Quantity AS Work_Order_Quantity_Produced
								   ,PC.parent_lot_number
								   ,PC.lot_number
    
  from
    WO_DETAILS wode
    , Production_Completion PC
  where
    1                    =1
  and PC.work_order_id   = wode.work_order_id
  and PC.organization_id = wode.organization_id
  and PC.WO_OPERATION_ID = wode.WO_OPERATION_ID)
  -- SELECT * FROM WO_PRODUCTION_COMPLETION WHERE Work_Order_Number='MFG002-100075'

select 

LOT_Org
,Item_Class
,Part_number
,Part_Description
,Work_Order_Number
,Work_Order_First_Pallet_Date
,TO_CHAR(Work_Order_Completion_Date, 'YYYY-MM-DD', 'NLS_DATE_LANGUAGE =ENGLISH') Work_Order_Completion_Date
,Work_Order_Quantity_Produced
,WO_Production_Org
-- ,Lot_Number
,Lot_Lot_Status
,Lot_Reason_Code
,SUM(Lot_Quantity_Distribution_Center)Lot_Quantity_Distribution_Center
,Lot_UOM
,MAX(TO_CHAR(Lot_Origination_Date, 'YYYY-MM-DD', 'NLS_DATE_LANGUAGE =ENGLISH')) Lot_Origination_Date
,cal_Working_Days_since_Origin_Date
,cal_Calendar_Days_since_Origin_Date
,Manufacturing_Lot_Comments
,Inspection_Manufacturing
,Inspection_Manufacturing_Status
,PARENT_LOT_NUMBER

from(
  SELECT distinct
    IOP.ORGANIZATION_CODE       AS LOT_Org
    ,EICV.ITEM_CLASS_NAME       AS Item_Class
    ,ESIV.ITEM_Number           AS Part_number
    ,ESIV.DESCRIPTION           AS Part_Description
    ,WO.WORK_ORDER_NUMBER       AS Work_Order_Number
    ,NULL                       AS Work_Order_First_Pallet_Date
    ,WO.Work_Order_Completion_Date AS Work_Order_Completion_Date
	,WO.Work_Order_Quantity_Produced
    -- ,SUM(WO.Work_Order_Quantity_Produced)OVER(PARTITION BY LOT.PARENT_LOT_NUMBER )  AS Work_Order_Quantity_Produced
    ,WO.WO_Production_Org  AS WO_Production_Org
    ,IOQ.LOT_NUMBER             AS Lot_Number
    ,IMT.STATUS_CODE            AS Lot_Lot_Status
    ,LOT.ATTRIBUTE2             AS Lot_Reason_Code
    ,(
      SELECT
        SUM(NVL(IOQ1.TRANSACTION_QUANTITY, 0))
      FROM
        INV_ONHAND_QUANTITIES_DETAIL IOQ1
      WHERE
        1                       =1
      AND ESIV.INVENTORY_ITEM_ID=IOQ1.INVENTORY_ITEM_ID
      AND ESIV.ORGANIZATION_ID  =IOQ1.ORGANIZATION_ID
      AND IOQ1.ORGANIZATION_ID  = IOP.ORGANIZATION_ID
      AND IOQ1.LOT_NUMBER       = LOT.LOT_NUMBER
      -- and IOQ.SUBINVENTORY_CODE = IMT.SUBINVENTORY_CODE
    ) AS Lot_Quantity_Distribution_Center
    ,(
      SELECT
        Max(IOQ1.TRANSACTION_UOM_CODE)
      FROM
        INV_ONHAND_QUANTITIES_DETAIL IOQ1
      WHERE
        1                       =1
      AND ESIV.INVENTORY_ITEM_ID=IOQ1.INVENTORY_ITEM_ID
      AND ESIV.ORGANIZATION_ID  =IOQ1.ORGANIZATION_ID
      AND IOQ1.ORGANIZATION_ID  = IOP.ORGANIZATION_ID
      AND IOQ1.LOT_NUMBER       = LOT.LOT_NUMBER
      -- and IOQ.SUBINVENTORY_CODE = IMT.SUBINVENTORY_CODE
    )                                AS Lot_UOM
    , LOT.ORIGINATION_DATE           AS Lot_Origination_Date
    ,ROUND((SD.WORKING_DAYS*(TRUNC(SYSDATE)- Trunc(LOT.ORIGINATION_DATE))),2)      AS cal_Working_Days_since_Origin_Date
    ,(TRUNC(SYSDATE)- Trunc(LOT.ORIGINATION_DATE))                                 AS cal_Calendar_Days_since_Origin_Date
	-- ,(SELECT  COUNT (*) AS num_weekdays
		-- FROM	dual
		-- WHERE   TO_CHAR ( sysdate + LEVEL
				-- , 'DY'
				-- , 'NLS_DATE_LANGUAGE=ENGLISH'
				-- ) NOT IN ('SAT', 'SUN') 
		-- CONNECT BY LEVEL <= TRUNC(SYSDATE) - Trunc(LOT.ORIGINATION_DATE))AS cal_Working_Days_since_Origin_Date
	
	
    ,LOT.ATTRIBUTE1                  AS Manufacturing_Lot_Comments
    ,LOT.ATTRIBUTE10                 AS Inspection_Manufacturing
    ,IM.STATUS_NAME                  AS Inspection_Manufacturing_Status
	,LOT.PARENT_LOT_NUMBER AS PARENT_LOT_NUMBER
  FROM
    INV_ORG_PARAMETERS IOP
    ,INV_ONHAND_QUANTITIES_DETAIL IOQ
    ,EGP_SYSTEM_ITEMS_V ESIV
    ,INV_LOT_NUMBERS LOT

    ,EGP_ITEM_CLASSES_VL EICV
    ,INV_MATERIAL_STATUSES_TL IMT
    ,Inspection_Manufacturing IM
	,SHIFT_DURATION SD
	,WO_PRODUCTION_COMPLETION WO
  WHERE
    1                                                     =1
  AND IOQ.ORGANIZATION_ID                                 = IOP.ORGANIZATION_ID
  AND ESIV.INVENTORY_ITEM_ID                              =IOQ.INVENTORY_ITEM_ID
  AND ESIV.ORGANIZATION_ID                                =IOQ.ORGANIZATION_ID
  AND LOT.INVENTORY_ITEM_ID                               =IOQ.INVENTORY_ITEM_ID
  AND LOT.ORGANIZATION_ID                                 =IOQ.ORGANIZATION_ID
  AND IOQ.LOT_NUMBER                                      = LOT.LOT_NUMBER

  AND ESIV.item_catalog_group_id                          = EICV.item_class_id(                     +)
  AND IMT.LANGUAGE (                                                       +) = 'US'
  AND LOT.STATUS_ID                                       = IMT.STATUS_ID( +)
  -- AND IOQ.LOT_NUMBER                                      = IM.LOT( +)
   AND LOT.PARENT_LOT_NUMBER                                      = IM.PARENT_LOT( +)
  AND IOP.SCHEDULE_ID                                      = SD.SCHEDULE_ID( +)
  AND ESIV.ITEM_Number=WO.Part_number
  AND LOT.PARENT_LOT_NUMBER=WO.parent_lot_number
  AND IOQ.LOT_NUMBER=WO.lot_number
  AND IMT.STATUS_CODE IN('Hold','Restricted','Rejected')
  AND (
      WO.WO_Production_Org IN ( :P_ORG)
    OR COALESCE(:P_ORG, NULL) IS NULL )
  AND (
      IMT.STATUS_CODE IN ( :P_MATERIAL_STATUS)
    OR COALESCE(:P_MATERIAL_STATUS, NULL) IS NULL )
  AND (
     LOT.PARENT_LOT_NUMBER IN ( :P_LOT_NUMBER)
    OR COALESCE(:P_LOT_NUMBER, NULL) IS NULL )
  AND (
      EICV.ITEM_CLASS_NAME IN ( :P_ITEM_CLASS)
    OR COALESCE(:P_ITEM_CLASS, NULL) IS NULL )
  AND (
      ESIV.ITEM_Number IN ( :P_item_number)
    OR COALESCE(:P_item_number, NULL) IS NULL )
	)
	GROUP BY
	LOT_Org
    ,Item_Class
    ,Part_number
    ,Part_Description
    ,Work_Order_Number
    ,Work_Order_First_Pallet_Date
	,TO_CHAR(Work_Order_Completion_Date, 'YYYY-MM-DD', 'NLS_DATE_LANGUAGE =ENGLISH')
    ,Work_Order_Quantity_Produced
    ,WO_Production_Org
    -- ,Lot_Number
    ,Lot_Lot_Status
    ,Lot_Reason_Code
	,Lot_UOM
-- ,TO_CHAR(Lot_Origination_Date, 'YYYY-MM-DD', 'NLS_DATE_LANGUAGE =ENGLISH')
,cal_Working_Days_since_Origin_Date
,cal_Calendar_Days_since_Origin_Date
,Manufacturing_Lot_Comments
,Inspection_Manufacturing
,Inspection_Manufacturing_Status
,PARENT_LOT_NUMBER
order by 
cal_Working_Days_since_Origin_Date Desc