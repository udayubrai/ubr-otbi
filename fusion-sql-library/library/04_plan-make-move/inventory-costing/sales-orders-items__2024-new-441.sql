-- ============================================================
-- REPORT  : Sales Orders Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_B_V, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_TL
-- PARAMS  : :ORGANIZATION, :PLANNED_FROM_DATE, :PLANNED_TO_DATE, :PRODUCT, :WO_STATUS, :WORKORDER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 441.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/***************************************************************************
ReportName/DataModelName : Savola Producation Material Variance Report
Module : Order managment
Purpose: Savola Producation Material Variance Report
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              Description
** --   --------       -------           -------------------------------
** 1    13/11/23       Sudheer T           Initial Version 1.0
***************************************************************************/
WITH SAWITH0 AS
     (
       select
         /*+ inline */
         T2503075.C514647136   as c3
         , T2503075.C532986276 as c4
         , T2503075.C425992714 as c6
         , T2503075.C131240376 as c7
         , T2503075.C194661000 as c8
         , T2503075.C307307540 as c9
         , T2503075.C535128121 as c10
         , T2503075.C393481493 as c11
         , T2503075.C239324710 as c12
         , T2503075.C158951593 as c14
         , T2503075.C11520635  as c15
       from
         (
           SELECT
             V378971821.ORGANIZATION_CODE             AS C514647136
             , V196696337.ITEM_NUMBER                 AS C532986276
             , V50368455.WOOA_PLANNED_COMPLETION_DATE AS C425992714
             , V50368455.WOOA_PLANNED_START_DATE      AS C131240376
             , V387872620.WO_STATUS_NAME              AS C194661000
             , V465050919.ACTUAL_COMPLETION_DATE      AS C307307540
             , V465050919.WORK_ORDER_NUMBER           AS C535128121
             , V196696337.INVENTORY_ITEM_ID           AS C393481493
             , V196696337.PRIMARY_UOM_CODE            AS C239324710
             , V317794909.WOA_PLANNED_START_QUANTITY  AS C158951593
             , V317794909.OP_COMPLETED_QUANTITY       AS C11520635
             , V317794909.WO_OPERATION_ID             AS PKA_WoOperationId0
             , V317794909.WOA_WORK_ORDER_ID           AS PKA_WorkOrderAnalyticsPEOWork0
             , V196696337.ORGANIZATION_ID1596         AS PKA_OrganizationId0
             , V378971821.ORGANIZATION_ID             AS PKA_OrganizationId1
             , V465050919.WORK_ORDER_ID               AS PKA_WorkOrderId0
             , V50368455.WOOA_WO_OPERATION_ID         AS PKA_WoOperationId1
             , V387872620.WO_STATUS_ID1               AS PKA_WorkOrderStatusTranslatio0
             , V387872620.LANGUAGE                    AS PKA_WorkOrderStatusTranslatio1
           FROM
             (
               SELECT
                 WOOperationAnalyticsPEO.WO_OPERATION_ID
                 , WOOperationAnalyticsPEO.COMPLETED_QUANTITY   AS OP_COMPLETED_QUANTITY
                 , WOOperationAnalyticsPEO.WORK_ORDER_ID        AS OP_WORK_ORDER_ID
                 , WorkOrderAnalyticsPEO.INVENTORY_ITEM_ID      AS WOA_INVENTORY_ITEM_ID
                 , WorkOrderAnalyticsPEO.ORGANIZATION_ID        AS WOA_ORGANIZATION_ID
                 , WorkOrderAnalyticsPEO.PLANNED_START_QUANTITY AS WOA_PLANNED_START_QUANTITY
                 , WorkOrderAnalyticsPEO.WORK_ORDER_ID          AS WOA_WORK_ORDER_ID
                 , WorkOrderAnalyticsPEO.WORK_ORDER_STATUS_ID   AS WOA_WORK_ORDER_STATUS_ID
               FROM
                 WIE_WO_OPERATIONS_B   WOOperationAnalyticsPEO
                 , WIE_WORK_ORDERS_B   WorkOrderAnalyticsPEO
                 , WIS_WORK_METHODS_VL WorkMethodPEO
               WHERE
                 (
                   WOOperationAnalyticsPEO.WORK_ORDER_ID    = WorkOrderAnalyticsPEO.WORK_ORDER_ID
                   AND WorkOrderAnalyticsPEO.WORK_METHOD_ID = WorkMethodPEO.WORK_METHOD_ID)
               AND (
                   (
                     (
                       1=1))
                   AND (
                     (
                       (
                         WorkMethodPEO.WORK_METHOD_CODE <> 'MAINTENANCE' ) ) ) )) V317794909
             , (
               SELECT
                 ItemBasePEO.INVENTORY_ITEM_ID
                 , ItemBasePEO.ITEM_NUMBER
                 , ItemBasePEO.ORGANIZATION_ID AS ORGANIZATION_ID1596
                 , ItemBasePEO.PRIMARY_UOM_CODE
               FROM
                 EGP_SYSTEM_ITEMS_B_V ItemBasePEO
               WHERE
                 (
                   (
                     ItemBasePEO.TEMPLATE_ITEM_FLAG = 'N' ) ) ) V196696337
             , (
               SELECT
                 OrganizationParameterPEO.ORGANIZATION_CODE
                 , OrganizationParameterPEO.ORGANIZATION_ID
               FROM
                 INV_ORG_PARAMETERS OrganizationParameterPEO) V378971821
             , (
               SELECT
                 WorkOrderAnalyticsPEO.ACTUAL_COMPLETION_DATE
                 , WorkOrderAnalyticsPEO.WORK_ORDER_ID
                 , WorkOrderAnalyticsPEO.WORK_ORDER_NUMBER
               FROM
                 WIE_WORK_ORDERS_B WorkOrderAnalyticsPEO) V465050919
             , (
               SELECT
                 WOOperationAnalyticsPEO.PLANNED_COMPLETION_DATE AS WOOA_PLANNED_COMPLETION_DATE
                 , WOOperationAnalyticsPEO.PLANNED_START_DATE    AS WOOA_PLANNED_START_DATE
                 , WOOperationAnalyticsPEO.WO_OPERATION_ID       AS WOOA_WO_OPERATION_ID
               FROM
                 WIE_WO_OPERATIONS_B WOOperationAnalyticsPEO) V50368455
             , (
               SELECT
                 WorkOrderStatusPEO.WO_STATUS_ID
                 , WorkOrderStatusTranslationPEO.LANGUAGE
                 , WorkOrderStatusTranslationPEO.WO_STATUS_ID AS WO_STATUS_ID1
                 , WorkOrderStatusTranslationPEO.WO_STATUS_NAME
               FROM
                 WIE_WO_STATUSES_B    WorkOrderStatusPEO
                 , WIE_WO_STATUSES_TL WorkOrderStatusTranslationPEO
               WHERE
                 WorkOrderStatusPEO.WO_STATUS_ID = WorkOrderStatusTranslationPEO.WO_STATUS_ID(+)
               AND (
                   USERENV('LANG')) = WorkOrderStatusTranslationPEO.LANGUAGE(+)) V387872620
           WHERE
             (
               V317794909.WOA_INVENTORY_ITEM_ID        = V196696337.INVENTORY_ITEM_ID(  +)
               AND V317794909.WOA_ORGANIZATION_ID      = V196696337.ORGANIZATION_ID1596(+)
               AND V317794909.WOA_ORGANIZATION_ID      = V378971821.ORGANIZATION_ID(    +)
               AND V317794909.OP_WORK_ORDER_ID         = V465050919.WORK_ORDER_ID(      +)
               AND V317794909.WO_OPERATION_ID          = V50368455.WOOA_WO_OPERATION_ID(+)
               AND V317794909.WOA_WORK_ORDER_STATUS_ID = V387872620.WO_STATUS_ID(       +))
           AND (
               (
                 (
                   V387872620.WO_STATUS_NAME = 'Closed' ) )
               OR (
                 (
                   V387872620.WO_STATUS_NAME = 'Completed' ) ) )) T2503075)
     , SAWITH1 AS
     (
       select
         /*+ inline */
         sum(nvl(D1.c14 , 0))   as c1
         , sum(nvl(D1.c15 , 0)) as c2
         , D1.c3                as c3
         , D1.c4                as c4
         , D1.c6                as c6
         , D1.c7                as c7
         , D1.c8                as c8
         , D1.c9                as c9
         , D1.c10               as c10
         , D1.c11               as c11
         , D1.c12               as c12
       from
         SAWITH0 D1
       group by
         D1.c3
         , D1.c4
         , D1.c6
         , D1.c7
         , D1.c8
         , D1.c9
         , D1.c10
         , D1.c11
         , D1.c12)
     , SAWITH2 AS
     (
       select
         /*+ inline */
         T2503076.C325633541   as c1
         , T2503076.C382769506 as c2
       from
         (
           SELECT
             InvUomTLPEO.UNIT_OF_MEASURE      AS C325633541
             , V41592858.UOM_CODE             AS C382769506
             , InvUomTLPEO.LANGUAGE           AS C394248487
             , V41592858.UNIT_OF_MEASURE_ID   AS PKA_UnitOfMeasureId0
             , InvUomTLPEO.UNIT_OF_MEASURE_ID AS PKA_InvUomTLPEOUnitOfMeasureI0
           FROM
             INV_UNITS_OF_MEASURE_B    V41592858
             , INV_UNITS_OF_MEASURE_TL InvUomTLPEO
           WHERE
             V41592858.UNIT_OF_MEASURE_ID = InvUomTLPEO.UNIT_OF_MEASURE_ID
           AND (
               (
                 (
                   InvUomTLPEO.LANGUAGE = 'US' ) ) )) T2503076)
     , SAWITH3 AS
     (
       select
         /*+ inline */
         D1.c1    as c1
         , D1.c2  as c2
         , D1.c3  as c3
         , D1.c4  as c4
         , D2.c1  as c5
         , D1.c12 as c6
         , D1.c6  as c7
         , D1.c7  as c8
         , D1.c8  as c9
         , D1.c9  as c10
         , D1.c10 as c11
         , D1.c11 as c12
       from
         SAWITH1 D1
       left outer join
         SAWITH2 D2
       On
         D1.c12 = D2.c2)
     , SAWITH4 AS
     (
       select
         /*+ inline */
         D901.c1                  as c1
         , D901.c2                as c2
         , D901.c3                as c3
         , D901.c4                as c4
         , nvl(D901.c5 , D901.c6) as c5
         , D901.c7                as c6
         , D901.c8                as c7
         , D901.c9                as c8
         , D901.c10               as c9
         , D901.c11               as c10
         , D901.c12               as c11
         , D901.c6                as c12
       from
         SAWITH3 D901)
     , SAWITH5 AS
     (
       select
         /*+ inline */
         T2503077.C88561752    as c3
         , T2503077.C144823623 as c4
       from
         (
           SELECT
             V340504322.PLANNED_START_QUANTITY AS C88561752
             , V340504322.COMPLETED_QUANTITY   AS C144823623
             , V387872620.WO_STATUS_NAME       AS C194661000
             , V340504322.WORK_ORDER_ID        AS PKA_WorkOrderPEOWorkOrderId0
             , V387872620.WO_STATUS_ID1        AS PKA_WorkOrderStatusTranslatio0
             , V387872620.LANGUAGE             AS PKA_WorkOrderStatusTranslatio1
           FROM
             (
               SELECT
                 WorkOrderPEO.COMPLETED_QUANTITY
                 , WorkOrderPEO.PLANNED_START_QUANTITY
                 , WorkOrderPEO.WORK_ORDER_ID
                 , WorkOrderPEO.WORK_ORDER_STATUS_ID
               FROM
                 WIE_WORK_ORDERS_B     WorkOrderPEO
                 , WIS_WORK_METHODS_VL WorkMethodPEO
               WHERE
                 (
                   WorkOrderPEO.WORK_METHOD_ID = WorkMethodPEO.WORK_METHOD_ID)
               AND (
                   (
                     (
                       (
                         WorkMethodPEO.WORK_METHOD_CODE <> 'MAINTENANCE' ) ) )
                   AND (
                     (
                       1=1)) )) V340504322
             , (
               SELECT
                 WorkOrderStatusPEO.WO_STATUS_ID
                 , WorkOrderStatusTranslationPEO.LANGUAGE
                 , WorkOrderStatusTranslationPEO.WO_STATUS_ID AS WO_STATUS_ID1
                 , WorkOrderStatusTranslationPEO.WO_STATUS_NAME
               FROM
                 WIE_WO_STATUSES_B    WorkOrderStatusPEO
                 , WIE_WO_STATUSES_TL WorkOrderStatusTranslationPEO
               WHERE
                 WorkOrderStatusPEO.WO_STATUS_ID = WorkOrderStatusTranslationPEO.WO_STATUS_ID(+)
               AND (
                   USERENV('LANG')) = WorkOrderStatusTranslationPEO.LANGUAGE(+)) V387872620
           WHERE
             (
               V340504322.WORK_ORDER_STATUS_ID = V387872620.WO_STATUS_ID(+))
           AND (
               (
                 (
                   V387872620.WO_STATUS_NAME = 'Closed' ) )
               OR (
                 (
                   V387872620.WO_STATUS_NAME = 'Completed' ) ) )) T2503077)
     , SAWITH6 AS
     (
       select
         /*+ inline */
         sum(nvl(D1.c3 , 0))   as c1
         , sum(nvl(D1.c4 , 0)) as c2
       from
         SAWITH5 D1)
     , SAWITH7 AS
     (
       select
         D1.c1    as c1
         , D1.c2  as c2
         , D1.c3  as c3
         , D1.c4  as c4
         , D1.c5  as c5
         , D1.c6  as c6
         , D1.c7  as c7
         , D1.c8  as c8
         , D1.c9  as c9
         , D1.c10 as c10
         , D1.c11 as c11
         , D1.c12 as c12
         , D1.c13 as c13
         , D1.c14 as c14
         , D1.c15 as c15
         , D1.c16 as c16
       from
         (
           select
             0                                             as c1
             , D1.c3                                       as c2
             , D1.c4                                       as c3
             , D1.c5                                       as c4
             , D1.c6                                       as c5
             , D1.c7                                       as c6
             , D1.c8                                       as c7
             , D1.c9                                       as c8
             , D1.c10                                      as c9
             , D1.c11                                      as c10
             , D1.c12                                      as c11
             , D1.c2                                       as c12
             , D1.c1                                       as c13
             , D1.c1                               - D1.c2 as c14
             , ( (D1.c1 - D1.c2) / nvl( D1.c1, 1)) * 100   as c15
             , ( (D2.c1 - D2.c2) / nvl( D2.c1, 1)) * 100   as c16
             , ROW_NUMBER() OVER
                                 (
                                   PARTITION BY D1.c3
                                     , D1.c4
                                     , D1.c5
                                     , D1.c6
                                     , D1.c7
                                     , D1.c8
                                     , D1.c9
                                     , D1.c10
                                     , D1.c11
                                     , D1.c12
                                   ORDER BY D1.c3 ASC
                                     , D1.c4 ASC
                                     , D1.c5 ASC
                                     , D1.c6 ASC
                                     , D1.c7 ASC
                                     , D1.c8 ASC
                                     , D1.c9 ASC
                                     , D1.c10 ASC
                                     , D1.c11 ASC
                                     , D1.c12 ASC
                                 )
             as c20
           from
             SAWITH4   D1
             , SAWITH6 D2 ) D1
       where
         (
           D1.c20 = 1 ) )
     , SAWITH8 AS
     (
       select
         /*+ inline */
         D1.c1    as c1
         , D1.c2  as c2
         , D1.c3  as c3
         , D1.c4  as c4
         , D1.c5  as c5
         , D1.c6  as c6
         , D1.c7  as c7
         , D1.c8  as c8
         , D1.c9  as c9
         , D1.c10 as c10
         , D1.c11 as c11
         , D1.c12 as c12
         , D1.c13 as c13
         , D1.c14 as c14
         , D1.c15 as c15
         , D1.c16 as c16
         , ROW_NUMBER() OVER
                             (
                               PARTITION BY D1.c10
                                 , D1.c8
                                 , D1.c9
                                 , D1.c7
                                 , D1.c4
                                 , D1.c3
                                 , D1.c2
                                 , D1.c5
                                 , D1.c6
                                 , D1.c11
                               ORDER BY D1.c10 DESC
                                 , D1.c8 DESC
                                 , D1.c9 DESC
                                 , D1.c7 DESC
                                 , D1.c4 DESC
                                 , D1.c3 DESC
                                 , D1.c2 DESC
                                 , D1.c5 DESC
                                 , D1.c6 DESC
                                 , D1.c11 DESC
                             )
         as c20
       from
         SAWITH7 D1)
     , SAWITH9 AS
     (
       select
         /*+ inline */
         D1.c1    as c1
         , D1.c2  as c2
         , D1.c3  as c3
         , D1.c4  as c4
         , D1.c5  as c5
         , D1.c6  as c6
         , D1.c7  as c7
         , D1.c8  as c8
         , D1.c9  as c9
         , D1.c10 as c10
         , D1.c11 as c11
         , D1.c12 as c12
         , D1.c13 as c13
         , D1.c14 as c14
         , D1.c15 as c15
         , D1.c16 as c16
         , sum(
           case
             D1.c20
           when
             1
           then
             D1.c12
           else
             NULL
           end ) over () as c18
         , sum(
           case
             D1.c20
           when
             1
           then
             D1.c13
           else
             NULL
           end ) over () as c19
       from
         SAWITH8 D1)
select DISTINCT
  --D1.c1 as C1,
  D1.c2                                 as ORG
  , D1.c9                               as Work_ORDER
  , D1.c7                               as Status
  , D1.c3                               as Product_NUM
  , D1.c4                               as Product_UOM
  , D1.c13                              as Planned_Quantity_Product
  , to_char(D1.c6,'DD-MON-YY HH:MM:SS') as PLANNED_START_DATE
  , to_char(D1.c5,'DD-MON-YY HH:MM:SS') as PLANNED_COMPLETION_DATE
  , D1.c12                              as ACTUAL_Quantity_Product
  , to_Char(D1.c8,'DD-MON-YY HH:MM:SS') as ACTUAL_COMPLETION_DATE
  ,
  -- /*
  -- D1.c10 as c10,
  -- D1.c11 as c11,*/
  round(D1.c14,5)   as Product_Varience
  , round(D1.c15,5) as Prodcut_P_Varienc--,
  -- D1.c16 as c16,
  -- D1.c17 as c17,
  -- D1.c18 as c18,
  -- D1.c19 as c19
from
  (
    select distinct
      --D1.c1 as c1,
      D1.c2   as c2
      , D1.c3 as c3
      , D1.c4 as c4
      , D1.c5 as c5
      , D1.c6 as c6
      , D1.c7 as c7
      , D1.c8 as c8
      , D1.c9 as c9
      ,
      --  D1.c10 as c10,
      --  D1.c11 as c11,
      D1.c12   as c12
      , D1.c13 as c13
      , D1.c14 as c14
      , D1.c15 as c15--,
      -- D1.c16 as c16,
      --  D1.c19 - D1.c18 as c17,
      --  D1.c18 as c18,
      --  D1.c19 as c19
    from
      SAWITH9 D1
    order by
      c6
      , c9
      , c2
      , c7
      , c3
      , c4
      , c5
      , c8 ) D1
where
  1=1
AND (
    D1.c9 IN (:WorkOrder)
    OR Coalesce(:WorkOrder, NULL) IS NULL )
AND (
    D1.c2 IN (
              (
                select
                  DECODE(:Organization
                         , 'IFI','5F1'
                         , :Organization)
                from
                  dual ))
    OR Coalesce(:Organization, NULL) IS NULL )
AND (
    D1.c3 IN (:Product)
    OR Coalesce(:Product, NULL) IS NULL )
AND (
    D1.c7 IN (:WO_Status)
    OR Coalesce(:WO_Status, NULL) IS NULL )
  -- AND (to_char(D1.c6 ,'MM-DD-YYYY') BETWEEN   ( To_char(:Planned_From_Date,'MM-DD-YYYY')
  -- OR Coalesce(To_char(:Planned_From_Date,'MM-DD-YYYY'), NULL) IS NULL )
  -- AND
  -- ( TO_Char(:Planned_TO_Date,'MM-DD-YYYY')
  -- OR Coalesce(To_char(:Planned_TO_Date,'MM-DD-YYYY'), NULL) IS NULL )
  -- )
  -- AND to_char(D1.c6 ,'MM-DD-YYYY') BETWEEN NVL(To_char(:Planned_From_Date,'MM-DD-YYYY'),to_char(D1.c6 ,'MM-DD-YYYY'))
  -- AND NVL( TO_Char(:Planned_TO_Date,'MM-DD-YYYY'),to_char(D1.c6 ,'MM-DD-YYYY'))
AND (
    (
      TRUNC(D1.c6) ) BETWEEN NVL(:Planned_From_Date, TRUNC(D1.c6)) AND NVL(:Planned_TO_Date, TRUNC(D1.c6)) )