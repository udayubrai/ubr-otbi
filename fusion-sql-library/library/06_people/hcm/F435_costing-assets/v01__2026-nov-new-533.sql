-- ============================================================
-- REPORT  : Costing Assets (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : FA_BOOK_CONTROLS, FND_SETID_SETS, FUN_INTERCO_ORGANIZATIONS, FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SETS, GL_LEDGERS, HR_ALL_ORGANIZATION_UNITS, INV_ORG_PARAMETERS, PER_LDAP_USERS, PER_ROLES_DN, PER_ROLES_DN_TL, PER_USERS, XLE_ENTITY_PROFILES
-- PARAMS  : :P_CONTEXT_TYPE, :P_CONTEXT_VALUE, :P_ROLE_NAME, :P_USERNAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 533.sql (last saved 2026-11-25)
-- FAMILY  : F435 (variant)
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
                                             furda.inv_organization_id IS NOT NULL
                                           THEN
                                             'Inventory organization'
                                           WHEN
                                             furda.mfg_organization_id IS NOT NULL
                                           THEN
                                             'Manufacturing plant'
                                           WHEN
                                             furda.org_id IS NOT NULL
                                           THEN
                                             'Business unit'
                                           WHEN
                                             furda.cst_organization_id IS NOT NULL
                                           THEN
                                             'Cost organization'
                                           WHEN
                                             furda.access_set_id IS NOT NULL
                                           THEN
                                             'Data access set'
                                           WHEN
                                             furda.set_id IS NOT NULL
                                           THEN
                                             'Reference data set'
                                           WHEN
                                             furda.control_budget_id IS NOT NULL
                                           THEN
                                             'Control budget'
                                           WHEN
                                             furda.ledger_id IS NOT NULL
                                           THEN
                                             'Ledger'
                                           WHEN
                                             furda.book_id IS NOT NULL
                                           THEN
                                             'Asset book'
                                           WHEN
                                             furda.DATASEC_CONTEXT_VALUE1 IS NOT NULL
                                           THEN
                                             'Legal entity'
                                           WHEN
                                             furda.INTERCO_ORG_ID is not null
                                           then
                                             'Intercompany organization'
                                           ELSE
                                             'Unassigned'
                                           END) security_context_type
                                       , (
                                           CASE
                                           WHEN
                                             -- furda.mfg_organization_id IS NOT NULL
                                             -- OR furda.inv_organization_id IS NOT NULL
                                             --OR
                                             furda.org_id IS NOT NULL
                                             OR furda.cst_organization_id IS NOT NULL
                                           THEN
                                             haou.name
                                           WHEN
                                             furda.inv_organization_id IS NOT NULL
                                           THEN
                                             iop.ORGANIZATION_CODE
                                           WHEN
                                             furda.mfg_organization_id IS NOT NULL
                                           THEN
                                             iop1.ORGANIZATION_CODE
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
                                             furda.DATASEC_CONTEXT_VALUE1 IS NOT NULL
                                           THEN
                                             xep.NAME
                                           WHEN
                                             furda.INTERCO_ORG_ID is not null
                                           THEN
                                             org1.INTERCO_ORG_NAME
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
                                       , furda.created_by
                                       , (
                                           CASE
                                           WHEN
                                             furda.active_flag = 'Y'
                                           THEN
                                             NULL
                                           ELSE
                                             furda.last_updated_by
                                           END) last_updated_by
                                       , furda.creation_date
                                       , (
                                           CASE
                                           WHEN
                                             furda.active_flag = 'Y'
                                           THEN
                                             NULL
                                           ELSE
                                             furda.last_update_date
                                           END) last_update_date
                                         /*
                                         										 --
                                         										 -- , furda.active_flag
                                         -- , furda.start_date_active
                                         -- , furda.end_date_active
                                         										 */
                                       , furda.mfg_organization_id mfg_organization_id
                         FROM            fun_user_role_data_asgnmnts furda
                                       , per_ldap_users plu
                                       , per_users pu
                                       , per_roles_dn_tl prt
                                       , per_roles_dn pr
                                       , hr_all_organization_units haou
                                       , gl_access_sets gas
                                       , fnd_setid_sets fss
                                       , xcc_control_budgets xcb
                                       , gl_ledgers gl
                                       , xle_entity_profiles xep
                                       , fun_interco_organizations org1
                                       , INV_ORG_PARAMETERS IOP
                                       , INV_ORG_PARAMETERS IOP1
                         WHERE           1 =1
                         AND             furda.user_guid = plu.user_guid
                         AND             plu.username = pu.username
                         AND             furda.role_name = pr.role_common_name
                         AND             prt.role_id = pr.role_id
                         AND             furda.active_flag ='Y'
                         AND             prt.language = 'US'
                         AND             haou.organization_id ( +) = nvl(nvl(nvl(furda.mfg_organization_id, furda.inv_organization_id), furda.cst_organization_id), furda.org_id)
                         AND             furda.access_set_id = gas.access_set_id ( +)
                         AND             furda.set_id = fss.set_id ( +)
                         AND             furda.control_budget_id = xcb.control_budget_id (+)
                         AND             furda.ledger_id = gl.ledger_id ( +)
                         AND             furda.DATASEC_CONTEXT_VALUE1 = xep.legal_entity_id(+)
                         AND             furda.INTERCO_ORG_ID = org1.interco_org_id(+)
                         AND             furda.inv_organization_id = iop.organization_id(+)
                         AND             furda.mfg_organization_id = iop1.organization_id(+)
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
       , prt_role_name
       , SECURITY_CONTEXT_TYPE
       , SECURITY_CONTEXT_VALUE