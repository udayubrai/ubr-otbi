-- ============================================================
-- REPORT  : Costing Assets (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : FND_SETID_SETS, FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SETS, GL_LEDGERS, HR_ALL_ORGANIZATION_UNITS, PER_LDAP_USERS, PER_ROLES_DN, PER_ROLES_DN_TL, PER_USERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 487.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : costing, assets
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
                (CASE
                WHEN
                  furda.mfg_organization_id IS NOT NULL
                  OR furda.inv_organization_id IS NOT NULL
                THEN
                  'Inventory Organization'
                WHEN
                  furda.org_id IS NOT NULL
                THEN
                  'Business Unit'
                WHEN
                  furda.cst_organization_id IS NOT NULL
                THEN
                  'Cost Organization'
                WHEN
                  furda.access_set_id IS NOT NULL
                THEN
                  'Data Access Set'
                WHEN
                  furda.set_id IS NOT NULL
                THEN
                  'Reference Data Set'
                WHEN
                  furda.control_budget_id IS NOT NULL
                THEN
                  'Control Budget'
                WHEN
                  furda.ledger_id IS NOT NULL
                THEN
                  'Ledger'
                WHEN
                  furda.book_id IS NOT NULL
                THEN
                  'Asset Book'
                ELSE
                  'Unassigned'
                END)                        security_context_type
FROM            fun_user_role_data_asgnmnts furda
              , per_ldap_users              plu
              , per_users                   pu
              , per_roles_dn_tl             prt
              , per_roles_dn                pr
              , hr_all_organization_units   haou
              -- , INV_ORG_PARAMETERS   haou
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