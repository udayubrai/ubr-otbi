-- ============================================================
-- REPORT  : Assets Sales Orders (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FUN_ALL_BUSINESS_UNITS_V
-- PARAMS  : :P_BU_NAME, :P_FROM, :P_SUB_TUPE, :P_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 813.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : assets, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  FABU.BU_NAME        as BU_NAME
  , SSR.SR_NUMBER     as Work_Request_Number
  , SSR.CREATION_DATE as Work_Creation_Date
  , WO.WORK_ORDER_NUMBER WO_Number
  , SSR.PROBLEM_DESC as Work_Request_DESC
  , WO.RELEASED_DATE
  , WO.WORK_ORDER_DESCRIPTION WO_Description
  , WO.ACTUAL_COMPLETION_DATE
  , CA.ASSET_NUMBER                                                                                                                                as Asset_number
  , CA.DESCRIPTION                                                                                                                                 as Asset_Description
  ,(( trunc(WO.ACTUAL_COMPLETION_DATE)-trunc(SSR.CREATION_DATE ))*24+ ( to_char(WO.ACTUAL_COMPLETION_DATE,'HH')-to_char(SSR.CREATION_DATE ,'HH'))) AS Total_Downtime
  , WO.WORK_ORDER_TYPE WO_Typ
from
  FUN_ALL_BUSINESS_UNITS_V FABU
  , CSE_ASSETS_VL CA
  , SVC_SERVICE_REQUESTS SSR
  , WIE_WO_STATUSES_VL WS
  , WIE_WORK_ORDERS_V WO
  , mnt_wo_doc_references mwd
  -- , SVC_categories_b         scb
where
  SSR.IB_ASSET_ID = CA.ASSET_ID(    +)
and SSR.BU_ORG_ID = FABU.BU_ID(     +)
AND ssr.sr_number = mwd.doc_number( +)
and WO.WORK_ORDER_TYPE             in ('CORRECTIVE'
                          ,'PREVENTIVE')
AND mwd.work_order_id(                      +)  =wo.work_order_id
and WO.WORK_ORDER_STATUS_ID=WS.WO_STATUS_ID(+)
AND (
    FABU.BU_Name IN (:p_Bu_Name)
  OR Coalesce(:p_Bu_Name, NULL) IS NULL )
AND (
    WO.WORK_ORDER_TYPE IN (:P_Sub_Tupe)
  OR Coalesce(:P_Sub_Tupe, NULL) IS NULL )
and (
    trunc(SSR.CREATION_DATE) between nvl(:p_from,trunc(SSR.CREATION_DATE))
  and nvl(:p_to,trunc(SSR.CREATION_DATE))
  or SSR.CREATION_DATE is null)