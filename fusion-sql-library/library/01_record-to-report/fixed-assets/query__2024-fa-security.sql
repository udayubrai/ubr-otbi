-- ============================================================
-- REPORT  : Query (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_BOOK_CONTROLS, FUN_USER_ROLE_DATA_ASGNMNTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/FA_Security.sql (last saved 2025-11-03)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  fbc.book_type_code
  ,fbc.book_control_id
from
  fa_book_controls fbc
where
  1=1
and fbc.book_control_id in
  (
    select distinct
      furda.book_id
	  , furda.USER_GUID 
    from
      -- per_users pu
      FUN_USER_ROLE_DATA_ASGNMNTS furda
    where
      1                            =1
    -- and pu.USER_GUID               = furda.USER_GUID
    and nvl(furda.active_flag,'N') = 'Y'
    and sysdate between furda.start_date_active and nvl(furda.end_date_active,sysdate)
    -- and upper(pu.username) = upper(:xdo_user_name)
    -- and upper(pu.username) = upper('<login userid>')
  )
order by
  1