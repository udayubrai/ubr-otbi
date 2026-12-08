-- ============================================================
-- REPORT  : Journals (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SET_LEDGERS, GL_ACCESS_SETS, GL_JE_HEADERS, PER_USERS, XLE_ENTITY_PROFILES
-- PARAMS  : :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/LE Security.sql (last saved 2025-11-03)
-- FAMILY  : none (single query)
-- TAGS    : journals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* Legal_entity list that an user has access */
select distinct 
  XleEntityProfiles.NAME Legal_Entity_Name
  ,XleEntityProfiles.LEGAL_ENTITY_ID
from
  GL_JE_HEADERS JrnlHdr
  , XLE_ENTITY_PROFILES XleEntityProfiles
where
  1                         =1
AND JrnlHdr.LEGAL_ENTITY_ID = XleEntityProfiles.LEGAL_ENTITY_ID(+)
and JrnlHdr.ledger_id                                           in
  (
    select distinct
      gasl.ledger_id
    from
      per_users pu
      ,gl_access_sets gas
      ,GL_ACCESS_SET_LEDGERS gasl
      ,FUN_USER_ROLE_DATA_ASGNMNTS furda
    where
      1                            =1
    and pu.USER_GUID               = furda.USER_GUID
    and furda.access_set_id        = gasl.access_set_id
    and furda.access_set_id        = gas.access_set_id
    and nvl(furda.active_flag,'N') = 'Y'
    and sysdate between furda.start_date_active and nvl(furda.end_date_active,sysdate)
    and upper(pu.username) = upper(:xdo_user_name)
    -- and upper(pu.username) = upper('<login userid>')
  )
order by
  1