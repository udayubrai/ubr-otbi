-- ============================================================
-- REPORT  : Projects (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_USER_ROLE_DATA_ASGNMNTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 46.sql (last saved 2026-11-13)
-- FAMILY  : F442 (variant)
-- TAGS    : projects
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
       select
         /*+ inline */
         T288906.C195472121 as c2
       from (
           SELECT
             V170614900.EXPENDITURE_ITEM_ID AS C195472121
           FROM (
               SELECT
                 /*+ qb_name(ExpenditureItemPVO) */
                 ExpenditureItemPEO.EXPENDITURE_ITEM_ID
               FROM PJC_EXP_ITEMS_ALL ExpenditureItemPEO
               WHERE (
                   EXISTS
                   (
                     SELECT
                       NULL
                     FROM fnd_grants gnt
                     WHERE exists
                       (
                         SELECT
                           /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                           null
                         FROM fnd_session_role_sets
                         WHERE session_role_set_key = fnd_global.session_role_set_key
                         and role_guid              = gnt.grantee_key
                         
                         UNION ALL
                         
                         SELECT
                           fnd_global.user_guid AS path
                         FROM dual
                         WHERE fnd_global.user_guid = gnt.grantee_key)
                     AND exists
                       (
                         select
                           /*+ no_unnest */
                           null
                         from fnd_compiled_menu_functions cmf
                         where cmf.function_id = 300000000025602
                         and cmf.menu_id       = gnt.menu_id)
                     AND gnt.object_id     = 300000000019337
                     AND gnt.grant_type    = 'ALLOW'
                     AND gnt.instance_type = 'SET'
                     AND gnt.start_date    <= SYSDATE
                     and (
                         gnt.end_date is null
                         or gnt.end_date >= sysdate)
                     AND (
                         (
                           gnt.CONTEXT_NAME is NULL)
                         or (
                           gnt.context_name is not null
                           and gnt.context_value like fnd_global.get_conn_ds_attribute(gnt.context_name)))
                     AND (
                         gnt.instance_set_id = 300000000019343
                         AND ExpenditureItemPEO.ORG_ID IN
                         (
                           SELECT
                             ORG_ID
                           FROM FUN_USER_ROLE_DATA_ASGNMNTS
                           WHERE USER_GUID = FND_GLOBAL.USER_GUID
                           AND ROLE_NAME   = GNT.ROLE_NAME
                           AND ACTIVE_FLAG !='N'))))) V170614900) T288906)
     , SAWITH1 AS
     (
       select
         /*+ inline */
         cast(D1.c2 as CHARACTER ( 30 ) ) as c1
       from SAWITH0                       D1)
select
  D1.c1   as c1
  , D1.c2 as c2
from (
    select distinct
      0          as c1
      , D1.c1    as c2
    from SAWITH1 D1
    order by c2 ) D1
where rownum <= 75001