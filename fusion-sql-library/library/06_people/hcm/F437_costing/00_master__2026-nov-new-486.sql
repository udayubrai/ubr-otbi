-- ============================================================
-- REPORT  : Costing (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : FA_BOOK_CONTROLS, FND_SETID_SETS, FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SETS, GL_LEDGERS, HR_ALL_ORGANIZATION_UNITS, PER_LDAP_USERS, PER_ROLES_DN, PER_ROLES_DN_TL, PER_USERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 486.sql (last saved 2026-11-25)
-- FAMILY  : F437 (master)
-- TAGS    : costing
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
                (
                  CASE
                  WHEN
                    furda.mfg_organization_id IS NOT NULL
                    OR furda.inv_organization_id IS NOT NULL
                    OR furda.org_id IS NOT NULL
                    OR furda.cst_organization_id IS NOT NULL
                  THEN
                    haou.name
                  WHEN
                    furda.access_set_id IS NOT NULL
                  THEN
                    gas.name
                  WHEN
                    furda.set_id IS NOT NULL
                  THEN
                    fss.set_name
                  WHEN
                    furda.control_budget_id IS NOT NULL
                  THEN
                    xcb.name
                  WHEN
                    furda.ledger_id IS NOT NULL
                  THEN
                    gl.name
                  WHEN
                    furda.book_id IS NOT NULL
                  THEN
                    (
                           SELECT
                                  fbc.book_type_name
                           FROM   fa_book_controls fbc
                           WHERE  fbc.book_control_id = furda.book_id)
                  ELSE
                    'Unassigned'
                  END)                      security_context_value
FROM            fun_user_role_data_asgnmnts furda
              , per_ldap_users              plu
              , per_users                   pu
              , per_roles_dn_tl             prt
              , per_roles_dn                pr
              , hr_all_organization_units   haou
              , gl_access_sets              gas
              , fnd_setid_sets              fss
              , xcc_control_budgets         xcb
              , gl_ledgers                  gl
WHERE           furda.user_guid           = plu.user_guid
AND             plu.username              = pu.username
AND             furda.role_name           = pr.role_common_name
AND             prt.role_id               = pr.role_id
AND             prt.language              = 'US'
AND             haou.organization_id ( +) = nvl(nvl(nvl(furda.mfg_organization_id, furda.inv_organization_id), furda.cst_organization_id), furda.org_id)
AND             gas.access_set_id (    +) = furda.access_set_id
AND             fss.set_id (           +) = furda.set_id
AND             xcb.control_budget_id (+) = furda.control_budget_id
AND             gl.ledger_id (         +) = furda.ledger_id