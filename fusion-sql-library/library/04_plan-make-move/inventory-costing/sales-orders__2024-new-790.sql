-- ============================================================
-- REPORT  : Sales Orders (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : FUN_ALL_BUSINESS_UNITS_V, INV_ORG_PARAMETERS_V
-- PARAMS  : :P_FROM, :P_ORG, :P_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 790.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  BU_NAME
  ,ORGANIZATION_CODE
  ,Assigned_Dept
  ,WORK_ORDER_TYPE
  ,created_by
  , sum(wo_duration) wo_duration
  , count(WORK_ORDER_NUMBER) qty
from
  (
    select
      FABU.BU_NAME
        , IOPV.ORGANIZATION_CODE   as ORGANIZATION_CODE
        , WWOV.WORK_ORDER_NUMBER   as WORK_ORDER_NUMBER
        , WWSVL.WO_STATUS_NAME     as WO_STATUS_NAME
        , WWOV.WORK_ORDER_SUB_TYPE as WORK_ORDER_SUB_TYPE
        , nvl((substr( WWOV.WORK_ORDER_SUB_TYPE,1,instr( WWOV.WORK_ORDER_SUB_TYPE,'-',1)-1)),WWOV.WORK_ORDER_SUB_TYPE)Assigned_Dept
        , decode( WWOV.WORK_ORDER_TYPE
        ,'PREVENTIVE','PM'
          ,'CM') as WORK_ORDER_TYPE
      , WWOV.created_by
      ,
      /*
      WWOV.PLANNED_START_DATE as PLANNED_START_DATE,
      WWOV.PLANNED_COMPLETION_DATE as PLANNED_COMPLETION_DATE, */
      -- WWOV.ACTUAL_START_DATE as ACTUAL_START_DATE,
      (( trunc(WWOV.ACTUAL_COMPLETION_DATE)-trunc(WWOV.RELEASED_DATE ))*24+ ( to_char(WWOV.ACTUAL_COMPLETION_DATE,'HH')-to_char(WWOV.RELEASED_DATE ,'HH')) ) wo_duration
      -- WWOV.COMPLETED_QUANTITY as COMPLETED_QUANTITY
    from
      INV_ORG_PARAMETERS_V IOPV
      , WIE_WO_STATUSES_VL WWSVL
      , WIE_WORK_ORDERS_V WWOV
      , FUN_ALL_BUSINESS_UNITS_V FABU
    where
      WWOV.WORK_ORDER_STATUS_ID=WWSVL.WO_STATUS_ID
    and WWOV.ORGANIZATION_ID   =IOPV.ORGANIZATION_ID
    AND FABU.BU_ID             =IOPV.BUSINESS_UNIT_ID
    and WWSVL.WO_STATUS_NAME in('Closed'
                                ,'Completed')
    and WORK_METHOD_CODE='MAINTENANCE'
    and WORK_ORDER_TYPE in (
                           /* 'PREVENTIVE', */
                           'CORRECTIVE')
    and FABU.BU_ID=:P_org
    and trunc(WWOV.ACTUAL_COMPLETION_DATE) between :p_from and :p_to
    --(date1-date2)*24
  )
where
  1=1
group by
  BU_NAME
  ,ORGANIZATION_CODE
  ,Assigned_Dept
  ,WORK_ORDER_TYPE
  ,created_by