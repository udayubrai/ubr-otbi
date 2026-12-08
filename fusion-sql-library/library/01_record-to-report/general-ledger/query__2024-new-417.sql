-- ============================================================
-- REPORT  : Query (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_INTERCO_ORGANIZATIONS, FUN_LOOKUPS, FUN_USER_ROLE_DATA_ASGNMNTS, GL_DATE
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 417.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T289077.C349387869   as c1
      , T289077.C84549048  as c2
      , T289077.C67921981  as c3
      , T289077.C85689421  as c4
      , T289077.C182879696 as c5
    from
      (
        SELECT
          V59164774.BATCH_DATE       AS C349387869
          , V59164774.DESCRIPTION198 AS C84549048
          , V59164774.GL_DATE        AS C67921981
          , V59164774.BATCH_NUMBER   AS C85689421
          , V59164774.MEANING        AS C182879696
          , V59164774.BATCH_ID       AS PKA_BatchId0
          , V59164774.LOOKUP_TYPE1   AS PKA_BatchLookupLookupType0
          , V59164774.LOOKUP_CODE    AS PKA_BatchLookupLookupCode0
        FROM
          (
            SELECT
              TransactionBatch.BATCH_DATE
              , TransactionBatch.BATCH_ID
              , TransactionBatch.BATCH_NUMBER
              , TransactionBatch.DESCRIPTION AS DESCRIPTION198
              , TransactionBatch.GL_DATE
              , BatchLookup.LOOKUP_CODE
              , BatchLookup.LOOKUP_TYPE AS LOOKUP_TYPE1
              , BatchLookup.MEANING
            FROM
              FUN_TRX_BATCHES TransactionBatch
              , FUN_LOOKUPS BatchLookup
              , FUN_INTERCO_ORGANIZATIONS IntercoOrg
            WHERE
              (
                TransactionBatch.STATUS = BatchLookup.LOOKUP_CODE(+)
              AND (
                  'FUN_BATCH_STATUS')           = BatchLookup.LOOKUP_TYPE(+)
              AND TransactionBatch.INITIATOR_ID = IntercoOrg.INTERCO_ORG_ID)
            AND (
                (
                  EXISTS
                  (
                    SELECT
                      NULL
                    FROM
                      fnd_grants gnt
                    WHERE exists
                      (
                        SELECT
                          /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                          null
                        FROM
                          fnd_session_role_sets
                        WHERE
                          session_role_set_key = fnd_global.session_role_set_key
                        and role_guid          = gnt.grantee_key
                        
                        UNION ALL
                        
                        SELECT
                          fnd_global.user_guid AS path
                        FROM
                          dual
                        WHERE
                          fnd_global.user_guid = gnt.grantee_key)
                    AND exists
                      (
                        select
                          /*+ no_unnest */
                          null
                        from
                          fnd_compiled_menu_functions cmf
                        where
                          cmf.function_id = 300000000024935
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000020770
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
                        gnt.instance_set_id = 300000000020771
                      AND IntercoOrg.INTERCO_ORG_ID IN
                        (
                          SELECT
                            INTERCO_ORG_ID
                          FROM
                            FUN_USER_ROLE_DATA_ASGNMNTS
                          WHERE
                            USER_GUID    = FND_GLOBAL.USER_GUID
                          AND ROLE_NAME  = GNT.ROLE_NAME
                          AND ACTIVE_FLAG!='N')))))) V59164774) T289077)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
  , D1.c4 as c4
  , D1.c5 as c5
  , D1.c6 as c6
from
  (
    select distinct
      0       as c1
      , D1.c1 as c2
      , D1.c2 as c3
      , D1.c3 as c4
      , D1.c4 as c5
      , D1.c5 as c6
    from
      SAWITH0 D1
    order by
      c5
      , c6
      , c3
      , c2
      , c4 ) D1
where
  rownum <= 75001