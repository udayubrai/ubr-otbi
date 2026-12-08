-- ============================================================
-- REPORT  : Costing Assets (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : FA_BOOK_CONTROLS, FND_SETID_SETS, FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SETS, GL_LEDGERS, HR_ALL_ORGANIZATION_UNITS, PER_LDAP_USERS, PER_ROLES_DN, PER_ROLES_DN_TL, PER_USERS
-- PARAMS  : :P_CONTEXT_TYPE, :P_CONTEXT_VALUE, :P_ROLE_NAME, :P_USERNAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 485.sql (last saved 2026-11-25)
-- FAMILY  : F437 (variant)
-- TAGS    : costing, assets
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
Report Name: User Data Access Extract
--*----------------------------------------------------------------------------------------------*
--*$*$ M O D I F I C A T I O N   L O G
--*----------------------------------------------------------------------------------------------*
--* Date            Programmer    Description
--* ----------     ------------  ----------------------------------------------------------------*
--* 12 Feb 2026  Uday Bhasker  Creation of the report as per the initial discussion
--*----------------------------------------------------------------------------------------------*
*/
SELECT
         *
FROM     (
                         SELECT distinct
                                         -- plu.last_name
                                         -- ||', '
                                         -- ||plu.first_name
                                         pu.username
                                       , pr.role_common_name
                                       , prt.role_name prt_role_name
                                       , (
                                           CASE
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
                                           END) security_context_type
                                       , (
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
                                           END) security_context_value
                                       , furda.ledger_id
                                       , furda.book_id
                                       , furda.set_id
                                       , furda.access_set_id
                                       , furda.interco_org_id
                                       , furda.control_budget_id
                                       , furda.inv_organization_id
                                       , plu.user_guid
                                       , furda.role_name xx_role_name
                                         -- , furda.active_flag
                                         -- , furda.start_date_active
                                         -- , furda.end_date_active
                                         -- , furda.created_by
                                         -- , furda.creation_date
                                         /*  , (
                                         CASE
                                         WHEN
                                         furda.active_flag = 'Y'
                                         THEN
                                         NULL
                                         ELSE
                                         furda.last_updated_by
                                         END) last_updated_by
                                         , (
                                         CASE
                                         WHEN
                                         furda.active_flag = 'Y'
                                         THEN
                                         NULL
                                         ELSE
                                         furda.last_update_date
                                         END)                      last_update_date */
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
                         WHERE           1                         =1
                         AND             furda.user_guid           = plu.user_guid
                         AND             plu.username              = pu.username
                         AND             furda.role_name           = pr.role_common_name
                         AND             prt.role_id               = pr.role_id
                         AND             furda.active_flag         ='Y'
                         AND             prt.language              = 'US'
                         AND             haou.organization_id ( +) = nvl(nvl(nvl(furda.mfg_organization_id, furda.inv_organization_id), furda.cst_organization_id), furda.org_id)
                         AND             gas.access_set_id (    +) = furda.access_set_id
                         AND             fss.set_id (           +) = furda.set_id
                         AND             xcb.control_budget_id (+) = furda.control_budget_id
                         AND             gl.ledger_id (         +) = furda.ledger_id
                         AND             (
                                           pu.username IN (:P_username)
                                           OR coalesce(:P_username, NULL) IS NULL )
                         AND             (
                                           prt.role_name IN (:P_Role_Name)
                                           OR coalesce(:P_Role_Name, NULL) IS NULL ) )a
WHERE    1=1
AND      (
           a.security_context_type IN (:P_Context_Type)
           OR coalesce(:P_Context_Type, NULL) IS NULL )
AND      (
           a.security_context_value IN (:P_CONTEXT_VALUE)
           OR coalesce(:P_CONTEXT_VALUE, NULL) IS NULL )
order by username
       , SECURITY_CONTEXT_TYPE
       , SECURITY_CONTEXT_VALUE