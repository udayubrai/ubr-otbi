-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_ALL_BUSINESS_UNITS_V, FUN_USER_ROLE_DATA_ASGNMNTS, WSH_DELIVERY_ASSIGNMENTS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 426.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   /*+ inline */
                   T3904523.C382080085 as c1
                 , T3904523.C119470380 as c2
                 , T3904523.C420516755 as c3
                 , T3904523.C21589299  as c4
            from   (
                          SELECT
                                 V427915779.SHIP_SET_NAME      AS C382080085
                               , V427915779.DELIVERY_NAME      AS C119470380
                               , V427915779.REQUESTED_QUANTITY AS C420516755
                               , V157420432.ORDER_NUMBER       AS C21589299
                               , V427915779.DELIVERY_DETAIL_ID AS PKA_DeliveryDetailId0
                               , V427915779.DELIVERY_ID        AS PKA_DeliveryPEODeliveryId0
                               , V157420432.HEADER_ID2         AS PKA_HeaderHeaderId0
                          FROM   (
                                        SELECT
                                               DeliveryLinePEO.DELIVERY_DETAIL_ID
                                             , DeliveryLinePEO.REQUESTED_QUANTITY
                                             , DeliveryLinePEO.SHIP_SET_NAME
                                             , DeliveryLinePEO.SOURCE_SHIPMENT_ID
                                             , DeliveryPEO.DELIVERY_ID
                                             , DeliveryPEO.DELIVERY_NAME
                                             , FulfillLinePEO.FULFILL_LINE_ID
                                        FROM   WSH_DELIVERY_DETAILS     DeliveryLinePEO
                                             , WSH_DELIVERY_ASSIGNMENTS DeliveryLineAssignmentPEO
                                             , WSH_NEW_DELIVERIES       DeliveryPEO
                                             , DOO_FULFILL_LINES_ALL    FulfillLinePEO
                                        WHERE  
                                                 DeliveryLinePEO.DELIVERY_DETAIL_ID        = DeliveryLineAssignmentPEO.DELIVERY_DETAIL_ID
                                                 AND DeliveryLineAssignmentPEO.DELIVERY_ID = DeliveryPEO.DELIVERY_ID(       +)
                                                 AND DeliveryLinePEO.SOURCE_SHIPMENT_ID    = FulfillLinePEO.FULFILL_LINE_ID(+)
                                        AND    (
                                                 (
                                                   EXISTS
                                                   (
                                                                SELECT
                                                                             NULL
                                                                FROM         fnd_grants gnt
                                                                WHERE exists
                                                                             (
                                                                                    SELECT
                                                                                           /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                                                                                           null
                                                                                    FROM   fnd_session_role_sets
                                                                                    WHERE  session_role_set_key = fnd_global.session_role_set_key
                                                                                    and    role_guid            = gnt.grantee_key
                                                                                    
                                                                                    UNION ALL
                                                                                    
                                                                                    SELECT
                                                                                           fnd_global.user_guid AS path
                                                                                    FROM   dual
                                                                                    WHERE  fnd_global.user_guid = gnt.grantee_key)
                                                                AND          exists
                                                                             (
                                                                                    select
                                                                                           /*+ no_unnest */
                                                                                           null
                                                                                    from   fnd_compiled_menu_functions cmf
                                                                                    where  cmf.function_id = 300000000033169
                                                                                    and    cmf.menu_id     = gnt.menu_id)
                                                                AND          gnt.object_id     = 300000000021471
                                                                AND          gnt.grant_type    = 'ALLOW'
                                                                AND          gnt.instance_type = 'SET'
                                                                AND          gnt.start_date    <= SYSDATE
                                                                and          (
                                                                               gnt.end_date is null
                                                                               or gnt.end_date >= sysdate)
                                                                AND          (
                                                                               (
                                                                                 gnt.CONTEXT_NAME is NULL)
                                                                               or (
                                                                                 gnt.context_name is not null
                                                                                 and gnt.context_value like fnd_global.get_conn_ds_attribute(gnt.context_name)))
                                                                AND          (
                                                                               gnt.instance_set_id = 300000000021476
                                                                               AND DeliveryLinePEO.ORGANIZATION_ID IN
                                                                               (
                                                                                      SELECT
                                                                                             INV_ORGANIZATION_ID
                                                                                      FROM   FUN_USER_ROLE_DATA_ASGNMNTS
                                                                                      WHERE  USER_GUID   = FND_GLOBAL.USER_GUID
                                                                                      AND    ROLE_NAME   = GNT.ROLE_NAME
                                                                                      AND    ACTIVE_FLAG <> 'N')))
                                                   OR EXISTS
                                                   (
                                                                SELECT
                                                                             NULL
                                                                FROM         fnd_grants gnt
                                                                WHERE exists
                                                                             (
                                                                                    SELECT
                                                                                           /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                                                                                           null
                                                                                    FROM   fnd_session_role_sets
                                                                                    WHERE  session_role_set_key = fnd_global.session_role_set_key
                                                                                    and    role_guid            = gnt.grantee_key
                                                                                    
                                                                                    UNION ALL
                                                                                    
                                                                                    SELECT
                                                                                           fnd_global.user_guid AS path
                                                                                    FROM   dual
                                                                                    WHERE  fnd_global.user_guid = gnt.grantee_key)
                                                                AND          exists
                                                                             (
                                                                                    select
                                                                                           /*+ no_unnest */
                                                                                           null
                                                                                    from   fnd_compiled_menu_functions cmf
                                                                                    where  cmf.function_id = 300000000033169
                                                                                    and    cmf.menu_id     = gnt.menu_id)
                                                                AND          gnt.object_id     = 300000000021471
                                                                AND          gnt.grant_type    = 'ALLOW'
                                                                AND          gnt.instance_type = 'SET'
                                                                AND          gnt.start_date    <= SYSDATE
                                                                and          (
                                                                               gnt.end_date is null
                                                                               or gnt.end_date >= sysdate)
                                                                AND          (
                                                                               (
                                                                                 gnt.CONTEXT_NAME is NULL)
                                                                               or (
                                                                                 gnt.context_name is not null
                                                                                 and gnt.context_value like fnd_global.get_conn_ds_attribute(gnt.context_name)))
                                                                AND          (
                                                                               gnt.instance_set_id = 300000000021473
                                                                               AND DeliveryLinePEO.ORGANIZATION_ID IN
                                                                               (
                                                                                      SELECT
                                                                                             MFG_ORGANIZATION_ID
                                                                                      FROM   FUN_USER_ROLE_DATA_ASGNMNTS
                                                                                      WHERE  USER_GUID   = FND_GLOBAL.USER_GUID
                                                                                      AND    ROLE_NAME   = GNT.ROLE_NAME
                                                                                      AND    ACTIVE_FLAG <> 'N')))))) V427915779
                               , (
                                        SELECT
                                               FulfillLine.FULFILL_LINE_ID
                                             , Header.HEADER_ID AS HEADER_ID2
                                             , Header.ORDER_NUMBER
                                        FROM   DOO_FULFILL_LINES_ALL    FulfillLine
                                             , DOO_LINES_ALL            Line
                                             , DOO_HEADERS_ALL          Header
                                             , FUN_ALL_BUSINESS_UNITS_V BU
                                        WHERE  (
                                                 FulfillLine.LINE_ID    = Line.LINE_ID
                                                 AND Line.HEADER_ID     = Header.HEADER_ID
                                                 AND FulfillLine.ORG_ID = BU.BU_ID)
                                       
                          WHERE  (
                                   V427915779.SOURCE_SHIPMENT_ID = V157420432.FULFILL_LINE_ID(+))
                          AND    (
                                   (
                                     (
                                       V427915779.DELIVERY_NAME = '361619' ) ) )) T3904523)
select
       D1.c1 as c1
     , D1.c2 as c2
     , D1.c3 as c3
     , D1.c4 as c4
     , D1.c5 as c5
from   (
                       select distinct
                                       0       as c1
                                     , D1.c1   as c2
                                     , D1.c2   as c3
                                     , D1.c3   as c4
                                     , D1.c4   as c5
                       from            SAWITH0 D1
                       order by        c3
                                     , c5
                                     , c4
                                     , c2 ) D1
where  rownum <= 75001