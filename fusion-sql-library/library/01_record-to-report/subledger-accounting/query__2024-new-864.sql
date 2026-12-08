-- ============================================================
-- REPORT  : Query (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : FND_LOOKUP_VALUES_VL, INV_ORG_PARAMETERS, INV_SECONDARY_INVENTORIES, XLA_MAPPING_SET_VALUES, XLA_MAPPING_SETS_VL
-- PARAMS  : :P_INV_ORG, :P_SUBINV_CODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 864.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  xmsv.VALUE_CONSTANT channel
  , xmsv.INPUT_VALUE_CONSTANT1 subinv_code
  , IOP.organization_code
from
  XLA_MAPPING_SET_VALUES xmsv
  , xla_mapping_sets_vl xmpsv
  , fnd_lookup_values_vl flv
  , inv_org_parameters IOP
  , inv_secondary_inventories ISI
where
  1                              =1
and xmsv.mapping_set_code        = xmpsv.mapping_set_code
and xmpsv.name                   = flv.MEANING
and flv.lookup_type              = 'SN_NA_DROPSHIP_AC_MAP'
and flv.LOOKUP_CODE              = 'Account'
AND ISI.SECONDARY_INVENTORY_NAME = xmsv.INPUT_VALUE_CONSTANT1
and IOP.ORGANIZATION_ID          = ISI.ORGANIZATION_ID
AND (
    iop.organization_code IN (:p_inv_org )
  OR coalesce(:p_inv_org, NULL) IS NULL )
AND (
    xmsv.INPUT_VALUE_CONSTANT1 IN (:p_Subinv_Code )
  OR coalesce(:p_Subinv_Code, NULL) IS NULL )