-- ============================================================
-- REPORT  : Onhand Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, DOO_STATUSES_VL, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_V, FND_FLEX_VALUES, FND_FLEX_VALUES_TL, FND_VS_VALUE_SETS, FND_VS_VALUES_VL, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTY_SITES, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_RESERVATIONS_DEMAND_V, MSC_PARAMETERS, MSC_SR_LOOKUP_VALUES_TL, MSC_SUPPLIES, MSC_SYSTEM_ITEMS
-- PARAMS  : :P_CSR, :P_ORG_NAME, :P_SCHEDULE_SHIP_DATE_FROM, :P_SCHEDULE_SHIP_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 833.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : onhand, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===================================================================================================*
|                   	  Open Order Item Availability Report                	                     |
|--------------------------------------------------------------------------------------------------- |
|                           		MODIFICATION LOG                                         		 |
|--------------------------------------------------------------------------------------------------- |
|   Date         		|   Author          |   Description                    						 |
|--------------------- |------------------ |-------------------------------------------------------- |
|  16 March 2026    		| Chinmayee K      | Creation of the report as per the   spec document	 |
*===================================================================================================*
*/
WITH attribute_description AS
     (
            SELECT
                   vb.value
                 , vb.description
                 , vs.value_set_code
            FROM   fnd_vs_value_sets vs
                 , fnd_vs_values_vl  vb
            WHERE  1               = 1
            AND    vs.value_set_id = vb.value_set_id
            AND    vb.enabled_flag = 'Y' )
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
                       -- AND      (
                       -- esib.item_number IN (:p_item)
                       -- OR COALESCE (:p_item,NULL) IS NULL )
              AND      (
                         inv.organization_code = (:p_org_name) )
              GROUP BY IODL.inventory_item_id
                     , IODL.organization_id
                     , inv.organization_code
                     , ESIB.item_number )
   , onhand AS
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
   , onhand1 AS
     (
              SELECT
                       inventory_item_id
                     , organization_id
                     , SUM(nvl(transaction_quantity, 0)) onhand_qty
              FROM     inv_onhand_quantities_detail
              GROUP BY inventory_item_id
                     , organization_id )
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
                       -- AND      (
                       -- item_name IN (:p_item)
                       -- OR COALESCE (:p_item,NULL) IS NULL )
              GROUP BY DEMAND_SOURCE_HEADER_NUMBER
                     , inventory_item_id
                     , organization_id
                     , DEMAND_SOURCE_TYPE_NAME )
   , supply AS
     (
              SELECT
                       item_name
                     , organization_code
                     , order_type
                     , ship_date
                     , SUM(nvl(order_quantity, 0)) order_quantity
              FROM     (
                              SELECT
                                     esib.item_number item_name
                                   , iop.organization_code
                                   , 'Work Order'                                                                             order_type
                                   , ( wob.planned_start_quantity - nvl(wob.completed_quantity, 0) )                          order_quantity
                                   , trunc(from_tz(CAST(wob.planned_completion_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') ship_date
                              FROM   wie_work_orders_b                                                                        wob
                                   , wie_wo_statuses_vl                                                                       wst
                                   , inv_org_parameters                                                                       iop
                                   , egp_system_items_b                                                                       esib
                              WHERE  wob.organization_id      = iop.organization_id
                              AND    wob.inventory_item_id    = esib.inventory_item_id
                              AND    wob.organization_id      = esib.organization_id
                              AND    wob.work_order_status_id = wst.wo_status_id
                              AND    wst.wo_status_name NOT IN ( 'Canceled'
                                                               , 'Closed'
                                                               , 'Completed'
                                                               , 'Aborted' )
                              
                              UNION ALL
                              
                              SELECT
                                     ms.item_name
                                   , ms.organization_code
                                   , ms.demand_source_type_name                                               order_type
                                   , ms.demand_quantity                                                       order_quantity
                                   , trunc(from_tz(CAST(ms.due_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') ship_date
                              FROM   inv_reservations_demand_v                                                ms
                              WHERE  1                          = 1
                              AND    ms.demand_source_type_name = 'Sales order'---salesorder type
                       )
                       /*where 1=1
                       		AND item_name='714-5000'
                       		AND organization_code='KY110'*/
              GROUP BY item_name
                     , organization_code
                     , order_type
                     , ship_date )
   , Main_WO AS
     (
            SELECT
                   ms.ORDER_NUMBER
                 , NULL AS customer_po_number
                   -- , WWOB.PLANNED_COMPLETION_DATE AS schedule_ship_date
                 , to_char(from_tz(CAST(WWOB.PLANNED_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'YYYY/MM/DD') AS schedule_ship_date
                 , NULL                                                                                                      AS ship_to_site_name
                 , NULL                                                                                                      AS region
                 , NULL                                                                                                      AS corporate_customer
                 , NULL                                                                                                      AS csr
                 , NULL                                                                                                      AS sales_channel
                 , NULL                                                                                                      AS department
                 , mp.organization_code
                   ||' - '
                   ||MP.ORGANIZATION_NAME CODE_NAME
                 , msi.item_name          AS item_number
                 , msi.description
                 , NULL                                                                        AS attribute_char1
                 , NULL                                                                        AS dpg
                 , NULL                                                                        AS brand_code
                 , ms.new_order_quantity                                                       AS ordered_qty
                 , NULL                                                                        AS freight_terms
                 , CAST(NULL AS NUMBER)                                                        AS shorted_units
                 , nvl(ioqd.onhand_qty,0)                                                      AS onhand_quantity
                 , ms.new_order_quantity                                                       AS inbound
                 , 'Work order'                                                                AS document_type
                 , ( nvl(ioqd.onhand_qty, 0) )       + ( nvl(ms.new_order_quantity, 0) )       available
                 , ( nvl(ms.new_order_quantity, 0) ) /nullif( nvl(ms.new_order_quantity,0) ,0) fill_rate
                   ----------
            FROM   msc_supplies ms
                   -- , fnd_lookup_values_tl         fnd
                 , msc_parameters    mp
                 , msc_system_items  msi
                 , MSI_onhand        ioqd
                 , wie_work_orders_b WWOB
            WHERE  1               = 1
            AND    ms.order_number = WWOB.work_order_number(+)
            AND    WWOB.ACTUAL_COMPLETION_DATE is null
            AND    ms.organization_id   = mp.organization_id
            AND    MS.plan_id           =-1
            AND    ms.plan_id           = msi.plan_id
            AND    ms.organization_id   = msi.organization_id
            AND    ms.inventory_item_id = msi.inventory_item_id
            AND    ms.uom_code          = msi.uom_code
            AND    msi.item_name        = ioqd.item_number(       +)
            AND    MP.organization_code = ioqd.organization_code( +)
            AND    order_type           = '3'
                   ---
            AND    trunc(from_tz(CAST(WWOB.PLANNED_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= nvl(:p_schedule_ship_date_from, trunc(from_tz(CAST(WWOB.PLANNED_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
            AND    trunc(from_tz(CAST(WWOB.PLANNED_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_schedule_ship_date_to, trunc(from_tz(CAST(WWOB.PLANNED_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
            AND    (
                     mp.organization_code IN (:p_org_name) ) )
   , Main_SO AS
     (
            SELECT
                   dha.order_number
                 , dha.customer_po_number
                 , to_char(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'YYYY/MM/DD') schedule_ship_date
                 , hps.party_site_number
                   ||' - '
                   ||hps.party_site_name ship_to_site_name
                 , hcsua.attribute3
                   ||' - '
                   ||reg.description region
                 , hcsua.attribute_number2
                   ||' - '
                   ||cor.description corporate_customer
                 , dhe.attribute_char3
                   ||' - '
                   ||cs.description  csr
                 , sales.description sales_channel
                 , dep.description   department
                 , (
                     CASE
                     WHEN
                       inv.organization_code IS NOT NULL
                     THEN
                       ( inv.organization_code
                       ||' - '
                       ||hro.name )
                     ELSE
                       ''
                     END ) organization_code
                 , esib.item_number
                 , esib.description
                 , egf.attribute_char1
                 , ( dpg.value
                   ||' - '
                   ||dpg.description ) dpg
                 , ( brand.value
                   ||' - '
                   ||brand.description ) brand_code
                 , dfla.ordered_qty
                 , ft.meaning               freight_terms
                 , nvl(dfla.canceled_qty,0) shorted_units
                 , nvl(ioqd.onhand_qty ,0)  onhand_quantity
                   -- , nvl(su.DEMAND_QUANTITY,0) inbound
                   -- , su.DEMAND_SOURCE_TYPE_NAME document_type
                   -- , ( nvl(ioqd.onhand_qty, 0) ) - ( nvl(dfla.ordered_qty, 0) + nvl(su.DEMAND_QUANTITY,0) ) available
                 , ( nvl(dfla.ordered_qty, 0) - nvl(dfla.canceled_qty, 0) ) /nullif( nvl(dfla.ordered_qty,0) ,0) fill_rate
                 , esib.organization_id
                 , esib.inventory_item_id
            FROM   doo_headers_all        dha
                 , doo_headers_eff_b      dhe
                 , doo_lines_all          dla
                 , egp_system_items_v     esib
                 , ego_item_eff_b         egf
                 , doo_fulfill_lines_all  dfla
                 , doo_statuses_vl        dsv
                 , doo_order_addresses    doa
                 , hz_party_sites         hps
                 , hz_cust_acct_sites_all hcas
                 , hz_cust_site_uses_all  hcsua
                 , (
                          SELECT
                                 ffv.flex_value
                               , ffvt.description
                          FROM   fnd_flex_value_sets ffvs
                               , fnd_flex_values     ffv
                               , fnd_flex_values_tl  ffvt
                          WHERE  ffv.flex_value_id        = ffvt.flex_value_id
                          AND    ffv.flex_value_set_id    = ffvs.flex_value_set_id
                          AND    ffvt.language            = 'US'
                          AND    ffvs.flex_value_set_name = 'SALES_CHANNEL'
                          AND    ffv.enabled_flag         = 'Y' ) sales
                 , (
                          SELECT
                                 ds.value
                               , ds.description
                          FROM   attribute_description ds
                          WHERE  1                 = 1
                          AND    ds.value_set_code = 'CORPORATE_CUSTOMER' ) cor
                 , (
                          SELECT
                                 ds.value
                               , ds.description
                          FROM   attribute_description ds
                          WHERE  1                 = 1
                          AND    ds.value_set_code = 'CSR_CODE' ) cs
                 , (
                          SELECT
                                 ds.value
                               , ds.description
                          FROM   attribute_description ds
                          WHERE  1                 = 1
                          AND    ds.value_set_code = 'REGION' ) reg
                 , (
                          SELECT
                                 ds.value
                               , ds.description
                          FROM   attribute_description ds
                          WHERE  1                 = 1
                          AND    ds.value_set_code = 'GL_COA_DEPT' ) dep
                 , (
                          SELECT
                                 ds.value
                               , ds.description
                          FROM   attribute_description ds
                          WHERE  1                 = 1
                          AND    ds.value_set_code = 'KCO DPG' ) dpg
                 , (
                          SELECT
                                 ds.value
                               , ds.description
                          FROM   attribute_description ds
                          WHERE  1                 = 1
                          AND    ds.value_set_code = 'KCO Formula Brands' ) brand
                 , (
                          SELECT
                                 sr.meaning
                               , sr.lookup_code
                          FROM   msc_sr_lookup_values_tl sr
                          WHERE  sr.lookup_type = 'WSH_FREIGHT_CHARGE_TERMS' ) ft
                 , inv_org_parameters                                          inv
                 , hr_organization_units                                       hro
                 , onhand                                                      ioqd
                   -- , supply su
                 -- , SO_demand su
            WHERE  1             = 1
            AND    dha.header_id = dhe.header_id
                   --AND dha.open_flag = 'Y'
            AND    dha.submitted_flag = 'Y'
            AND    dha.status_code NOT IN ( 'CANCELED'
                                          , 'CLOSED'
                                          , 'DOO_DRAFT' )
            AND    dha.order_type_code NOT IN ( 'RETURN'
                                              , 'BILL_ONLY' )
            AND    dhe.context_code = 'Generic_Header' ----context code mentioned in  spec document
            AND    dha.header_id    = dla.header_id
                   --AND dla.open_flag = 'Y'
            AND    dla.status_code NOT IN ( 'CANCELED'
                                          , 'CLOSED' )
            AND    dla.line_id     = dfla.line_id
            AND    dsv.status_code = dfla.status_code
            AND    NOT EXISTS
                   (
                          SELECT
                                 1
                          FROM   doo_fulfill_lines_all dfla_shipped
                          WHERE  dfla_shipped.header_id = dha.header_id
                                 --AND dfla_shipped.line_id = dla.line_id
                          AND    dfla_shipped.status_code IN ( 'SHIPPED' ) )
            AND    dfla.status_code NOT IN ( 'CANCELED'
                                           , 'CLOSED'
                                           , 'CANCEL_PENDING'
                                           , 'DOO_CANCEL_REQUESTED' )
            AND    dfla.actual_ship_date IS NULL
            AND    dla.inventory_item_id = esib.inventory_item_id
                   -- AND    dla.inventory_organization_id = esib.organization_id
            AND    dfla.fulfill_org_id           = esib.organization_id
            AND    dla.inventory_item_id         = egf.inventory_item_id
            AND    dla.inventory_organization_id = egf.organization_id
            AND    egf.context_code              = 'Sales Attributes'
            AND    dha.header_id                 = doa.header_id
            AND    doa.address_use_type          = 'SHIP_TO' ----for ship to site name
            AND    doa.party_site_id             = hps.party_site_id
            AND    hps.party_site_id             = hcas.party_site_id
            AND    hcas.cust_acct_site_id        = hcsua.cust_acct_site_id
            AND    hcsua.site_use_code           = 'SHIP_TO' ----------for ship to site name
            AND    hcsua.attribute16             = sales.flex_value (+)
            AND    hcsua.attribute_number2       = cor.value (       +)
            AND    dhe.attribute_char3           = cs.value (        +)
            AND    hcsua.attribute3              = reg.value (       +)
            AND    hcsua.attribute15             = dep.value (       +)
            AND    egf.attribute_char1           = dpg.value (       +)
            AND    egf.attribute_char4           = brand.value (     +)
            AND    dfla.freight_terms_code       = ft.lookup_code
            AND    dfla.fulfill_org_id           = inv.organization_id (+)
            AND    inv.organization_id           = hro.organization_id (+)
            AND    esib.inventory_item_id        = ioqd.inventory_item_id
            AND    dfla.fulfill_org_id           = ioqd.organization_id
            AND    esib.inventory_item_id        = su.inventory_item_id
                   -- AND    esib.organization_id = su.organization_id
                   -- AND    dha.order_number = su.DEMAND_SOURCE_HEADER_NUMBER
                   --AND to_char(dfla.schedule_ship_date) = to_char(su.ship_date(+))
                   --AND      trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') = su.ship_date
                   --AND dha.order_number IN ( '3763670' )
                   --AND esib.item_number='714-5000'
                   --AND inv.organization_code='KY110'
                   -- AND    trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= nvl(:p_schedule_ship_date_from, trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
                   -- AND    trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_schedule_ship_date_to, trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
            AND    (
                     dhe.attribute_char3
                     ||' - '
                     ||cs.description IN ( :p_csr )
                     OR least(:p_csr) IS NULL )
            AND    (
                     inv.organization_code
                     ||' - '
                     ||hro.name IN ( :p_org_name )
                     OR least(:p_org_name) IS NULL ) )
SELECT
         *
FROM     (
                SELECT
                       *
                FROM   Main_SO
                -- UNION
                -- SELECT
                -- *
                -- FROM   Main_WO
                --
         )
order BY item_number
       , order_number
       , schedule_ship_date