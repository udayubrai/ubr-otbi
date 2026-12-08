-- ============================================================
-- REPORT  : Employees (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SET_ASSIGNMENTS, GL_LEDGERS, PER_USERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1266.sql (last saved 2026-11-25)
-- FAMILY  : F020 (variant)
-- TAGS    : employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  gl.name        ledger_name
  ,gl.ledger_id
from
  gl_ledgers gl
where
  1 = 1
and nvl(gl.complete_flag,'Y') = 'Y'
and gl.ledger_id in
  (
    select distinct
      gasa.ledger_id
    from
      per_users pu
      ,fun_user_role_data_asgnmnts furda
      ,gl_access_set_assignments gasa
    where
      1                            = 1
    and pu.user_guid               = furda.user_guid
    and furda.org_id               = gasa.access_set_id
    and nvl(furda.active_flag,'N') = 'Y'
    and sysdate between furda.start_date_active and nvl(furda.end_date_active,sysdate)
    and upper(pu.username)         = upper('user@example.com')
    -- and upper(pu.username)      = upper('<login userid>')
  )
order by
  1