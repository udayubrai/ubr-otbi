-- ============================================================
-- REPORT  : Sales Orders (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 504.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   /*+ inline */
                   T2366834.C353528331 as c1
                 , T2366834.C496223548 as c2
            from   (
                          SELECT
                                 V123184447.WORK_ORDER_DESCRIPTION AS C353528331
                               , V123184447.WORK_ORDER_NUMBER      AS C496223548
                               , V123184447.WORK_ORDER_ID          AS PKA_WorkOrderPEOWorkOrderId0
                               , V123184447.WORK_ORDER_ID1         AS PKA_WorkOrderTranslationPEOWo0
                               , V123184447.WO_LANGUAGE            AS PKA_WorkOrderTranslationPEOLa0
                          FROM   (
                                        SELECT
                                               WorkOrderPEO.WORK_ORDER_ID
                                             , WorkOrderPEO.WORK_ORDER_NUMBER
                                             , WorkOrderTranslationPEO.LANGUAGE AS WO_LANGUAGE
                                             , WorkOrderTranslationPEO.WORK_ORDER_DESCRIPTION
                                             , WorkOrderTranslationPEO.WORK_ORDER_ID AS WORK_ORDER_ID1
                                        FROM   WIE_WORK_ORDERS_B                     WorkOrderPEO
                                             , WIE_WORK_ORDERS_TL                    WorkOrderTranslationPEO
                                             , WIS_WORK_METHODS_VL                   WorkMethodPEO
                                        WHERE  (
                                                 WorkOrderPEO.WORK_ORDER_ID = WorkOrderTranslationPEO.WORK_ORDER_ID(+)
                                                 AND (
                                                   USERENV('LANG'))              = WorkOrderTranslationPEO.LANGUAGE(+)
                                                 AND WorkOrderPEO.WORK_METHOD_ID = WorkMethodPEO.WORK_METHOD_ID)
                                        AND    (
                                                 (
                                                   (
                                                     (
                                                       WorkMethodPEO.WORK_METHOD_CODE <> 'MAINTENANCE' ) ) )
                                                 AND (
                                                   (
                                                     1=1)) )) V123184447) T2366834)
select
       D1.c1 as c1
     , D1.c2 as c2
     , D1.c3 as c3
from   (
                       select distinct
                                       0       as c1
                                     , D1.c1   as c2
                                     , D1.c2   as c3
                       from            SAWITH0 D1
                       order by        c2
                                     , c3 ) D1
where  rownum <= 75001