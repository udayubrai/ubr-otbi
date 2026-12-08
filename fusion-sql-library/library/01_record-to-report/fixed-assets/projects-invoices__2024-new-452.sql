-- ============================================================
-- REPORT  : Projects Invoices (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_B, FA_ASSET_INVOICES, FA_DEPRN_SUMMARY, PJF_PROJECTS_ALL_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 452.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : projects, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  distinct ds.ASSET_ID, trunc(ds.creation_date), pa.project_id
from
  FA_DEPRN_SUMMARY DS
  , FA_ADDITIONS_B fa
  , fa_asset_invoices ai
  , pjf_projects_all_vl pa
where
  fa.asset_id    =ai.asset_id
and pa.project_id=ai.project_id
and DS.ASSET_ID  = fa.ASSET_ID
-- and PA.name      ='IFI Planned HR 1'