-- ============================================================
-- REPORT  : Shipments Receiving (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : HR_LOCATIONS_ALL_F, INV_ORG_PARAMETERS, RCV_TRANSACTIONS, WSH_TRANSIT_TIME_VALUES, WSH_TRANSIT_TIMES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 275.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with transit_time as
  (
    SELECT
      -- wtt.TRANSIT_TIME_ID
      wtt.ORIGIN_TYPE
    , wttv.INTRANSIT_TIME
    , wtt.DESTINATION_TYPE
    , wtt.TO_LOCATION_ID
    , wtt.FROM_LOCATION_ID
    , iop.ORGANIZATION_ID
    , (
        select
          INTERNAL_LOCATION_CODE
        from
          fusion.HR_LOCATIONS_ALL_F hla
        WHERE
          hla.location_id =wtt.FROM_LOCATION_ID
          and sysdate between EFFECTIVE_START_DATE and EFFECTIVE_END_DATE
      )
      as FROM_LOCATION
    , (
        select
          INTERNAL_LOCATION_CODE
        from
          fusion.HR_LOCATIONS_ALL_F hla
        WHERE
          hla.location_id =wtt.TO_LOCATION_ID
          and sysdate between EFFECTIVE_START_DATE and EFFECTIVE_END_DATE
      )
      as TO_LOCATION
    , DEFAULT_FLAG
    , wttv.carrier_id         ||
        wttv.mode_of_transport||
        wttv.service_level transit_shipping_method
    FROM
      WSH_TRANSIT_TIMEs       wtt
    , WSH_TRANSIT_TIME_VALUES wttv
    , inv_org_parameters      iop
    , HR_LOCATIONS_ALL_F      hlaf
    where
      1                       =1
      and wtt.TRANSIT_TIME_ID = wttv.transit_time_id
      -- and iop.organization_id           = RT.ORGANIZATION_ID
      and hlaf.INVENTORY_ORGANIZATION_ID = iop.ORGANIZATION_ID
      and hlaf.LOCATION_ID               = wtt.FROM_LOCATION_ID
      and sysdate between EFFECTIVE_START_DATE and EFFECTIVE_END_DATE
      -- and DEFAULT_FLAG = 'Y'
      AND iop.attribute1 = 'VIRTUAL'
	  -- and iop.attribute2
      /*and iop.organization_code in ('VTW'
      , 'VCW'
      , 'VHW')*/
  )
select *
from
  transit_time     tt
, RCV_TRANSACTIONS RT
where
  1                         =1
  and tt.ORGANIZATION_ID(+) = RT.ORGANIZATION_ID