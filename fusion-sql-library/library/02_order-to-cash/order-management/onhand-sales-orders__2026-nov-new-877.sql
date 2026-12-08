-- ============================================================
-- REPORT  : Onhand Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, DOO_STATUSES_VL, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_V, FND_FLEX_VALUES_VL, HR_ORGANIZATION_UNITS_F_TL, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTY_SITES, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_RESERVATIONS_DEMAND_V, MSC_PARAMETERS, MSC_SUPPLIES, MSC_SYSTEM_ITEMS, MSC_XREF_MAPPING
-- PARAMS  : :P_ITEM, :P_ORG_NAME, :P_SCHEDULE_SHIP_DATE_FROM, :P_SCHEDULE_SHIP_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 877.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : onhand, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH onhand AS
     (
              SELECT
                       /*+ MATERIALIZE */
                       IODL.inventory_item_id
                     , IODL.organization_id
                     , SUM(NVL(IODL.PRIMARY_TRANSACTION_QUANTITY, 0)) onhand_qty
              FROM     inv_onhand_quantities_detail                   IODL
              WHERE    IODL.SUBINVENTORY_CODE != 'UNAVAIL'
              GROUP BY IODL.inventory_item_id
                     , IODL.organization_id )
   , Line_Status AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   STATUS_CODE
                 , DISPLAY_NAME
            FROM   DOO_STATUSES_VL
            WHERE  ORCHESTRATION_APPLICATION_ID = 10008 )
   , onhand_unavail AS
     (
              SELECT
                       /*+ MATERIALIZE */
                       IODL.inventory_item_id
                     , IODL.organization_id
                     , SUM(NVL(IODL.PRIMARY_TRANSACTION_QUANTITY, 0)) onhand_qty
              FROM     inv_onhand_quantities_detail                   IODL
              WHERE    IODL.SUBINVENTORY_CODE = 'UNAVAIL'
              GROUP BY IODL.inventory_item_id
                     , IODL.organization_id )
   , ORG_NAMES AS
     (
            SELECT
                   /*+ MATERIALIZE */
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
            WHERE  IOP.ORGANIZATION_ID   = HOUF.ORGANIZATION_ID(+)
            AND    USERENV('LANG')       = HOUF.LANGUAGE(       +)
            AND    IOP.organization_code = (:p_org_name)
            AND    SYSDATE BETWEEN HOUF.EFFECTIVE_START_DATE(+) AND HOUF.EFFECTIVE_END_DATE(+) )
   , MSI_onhand AS
     (
              SELECT
                       /*+ MATERIALIZE */
                       IODL.inventory_item_id
                     , IODL.organization_id
                     , SUM(NVL(IODL.PRIMARY_TRANSACTION_QUANTITY, 0)) onhand_qty
                     , inv.organization_code
                     , ESIB.item_number
              FROM     inv_onhand_quantities_detail IODL
                     , egp_system_items_v           ESIB
                     , inv_org_parameters           inv
              WHERE    ESIB.inventory_item_id = IODL.inventory_item_id
              AND      ESIB.organization_id   = inv.organization_id
              AND      ESIB.organization_id   = IODL.organization_id
              AND      (
                         ESIB.item_number IN (:p_item)
                         OR COALESCE(:p_item, NULL) IS NULL )
              AND      inv.organization_code = (:p_org_name)
              GROUP BY IODL.inventory_item_id
                     , IODL.organization_id
                     , inv.organization_code
                     , ESIB.item_number )
   , SHIPPED_ORDERS AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   DISTINCT              dla_inner.header_id
            FROM   doo_lines_all         dla_inner
                 , doo_fulfill_lines_all dfla_inner
                 , doo_statuses_vl       dsv_inner
                 , ORG_NAMES             inv
            WHERE  dla_inner.line_id         = dfla_inner.line_id
            AND    dsv_inner.status_code     = dfla_inner.status_code
            AND    dfla_inner.fulfill_org_id = inv.organization_id
            AND    inv.organization_code     = (:p_org_name)
            AND    dsv_inner.display_name    = 'Shipped'
            AND    dla_inner.open_flag       = 'Y' )
   , CLosed_Order AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   DISTINCT              dla_inner2.header_id
            FROM   doo_lines_all         dla_inner2
                 , doo_fulfill_lines_all dfla_inner2
                 , doo_statuses_vl       dsv_inner2
                 , ORG_NAMES             inv
            WHERE  dla_inner2.line_id         = dfla_inner2.line_id
            AND    dsv_inner2.status_code     = dfla_inner2.status_code
            AND    dla_inner2.open_flag       = 'Y'
            AND    dfla_inner2.fulfill_org_id = inv.organization_id
            AND    inv.organization_code      = (:p_org_name)
            AND    dsv_inner2.display_name IN ('Closed') )
   , SO_ITEMS AS
     (
              SELECT
                       /*+ MATERIALIZE */
                       DISTINCT ESIV.item_number
                     , ESIV.inventory_item_id
              FROM     egp_system_items_b    ESIV
                     , inv_org_parameters    IOP
                     , DOO_FULFILL_LINES_ALL DFLA
                     , egp_item_classes_vl   ICV
                     , doo_headers_all       dha
              WHERE    IOP.organization_code = (:p_org_name)
              AND      (
                         ESIV.item_number IN (:p_item)
                         OR COALESCE(:p_item, NULL) IS NULL )
              AND      ESIV.ORGANIZATION_ID       = IOP.ORGANIZATION_ID
              AND      ICV.ITEM_CLASS_CODE        ='Finished_Good'
              AND      ESIV.ITEM_CATALOG_GROUP_ID = ICV.ITEM_CLASS_ID
              AND      DFLA.INVENTORY_ITEM_ID     = ESIV.INVENTORY_ITEM_ID
              AND      DFLA.FULFILL_ORG_ID        = ESIV.ORGANIZATION_ID
              AND      DHA.HEADER_ID              = DFLA.HEADER_ID
              AND      DHA.SUBMITTED_FLAG         ='Y'
              AND      DFLA.ACTUAL_SHIP_DATE IS NULL
              AND      DFLA.CANCELED_QTY IS NULL
              GROUP BY ESIV.item_number
                     , ESIV.inventory_item_id )
   , SO_demand AS
     (
              SELECT
                       /*+ MATERIALIZE */
                       SUM(DEMAND_QUANTITY) DEMAND_QUANTITY
                     , DEMAND_SOURCE_HEADER_NUMBER
                     , inventory_item_id
                     , organization_id
                     , DEMAND_SOURCE_TYPE_NAME
              FROM     inv_reservations_demand_v
              WHERE    DEMAND_SOURCE_TYPE_ID = 2
              AND      (
                         item_name IN (:p_item)
                         OR COALESCE(:p_item, NULL) IS NULL )
              AND      organization_code = (:p_org_name)
              GROUP BY DEMAND_SOURCE_HEADER_NUMBER
                     , inventory_item_id
                     , organization_id
                     , DEMAND_SOURCE_TYPE_NAME )
   , valid_demand_orders AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   DISTINCT              dha.order_number
            FROM   doo_lines_all         dla
                 , doo_fulfill_lines_all dfla
                 , doo_statuses_vl       dsv
                 , doo_headers_all       dha
                 , ORG_NAMES             inv
            WHERE  dla.line_id           = dfla.line_id
            AND    dha.header_id         = dla.header_id
            AND    dsv.status_code       = dfla.status_code
            AND    dfla.fulfill_org_id   = inv.organization_id
            AND    inv.organization_code = (:p_org_name)
            AND    NOT EXISTS
                   (
                          SELECT
                                 1
                          FROM   SHIPPED_ORDERS SO
                          WHERE  SO.header_id = dla.header_id )
            AND    NOT EXISTS
                   (
                          SELECT
                                 1
                          FROM   CLosed_Order CO
                          WHERE  CO.header_id = dla.header_id )
            AND    EXISTS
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
                          AND    dfla.schedule_ship_date IS NOT NULL
                          AND    dfla.actual_ship_date IS NULL
                          AND    dfla.fulfill_org_id   = inv.organization_id
                          AND    inv.organization_code = (:p_org_name)
                          AND    dla_check.open_flag   = 'Y' ) )
   , Freight_terms AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   MXM.TARGET_VALUE
                 , RL.MEANING
            FROM   MSC_XREF_MAPPING MXM
                 , RCS_LOOKUPS      RL
            WHERE  MXM.Entity_Name = 'WSH_FREIGHT_CHARGE_TERMS'
            AND    RL.LOOKUP_CODE  = MXM.SOURCE_VALUE
            AND    RL.LOOKUP_TYPE  = 'WSH_FREIGHT_CHARGE_TERMS' )
   , Region_Value AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   DESCRIPTION
                 , FLEX_VALUE
            FROM   FND_FLEX_VALUES_VL
            WHERE  VALUE_CATEGORY = 'REGION' )
   , Main_SO AS
     (
                  SELECT
                               inv.organization_code
                             , INV.CODE_NAME
                             , esib.item_number item_name
                             , esib.description
                             , esib.primary_uom_code
                             , ioqd.onhand_qty onhand_quantity
                             , NULL            onhold
                             , dha.order_number
                             , dha.customer_po_number po_number
                             , RV.DESCRIPTION         region
                             , hps.party_site_name    ship_to_site_name
                             , hzl.city
                             , hzl.state
                             , dsv.display_name                                                                     line_status
                             , TRUNC(FROM_TZ(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') schedule_ship_date
                             , MXM.MEANING                                                                          freight_terms_code
                             , dfla.request_arrival_date                                                            request_arrival_date
                             , 0                                                                                    inbound
                             , NVL(irdv.DEMAND_QUANTITY, 0)                                                         outbound
                             , NVL(ioqd.onhand_qty, 0)                                                              Available_qty
                             , irdv.DEMAND_SOURCE_TYPE_NAME                                                         document_type
                             , NULL                                                                                 AS supply_date
                             , TRUNC(FROM_TZ(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') AS Date_order
                             , 2                                                                                    sort_order
                  FROM         doo_headers_all                                                                      dha
                             , doo_headers_eff_b                                                                    dhe
                             , doo_lines_all                                                                        dla
                             , egp_system_items_v                                                                   esib
                             , doo_fulfill_lines_all                                                                dfla
                             , Line_Status                                                                          dsv
                             , doo_order_addresses                                                                  doa
                             , hz_party_sites                                                                       hps
                             , hz_locations                                                                         hzl
                             , hz_cust_acct_sites_all                                                               hcas
                             , hz_cust_site_uses_all                                                                hcsua
                             , ORG_NAMES                                                                            inv
                             , onhand                                                                               ioqd
                             , SO_demand                                                                            irdv
                             , Freight_terms                                                                        MXM
                             , Region_Value                                                                         RV
                  WHERE EXISTS
                               (
                                      SELECT
                                             1
                                      FROM   SO_ITEMS SI
                                      WHERE  SI.inventory_item_id = esib.inventory_item_id )
                  AND          EXISTS
                               (
                                      SELECT
                                             1
                                      FROM   valid_demand_orders VDO
                                      WHERE  VDO.order_number = dha.order_number )
                  AND          dha.header_id                                                                        = dhe.header_id
                  AND          dha.open_flag                                                                        = 'Y'
                  AND          dha.submitted_flag                                                                   = 'Y'
                  AND          dha.status_code                                                                      <> 'CANCELED'
                  AND          dhe.context_code                                                                     = 'Generic_Header'
                  AND          dha.header_id                                                                        = dla.header_id
                  AND          dla.open_flag                                                                        = 'Y'
                  AND          dla.line_id                                                                          = dfla.line_id
                  AND          dsv.status_code                                                                      = dfla.status_code
                  AND          dla.inventory_item_id                                                                = esib.inventory_item_id
                  AND          dfla.fulfill_org_id                                                                  = esib.organization_id
                  AND          dha.header_id                                                                        = doa.header_id
                  AND          doa.address_use_type                                                                 = 'SHIP_TO'
                  AND          doa.party_site_id                                                                    = hps.party_site_id
                  AND          hps.location_id                                                                      = hzl.location_id
                  AND          hps.party_site_id                                                                    = hcas.party_site_id
                  AND          hcas.cust_acct_site_id                                                               = hcsua.cust_acct_site_id
                  AND          hcsua.site_use_code                                                                  = 'SHIP_TO'
                  AND          dfla.fulfill_org_id                                                                  = inv.organization_id
                  AND          esib.inventory_item_id                                                               = ioqd.inventory_item_id
                  AND          dfla.fulfill_org_id                                                                  = ioqd.organization_id
                  AND          esib.inventory_item_id                                                               = irdv.inventory_item_id
                  AND          esib.organization_id                                                                 = irdv.organization_id
                  AND          irdv.DEMAND_SOURCE_HEADER_NUMBER                                                     = dha.order_number
                  AND          DFLA.FREIGHT_TERMS_CODE                                                              = MXM.TARGET_VALUE(+)
                  AND          hcsua.ATTRIBUTE3                                                                     = RV.FLEX_VALUE(   +)
                  AND          dsv.display_name                                                                     != 'Closed'
                  AND          TRUNC(FROM_TZ(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= NVL(:p_schedule_ship_date_from, TRUNC(FROM_TZ(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
                  AND          TRUNC(FROM_TZ(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= NVL(:p_schedule_ship_date_to, TRUNC(FROM_TZ(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
                  AND          (
                                 esib.item_number IN (:p_item)
                                 OR COALESCE(:p_item, NULL) IS NULL )
                  AND          inv.organization_code = (:p_org_name) )
   , Main_WO AS
     (
                  SELECT
                               mp.organization_code
                             , mp.organization_code
                               ||' - '
                               ||MP.ORGANIZATION_NAME CODE_NAME
                             , msi.item_name
                             , msi.description
                             , msi.uom_code AS primary_uom_code
                             , NULL         onhand_quantity
                             , NULL         onhold
                             , ms.ORDER_NUMBER
                             , NULL                  po_number
                             , NULL                  region
                             , NULL                  ship_to_site_name
                             , NULL                  city
                             , NULL                  state
                             , NULL                  line_status
                             , NULL                  schedule_ship_date
                             , NULL                  freight_terms_code
                             , NULL                  request_arrival_date
                             , ms.new_order_quantity inbound-- Comment as this was picking Demand WO(KY1101159- partial WO--Item- 741-4000)
                               -- , ms.START_QUANTITY            inbound
                             , 0                            outbound
                             , NVL(ioqd.onhand_qty, 0)      Available_qty
                             , 'Work order'                 document_type
                             , WWOB.PLANNED_COMPLETION_DATE supply_date
                             , WWOB.PLANNED_COMPLETION_DATE AS Date_order
                             , 2                            sort_order
                  FROM         msc_supplies                 ms
                             , msc_parameters               mp
                             , msc_system_items             msi
                             , MSI_onhand                   ioqd
                             , wie_work_orders_b            WWOB
                  WHERE EXISTS
                               (
                                      SELECT
                                             1
                                      FROM   SO_ITEMS SI
                                      WHERE  SI.item_number = MSI.item_name )
                  AND          ms.order_number = WWOB.work_order_number(+)
                  AND          WWOB.ACTUAL_COMPLETION_DATE IS NULL
                  AND          ms.organization_id   = mp.organization_id
                  AND          MS.plan_id           = -1
                  AND          ms.plan_id           = msi.plan_id
                  AND          ms.organization_id   = msi.organization_id
                  AND          ms.inventory_item_id = msi.inventory_item_id
                  AND          ms.uom_code          = msi.uom_code
                  AND          msi.item_name        = ioqd.item_number(      +)
                  AND          MP.organization_code = ioqd.organization_code(+)
                  AND          ms.order_type IN ('3'
                                               , '7')
                  AND          TRUNC(FROM_TZ(CAST(WWOB.PLANNED_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= NVL(:p_schedule_ship_date_from, TRUNC(FROM_TZ(CAST(WWOB.PLANNED_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
                  AND          TRUNC(FROM_TZ(CAST(WWOB.PLANNED_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= NVL(:p_schedule_ship_date_to, TRUNC(FROM_TZ(CAST(WWOB.PLANNED_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
                  AND          (
                                 msi.item_name IN (:p_item)
                                 OR COALESCE(:p_item, NULL) IS NULL )
                  AND          mp.organization_code = (:p_org_name) )
/* SELECT
inv.organization_code
, INV.CODE_NAME
, esib.item_number item_name
, esib.description
, esib.primary_uom_code
FROM         egp_system_items_v esib
, ORG_NAMES          inv
WHERE EXISTS
(
SELECT
1
FROM   SO_ITEMS SI
WHERE  SI.inventory_item_id = esib.inventory_item_id )
AND          esib.organization_id   = inv.organization_id
AND          (
esib.item_number IN (:p_item)
OR COALESCE(:p_item, NULL) IS NULL )
AND          inv.organization_code = (:p_org_name) */
SELECT
         /*+ MATERIALIZE */
         DISTINCT ESIV.item_number
       , ESIV.inventory_item_id
       , dha.order_number
       , DFLA.ACTUAL_SHIP_DATE
       , DFLA.CANCELED_QTY
	   , dfla.status_code
FROM     egp_system_items_b    ESIV
       , inv_org_parameters    IOP
       , DOO_FULFILL_LINES_ALL DFLA
       , egp_item_classes_vl   ICV
       , doo_headers_all       dha
WHERE    IOP.organization_code = (:p_org_name)
AND      (
           ESIV.item_number IN (:p_item)
           OR COALESCE(:p_item, NULL) IS NULL )
AND      ESIV.ORGANIZATION_ID       = IOP.ORGANIZATION_ID
AND      ICV.ITEM_CLASS_CODE        ='Finished_Good'
AND      ESIV.ITEM_CATALOG_GROUP_ID = ICV.ITEM_CLASS_ID
AND      DFLA.INVENTORY_ITEM_ID     = ESIV.INVENTORY_ITEM_ID
AND      DFLA.FULFILL_ORG_ID        = ESIV.ORGANIZATION_ID
AND      DHA.HEADER_ID              = DFLA.HEADER_ID
AND      DHA.SUBMITTED_FLAG         ='Y'
AND      DFLA.ACTUAL_SHIP_DATE IS NULL
AND      DFLA.CANCELED_QTY IS NULL
GROUP BY ESIV.item_number
       , ESIV.inventory_item_id
       , dha.order_number
       , DFLA.ACTUAL_SHIP_DATE
       , DFLA.CANCELED_QTY
	   , DFLA.status_code
order by 1