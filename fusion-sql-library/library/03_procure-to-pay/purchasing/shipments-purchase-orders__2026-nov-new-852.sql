-- ============================================================
-- REPORT  : Shipments Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_AGENT_ACCESSES, PO_HEADER_ID, PO_HEADER_ID350, PO_HEADERS_ALL, PO_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 852.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : shipments, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   T289279.C221398217 as c1
                 , T289279.C474076761 as c3
                 , T289279.C285075238 as c4
                 , T289279.C125250260 as c5
            from   (
                          SELECT
                                 V458654082.QUANTITY69          AS C221398217
                               , V458654082.PO_HEADER_ID350     AS C474076761
                               , V458654082.TYPE_LOOKUP_CODE380 AS C285075238
                               , V458654082.SEGMENT1365         AS C125250260
                               , V458654082.LINE_LOCATION_ID    AS PKA_LineLocationId0
                          FROM   (
                                        SELECT
                                               PurchasingDocumentShipment.LINE_LOCATION_ID
                                             , PurchasingDocumentShipment.QUANTITY       AS QUANTITY69
                                             , PurchasingDocumentHeader.PO_HEADER_ID     AS PO_HEADER_ID350
                                             , PurchasingDocumentHeader.SEGMENT1         AS SEGMENT1365
                                             , PurchasingDocumentHeader.TYPE_LOOKUP_CODE AS TYPE_LOOKUP_CODE380
                                        FROM   PO_LINE_LOCATIONS_ALL                     PurchasingDocumentShipment
                                             , PO_LINES_ALL                              PurchasingDocumentLine
                                             , PO_HEADERS_ALL                            PurchasingDocumentHeader
                                        WHERE  (
                                                 PurchasingDocumentShipment.PO_LINE_ID   = PurchasingDocumentLine.PO_LINE_ID
                                                 AND PurchasingDocumentLine.PO_HEADER_ID = PurchasingDocumentHeader.PO_HEADER_ID)
                                        AND    (
                                                 (
                                                   (
                                                     (
                                                       EXISTS
                                                       (
                                                              SELECT
                                                                     0
                                                              FROM   PO_AGENT_ACCESSES PoAgentAccess
                                                              WHERE  PoAgentAccess.agent_id IN
                                                                     (
                                                                            SELECT
                                                                                   HRC_SESSION_UTIL.GET_USER_PERSONID
                                                                            FROM   DUAL)
                                                              AND    PoAgentAccess.PRC_BU_ID = PurchasingDocumentHeader.PRC_BU_ID
                                                              AND    (
                                                                       (
                                                                         PurchasingDocumentHeader.type_lookup_code = 'STANDARD'
                                                                         AND PoAgentAccess.access_action_code      = 'MANAGE_PURCHASE_ORDERS')
                                                                       OR (
                                                                         PurchasingDocumentHeader.type_lookup_code IN ('BLANKET'
                                                                                                                     , 'CONTRACT')
                                                                         AND PoAgentAccess.access_action_code = 'MANAGE_PURCHASE_AGREEMENTS') )
                                                              AND    PoAgentAccess.active_flag  = 'Y'
                                                              AND    PoAgentAccess.allowed_flag = 'Y'
                                                              AND    (
                                                                       PoAgentAccess.access_others_level_code IN ('VIEW'
                                                                                                                , 'MODIFY'
                                                                                                                , 'FULL')
                                                                       OR PurchasingDocumentHeader.agent_id = PoAgentAccess.agent_id) ))))
                                                 AND (
                                                   (
                                                     (
                                                       PurchasingDocumentHeader.TYPE_LOOKUP_CODE = 'BLANKET' ) ) ) )) V458654082) T289279
            where  (
                     case
                     when
                       T289279.C285075238 = 'BLANKET'
                     then
                       T289279.C125250260
                     end = '10700' ) )
   , SAWITH1 AS
     (
            select
                   D1.c1 as c1
                 ,
                   case
                   when
                     D1.c4 = 'BLANKET'
                   then
                     D1.c5
                   end     as c2
                 , D1.c3   as c3
            from   SAWITH0 D1)
   , SAWITH2 AS
     (
                     select distinct
                                     0                               as c1
                                   , D1.c1                           as c2
                                   , D1.c2                           as c3
                                   , cast(NULL as DOUBLE PRECISION ) as c4
                                   , cast(NULL as DOUBLE PRECISION ) as c5
                                   , cast(NULL as DOUBLE PRECISION ) as c6
                                   , D1.c3                           as c7
                     from            SAWITH1                         D1)
select
       D1.c1 as c1
     , D1.c2 as c2
     , D1.c3 as c3
     , D1.c4 as c4
     , D1.c5 as c5
     , D1.c6 as c6
from   (
                select
                         D1.c1   as c1
                       , D1.c2   as c2
                       , D1.c3   as c3
                       , D1.c4   as c4
                       , D1.c4   as c5
                       , D1.c4   as c6
                from     SAWITH2 D1
                order by c3
                       , c2 ) D1
where  rownum <= 75001