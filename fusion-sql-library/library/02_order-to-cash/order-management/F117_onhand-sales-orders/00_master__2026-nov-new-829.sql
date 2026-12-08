-- ============================================================
-- REPORT  : Onhand Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_STATUSES_VL, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_V, FND_FLEX_VALUES_VL, HR_ORGANIZATION_UNITS_F_TL, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_RESERVATIONS_DEMAND_V, MSC_XREF_MAPPING
-- PARAMS  : :P_ITEM, :P_ORG_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 829.sql (last saved 2026-11-25)
-- FAMILY  : F117 (master)
-- TAGS    : onhand, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- 9-00004
-- 744-6340
WITH onhand AS
     (
              SELECT
                       IODL.inventory_item_id
                     , IODL.organization_id
                     , SUM(nvl(IODL.PRIMARY_TRANSACTION_QUANTITY , 0)) onhand_qty
              FROM     inv_onhand_quantities_detail                    IODL
              WHERE    1                      = 1
              AND      IODL.SUBINVENTORY_CODE !='UNAVAIL'
              GROUP BY IODL.inventory_item_id
                     , IODL.organization_id )
   , Line_Status AS
     (
            select
                   STATUS_CODE
                 , DISPLAY_NAME
            from   DOO_STATUSES_VL
            where  ORCHESTRATION_APPLICATION_ID = 10008)
   , onhand_unavail AS
     (
              SELECT
                       IODL.inventory_item_id
                     , IODL.organization_id
                     , SUM(nvl(IODL.PRIMARY_TRANSACTION_QUANTITY , 0)) onhand_qty
              FROM     inv_onhand_quantities_detail                    IODL
              WHERE    1                      = 1
              AND      IODL.SUBINVENTORY_CODE ='UNAVAIL'
              GROUP BY IODL.inventory_item_id
                     , IODL.organization_id )
   , ORG_NAMES AS
     (
            SELECT
                   IOP.ORGANIZATION_ID
                 , HOUF.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE
                 , HOUF.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE
                 , HOUF.LANGUAGE             AS LANGUAGE
                 , HOUF.NAME                 AS NAME
                 , IOP.ORGANIZATION_CODE
                 , IOP.ORGANIZATION_CODE
                   ||' - '
                   ||HOUF.NAME                CODE_NAME
            FROM   INV_ORG_PARAMETERS         IOP
                 , HR_ORGANIZATION_UNITS_F_TL HOUF
            WHERE  IOP.ORGANIZATION_ID = HOUF.ORGANIZATION_ID(+)
            AND    USERENV('LANG')     = HOUF.LANGUAGE(       +)
            AND    (
                     IOP.organization_code = (:p_org_name) )
            AND    sysdate BETWEEN HOUF.EFFECTIVE_START_DATE( +) AND HOUF.EFFECTIVE_END_DATE(+) )
   , MSI_onhand AS
     (
              SELECT
                       IODL.inventory_item_id
                     , IODL.organization_id
                     , SUM(nvl(IODL.PRIMARY_TRANSACTION_QUANTITY , 0)) onhand_qty
                     , inv.organization_code
                     , ESIB.item_number
              FROM     inv_onhand_quantities_detail IODL
                     , egp_system_items_v           esib
                     , inv_org_parameters           inv
              WHERE    1                     =1
              and      esib.inventory_item_id= iodl.inventory_item_id
              AND      esib.organization_id  = inv.organization_id
              AND      esib.organization_id  = IODL.organization_id
              AND      (
                         esib.item_number IN (:p_item)
                         OR COALESCE (:p_item,NULL) IS NULL )
              AND      (
                         inv.organization_code = (:p_org_name) )
              GROUP BY IODL.inventory_item_id
                     , IODL.organization_id
                     , inv.organization_code
                     , ESIB.item_number )
   , SHIPPED_ORDERS AS
     (
                     SELECT DISTINCT
                                     dla_inner.header_id
                     FROM            doo_lines_all         dla_inner
                                   , doo_fulfill_lines_all dfla_inner
                                   , doo_statuses_vl       dsv_inner
                                   , ORG_NAMES             inv
                     WHERE           dla_inner.line_id         = dfla_inner.line_id
                     AND             dsv_inner.status_code     = dfla_inner.status_code
                     AND             dfla_inner.fulfill_org_id = inv.organization_id
                     AND             (
                                       inv.organization_code = (:p_org_name) )
                     AND             dsv_inner.display_name = 'Shipped'
                     AND             dla_inner.open_flag    = 'Y')
   , CLosed_Order AS
     (
                     SELECT DISTINCT
                                     dla_inner2.header_id
                     FROM            doo_lines_all         dla_inner2
                                   , doo_fulfill_lines_all dfla_inner2
                                   , doo_statuses_vl       dsv_inner2
                                   , ORG_NAMES             inv
                     WHERE           dla_inner2.line_id         = dfla_inner2.line_id
                     AND             dsv_inner2.status_code     = dfla_inner2.status_code
                     AND             dla_inner2.open_flag       = 'Y'
                     AND             dfla_inner2.fulfill_org_id = inv.organization_id
                     AND             (
                                       inv.organization_code = (:p_org_name) )
                                     -- Shippable lines that are NOT in Awaiting Shipping and NOT Cancelled
                     AND             dsv_inner2.display_name in ( 'Closed' ))
   ,
     -- CTE to identify valid  orders
     valid_demand_orders AS
     (
                     SELECT DISTINCT
                                     dha.order_number
                     FROM            doo_lines_all         dla
                                   , doo_fulfill_lines_all dfla
                                   , doo_statuses_vl       dsv
                                   , doo_headers_all       dha
                                   , ORG_NAMES             inv
                     WHERE           dla.line_id         = dfla.line_id
                     AND             dha.header_id       = dla.header_id
                     AND             dsv.status_code     = dfla.status_code
                     AND             dfla.fulfill_org_id = inv.organization_id
                     AND             (
                                       inv.organization_code = (:p_org_name) )
                                     -- Exclude entire order if ANY line is in Shipped status
                     AND             dla.header_id NOT IN
                                     (
                                            SELECT
                                                   header_id
                                            FROM   SHIPPED_ORDERS )
                                     -- All remaining shippable (non-cancelled) lines must be in Awaiting Shipping
                     AND             dla.header_id NOT IN
                                     (
                                            SELECT
                                                   header_id
                                            FROM   CLosed_Order )
                                     -- At least one line must be in Awaiting Shipping
                     AND             EXISTS
                                     (
                                            SELECT
                                                   1
                                            FROM   doo_lines_all         dla_check
                                                 , doo_fulfill_lines_all dfla_check
                                                 , doo_statuses_vl       dsv_check
                                                 , ORG_NAMES             inv
                                            WHERE  dla_check.header_id   = dla.header_id
                                            AND    dla_check.line_id     = dfla_check.line_id
                                            AND    dsv_check.status_code = dfla_check.status_code
                                            and    dfla.schedule_ship_date is not null
                                            AND    dfla.actual_ship_date is null
                                            AND    dfla.fulfill_org_id = inv.organization_id
                                            AND    (
                                                     inv.organization_code = (:p_org_name) )
                                            AND    dla_check.open_flag = 'Y' ) )
   , Freight_terms as
     (
            SELECT
                   MXM.TARGET_VALUE
                 , RL.MEANING
            FROM   MSC_XREF_MAPPING MXM
                 , RCS_LOOKUPS      RL
            WHERE  1               =1
            AND    MXM.Entity_Name = 'WSH_FREIGHT_CHARGE_TERMS'
            AND    RL.LOOKUP_CODE  = MXM.SOURCE_VALUE
            AND    RL.LOOKUP_TYPE  = 'WSH_FREIGHT_CHARGE_TERMS' )
   , Region_Value AS
     (
            SELECT
                   DESCRIPTION
                 , FLEX_VALUE
            FROM   FND_FLEX_VALUES_VL
            WHERE  VALUE_CATEGORY ='REGION')
   , SO_demand AS
     (
              SELECT
                       SUM (DEMAND_QUANTITY) DEMAND_QUANTITY
                     , DEMAND_SOURCE_HEADER_NUMBER
                     , inventory_item_id
                     , organization_id
                     , DEMAND_SOURCE_TYPE_NAME
              FROM     inv_reservations_demand_v
              WHERE    1                     = 1
              AND      DEMAND_SOURCE_TYPE_ID = 2
              AND      (
                         item_name IN (:p_item)
                         OR COALESCE (:p_item,NULL) IS NULL )
              AND      (
                         organization_code = (:p_org_name) )
              GROUP BY DEMAND_SOURCE_HEADER_NUMBER
                     , inventory_item_id
                     , organization_id
                     , DEMAND_SOURCE_TYPE_NAME )
   , SO_ITEMS AS
     (
              SELECT
                       ESIV.item_number
                     , esiv.inventory_item_id
              FROM     egp_system_items_b    esiv
                     , inv_org_parameters    iop
                     , DOO_FULFILL_LINES_ALL DFLA
              WHERE    iop.organization_code = (:p_org_name)
              AND      (
                         ESIV.item_number IN (:p_item)
                         OR COALESCE (:p_item,NULL) IS NULL )
              AND      esiv.organization_id   = iop.organization_id
              AND      dfla.inventory_item_id = esiv.inventory_item_id
              AND      dfla.fulfill_org_id    = esiv.organization_id
              group by ESIV.item_number
                     , esiv.inventory_item_id )
SELECT
       inv.organization_code
     , INV.CODE_NAME
     , esib.item_number item_name
     , esib.description
     , esib.primary_uom_code
     -- , OH.onhand_qty        AS onhand_quantity
     , nvl(OU.onhand_qty,0) AS onhold
     , null                 AS order_number
     , null                 AS po_number
     , null                 AS region
     , null                 AS ship_to_site_name
     , null                 AS city
     , null                 AS state
     , NULL                 AS line_status
     , NULL                 AS schedule_ship_date
     , null                 AS freight_terms_code
     , NULL                 AS request_arrival_date
     , 0                    AS inbound
     , 0                    AS outbound
     -- , nvl(OH.onhand_qty,0) AS Available_qty
     , 'On Hand'            AS document_type
       ------
     , SYSDATE AS supply_date
     , SYSDATE as Date_order
     , 1       sort_order
	 , esib.inventory_item_id
       -----
FROM   egp_system_items_v esib
     -- , onhand             OH
     , ORG_NAMES          inv
     , onhand_unavail     OU
WHERE  1 =1
-- AND    EXISTS
       -- (
              -- SELECT
                     -- 1
              -- FROM   SO_ITEMS SI
              -- where  SI.inventory_item_id=esib.inventory_item_id)
-- AND    esib.inventory_item_id = OH.inventory_item_id
-- AND    esib.organization_id   = OH.organization_id
AND    esib.inventory_item_id = OU.inventory_item_id(+)
AND    esib.organization_id   = OU.organization_id(  +)
AND    esib.organization_id   = inv.organization_id
AND    (
         esib.item_number IN (:p_item)
         OR COALESCE (:p_item,NULL) IS NULL )
AND    (
         inv.organization_code = (:p_org_name)
                                        )