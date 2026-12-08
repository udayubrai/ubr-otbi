-- ============================================================
-- REPORT  : Query (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : PER_ROLES_DN_VL, PER_USER_ROLES, PER_USERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 537.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
                pu.USERNAME         AS user_login
              , pr.ROLE_NAME        AS assigned_role_name
              , pr.ROLE_COMMON_NAME AS assigned_role_code
FROM            PER_USERS           pu
              , PER_USER_ROLES      pur
              , PER_ROLES_DN_VL     pr
WHERE           1                         =1
AND             pu.USER_ID                = pur.USER_ID
AND             pur.ROLE_ID               = pr.ROLE_ID
AND             pr.ROLE_NAME              = 'Order Manager'
AND             pr.ROLE_COMMON_NAME       = 'ORA_DOO_ORDER_MANAGER_JOB'
AND             NVL(pu.ACTIVE_FLAG, 'Y')  = 'Y'
AND             NVL(pur.ACTIVE_FLAG, 'Y') = 'Y'
                order by USERname