-- ============================================================
-- REPORT  : Projects (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_USER_ROLE_DATA_ASGNMNTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 75.sql (last saved 2026-11-13)
-- FAMILY  : F442 (master)
-- TAGS    : projects
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
       select
         /*+ inline */
         T288906.C135374040   as c5
         , T288906.C281264931 as c6
         , T288906.C468611048 as c7
         , T288906.C175038915 as c8
       from (
           SELECT
             V170614900.PROJFUNC_RAW_COST        AS C135374040
             , V170614900.DENOM_RAW_COST         AS C281264931
             , V170614900.PROJFUNC_BURDENED_COST AS C468611048
             , V170614900.DENOM_BURDENED_COST    AS C175038915
             , V170614900.EXPENDITURE_ITEM_ID    AS PKA_ExpenditureItemId0
           FROM (
               SELECT
                 /*+ qb_name(ExpenditureItemPVO) */
                 ExpenditureItemPEO.DENOM_BURDENED_COST
                 , ExpenditureItemPEO.DENOM_RAW_COST
                 , ExpenditureItemPEO.EXPENDITURE_ITEM_ID
                 , ExpenditureItemPEO.PROJFUNC_BURDENED_COST
                 , ExpenditureItemPEO.PROJFUNC_RAW_COST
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
         sum(D1.c5)   as c1
         , sum(D1.c6) as c2
         , sum(D1.c7) as c3
         , sum(D1.c8) as c4
       from SAWITH0   D1)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
  , D1.c4 as c4
  , D1.c5 as c5
from (
    select distinct
      0                                 as c1
      , nvl(D1.c4 , 0) - nvl(D1.c2 , 0) as c2
      , nvl(D1.c3 , 0) - nvl(D1.c1 , 0) as c3
      , D1.c2                           as c4
      , D1.c1                           as c5
    from SAWITH1                        D1 ) D1
where rownum <= 75001