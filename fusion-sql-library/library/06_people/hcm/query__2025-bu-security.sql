-- ============================================================
-- REPORT  : Query (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : FUN_ALL_BUSINESS_UNITS_V, FUN_USER_ROLE_DATA_ASGNMNTS, PER_USERS
-- PARAMS  : :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/BU Security.sql (last saved 2025-11-03)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  bu.bu_name
  ,bu.bu_id
from
  FUN_ALL_BUSINESS_UNITS_V bu
where
  1           =1
and bu.status = 'A'
and bu.bu_id in
  (
    select distinct
      furda.org_id
    from
      per_users pu
      ,FUN_USER_ROLE_DATA_ASGNMNTS furda
    where
      1                            =1
    and pu.USER_GUID               = furda.USER_GUID
    and nvl(furda.active_flag,'N') = 'Y'
    and sysdate between furda.start_date_active and nvl(furda.end_date_active,sysdate)
    and upper(pu.username) = upper(:xdo_user_name)
    -- and upper(pu.username) = upper('<login userid>')
  )
order by
  1