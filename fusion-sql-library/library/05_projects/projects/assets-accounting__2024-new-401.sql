-- ============================================================
-- REPORT  : Assets Accounting (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : FA_ADDITIONS_B, FA_ASSET_INVOICES, FUN_ALL_BUSINESS_UNITS_V, PJC_COMMITMENT_TXNS, PJF_PROJECTS_ALL_B, PJF_PROJECTS_ALL_VL, RCV_TRANSACTIONS
-- PARAMS  : :P_BUSINESS_UNIT, :P_PROJECT_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 401.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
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
***************************************************************************/
SELECT
  XX.project_id
  , XX.project_name
  , XX.project_number
  , XX.status
  , XX.business_unit
  , XX.physical_percent_complete
  , XX.v_status
  , XX.v_pr
  , XX.v_po
  , v_re
  , V_Ast
  , V_AST_CAL
  , V_Close
  , ( XX.v_status + XX.v_pr + XX.v_po + v_re+V_Ast+V_AST_CAL+V_Close ) HIT
FROM
  (
    SELECT DISTINCT
      To_char(PPA.project_id) PROJECT_ID
      , PPA.name PROJECT_NAME
      , To_char(PPA.segment1) PROJECT_NUMBER
      , PPA.project_status_code STATUS
      , bu.bu_name AS Business_Unit
      , To_char(PPA.start_date, 'DD-MON-YYYY') start_date
      , To_char(PPA.completion_date, 'DD-MON-YYYY') completion_date
      , To_char(PPA.scheduled_finish_date, 'DD-MON-YYYY') closed_date
      , PPPL.physical_percent_complete
      ,
      CASE
      WHEN
        PPA.project_status_code = 'ACTIVE'
      THEN
        5
      ELSE
        0
      END V_Status
      ,
      CASE
      WHEN
        PCT_PR.line_type = 'R'
      THEN
        5
      ELSE
        0
      END V_PR
      ,
      CASE
      WHEN
        PCT_PO.line_type = 'P'
      THEN
        20
      ELSE
        0
      END V_PO
      ,
      CASE
      WHEN
        T_Recepit.tot != 0
      THEN
        35
      ELSE
        0
      END V_Re
      ,
      CASE
      WHEN
        T_Asset.TOT1!=0
      THEN
        5
      ELSE
        0
      END V_Ast
      ,
      CASE
      WHEN
        T_Asset_cal.TOT2!=0
      THEN
        20
      ELSE
        0
      END V_AST_CAL
      ,
      CASE
      WHEN
        PPA.project_status_code like 'CLOSE%'
      THEN
        10
      ELSE
        0
      END V_Close
    FROM
      fun_all_business_units_v BU
      , pjf_projects_all_b prj
      , pjt_proj_plan_lines PPPL
      , pjf_projects_all_vl PPA
      , pjc_commitment_txns PCT_PR
      , pjc_commitment_txns PCT_PO
      , (
        SELECT
          Count(*) tot
        FROM
          rcv_transactions RT
          , pjf_projects_all_vl ppav
        WHERE
          RT.project_id = ppav.project_id
        AND (
            (
              PPAV.segment1 ) IN ( :P_Project_Number )
          OR Coalesce(:P_Project_Number, NULL) IS NULL )) T_Recepit
      , (
        select
          count(*) tot1
        from
          FA_ADDITIONS_B fa
          , fa_asset_invoices ai
          , pjf_projects_all_vl pa
        where
          fa.asset_id    =ai.asset_id
        and pa.project_id=ai.project_id
        AND fa.ASSET_ID is not null
        AND (
            (
              PA.segment1 ) IN ( :P_Project_Number )
          OR Coalesce(:P_Project_Number, NULL) IS NULL )) T_Asset
      , (
        select
          count(*) tot2
        from
          FA_ADDITIONS_B fa
          , fa_asset_invoices ai
          , pjf_projects_all_vl pa
        where
          fa.asset_id    =ai.asset_id
        and pa.project_id=ai.project_id
        AND fa.ASSET_NUMBER is not null
        AND (
            (
              PA.segment1 ) IN ( :P_Project_Number )
          OR Coalesce(:P_Project_Number, NULL) IS NULL )) T_Asset_cal
    WHERE
      1                      = 1
    AND PPA.segment1         = prj.segment1
    AND Prj.org_id           = bu.bu_id
    AND prj.project_id       = PPA.project_id
    AND PPPL.project_id      = PPA.project_id
    AND PCT_PR.project_id(   +) = PPA.project_id
    AND PCT_PR.bu_id (       +) = BU.bu_id
    AND PCT_PR.line_type(    +) = 'R'
    AND PCT_PO.project_id(   +) = PPA.project_id
    AND PCT_PO.bu_id (       +) = BU.bu_id
    AND PCT_PO.line_type(    +) = 'P'
    AND PPPL.proj_element_id IN
      (
        SELECT
          Max(proj_element_id)
        FROM
          pjt_proj_plan_lines ppl
          , pjf_projects_all_vl ppav
        WHERE
          PPl.project_id = PPAV.project_id
        AND (
            (
              PPAV.segment1 ) IN ( :P_Project_Number )
          OR Coalesce(:P_Project_Number , NULL) IS                             NULL ))
    AND (
        (
          PPA.segment1 ) IN ( :P_Project_Number )
      OR Coalesce(:P_Project_Number, NULL) IS NULL )
    AND (
        (
          bu.bu_name ) IN ( :P_Business_Unit )
      OR Coalesce(:P_Business_Unit, NULL) IS NULL )) XX