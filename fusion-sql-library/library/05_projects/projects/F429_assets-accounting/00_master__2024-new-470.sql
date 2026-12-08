-- ============================================================
-- REPORT  : Assets Accounting (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : FA_ADDITIONS_B, FA_ASSET_INVOICES, FA_DEPRN_SUMMARY, FUN_ALL_BUSINESS_UNITS_V, PJC_COMMITMENT_TXNS, PJC_EXP_ITEMS_ALL, PJF_EXP_TYPES_VL, PJF_PROJECTS_ALL_VL, PO_DETAILS
-- PARAMS  : :P_BUSINESS_UNIT, :P_PROJECT_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 470.sql (last saved 2025-07-28)
-- FAMILY  : F429 (master)
-- TAGS    : assets, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/***************************************************************************
ReportName/DataModelName : SFC Project KPI Report
Module : Projects
Purpose: SFC Project KPI Report
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              Description
** --   --------       -------           -------------------------------
** 1   29 /11/23       Sudheer T           Initial Version 1.0
** 2   25 /01/24
Uday Bhaskar
Complete modification of existing query was done
***************************************************************************/
WIth PO_Details AS
  (
    Select
      MIN(CMT_NUMBER) PO_Number
      ,PCT.project_id
      ,PCT.bu_id
      ,PCT.CREATION_DATE
      -- , PCT_PO.CMT_NUMBER
    from
      pjc_commitment_txns PCT
    where
      1=1
      -- project_id  =300000003618877
    AND PCT.line_type = 'P'
    group by
      PCT.project_id
      , PCT.bu_id
      , PCT.CREATION_DATE )   ---
      , Asset_details AS
  (
    select
      *
    from
      (
        select
          FA.ASSET_NUMBER
          , pa.project_id
          , trunc(FA.CREATION_DATE) CREATION_DATE
          , ROW_NUMBER() over
                              (
                                Partition by pa.project_id
                                order by trunc(FA.CREATION_DATE)
                              )
          rownumber
        from
          FA_ADDITIONS_B fa
          , fa_asset_invoices ai
          , pjf_projects_all_vl pa
        where
          fa.asset_id    =ai.asset_id
        and pa.project_id=ai.project_id
         )
    where
      ROWNUMBER=1)
  , Asset_deprn as
  (
    select
      *
    from
      (
        select
          ds.ASSET_ID
          , trunc(ds.creation_date) creation_date
          , pa.project_id
          , ROW_NUMBER() over
                              (
                                Partition by pa.project_id
                                order by trunc(FA.CREATION_DATE)
                              )
          rownumber
        from
          FA_DEPRN_SUMMARY DS
          , FA_ADDITIONS_B fa
          , fa_asset_invoices ai
          , pjf_projects_all_vl pa
        where
          fa.asset_id    =ai.asset_id
        and pa.project_id=ai.project_id
        and DS.ASSET_ID  = fa.ASSET_ID )
    where
      ROWNUMBER=1 )
  ,EXP_Type_name as
  (
    select
      PET.EXPENDITURE_TYPE_NAME
      , PEI.PROJECT_ID
    from
      PJF_EXP_TYPES_vL PET
      , pjc_exp_items_all PEI
    where
      1                         =1
    AND PET.EXPENDITURE_TYPE_ID = PEI.EXPENDITURE_TYPE_ID)
SELECT
  XX.project_name
  , XX.project_number
  , NEW_HIT
  , Document
  , EXPENDITURE_TYPE_NAME
  -- , TASK_NUMBER
  -- , TASK_NAME
  , Type_nm
  , Planed_date
  , Actual_Date
FROM
  (
    ---------- For project status code = 'ACTIVE'-----------
    SELECT DISTINCT
      To_char(PPA.project_id) PROJECT_ID
      , PPA.name PROJECT_NAME
      , To_char(PPA.segment1) PROJECT_NUMBER
      -- , PPA.project_status_code STATUS
      , bu.bu_name AS Business_Unit
      , To_char(PPA.start_date, 'DD-MON-YYYY') start_date
      , To_char(PPA.completion_date, 'DD-MON-YYYY') completion_date
      , To_char(PPA.scheduled_finish_date, 'DD-MON-YYYY') closed_date
      , PPA.project_status_code Document
      ,
      CASE
      WHEN
        PPA.project_status_code = 'ACTIVE'
      THEN
        5
      ELSE
        0
      END NEW_HIT
      , null V_Status
      , null V_PR
      , null V_PO
      , null V_Re
      , null V_Ast
      , null V_AST_CAL
      , null V_Close
      , ATTRIBUTE1_DATE
      , ATTRIBUTE2_DATE
      , ATTRIBUTE3_DATE
      , ATTRIBUTE4_DATE
      , ATTRIBUTE5_DATE
      , ATTRIBUTE6_DATE
      , ETN.EXPENDITURE_TYPE_NAME
      -- , TASK_NUMBER
      -- , TASK_NAME
      , 'Status Active' Type_nm
      , ATTRIBUTE1_DATE Planed_date
      , PPA.start_date Actual_Date
    FROM
      fun_all_business_units_v BU
      , pjf_projects_all_vl PPA
      , EXP_Type_name ETN
      -- , PJF_TASKS_V PTV
    WHERE
      1                = 1
    AND PPA.PROJECT_ID = ETN.PROJECT_ID(+)
      -- AND PPA.PROJECT_ID = PTV.PROJECT_ID(+)
    AND PPA.ORG_ID = BU.bu_id
    AND (
        (
          PPA.segment1 ) IN ( :P_Project_Number )
      OR Coalesce(:P_Project_Number, NULL) IS NULL )
    AND (
        (
          bu.bu_name ) IN ( :P_Business_Unit )
      OR Coalesce(:P_Business_Unit, NULL) IS NULL )
    
    UNION ALL
    ---------- For project requisition created-----------
    SELECT DISTINCT
      To_char(PPA.project_id) PROJECT_ID
      , PPA.name PROJECT_NAME
      , To_char(PPA.segment1) PROJECT_NUMBER
      -- , PPA.project_status_code STATUS
      , bu.bu_name AS Business_Unit
      , To_char(PPA.start_date, 'DD-MON-YYYY') start_date
      , To_char(PPA.completion_date, 'DD-MON-YYYY') completion_date
      , To_char(PPA.scheduled_finish_date, 'DD-MON-YYYY') closed_date
      , PCT_PR.CMT_NUMBER Document
      ,
      CASE
      WHEN
        PCT_PR.line_type               = 'R'
        and trunc(PCT_PR.CREATION_DATE)>=trunc(PPA.ATTRIBUTE2_DATE)
      THEN
        5
      ELSE
        0
      END NEW_HIT
      , NULL V_Status
      , null V_PR
      ,NULL V_PO
      , NULL V_Re
      , NULL V_Ast
      , NULL V_AST_CAL
      , NULL V_Close
      , PPA.ATTRIBUTE1_DATE
      , PPA.ATTRIBUTE2_DATE
      , PPA.ATTRIBUTE3_DATE
      , PPA.ATTRIBUTE4_DATE
      , PPA.ATTRIBUTE5_DATE
      , PPA.ATTRIBUTE6_DATE
      , ETN.EXPENDITURE_TYPE_NAME
      -- , TASK_NUMBER
      -- , TASK_NAME
      , 'Purchase Requisition' Type_nm
      , ATTRIBUTE2_DATE Planed_date
      , PCT_PR.CREATION_DATE Actual_Date
    FROM
      fun_all_business_units_v BU
      , pjf_projects_all_vl PPA
      , pjc_commitment_txns PCT_PR
      , EXP_Type_name ETN
      -- , PJF_TASKS_V PTV
    WHERE
      1                       = 1
    AND PCT_PR.project_id( +) = PPA.project_id
    AND PCT_PR.bu_id (     +) = BU.bu_id
    AND PCT_PR.line_type(  +) = 'R'
    AND PPA.ORG_ID            = BU.bu_id
    AND PPA.PROJECT_ID        = ETN.PROJECT_ID(+)
      -- AND PPA.PROJECT_ID        = PTV.PROJECT_ID(+)
    AND (
        (
          PPA.segment1 ) IN ( :P_Project_Number )
      OR Coalesce(:P_Project_Number, NULL) IS NULL )
    AND (
        (
          bu.bu_name ) IN ( :P_Business_Unit )
      OR Coalesce(:P_Business_Unit, NULL) IS NULL )
    
    UNION ALL
    ---------- For Purchase Order created-----------
    SELECT DISTINCT
      To_char(PPA.project_id) PROJECT_ID
      , PPA.name PROJECT_NAME
      , To_char(PPA.segment1) PROJECT_NUMBER
      -- , PPA.project_status_code STATUS
      , bu.bu_name AS Business_Unit
      , To_char(PPA.start_date, 'DD-MON-YYYY') start_date
      , To_char(PPA.completion_date, 'DD-MON-YYYY') completion_date
      , To_char(PPA.scheduled_finish_date, 'DD-MON-YYYY') closed_date
      , PD.PO_Number Document
      ,
      CASE
      WHEN
        trunc(PD.CREATION_DATE)>=trunc(PPA.ATTRIBUTE3_DATE)
      THEN
        20
      ELSE
        0
      END NEW_HIT
      , NULL V_Status
      , null V_PR
      , NULL V_PO
      , NULL V_Re
      , NULL V_Ast
      , NULL V_AST_CAL
      , NULL V_Close
      , PPA.ATTRIBUTE1_DATE
      , PPA.ATTRIBUTE2_DATE
      , PPA.ATTRIBUTE3_DATE
      , PPA.ATTRIBUTE4_DATE
      , PPA.ATTRIBUTE5_DATE
      , PPA.ATTRIBUTE6_DATE
      , ETN.EXPENDITURE_TYPE_NAME
      -- , TASK_NUMBER
      -- , TASK_NAME
      , 'Purchase Order' Type_nm
      , ATTRIBUTE3_DATE Planed_date
      , PD.CREATION_DATE Actual_Date
    FROM
      fun_all_business_units_v BU
      , pjf_projects_all_vl PPA
      , PO_Details PD
      , EXP_Type_name ETN
      -- , PJF_TASKS_V PTV
    WHERE
      1                = 1
    AND PPA.project_id = PD.PROJECT_ID( +)
    AND PPA.ORG_ID     = BU.bu_id (     +)
    AND PPA.PROJECT_ID = ETN.PROJECT_ID(+)
      -- AND PPA.PROJECT_ID = PTV.PROJECT_ID(+)
    AND (
        (
          PPA.segment1 ) IN ( :P_Project_Number )
      OR Coalesce(:P_Project_Number, NULL) IS NULL )
    AND (
        (
          bu.bu_name ) IN ( :P_Business_Unit )
      OR Coalesce(:P_Business_Unit, NULL) IS NULL )
    
    UNION ALL
    ---------- For Receipt created-----------
    SELECT DISTINCT
      To_char(PPA.project_id) PROJECT_ID
      , PPA.name PROJECT_NAME
      , To_char(PPA.segment1) PROJECT_NUMBER
      , bu.bu_name AS Business_Unit
      , To_char(PPA.start_date, 'DD-MON-YYYY') start_date
      , To_char(PPA.completion_date, 'DD-MON-YYYY') completion_date
      , To_char(PPA.scheduled_finish_date, 'DD-MON-YYYY') closed_date
      , NULL Document
      , 0 NEW_HIT
      , NULL V_Status
      , null V_PR
      ,NULL V_PO
      , NULL V_Re
      , NULL V_Ast
      , NULL V_AST_CAL
      , NULL V_Close
      , PPA.ATTRIBUTE1_DATE
      , PPA.ATTRIBUTE2_DATE
      , PPA.ATTRIBUTE3_DATE
      , PPA.ATTRIBUTE4_DATE
      , PPA.ATTRIBUTE5_DATE
      , PPA.ATTRIBUTE6_DATE
      , ETN.EXPENDITURE_TYPE_NAME
      -- , TASK_NUMBER
      -- , TASK_NAME
      , 'Receipts' Type_nm
      , ATTRIBUTE4_DATE Planed_date
      , Null Actual_Date
    FROM
      fun_all_business_units_v BU
      , pjf_projects_all_vl PPA
      -- , PJF_TASKS_V PTV
      , EXP_Type_name ETN
    WHERE
      1                = 1
    AND PPA.ORG_id     = BU.bu_id (     +)
    AND PPA.PROJECT_ID = ETN.PROJECT_ID(+)
      -- AND PPA.PROJECT_ID = PTV.PROJECT_ID(+)
    AND (
        (
          PPA.segment1 ) IN ( :P_Project_Number )
      OR Coalesce(:P_Project_Number, NULL) IS NULL )
    AND (
        (
          bu.bu_name ) IN ( :P_Business_Unit )
      OR Coalesce(:P_Business_Unit, NULL) IS NULL )
    
    UNION ALL
    ---------- Asset created-----------
    SELECT DISTINCT
      To_char(PPA.project_id) PROJECT_ID
      , PPA.name PROJECT_NAME
      , To_char(PPA.segment1) PROJECT_NUMBER
      , bu.bu_name AS Business_Unit
      , To_char(PPA.start_date, 'DD-MON-YYYY') start_date
      , To_char(PPA.completion_date, 'DD-MON-YYYY') completion_date
      , To_char(PPA.scheduled_finish_date, 'DD-MON-YYYY') closed_date
      , NULL Document
      ,
      CASE
      WHEN
        trunc(AD.CREATION_DATE) >= TRUNC(PPA.ATTRIBUTE4_DATE)
      THEN
        5
      ELSE
        0
      END NEW_HIT
      , NULL V_Status
      , Null V_PR
      , NULL V_PO
      , NULL V_Re
      , NULL V_Ast
      , NULL V_AST_CAL
      , NULL V_Close
      , PPA.ATTRIBUTE1_DATE
      , PPA.ATTRIBUTE2_DATE
      , PPA.ATTRIBUTE3_DATE
      , PPA.ATTRIBUTE4_DATE
      , PPA.ATTRIBUTE5_DATE
      , PPA.ATTRIBUTE6_DATE
      , ETN.EXPENDITURE_TYPE_NAME
      -- , TASK_NUMBER
      -- , TASK_NAME
      , 'Asset Created' Type_nm
      , ATTRIBUTE5_DATE Planed_date
      , AD.CREATION_DATE Actual_Date
    FROM
      fun_all_business_units_v BU
      , pjf_projects_all_vl PPA
      , Asset_details AD
      , EXP_Type_name ETN
      -- , PJF_TASKS_V PTV
    WHERE
      1                = 1
    AND PPA.ORG_id     = BU.bu_id (     +)
    AND PPA.PROJECT_ID = AD.PROJECT_ID( +)
    AND PPA.PROJECT_ID = ETN.PROJECT_ID(+)
      -- AND PPA.PROJECT_ID = PTV.PROJECT_ID(+)
    AND (
        (
          PPA.segment1 ) IN ( :P_Project_Number )
      OR Coalesce(:P_Project_Number, NULL) IS NULL )
    AND (
        (
          bu.bu_name ) IN ( :P_Business_Unit )
      OR Coalesce(:P_Business_Unit, NULL) IS NULL )
    
    UNION ALL
    ---------- Asset Depreciated-----------
    SELECT DISTINCT
      To_char(PPA.project_id) PROJECT_ID
      , PPA.name PROJECT_NAME
      , To_char(PPA.segment1) PROJECT_NUMBER
      -- , PPA.project_status_code STATUS
      , bu.bu_name AS Business_Unit
      , To_char(PPA.start_date, 'DD-MON-YYYY') start_date
      , To_char(PPA.completion_date, 'DD-MON-YYYY') completion_date
      , To_char(PPA.scheduled_finish_date, 'DD-MON-YYYY') closed_date
      , AD.ASSET_NUMBER Document
      ,
      CASE
      WHEN
        trunc(ADEP.CREATION_DATE) >= TRUNC(PPA.ATTRIBUTE5_DATE)
      THEN
        20
      ELSE
        0
      END NEW_HIT
      , NULL V_Status
      , null V_PR
      ,NULL V_PO
      , NULL V_Re
      , NULL V_Ast
      , NULL V_AST_CAL
      , NULL V_Close
      , PPA.ATTRIBUTE1_DATE
      , PPA.ATTRIBUTE2_DATE
      , PPA.ATTRIBUTE3_DATE
      , PPA.ATTRIBUTE4_DATE
      , PPA.ATTRIBUTE5_DATE
      , PPA.ATTRIBUTE6_DATE
      , ETN.EXPENDITURE_TYPE_NAME
      -- , TASK_NUMBER
      -- , TASK_NAME
      , 'Asset Depreciated' Type_nm
      , ATTRIBUTE6_DATE Planed_date
      , ADEP.CREATION_DATE Actual_Date
    FROM
      fun_all_business_units_v BU
      , pjf_projects_all_vl PPA
      , PO_Details PD
      , Asset_details AD
      , Asset_deprn ADEP
      , EXP_Type_name ETN
      -- , PJF_TASKS_V PTV
    WHERE
      1                = 1
    AND PPA.project_id = PD.PROJECT_ID(   +)
    AND PPA.org_id     = BU.bu_id (       +)
    AND PPA.PROJECT_ID = AD.PROJECT_ID(   +)
    AND PPA.PROJECT_ID = ADEP.PROJECT_ID( +)
    AND PPA.PROJECT_ID = ETN.PROJECT_ID(  +)
      -- AND PPA.PROJECT_ID = PTV.PROJECT_ID(  +)
    AND (
        (
          PPA.segment1 ) IN ( :P_Project_Number )
      OR Coalesce(:P_Project_Number, NULL) IS NULL )
    AND (
        (
          bu.bu_name ) IN ( :P_Business_Unit )
      OR Coalesce(:P_Business_Unit, NULL) IS NULL )
    
    UNION ALL
    ---------- Project Closed-----------
    SELECT DISTINCT
      To_char(PPA.project_id) PROJECT_ID
      , PPA.name PROJECT_NAME
      , To_char(PPA.segment1) PROJECT_NUMBER
      , bu.bu_name AS Business_Unit
      , To_char(PPA.start_date, 'DD-MON-YYYY') start_date
      , To_char(PPA.completion_date, 'DD-MON-YYYY') completion_date
      , To_char(PPA.scheduled_finish_date, 'DD-MON-YYYY') closed_date
      , PPA.project_status_code Document
      ,
      CASE
      WHEN
        PPA.project_status_code = 'CLOSED'
      THEN
        5
      ELSE
        0
      END NEW_HIT
      , NULL V_Status
      , null V_PR
      ,NULL V_PO
      , NULL V_Re
      , NULL V_Ast
      , NULL V_AST_CAL
      , NULL V_Close
      , PPA.ATTRIBUTE1_DATE
      , PPA.ATTRIBUTE2_DATE
      , PPA.ATTRIBUTE3_DATE
      , PPA.ATTRIBUTE4_DATE
      , PPA.ATTRIBUTE5_DATE
      , PPA.ATTRIBUTE6_DATE
      , ETN.EXPENDITURE_TYPE_NAME
      -- , TASK_NUMBER
      -- , TASK_NAME
      , 'Status Closed' Type_nm
      , NULL Planed_date
      , PPA.scheduled_finish_date Actual_Date
    FROM
      fun_all_business_units_v BU
      , pjf_projects_all_vl PPA
      , EXP_Type_name ETN
      -- , PJF_TASKS_V PTV
    WHERE
      1                         = 1
    AND PPA.project_status_code = 'CLOSED'
    AND PPA.PROJECT_ID          = ETN.PROJECT_ID(+)
      -- AND PPA.PROJECT_ID          = PTV.PROJECT_ID(+)
    AND (
        (
          PPA.segment1 ) IN ( :P_Project_Number )
      OR Coalesce(:P_Project_Number, NULL) IS NULL )
    AND (
        (
          bu.bu_name ) IN ( :P_Business_Unit )
      OR Coalesce(:P_Business_Unit, NULL) IS NULL ) ) XX
order by
  PROJECT_NAME
  ,TYPE_NM