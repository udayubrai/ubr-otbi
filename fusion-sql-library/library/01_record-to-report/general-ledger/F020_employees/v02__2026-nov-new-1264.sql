-- ============================================================
-- REPORT  : Employees (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SET_ASSIGNMENTS, GL_LEDGERS, PER_USERS
-- PARAMS  : :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1264.sql (last saved 2026-11-25)
-- FAMILY  : F020 (variant)
-- TAGS    : employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         gl.name AS ledger_name
       , gl.ledger_id
FROM     gl_ledgers gl
WHERE    nvl(gl.complete_flag, 'Y') = 'Y'
AND      EXISTS
         (
                SELECT
                       1
                FROM   per_users pu
                JOIN   fun_user_role_data_asgnmnts furda
                ON     furda.user_guid = pu.user_guid
                JOIN   gl_access_set_assignments gasa
                ON     gasa.access_set_id = furda.access_set_id
                WHERE  gasa.ledger_id     = gl.ledger_id
                AND    upper(pu.username) = upper(:xdo_user_name)
                AND    pu.active_flag     = 'Y'
                AND    furda.active_flag  = 'Y'
                AND    sysdate            >= furda.start_date_active
                AND    (
                         furda.end_date_active IS NULL
                         OR sysdate <= furda.end_date_active )
                AND    (
                         gasa.start_date IS NULL
                         OR sysdate >= gasa.start_date )
                AND    (
                         gasa.end_date IS NULL
                         OR sysdate <= gasa.end_date ) )
ORDER BY gl.name
       , gl.ledger_id