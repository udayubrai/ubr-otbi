-- ============================================================
-- REPORT  : Query (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : FND_TERRITORIES_VL, HR_LOCATIONS, INV_ORGANIZATION_DEFINITIONS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 686.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  territory_short_name
  from
  INV_ORGANIZATION_DEFINITIONS_V HOV
  , hr_locations  HLA
  , fnd_territories_vl
  where 1=1
  -- HOV.ORGANIZATION_ID= IOP.ORGANIZATION_ID
  and HOV.LOCATION_ID= HLA.LOCATION_ID
  AND territory_code=HLA.country
  -- AND HOV.ORGANIZATION_NAME='INV_SN_HK'