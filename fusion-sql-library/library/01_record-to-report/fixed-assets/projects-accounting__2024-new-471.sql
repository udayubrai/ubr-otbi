-- ============================================================
-- REPORT  : Projects Accounting (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_B, FA_ASSET_INVOICES, PJF_PROJECTS_ALL_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 471.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : projects, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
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
    and PA.segment1  ='IFI-Planned-HR-1' )
where
  ROWNUMBER=1