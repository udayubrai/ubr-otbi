-- ============================================================
-- REPORT  : Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_ORDER_TOTALS, DOO_STATUSES_B, DOO_STATUSES_TL, FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_ALL_BUSINESS_UNITS_V, FUN_USER_ROLE_DATA_ASGNMNTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 91@2024-09-23_144630 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T6217874.C258455612   as c2
      , T6217874.C213224595 as c3
    from
      (
        SELECT
          V6225376.DISPLAY_NAME     AS C258455612
          , V494905976.ORDER_NUMBER AS C213224595
          , V494905976.HEADER_ID    AS C338886501
          , V6225376.LANGUAGE       AS PKA_StatusTranslationLanguage0
          , V6225376.STATUS_ID1     AS PKA_StatusTranslationStatusId0
        FROM
          (
            SELECT
              Header.HEADER_ID
              , Header.ORDER_NUMBER
              , Header.STATUS_CODE
            FROM
              DOO_HEADERS_ALL Header
              , FUN_ALL_BUSINESS_UNITS_V BU
            WHERE
              (
                Header.ORG_ID = BU.BU_ID)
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
                          cmf.function_id = 300000000028621
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000025129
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
                        gnt.instance_set_id = 300000000025131
                      AND BU.BU_ID IN
                        (
                          SELECT
                            ORG_ID
                          FROM
                            FUN_USER_ROLE_DATA_ASGNMNTS
                          WHERE
                            USER_GUID    = FND_GLOBAL.USER_GUID
                          AND ROLE_NAME  = GNT.ROLE_NAME
                          AND ACTIVE_FLAG!='N')))))) V494905976
          , (
            SELECT
              Status.STATUS_CODE
              , StatusTranslation.LANGUAGE
              , StatusTranslation.DISPLAY_NAME
              , Status.STATUS_ID
              , StatusTranslation.STATUS_ID AS STATUS_ID1
            FROM
              DOO_STATUSES_B Status
              , DOO_STATUSES_TL StatusTranslation
            WHERE
              (
                Status.STATUS_ID = StatusTranslation.STATUS_ID
              AND (
                  USERENV('LANG')) = StatusTranslation.LANGUAGE)
            AND (
                (
                  (
                    Status.ORCHESTRATION_APPLICATION_ID = 10008 ) ) )) V6225376
          , (
            SELECT
              OrderTotal.HEADER_ID
              , OrderTotal.ORDER_TOTAL_ID
            FROM
              DOO_ORDER_TOTALS OrderTotal
            WHERE
              (
                (
                  OrderTotal.TOTAL_CODE = 'QP_TOTAL_TAX' ) ) ) V122889906
        WHERE
          (
            V494905976.STATUS_CODE = V6225376.STATUS_CODE(+)
          AND V494905976.HEADER_ID = V122889906.HEADER_ID(+))
        AND (
            (
              (
                V494905976.ORDER_NUMBER = '10104' ) ) )) T6217874)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
from
  (
    select distinct
      0       as c1
      , D1.c2 as c2
      , D1.c3 as c3
    from
      SAWITH0 D1
    order by
      c2
      , c3 ) D1
where
  rownum <= 75001