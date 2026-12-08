-- ============================================================
-- REPORT  : Journals (tax)
-- MODULE  : 01_record-to-report / tax
-- TABLES  : FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_ALL_BUSINESS_UNITS_V, FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SET_LEDGERS, JE_HEADER_ID, XLE_ENTITY_PROFILES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 910.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : journals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T5520256.C433081680 as c1
    from
      (
        SELECT
          V209450752.LE_NAME1           AS C433081680
          , V209450752.LEGAL_ENTITY_ID1 AS PKA_JrnlHdrLegalEntityId0
        FROM
          (
            SELECT
              /*+ qb_name(JournalHeaderPVO) */
              XleEntityProfiles.NAME              AS LE_NAME1
              , XleEntityProfiles.LEGAL_ENTITY_ID AS LEGAL_ENTITY_ID1
              , JrnlHdr.JE_HEADER_ID
            FROM
              GL_JE_HEADERS JrnlHdr
              , XLE_ENTITY_PROFILES XleEntityProfiles
            WHERE
              (
                JrnlHdr.LEGAL_ENTITY_ID = XleEntityProfiles.LEGAL_ENTITY_ID(+))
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
                          cmf.function_id = 300000000026989
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000018694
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
                        gnt.instance_set_id = 300000000018695
                      AND LEDGER_ID IN
                        (
                          SELECT
                            GAL.LEDGER_ID
                          FROM
                            GL_ACCESS_SET_LEDGERS GAL
                            , FUN_USER_ROLE_DATA_ASGNMNTS URDA
                          WHERE
                            URDA.USER_GUID       = FND_GLOBAL.USER_GUID
                          AND URDA.ROLE_NAME     = GNT.ROLE_NAME
                          AND URDA.ACCESS_SET_ID = GAL.ACCESS_SET_ID
                          AND URDA.ACTIVE_FLAG!  ='N')))
                OR EXISTS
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
                          cmf.function_id = 300000000026989
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000018694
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
                        gnt.instance_set_id = 300000000018697
                      AND LEDGER_ID IN
                        (
                          SELECT
                            LEDGER_ID
                          FROM
                            FUN_USER_ROLE_DATA_ASGNMNTS
                          WHERE
                            USER_GUID     = FND_GLOBAL.USER_GUID
                          AND ROLE_NAME   = GNT.ROLE_NAME
                          AND ACTIVE_FLAG <> 'N')))
                OR EXISTS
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
                          cmf.function_id = 300000000026989
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000018694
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
                        gnt.instance_set_id = 300000000018696
                      AND TO_CHAR(LEDGER_ID) IN
                        (
                          SELECT
                            PRIMARY_LEDGER_ID
                          FROM
                            FUN_ALL_BUSINESS_UNITS_V BU
                            , FUN_USER_ROLE_DATA_ASGNMNTS URDA
                          WHERE
                            BU.BU_ID     = URDA.ORG_ID
                          AND USER_GUID  = FND_GLOBAL.USER_GUID
                          AND ROLE_NAME  = GNT.ROLE_NAME
                          AND ACTIVE_FLAG!='N')))))) V209450752) T5520256)
select
  D1.c1   as c1
  , D1.c2 as c2
from
  (
    select distinct
      0       as c1
      , D1.c1 as c2
    from
      SAWITH0 D1
    order by
      c2 ) D1
where
  rownum <= 75001