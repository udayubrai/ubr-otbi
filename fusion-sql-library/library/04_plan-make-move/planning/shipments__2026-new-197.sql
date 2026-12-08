-- ============================================================
-- REPORT  : Shipments (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : HZ_PARTIES, MSC_XREF_MAPPING
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 197.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Select
  PartyPEO.party_name||' '||ModeOfTransportPEO.MEANING||' '|| ServiceLevelPEO.MEANING carrier
  , 
  , mxm_CAR.source_value
from msc_xref_mapping                                         mxm_LOS
  , msc_xref_mapping                                          mxm_MOT
  , RCS_LOOKUPS                                               ServiceLevelPEO
  , RCS_LOOKUPS                                               ModeOfTransportPEO
  , msc_xref_mapping                                          mxm_CAR
  , HZ_PARTIES                                                PartyPEO
where (
    -- dfla.SHIP_CLASS_OF_SERVICE = mxm_LOS.target_value
    '16' = mxm_LOS.target_value
    AND mxm_LOS.entity_name    = 'WSH_SERVICE_LEVELS')
AND (
    -- dfla.SHIP_MODE_OF_TRANSPORT = mxm_MOT.target_value
    '1001' = mxm_MOT.target_value
    AND mxm_MOT.entity_name     = 'WSH_MODE_OF_TRANSPORT' )
AND (
    ModeOfTransportPEO.LOOKUP_CODE     = MXM_MOT.SOURCE_VALUE
    AND ModeOfTransportPEO.LOOKUP_TYPE = 'WSH_MODE_OF_TRANSPORT' )
AND (
    ServiceLevelPEO.LOOKUP_CODE     = MXM_LOS.SOURCE_VALUE
    AND ServiceLevelPEO.LOOKUP_TYPE = 'WSH_SERVICE_LEVELS' )
AND (
    '10000' = mxm_CAR.target_value
    AND mxm_CAR.entity_name  = 'CARRIERS' )
AND PartyPEO.party_id = mxm_CAR.source_value 