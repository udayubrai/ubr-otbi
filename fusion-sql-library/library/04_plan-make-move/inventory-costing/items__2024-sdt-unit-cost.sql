-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_ORG_PARAMETERS, CST_STD_COST_DETAILS, EGP_SYSTEM_ITEMS_B_V, FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_USER_ROLE_DATA_ASGNMNTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/sdt unit cost.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T5697018.C393481493   as c2
      , T5697018.C532986276 as c3
      , T5697018.C191178644 as c4
    from
      (
        SELECT
          V196696337.INVENTORY_ITEM_ID     AS C393481493
          , V196696337.ITEM_NUMBER         AS C532986276
          , V354276926.UNIT_COST           AS C191178644
          , V354276926.STD_COST_DETAIL_ID  AS PKA_CstStandardCostDetailsPEO0
          , V196696337.ORGANIZATION_ID1596 AS PKA_OrganizationId0
        FROM
          (
            SELECT
              CstStandardCostPEO.INVENTORY_ITEM_ID
              , CstStandardCostPEO.STD_COST_ID
              , CstStandardCostDetailsPEO.STD_COST_DETAIL_ID
              , CstStandardCostDetailsPEO.UNIT_COST
              , CostOrgParametersPEO.VALIDATION_ORGANIZATION_ID
            FROM
              CST_STD_COSTS CstStandardCostPEO
              , CST_STD_COST_DETAILS CstStandardCostDetailsPEO
              , CST_COST_ORG_PARAMETERS CostOrgParametersPEO
            WHERE
              (
                CstStandardCostPEO.STD_COST_ID   = CstStandardCostDetailsPEO.STD_COST_ID(+)
              AND CstStandardCostPEO.COST_ORG_ID = CostOrgParametersPEO.COST_ORG_ID(     +))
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
                          cmf.function_id = 300000000027151
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000015922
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
                        gnt.instance_set_id = 300000000015923
                      AND CstStandardCostPEO.COST_ORG_ID IN
                        (
                          SELECT
                            CST_ORGANIZATION_ID
                          FROM
                            FUN_USER_ROLE_DATA_ASGNMNTS
                          WHERE
                            USER_GUID     = FND_GLOBAL.USER_GUID
                          AND ROLE_NAME   = GNT.ROLE_NAME
                          AND ACTIVE_FLAG <> 'N')))))) V354276926
          , (
            SELECT
              ItemBasePEO.INVENTORY_ITEM_ID
              , ItemBasePEO.ITEM_NUMBER
              , ItemBasePEO.ORGANIZATION_ID AS ORGANIZATION_ID1596
            FROM
              EGP_SYSTEM_ITEMS_B_V ItemBasePEO
            WHERE
              (
                (
                  ItemBasePEO.TEMPLATE_ITEM_FLAG = 'N' ) ) ) V196696337
        WHERE
          (
            V354276926.INVENTORY_ITEM_ID            = V196696337.INVENTORY_ITEM_ID(  +)
          AND V354276926.VALIDATION_ORGANIZATION_ID = V196696337.ORGANIZATION_ID1596(+))
        AND (
            (
              (
                V196696337.INVENTORY_ITEM_ID = 100000017937268.000000 ) ) )) T5697018)
  , SAWITH1 AS
  (
    select
      /*+ inline */
      sum(D1.c4) as c1
      , D1.c2    as c2
      , D1.c3    as c3
    from
      SAWITH0 D1
    group by
      D1.c2
      , D1.c3)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
  , D1.c4 as c4
from
  (
    select
      0       as c1
      , D1.c2 as c2
      , D1.c3 as c3
      , D1.c1 as c4
    from
      SAWITH1 D1
    order by
      c2
      , c3 ) D1
where
  rownum <= 75001