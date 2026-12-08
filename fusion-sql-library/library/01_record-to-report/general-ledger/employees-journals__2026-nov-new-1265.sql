-- ============================================================
-- REPORT  : Employees Journals (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SET_ASSIGNMENTS, GL_ACCESS_SET_LEDGERS, GL_ACCESS_SETS, GL_JE_HEADERS, GL_LEDGER_LE_V, GL_LEDGER_SET_ASSIGNMENTS, PER_USERS, XLE_ENTITY_PROFILES
-- PARAMS  : :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1265.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : employees, journals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select distinct
                XleEntityProfiles.NAME Legal_Entity_Name
              , XleEntityProfiles.LEGAL_ENTITY_ID
from            GL_JE_HEADERS       JrnlHdr
              , XLE_ENTITY_PROFILES XleEntityProfiles
where           1                       =1
AND             JrnlHdr.LEGAL_ENTITY_ID = XleEntityProfiles.LEGAL_ENTITY_ID(+)
and             JrnlHdr.ledger_id in
                (
                                select distinct
                                                gasl.ledger_id
                                from            per_users                   pu
                                              , gl_access_sets              gas
                                              , GL_ACCESS_SET_LEDGERS       gasl
                                              , FUN_USER_ROLE_DATA_ASGNMNTS furda
                                where           1                          =1
                                and             pu.USER_GUID               = furda.USER_GUID
                                and             furda.access_set_id        = gasl.access_set_id
                                and             furda.access_set_id        = gas.access_set_id
                                and             nvl(furda.active_flag,'N') = 'Y'
                                and             sysdate between furda.start_date_active and nvl(furda.end_date_active,sysdate)
                                and             upper(pu.username) = upper(:xdo_user_name)
                                -- and upper(pu.username) = upper('<login userid>')
                )
order by
  1
  
  select
  xep.name            legal_entity_name
  ,xep.legal_entity_id
from
  xle_entity_profiles xep
where
  1 = 1
and nvl(xep.effective_to, sysdate+1) > sysdate
and xep.legal_entity_id in
  (
    select distinct
      glle.legal_entity_id
    from
      gl_ledger_le_v glle
    where
      glle.ledger_id in
      (
        select gasa.ledger_id
        from   per_users pu
               ,fun_user_role_data_asgnmnts furda
               ,gl_access_set_assignments gasa
        where  pu.user_guid               = furda.user_guid
        and    furda.org_id               = gasa.access_set_id
        and    nvl(furda.active_flag,'N') = 'Y'
        and    sysdate between furda.start_date_active and nvl(furda.end_date_active,sysdate)
        and    upper(pu.username)         = upper(:xdo_user_name)
        union
        select glsa.ledger_id
        from   per_users pu
               ,fun_user_role_data_asgnmnts furda
               ,gl_access_set_assignments gasa
               ,gl_ledger_set_assignments glsa
        where  pu.user_guid               = furda.user_guid
        and    furda.org_id               = gasa.access_set_id
        and    gasa.ledger_id             = glsa.ledger_set_id
        and    nvl(furda.active_flag,'N') = 'Y'
        and    sysdate between furda.start_date_active and nvl(furda.end_date_active,sysdate)
        and    upper(pu.username)         = upper(:xdo_user_name)
      )
  )
order by
  1