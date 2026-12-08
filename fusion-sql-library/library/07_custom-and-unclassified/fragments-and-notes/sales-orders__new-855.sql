-- ============================================================
-- REPORT  : Sales Orders (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 855.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select distinct
      T3667280.C422951096 as c2
    , T3667280.C535128121 as c3
    from
      (
        SELECT
          V324617618.WORK_DEF_NAME            AS C422951096
        , V465050919.WORK_ORDER_NUMBER        AS C535128121
        , V340504322.REJECTED_QUANTITY        AS C351802686
        , V340504322.WORK_ORDER_ID            AS PKA_WorkOrderPEOWorkOrderId0
        , V324617618.WORK_DEFINITION_NAME_ID1 AS PKA_WorkDefinitionNamePEOWork0
        , V465050919.WORK_ORDER_ID            AS PKA_WorkOrderId0
        FROM
          (
            SELECT
              WorkOrderPEO.REJECTED_QUANTITY
            , WorkOrderPEO.WORK_DEFINITION_ID
            , WorkOrderPEO.WORK_DEFINITION_VERSION_ID
            , WorkOrderPEO.WORK_ORDER_ID
            FROM
              WIE_WORK_ORDERS_B   WorkOrderPEO
            , WIS_WORK_METHODS_VL WorkMethodPEO
            WHERE
              (
                WorkOrderPEO.WORK_METHOD_ID = WorkMethodPEO.WORK_METHOD_ID
              )
              AND
              (
                (
                  (
                    (
                      WorkMethodPEO.WORK_METHOD_CODE <> 'MAINTENANCE'
                    )
                  )
                )
                AND
                (
                  (
                    1=1
                  )
                )
              )
          )
          V340504322
        , (
            SELECT
              WorkDefinitionPEO.WORK_DEFINITION_ID
            , WorkDefinitionNamePEO.WORK_DEFINITION_NAME_ID AS WORK_DEFINITION_NAME_ID1
            , WorkDefinitionNamePEO.WORK_DEF_NAME
            , WorkDefinitionVersionPEO.WORK_DEFINITION_VERSION_ID AS WDV_WORK_DEFINITION_VERSION_ID
            FROM
              WIS_WORK_DEFINITIONS         WorkDefinitionPEO
            , WIS_WORK_DEFINITION_NAMES_VL WorkDefinitionNamePEO
            , WIS_WD_VERSIONS              WorkDefinitionVersionPEO
            WHERE
              WorkDefinitionPEO.WORK_DEFINITION_NAME_ID = WorkDefinitionNamePEO.WORK_DEFINITION_NAME_ID(+)
              AND WorkDefinitionPEO.WORK_DEFINITION_ID  = WorkDefinitionVersionPEO.WORK_DEFINITION_ID(+)
          )
          V324617618
        , (
            SELECT
              WorkOrderAnalyticsPEO.WORK_ORDER_ID
            , WorkOrderAnalyticsPEO.WORK_ORDER_NUMBER
            FROM
              WIE_WORK_ORDERS_B WorkOrderAnalyticsPEO
          )
          V465050919
        WHERE
          V340504322.WORK_DEFINITION_ID             = V324617618.WORK_DEFINITION_ID(+)
          AND V340504322.WORK_DEFINITION_VERSION_ID = V324617618.WDV_WORK_DEFINITION_VERSION_ID(+)
          AND V340504322.WORK_ORDER_ID              = V465050919.WORK_ORDER_ID(+)
      )
      T3667280
  )
select
  D1.c1 as c1
, D1.c2 as c2
, D1.c3 as c3
from
  (
    select
      0     as c1
    , D1.c2 as c2
    , D1.c3 as c3
    from
      SAWITH0 D1
    order by
      c3
    , c2
  )
  D1
where
  rownum <= 75001