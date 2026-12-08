-- ============================================================
-- REPORT  : Sales Orders (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 899.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select distinct
      T2503075.C145060683 as c2
    , T2503075.C194661000 as c3
    , T2503075.C307307540 as c4
    , T2503075.C276269331 as c5
    , T2503075.C535128121 as c6
    from
      (
        SELECT
          V50368455.WOOT_OPERATION_NAME     AS C145060683
        , V387872620.WO_STATUS_NAME         AS C194661000
        , V465050919.ACTUAL_COMPLETION_DATE AS C307307540
        , V465050919.ACTUAL_START_DATE      AS C276269331
        , V465050919.WORK_ORDER_NUMBER      AS C535128121
        , V317794909.OP_REJECTED_QUANTITY   AS C489589622
        , V317794909.WO_OPERATION_ID        AS PKA_WoOperationId0
        , V465050919.WORK_ORDER_ID          AS PKA_WorkOrderId0
        , V50368455.WOOT_WO_OPERATION_ID    AS PKA_WOOperationTranslationPEO0
        , V50368455.WOOT_LANGUAGE           AS PKA_WOOperationTranslationPEO1
        , V387872620.WO_STATUS_ID1          AS PKA_WorkOrderStatusTranslatio0
        , V387872620.LANGUAGE               AS PKA_WorkOrderStatusTranslatio1
        FROM
          (
            SELECT
              WOOperationAnalyticsPEO.WO_OPERATION_ID
            , WOOperationAnalyticsPEO.REJECTED_QUANTITY  AS OP_REJECTED_QUANTITY
            , WOOperationAnalyticsPEO.WORK_ORDER_ID      AS OP_WORK_ORDER_ID
            , WorkOrderAnalyticsPEO.WORK_ORDER_STATUS_ID AS WOA_WORK_ORDER_STATUS_ID
            FROM
              WIE_WO_OPERATIONS_B WOOperationAnalyticsPEO
            , WIE_WORK_ORDERS_B   WorkOrderAnalyticsPEO
            , WIS_WORK_METHODS_VL WorkMethodPEO
            WHERE
              (
                WOOperationAnalyticsPEO.WORK_ORDER_ID    = WorkOrderAnalyticsPEO.WORK_ORDER_ID
                AND WorkOrderAnalyticsPEO.WORK_METHOD_ID = WorkMethodPEO.WORK_METHOD_ID
              )
              AND
              (
                (
                  (
                    1=1
                  )
                )
                AND
                (
                  (
                    (
                      WorkMethodPEO.WORK_METHOD_CODE <> 'MAINTENANCE'
                    )
                  )
                )
              )
          )
          V317794909
        , (
            SELECT
              WorkOrderAnalyticsPEO.ACTUAL_COMPLETION_DATE
            , WorkOrderAnalyticsPEO.ACTUAL_START_DATE
            , WorkOrderAnalyticsPEO.WORK_ORDER_ID
            , WorkOrderAnalyticsPEO.WORK_ORDER_NUMBER
            FROM
              WIE_WORK_ORDERS_B WorkOrderAnalyticsPEO
          )
          V465050919
        , (
            SELECT
              WOOperationAnalyticsPEO.WO_OPERATION_ID   AS WOOA_WO_OPERATION_ID
            , WOOperationTranslationPEO.LANGUAGE        AS WOOT_LANGUAGE
            , WOOperationTranslationPEO.OPERATION_NAME  AS WOOT_OPERATION_NAME
            , WOOperationTranslationPEO.WO_OPERATION_ID AS WOOT_WO_OPERATION_ID
            FROM
              WIE_WO_OPERATIONS_B  WOOperationAnalyticsPEO
            , WIE_WO_OPERATIONS_TL WOOperationTranslationPEO
            WHERE
              WOOperationAnalyticsPEO.WO_OPERATION_ID = WOOperationTranslationPEO.WO_OPERATION_ID(+)
              AND
              (
                USERENV('LANG')
              )
              = WOOperationTranslationPEO.LANGUAGE(+)
          )
          V50368455
        , (
            SELECT
              WorkOrderStatusPEO.WO_STATUS_ID
            , WorkOrderStatusTranslationPEO.LANGUAGE
            , WorkOrderStatusTranslationPEO.WO_STATUS_ID AS WO_STATUS_ID1
            , WorkOrderStatusTranslationPEO.WO_STATUS_NAME
            FROM
              WIE_WO_STATUSES_B  WorkOrderStatusPEO
            , WIE_WO_STATUSES_TL WorkOrderStatusTranslationPEO
            WHERE
              WorkOrderStatusPEO.WO_STATUS_ID = WorkOrderStatusTranslationPEO.WO_STATUS_ID(+)
              AND
              (
                USERENV('LANG')
              )
              = WorkOrderStatusTranslationPEO.LANGUAGE(+)
          )
          V387872620
        WHERE
          V317794909.OP_WORK_ORDER_ID             = V465050919.WORK_ORDER_ID(+)
          AND V317794909.WO_OPERATION_ID          = V50368455.WOOA_WO_OPERATION_ID(+)
          AND V317794909.WOA_WORK_ORDER_STATUS_ID = V387872620.WO_STATUS_ID(+)
      )
      T2503075
  )
select
  D1.c1 as c1
, D1.c2 as c2
, D1.c3 as c3
, D1.c4 as c4
, D1.c5 as c5
, D1.c6 as c6
from
  (
    select
      0     as c1
    , D1.c2 as c2
    , D1.c3 as c3
    , D1.c4 as c4
    , D1.c5 as c5
    , D1.c6 as c6
    from
      SAWITH0 D1
    order by
      c6
    , c5
    , c4
    , c3
    , c2
  )
  D1
where
  rownum <= 75001