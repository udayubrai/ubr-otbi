-- ============================================================
-- REPORT  : Onhand Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, DOO_STATUSES_VL, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_V, FND_FLEX_VALUES_VL, FND_LOOKUP_VALUES_TL, HR_ORGANIZATION_UNITS_F_TL, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTY_SITES, INV_MATERIAL_TXNS, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_RESERVATIONS_DEMAND_V, INV_SUPPLY, MSC_PARAMETERS, MSC_SUPPLIES, MSC_SYSTEM_ITEMS, MSC_XREF_MAPPING
-- PARAMS  : :P_ITEM, :P_ORG_NAME, :P_SCHEDULE_SHIP_DATE_FROM, :P_SCHEDULE_SHIP_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 825.sql (last saved 2026-11-25)
-- FAMILY  : F077 (variant)
-- TAGS    : onhand, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/**===*====*
|                             Critical Order by Item Report                                         |
|---------------------------------------------------------------------------------------------------|
|                                MODIFICATION LOG                                         		 	|
|---------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						|
|--------------------- |------------------ 	|--------------------------------------------------------|
| 02 Apr 2026    		| Sravanthi        	| Creation of the report as per the initial discussion	|
| 21 May 2026    		| Uday        		| Added the logic for transfer order	|
| 22 May 2026    		| Uday        		| Added the logic for internal order	|
*===*====*
*/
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
                         inv.organization_code IN (:p_org_name)
                         OR COALESCE (:p_org_name,NULL) IS NULL )
              GROUP BY IODL.inventory_item_id
                     , IODL.organization_id
                     , inv.organization_code
                     , ESIB.item_number )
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
                     WHERE           dla.line_id     = dfla.line_id
                     AND             dha.header_id   =dla.header_id
                     AND             dsv.status_code = dfla.status_code
                                     -- Exclude entire order if ANY line is in Shipped status
                     AND             dla.header_id NOT IN
                                     (
                                                     SELECT DISTINCT
                                                                     dla_inner.header_id
                                                     FROM            doo_lines_all         dla_inner
                                                                   , doo_fulfill_lines_all dfla_inner
                                                                   , doo_statuses_vl       dsv_inner
                                                     WHERE           dla_inner.line_id      = dfla_inner.line_id
                                                     AND             dsv_inner.status_code  = dfla_inner.status_code
                                                     AND             dsv_inner.display_name = 'Shipped'
                                                     AND             dla_inner.open_flag    = 'Y' )
                                     -- All remaining shippable (non-cancelled) lines must be in Awaiting Shipping
                     AND             dla.header_id NOT IN
                                     (
                                                     SELECT DISTINCT
                                                                     dla_inner2.header_id
                                                     FROM            doo_lines_all         dla_inner2
                                                                   , doo_fulfill_lines_all dfla_inner2
                                                                   , doo_statuses_vl       dsv_inner2
                                                     WHERE           dla_inner2.line_id     = dfla_inner2.line_id
                                                     AND             dsv_inner2.status_code = dfla_inner2.status_code
                                                     AND             dla_inner2.open_flag   = 'Y'
                                                                     -- Shippable lines that are NOT in Awaiting Shipping and NOT Cancelled
                                                     AND             dsv_inner2.display_name in ( 'Closed' ) )
                                     -- At least one line must be in Awaiting Shipping
                     AND             EXISTS
                                     (
                                            SELECT
                                                   1
                                            FROM   doo_lines_all         dla_check
                                                 , doo_fulfill_lines_all dfla_check
                                                 , doo_statuses_vl       dsv_check
                                            WHERE  dla_check.header_id   = dla.header_id
                                            AND    dla_check.line_id     = dfla_check.line_id
                                            AND    dsv_check.status_code = dfla_check.status_code
                                            and    dfla.schedule_ship_date is not null
                                            AND    dfla.actual_ship_date is null
                                                   -- AND    dsv_check.display_name = 'Awaiting Shipping'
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
              WHERE    1                     =1
              AND      DEMAND_SOURCE_TYPE_ID = 2
              AND      (
                         item_name IN (:p_item)
                         OR COALESCE (:p_item,NULL) IS NULL )
              AND      (
                         organization_code IN (:p_org_name)
                         OR COALESCE (:p_org_name,NULL) IS NULL )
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
              WHERE    iop.organization_code  = (:p_org_name)
              AND      esiv.organization_id   = iop.organization_id
              AND      dfla.inventory_item_id = esiv.inventory_item_id
              AND      dfla.fulfill_org_id    = esiv.organization_id
              group by ESIV.item_number
                     , esiv.inventory_item_id )
SELECT
         B.*
       ,
         CASE
         WHEN
           lag(B.New_qty) over
                               (
                                 Partition by B.item_name
                                 order by B.organization_code
                                 , B.item_name
                                 , B.sort_order
                                 , B.Date_order
                                 , B.Order_number
                               )
           is NULL
         THEN
           B.Available_qty
         ELSE
           lag(B.New_qty) over
                               (
                                 Partition by B.item_name
                                 order by B.organization_code
                                 , B.item_name
                                 , B.sort_order
                                 , B.Date_order
                                 , B.Order_number
                               )
         END LAg_qty
FROM     (
                SELECT
                       A.*
                     , A.Available_qty+ SUM(A.inbound-A.outbound) over
                                                                       (
                                                                         Partition by A.item_name
                                                                         order by A.organization_code
                                                                         , A.item_name
                                                                         , A.sort_order
                                                                         , A.Date_order
                                                                         , A.Order_number ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
                                                                       )
                       New_qty
                FROM   (
                              SELECT
                                     inv.organization_code
                                   , INV.CODE_NAME
                                   , esib.item_number item_name
                                   , esib.description
                                   , esib.primary_uom_code
                                   , ioqd.onhand_qty onhand_quantity
                                   , null            onhold
                                   , dha.order_number
                                   , dha.customer_po_number po_number
                                   , RV.DESCRIPTION         region
                                   , hps.party_site_name    ship_to_site_name
                                   , hzl.city
                                   , hzl.state
                                   , dsv.display_name                                                                     line_status
                                   , trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') schedule_ship_date
                                   , MXM.MEANING                                                                          freight_terms_code
                                   , dfla.request_arrival_date                                                            request_arrival_date
                                   , 0                                                                                    inbound
                                   , nvl(irdv.DEMAND_QUANTITY,0)                                                          outbound
                                   , nvl(ioqd.onhand_qty,0)                                                               Available_qty
                                   , irdv.DEMAND_SOURCE_TYPE_NAME                                                         document_type
                                   , NULL                                                                                 AS supply_date
                                   , trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') as Date_order
                                   , 2                                                                                    sort_order
                                     ---
                              FROM   doo_headers_all        dha
                                   , doo_headers_eff_b      dhe
                                   , doo_lines_all          dla
                                   , egp_system_items_v     esib
                                   , doo_fulfill_lines_all  dfla
                                   , Line_Status            dsv
                                   , doo_order_addresses    doa
                                   , hz_party_sites         hps
                                   , hz_locations           hzl
                                   , hz_cust_acct_sites_all hcas
                                   , hz_cust_site_uses_all  hcsua
                                   , ORG_NAMES              inv
                                   , onhand                 ioqd
                                   , SO_demand              irdv
                                   , Freight_terms          MXM
                                   , Region_Value           RV
                              WHERE  1 = 1
                              AND    (
                                       EXISTS
                                       (
                                              SELECT
                                                     1
                                              FROM   SO_ITEMS SI
                                              where  SI.inventory_item_id=esib.inventory_item_id)
                                       /* (
                                       SELECT
                                       1
                                       FROM   inv_reservations_demand_v IRD2
                                       where  esib.inventory_item_id = ird2.inventory_item_id
                                       AND    esib.organization_id   = ird2.ORGANIZATION_ID
                                       AND    ird2.DEMAND_SOURCE_TYPE_ID IN (2,10) )
                                       OR EXISTS
                                       (
                                       SELECT
                                       1
                                       from   INV_MATERIAL_TXNS IMT2
                                       where  1                        =1
                                       AND    IMT2.inventory_item_id   = esib.inventory_item_id
                                       AND    IMT2.ORGANIZATION_ID     = esib.organization_id
                                       AND    IMT2.TRANSACTION_TYPE_ID = 61 ) */
                                     )
                              AND    EXISTS
                                     (
                                            SELECT
                                                   order_number
                                            FROM   valid_demand_orders VDO
                                            WHERE  dha.order_number IN (VDO.order_number) )
                              AND    dha.header_id      = dhe.header_id
                              AND    dha.open_flag      = 'Y'
                              AND    dha.submitted_flag = 'Y'
                              AND    dha.status_code    <> 'CANCELED'
                              AND    dhe.context_code   = 'Generic_Header' ----context code mentioned in  spec document
                              AND    dha.header_id      = dla.header_id
                              AND    dla.open_flag      = 'Y'
                              AND    dla.line_id        = dfla.line_id
                              AND    dsv.status_code    = dfla.status_code
                                     -- AND    dsv.display_name IN ( 'Awaiting Shipping' )--Removed on 21-05-2026 to bring partial lines also
                                     -------
                              AND    dla.inventory_item_id            = esib.inventory_item_id
                              AND    dfla.fulfill_org_id              = esib.organization_id
                              AND    dha.header_id                    = doa.header_id
                              AND    doa.address_use_type             = 'SHIP_TO'
                              AND    doa.party_site_id                = hps.party_site_id
                              and    hps.location_id                  = hzl.location_id
                              AND    hps.party_site_id                = hcas.party_site_id
                              AND    hcas.cust_acct_site_id           = hcsua.cust_acct_site_id
                              AND    hcsua.site_use_code              = 'SHIP_TO'
                              AND    dfla.fulfill_org_id              = inv.organization_id
                              AND    esib.inventory_item_id           = ioqd.inventory_item_id
                              AND    dfla.fulfill_org_id              = ioqd.organization_id
                              AND    esib.inventory_item_id           = irdv.inventory_item_id
                              AND    esib.organization_id             = irdv.organization_id
                              AND    irdv.DEMAND_SOURCE_HEADER_NUMBER = dha.order_number
                              AND    DFLA.FREIGHT_TERMS_CODE          = MXM.TARGET_VALUE(+)
                              AND    hcsua.ATTRIBUTE3                 = RV.FLEX_VALUE(   +)
                              AND    dsv.display_name                 != 'Closed'
                                     -------
                              AND    trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= nvl(:p_schedule_ship_date_from, trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
                              AND    trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_schedule_ship_date_to, trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
                              AND    (
                                       esib.item_number IN (:p_item)
                                       OR COALESCE (:p_item,NULL) IS NULL )
                              AND    (
                                       inv.organization_code IN (:p_org_name)
                                       OR COALESCE (:p_org_name,NULL) IS NULL )
                              
                              UNION
                              --------- Supply----------
                              SELECT
                                     mp.organization_code
                                   , mp.organization_code
                                     ||' - '
                                     ||MP.ORGANIZATION_NAME CODE_NAME
                                   , msi.item_name
                                   , msi.description
                                   , msi.uom_code AS primary_uom_code
                                   , null         onhand_quantity
                                   , null         onhold
                                   , ms.ORDER_NUMBER
                                   , null                   po_number
                                   , null                   region
                                   , null                   ship_to_site_name
                                   , null                   city
                                   , null                   state
                                   , null                   line_status
                                   , null                   schedule_ship_date
                                   , null                   freight_terms_code
                                   , null                   request_arrival_date
                                   , ms.new_order_quantity  inbound
                                   , 0                      outbound
                                   , nvl(ioqd.onhand_qty,0) Available_qty
                                   , fnd.meaning            document_type
                                     -- , ms.new_schedule_date   supply_date
                                     -- , trunc(from_tz(CAST(WWOB.PLANNED_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') supply_date
                                   , WWOB.PLANNED_COMPLETION_DATE supply_date
                                     -- , ms.LAST_OP_COMPLETION_DATE supply_date
                                     -- , trunc(from_tz(CAST(WWOB.PLANNED_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') as Date_order
                                   , WWOB.PLANNED_COMPLETION_DATE as Date_order
                                   , 2                            sort_order
                              FROM   msc_supplies                 ms
                                   , fnd_lookup_values_tl         fnd
                                   , msc_parameters               mp
                                   , msc_system_items             msi
                                   , MSI_onhand                   ioqd
                                   , wie_work_orders_b            WWOB
                              WHERE  1 = 1
                                     -- AND    (
                                     -- EXISTS
                                     -- (
                                     -- SELECT
                                     -- 1
                                     -- FROM   SO_ITEMS SI
                                     -- where  SI.item_number=msi.item_name)
                                     -- )
                                     -- (
                                     -- SELECT
                                     -- 1
                                     -- FROM   inv_reservations_demand_v IRD2
                                     -- where  esib.inventory_item_id = ird2.inventory_item_id
                                     -- AND    esib.organization_id   = ird2.ORGANIZATION_ID
                                     -- AND    ird2.DEMAND_SOURCE_TYPE_ID IN (2,10) )
                                     -- OR EXISTS
                                     -- (
                                     -- SELECT
                                     -- 1
                                     -- from   INV_MATERIAL_TXNS IMT2
                                     -- where  1                        =1
                                     -- AND    IMT2.inventory_item_id   = esib.inventory_item_id
                                     -- AND    IMT2.ORGANIZATION_ID     = esib.organization_id
                                     -- AND    IMT2.TRANSACTION_TYPE_ID = 61 ) )
                              AND    ms.order_number = WWOB.work_order_number(+)
                              AND    WWOB.ACTUAL_COMPLETION_DATE is null
                              AND    ms.organization_id   = mp.organization_id
                              AND    MS.plan_id           =-1
                              AND    ms.plan_id           = msi.plan_id
                              AND    ms.organization_id   = msi.organization_id
                              AND    ms.inventory_item_id = msi.inventory_item_id
                              AND    ms.uom_code          = msi.uom_code
                              AND    ms.order_type        = fnd.lookup_code
                              AND    fnd.lookup_type      = 'MSC_ORDER_TYPE'
                              AND    fnd.language         = 'US'
                              AND    msi.item_name        = ioqd.item_number(       +)
                              AND    MP.organization_code = ioqd.organization_code( +)
                              AND    order_type           = '3'
                                     ---
                              AND    trunc(from_tz(CAST(WWOB.PLANNED_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= nvl(:p_schedule_ship_date_from, trunc(from_tz(CAST(WWOB.PLANNED_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
                              AND    trunc(from_tz(CAST(WWOB.PLANNED_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_schedule_ship_date_to, trunc(from_tz(CAST(WWOB.PLANNED_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
                              AND    (
                                       msi.item_name IN (:p_item)
                                       OR COALESCE (:p_item,NULL) IS NULL )
                              AND    (
                                       mp.organization_code IN (:p_org_name)
                                       OR COALESCE (:p_org_name,NULL) IS NULL )
                              
                              UNION
                              
                              SELECT
                                     inv.organization_code
                                   , INV.CODE_NAME
                                   , esib.item_number item_name
                                   , esib.description
                                   , esib.primary_uom_code
                                   , OH.onhand_qty        AS onhand_quantity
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
                                   , nvl(OH.onhand_qty,0) AS Available_qty
                                   , 'On Hand'            AS document_type
                                     ------
                                   , SYSDATE AS supply_date
                                   , SYSDATE as Date_order
                                   , 1       sort_order
                                     -----
                              FROM   egp_system_items_v esib
                                   , onhand             OH
                                   , ORG_NAMES          inv
                                   , onhand_unavail     OU
                              WHERE  1 =1
                              AND    (
                                       EXISTS
                                       (
                                              SELECT
                                                     1
                                              FROM   SO_ITEMS SI
                                              where  SI.inventory_item_id=esib.inventory_item_id)
                                       /* SELECT
                                       1
                                       FROM   inv_reservations_demand_v IRD2
                                       where  esib.inventory_item_id = ird2.inventory_item_id
                                       AND    esib.organization_id   = ird2.ORGANIZATION_ID
                                       AND    ird2.DEMAND_SOURCE_TYPE_ID IN (2,10) )
                                       OR EXISTS
                                       (
                                       SELECT
                                       1
                                       from   INV_MATERIAL_TXNS IMT2
                                       where  1                        =1
                                       AND    IMT2.inventory_item_id   = esib.inventory_item_id
                                       AND    IMT2.ORGANIZATION_ID     = esib.organization_id
                                       AND    IMT2.TRANSACTION_TYPE_ID = 61 ) */
                                     )
                              AND    esib.inventory_item_id = OH.inventory_item_id
                              AND    esib.organization_id   = OH.organization_id
                              AND    esib.inventory_item_id = OU.inventory_item_id(+)
                              AND    esib.organization_id   = OU.organization_id(  +)
                              AND    esib.organization_id   = inv.organization_id
                              AND    (
                                       esib.item_number IN (:p_item)
                                       OR COALESCE (:p_item,NULL) IS NULL )
                              AND    (
                                       inv.organization_code IN (:p_org_name)
                                       OR COALESCE (:p_org_name,NULL) IS NULL )
                              
                              UNION
                              
                              SELECT
                                     INV.organization_code
                                   , INV.CODE_NAME
                                   , esib.item_number item_name
                                   , esib.description
                                   , esib.primary_uom_code
                                   , ioqd.onhand_qty onhand_quantity
                                   , null            onhold
                                   , dha.order_number
                                   , NULL                                                                                 po_number
                                   , NULL                                                                                 region
                                   , NULL                                                                                 ship_to_site_name
                                   , NULL                                                                                 city
                                   , NULL                                                                                 state
                                   , dsv.display_name                                                                     line_status
                                   , trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') schedule_ship_date
                                   , NULL                                                                                 freight_terms_code
                                   , dfla.request_arrival_date                                                            request_arrival_date
                                   , 0                                                                                    inbound
                                   , nvl(irdv.DEMAND_QUANTITY,0)                                                          outbound
                                   , nvl(ioqd.onhand_qty,0)                                                               Available_qty
                                   , 'Transfer order shipment line'                                                       document_type
                                   , NULL                                                                                 AS supply_date
                                   , trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') as Date_order
                                   , 2                                                                                    sort_order
                                     --------
                              from   DOO_HEADERS_ALL           DHA
                                   , DOO_LINES_ALL             DLA
                                   , EGP_SYSTEM_ITEMS_V        ESIB
                                   , DOO_FULFILL_LINES_ALL     DFLA
                                   , Line_Status               DSV
                                   , ORG_NAMES                 INV
                                   , INV_RESERVATIONS_DEMAND_V IRDV
                                   , ONHAND                    IOQD
                              where  1 = 1
                              AND    (
                                       EXISTS
                                       (
                                              SELECT
                                                     1
                                              FROM   SO_ITEMS SI
                                              where  SI.inventory_item_id=esib.inventory_item_id)
                                       /* (
                                       SELECT
                                       1
                                       FROM   inv_reservations_demand_v IRD2
                                       where  esib.inventory_item_id = ird2.inventory_item_id
                                       AND    esib.organization_id   = ird2.ORGANIZATION_ID
                                       AND    ird2.DEMAND_SOURCE_TYPE_ID IN (2,10) )
                                       OR EXISTS
                                       (
                                       SELECT
                                       1
                                       from   INV_MATERIAL_TXNS IMT2
                                       where  1                        =1
                                       AND    IMT2.inventory_item_id   = esib.inventory_item_id
                                       AND    IMT2.ORGANIZATION_ID     = esib.organization_id
                                       AND    IMT2.TRANSACTION_TYPE_ID = 61 ) */
                                     )
                              AND    dha.SOURCE_DOCUMENT_TYPE_CODE    = 'TO'
                              AND    dha.submitted_flag               = 'Y'
                              AND    dfla.fulfill_org_id              = inv.organization_id
                              AND    dha.header_id                    = dla.header_id
                              AND    dla.line_id                      = dfla.line_id
                              AND    dsv.status_code                  = dfla.status_code
                              AND    dfla.inventory_item_id           = esib.inventory_item_id
                              AND    dfla.fulfill_org_id              = esib.organization_id
                              AND    esib.inventory_item_id           = irdv.inventory_item_id
                              AND    esib.ORGANIZATION_ID             = irdv.organization_id
                              AND    dfla.inventory_item_id           = ioqd.inventory_item_id
                              AND    dfla.fulfill_org_id              = ioqd.organization_id
                              AND    irdv.DEMAND_SOURCE_HEADER_NUMBER = dha.ORDER_NUMBER
                              AND    irdv.DEMAND_SOURCE_TYPE_ID       = 10
                              AND    dsv.display_name                 != 'Closed'
                                     --------
                              AND    trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= nvl(:p_schedule_ship_date_from, trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
                              AND    trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_schedule_ship_date_to, trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
                              AND    (
                                       esib.item_number IN (:p_item)
                                       OR COALESCE (:p_item,NULL) IS NULL )
                              AND    (
                                       inv.organization_code IN (:p_org_name)
                                       OR COALESCE (:p_org_name,NULL) IS NULL )
                              
                              UNION
                              
                              SELECT
                                     INV.organization_code
                                   , INV.CODE_NAME
                                   , esib.item_number item_name
                                   , esib.description
                                   , esib.primary_uom_code
                                   , ioqd.onhand_qty                                                                   onhand_quantity
                                   , NULL                                                                              onhold
                                   , TO_CHAR(imt.tRX_source_line_ID)                                                   Order_number
                                   , NULL                                                                              po_number
                                   , NULL                                                                              region
                                   , NULL                                                                              ship_to_site_name
                                   , NULL                                                                              city
                                   , NULL                                                                              state
                                   , NULL                                                                              line_status
                                   , trunc(from_tz(CAST(imt.TRANSACTION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') schedule_ship_date
                                   , NULL                                                                              freight_terms_code
                                   , NULL                                                                              request_arrival_date
                                   , 0                                                                                 inbound
                                   , NVL(imt.PRIMARY_QUANTITY,0)                                                       outbound
                                   , NVL(ioqd.onhand_qty,0)                                                            Available_qty
                                   , 'In transit shipment line'                                                        document_type
                                   , NULL                                                                              AS supply_date
                                   , trunc(from_tz(CAST(imt.TRANSACTION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') AS Date_order
                                   , 2                                                                                 sort_order
                              from   INV_MATERIAL_TXNS                                                                 IMT
                                   , EGP_SYSTEM_ITEMS_V                                                                ESIB
                                   , ORG_NAMES                                                                         INV
                                   , onhand                                                                            ioqd
                              where  1=1
                              AND    (
                                       EXISTS
                                       (
                                              SELECT
                                                     1
                                              FROM   SO_ITEMS SI
                                              where  SI.inventory_item_id=esib.inventory_item_id))
                                     /* (
                                     SELECT
                                     1
                                     FROM   inv_reservations_demand_v IRD
                                     where  esib.inventory_item_id = ird.inventory_item_id
                                     AND    esib.organization_id   = ird.ORGANIZATION_ID
                                     AND    ird.DEMAND_SOURCE_TYPE_ID IN (2,10) )
                                     OR EXISTS
                                     (
                                     SELECT
                                     1
                                     from   INV_MATERIAL_TXNS IMT2
                                     where  1                        =1
                                     AND    IMT2.inventory_item_id   = esib.inventory_item_id
                                     AND    IMT2.ORGANIZATION_ID     = esib.organization_id
                                     AND    IMT2.TRANSACTION_TYPE_ID = 61 ) */
                              AND    IMT.TRANSACTION_TYPE_ID = 61
                              AND    IMT.ORGANIZATION_ID     = inv.organization_id
                              AND    IMT.inventory_item_id   = esib.inventory_item_id
                              AND    IMT.ORGANIZATION_ID     = esib.organization_id
                              AND    IMT.inventory_item_id   = ioqd.inventory_item_id
                              AND    IMT.ORGANIZATION_ID     = ioqd.organization_id
                                     ---
                              AND    trunc(from_tz(CAST(imt.TRANSACTION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= nvl(:p_schedule_ship_date_from, trunc(from_tz(CAST(imt.TRANSACTION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
                              AND    trunc(from_tz(CAST(imt.TRANSACTION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_schedule_ship_date_to, trunc(from_tz(CAST(imt.TRANSACTION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
                              AND    (
                                       esib.item_number IN (:p_item)
                                       OR COALESCE (:p_item,NULL) IS NULL )
                              AND    (
                                       inv.organization_code IN (:p_org_name)
                                       OR COALESCE (:p_org_name,NULL) IS NULL )
                              
                              UNION
                              /* SELECT
                              INV.organization_code
                              , INV.CODE_NAME
                              , esib.item_number item_name
                              , esib.description
                              , esib.primary_uom_code
                              , ioqd.onhand_qty                                                                   onhand_quantity
                              , NULL                                                                              onhold
                              , NULL                                                                              Order_number
                              , NULL                                                                              po_number
                              , NULL                                                                              region
                              , NULL                                                                              ship_to_site_name
                              , NULL                                                                              city
                              , NULL                                                                              state
                              , NULL                                                                              line_status
                              , trunc(from_tz(CAST(imt.TRANSACTION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') schedule_ship_date
                              , NULL                                                                              freight_terms_code
                              , NULL                                                                              request_arrival_date
                              , NVL(imt.PRIMARY_QUANTITY,0) *-1                                                   inbound
                              , 0                                                                                 outbound
                              , NVL(ioqd.onhand_qty,0)                                                            Available_qty
                              , 'In transit shipment line'                                                        document_type
                              , NULL                                                                              AS supply_date
                              , trunc(from_tz(CAST(imt.TRANSACTION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') AS Date_order
                              , 2                                                                                 sort_order
                              from   INV_MATERIAL_TXNS                                                                 IMT
                              , EGP_SYSTEM_ITEMS_V                                                                ESIB
                              , ORG_NAMES                                                                         INV
                              , onhand                                                                            ioqd
                              WHERE  1=1
                              AND    (
                              EXISTS
                              (
                              SELECT
                              1
                              FROM   SO_ITEMS SI
                              WHERE  SI.inventory_item_id = esib.inventory_item_id )
                              )
                              (
                              SELECT
                              1
                              FROM   inv_reservations_demand_v IRD
                              where  esib.inventory_item_id = ird.inventory_item_id
                              AND    esib.organization_id   = ird.ORGANIZATION_ID
                              AND    ird.DEMAND_SOURCE_TYPE_ID IN (2,10) )
                              OR EXISTS
                              (
                              SELECT
                              1
                              from   INV_MATERIAL_TXNS IMT2
                              where  1                        =1
                              AND    IMT2.inventory_item_id   = esib.inventory_item_id
                              AND    IMT2.ORGANIZATION_ID     = esib.organization_id
                              AND    IMT2.TRANSACTION_TYPE_ID = 61 )
                              AND    IMT.TRANSACTION_TYPE_ID      = 62
                              AND    IMT.TRANSFER_ORGANIZATION_ID = inv.organization_id
                              AND    IMT.inventory_item_id        = esib.inventory_item_id
                              AND    IMT.TRANSFER_ORGANIZATION_ID = esib.organization_id
                              AND    IMT.inventory_item_id        = ioqd.inventory_item_id
                              AND    IMT.TRANSFER_ORGANIZATION_ID = ioqd.organization_id
                              ---
                              AND    trunc(from_tz(CAST(imt.TRANSACTION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= nvl(:p_schedule_ship_date_from, trunc(from_tz(CAST(imt.TRANSACTION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
                              AND    trunc(from_tz(CAST(imt.TRANSACTION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_schedule_ship_date_to, trunc(from_tz(CAST(imt.TRANSACTION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
                              AND    (
                              esib.item_number IN (:p_item)
                              OR COALESCE (:p_item,NULL) IS NULL )
                              AND    (
                              inv.organization_code IN (:p_org_name)
                              OR COALESCE (:p_org_name,NULL) IS NULL ) */
                              SELECT
                                       INV.organization_code
                                     , INV.CODE_NAME
                                     , esib.item_number item_name
                                     , esib.description
                                     , esib.primary_uom_code
                                     , ioqd.onhand_qty                                                               onhand_quantity
                                     , NULL                                                                          onhold
                                     , ISP.TRANSFER_ORDER_HEADER_NUMBER                                              Order_number
                                     , NULL                                                                          po_number
                                     , NULL                                                                          region
                                     , NULL                                                                          ship_to_site_name
                                     , NULL                                                                          city
                                     , NULL                                                                          state
                                     , NULL                                                                          line_status
                                     , trunc(from_tz(CAST(ISP.SHIPPED_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') schedule_ship_date
                                     , NULL                                                                          freight_terms_code
                                     , NULL                                                                          request_arrival_date
                                     , NVL(SUM(ISP.QUANTITY),0)                                                      inbound
                                     , 0                                                                             outbound
                                     , NVL(ioqd.onhand_qty,0)                                                        Available_qty
                                     , 'In transit shipment line'                                                    document_type
                                     , NULL                                                                          AS supply_date
                                     , trunc(from_tz(CAST(ISP.SHIPPED_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') AS Date_order
                                     , 2                                                                             sort_order
                              from     INV_Supply                                                                    ISP
                                     , EGP_SYSTEM_ITEMS_V                                                            ESIB
                                     , ORG_NAMES                                                                     INV
                                     , onhand                                                                        ioqd
                              where    1=1
                              AND      (
                                         EXISTS
                                         (
                                                SELECT
                                                       1
                                                FROM   SO_ITEMS SI
                                                where  SI.inventory_item_id=esib.inventory_item_id))
                              AND      ISP.SUPPLY_TYPE_CODE IN ('SHIPMENT')
                                       -- , 'TRANSFER_ORDER')
                              AND      ISP.item_id            = esib.inventory_item_id
                              AND      ISP.TO_ORGANIZATION_ID = esib.organization_id
                              AND      ISP.item_id            = ioqd.inventory_item_id
                              AND      ISP.TO_ORGANIZATION_ID = ioqd.organization_id
                              AND      ISP.TO_ORGANIZATION_ID = INV.organization_id
                              AND      (
                                         esib.item_number IN (:p_item)
                                         OR COALESCE (:p_item,NULL) IS NULL )
                              AND      (
                                         inv.organization_code IN (:p_org_name)
                                         OR COALESCE (:p_org_name,NULL) IS NULL )
                              AND      trunc(from_tz(CAST(ISP.SHIPPED_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= nvl(:p_schedule_ship_date_from, trunc(from_tz(CAST(ISP.SHIPPED_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
                              AND      trunc(from_tz(CAST(ISP.SHIPPED_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_schedule_ship_date_to, trunc(from_tz(CAST(ISP.SHIPPED_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
                              GROUP BY INV.organization_code
                                     , INV.CODE_NAME
                                     , esib.item_number
                                     , esib.description
                                     , esib.primary_uom_code
                                     , ioqd.onhand_qty
                                     , ISP.TRANSFER_ORDER_HEADER_NUMBER
                                     , ISP.SHIPPED_DATE
                                     , ioqd.onhand_qty
                              
                              UNION
                              
                              SELECT
                                     INV.organization_code
                                   , INV.CODE_NAME
                                   , esib.item_number item_name
                                   , esib.description
                                   , esib.primary_uom_code
                                   , ioqd.onhand_qty                                                               onhand_quantity
                                   , NULL                                                                          onhold
                                   , ISP.TRANSFER_ORDER_HEADER_NUMBER                                              Order_number
                                   , NULL                                                                          po_number
                                   , NULL                                                                          region
                                   , NULL                                                                          ship_to_site_name
                                   , NULL                                                                          city
                                   , NULL                                                                          state
                                   , NULL                                                                          line_status
                                   , trunc(from_tz(CAST(ISP.NEED_BY_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') schedule_ship_date
                                   , NULL                                                                          freight_terms_code
                                   , NULL                                                                          request_arrival_date
                                   , NVL(ISP.QUANTITY,0)                                                           inbound
                                   , 0                                                                             outbound
                                   , NVL(ioqd.onhand_qty,0)                                                        Available_qty
                                   , 'Transfer order supply'                                                       document_type
                                   , NULL                                                                          AS supply_date
                                   , trunc(from_tz(CAST(ISP.NEED_BY_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') AS Date_order
                                   , 2                                                                             sort_order
                              from   INV_Supply                                                                    ISP
                                   , EGP_SYSTEM_ITEMS_V                                                            ESIB
                                   , ORG_NAMES                                                                     INV
                                   , onhand                                                                        ioqd
                              where  1=1
                              AND    (
                                       EXISTS
                                       (
                                              SELECT
                                                     1
                                              FROM   SO_ITEMS SI
                                              where  SI.inventory_item_id=esib.inventory_item_id))
                              AND    ISP.SUPPLY_TYPE_CODE = ('TRANSFER_ORDER')
                                     -- , '')
                              AND    ISP.item_id            = esib.inventory_item_id
                              AND    ISP.TO_ORGANIZATION_ID = esib.organization_id
                              AND    ISP.item_id            = ioqd.inventory_item_id
                              AND    ISP.TO_ORGANIZATION_ID = ioqd.organization_id
                              AND    ISP.TO_ORGANIZATION_ID = INV.organization_id
                              AND    (
                                       esib.item_number IN (:p_item)
                                       OR COALESCE (:p_item,NULL) IS NULL )
                              AND    (
                                       inv.organization_code IN (:p_org_name)
                                       OR COALESCE (:p_org_name,NULL) IS NULL )
                              AND    trunc(from_tz(CAST(ISP.NEED_BY_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= nvl(:p_schedule_ship_date_from, trunc(from_tz(CAST(ISP.NEED_BY_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
                              AND    trunc(from_tz(CAST(ISP.NEED_BY_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_schedule_ship_date_to, trunc(from_tz(CAST(ISP.NEED_BY_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST')) )A )B
WHERE    1=1
AND      (
           B.item_name IN (:p_item)
           OR COALESCE (:p_item,NULL) IS NULL )
AND      (
           B.organization_code IN (:p_org_name)
           OR COALESCE (:p_org_name,NULL) IS NULL )
order by B.organization_code
       , B.item_name
       , B.sort_order
       , B.Date_order
       , b.order_number