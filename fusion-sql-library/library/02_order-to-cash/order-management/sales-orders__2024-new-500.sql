-- ============================================================
-- REPORT  : Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_ORDER_TOTALS, FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_ALL_BUSINESS_UNITS_V, FUN_USER_ROLE_DATA_ASGNMNTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 500.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T5393393.C213224595   as c1
      , T5393393.C282569186 as c2
      , T5393393.C449745857 as c3
      , T5393393.C351517246 as c4
    from
      (
        SELECT
          V494905976.ORDER_NUMBER     AS C213224595
          , V471506274.TOTAL_AMOUNT   AS C282569186
          , V140341607.TOTAL_AMOUNT   AS C449745857
          , V497059567.TOTAL_AMOUNT   AS C351517246
          , V494905976.HEADER_ID      AS PKA_HeaderId0
          , V497059567.ORDER_TOTAL_ID AS PKA_OrderTotalId0
          , V140341607.ORDER_TOTAL_ID AS PKA_OrderTotalId1
          , V471506274.ORDER_TOTAL_ID AS PKA_OrderTotalId2
        FROM
          (
            SELECT
              Header.HEADER_ID
              , Header.ORDER_NUMBER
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
                          cmf.function_id = 300000000031111
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000019537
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
                        gnt.instance_set_id = 300000000019539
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
              OrderTotal.HEADER_ID
              , OrderTotal.ORDER_TOTAL_ID
              , OrderTotal.TOTAL_AMOUNT
            FROM
              DOO_ORDER_TOTALS OrderTotal
            WHERE
              (
                (
                  OrderTotal.TOTAL_CODE = 'QP_TOTAL_NET_PRICE' ) ) ) V497059567
          , (
            SELECT
              OrderTotal.HEADER_ID
              , OrderTotal.ORDER_TOTAL_ID
              , OrderTotal.TOTAL_AMOUNT
            FROM
              DOO_ORDER_TOTALS OrderTotal
            WHERE
              (
                (
                  OrderTotal.TOTAL_CODE = 'QP_TOTAL_LIST_PRICE' ) ) ) V140341607
          , (
            SELECT
              OrderTotal.HEADER_ID
              , OrderTotal.ORDER_TOTAL_ID
              , OrderTotal.TOTAL_AMOUNT
            FROM
              DOO_ORDER_TOTALS OrderTotal
            WHERE
              (
                (
                  UPPER(OrderTotal.TOTAL_CODE) = UPPER('QP_TOTAL_DISCOUNT') ) ) ) V471506274
        WHERE
          V494905976.HEADER_ID   = V497059567.HEADER_ID(+)
        AND V494905976.HEADER_ID = V140341607.HEADER_ID(+)
        AND V494905976.HEADER_ID = V471506274.HEADER_ID(+)) T5393393)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
  , D1.c4 as c4
  , D1.c5 as c5
from
  (
    select distinct
      0       as c1
      , D1.c1 as c2
      , D1.c2 as c3
      , D1.c3 as c4
      , D1.c4 as c5
    from
      SAWITH0 D1
    order by
      c4
      , c5
      , c3
      , c2 ) D1
where
  rownum <= 75001