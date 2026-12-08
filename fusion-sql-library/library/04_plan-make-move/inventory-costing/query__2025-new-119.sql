-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : FUN_ALL_BUSINESS_UNITS_V, INV_ORG_PARAMETERS
-- PARAMS  : :P_BU
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 119@2024-10-01_121553 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Select Bu.Bu_id BU_Id,
        bu.Bu_Name,
       iop.organization_id Org_Id,
        iop.organization_code
 from 
 FUN_ALL_BUSINESS_UNITS_V  BU,
 INV_ORG_PARAMETERS Iop
 where 1=1
 and BU.bu_id = Iop.business_unit_id(+)
 --and (bu.bu_name IN (:p_BU) OR coalesce(:p_BU, NULL) IS NULL)
 and bu.bu_name in ( SELECT TRIM(BU) FROM ( select regexp_substr(:p_BU,'[^,]+', 1, level) as BU from dual connect by regexp_substr(:p_BU, '[^,]+', 1, level) is not null ) )