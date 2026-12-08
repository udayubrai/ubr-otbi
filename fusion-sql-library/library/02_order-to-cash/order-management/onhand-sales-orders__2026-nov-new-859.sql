-- ============================================================
-- REPORT  : Onhand Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, DOO_STATUSES_VL, EGP_SYSTEM_ITEMS_B, FND_FLEX_VALUES_VL, HR_ORGANIZATION_UNITS_F_TL, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTY_SITES, INV_MATERIAL_TXNS, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_RESERVATIONS_DEMAND_V, INV_SUPPLY, MSC_PARAMETERS, MSC_SUPPLIES, MSC_SYSTEM_ITEMS, MSC_XREF_MAPPING, PO_NUMBER
-- PARAMS  : :P_ITEM, :P_ORG_NAME, :P_SCHEDULE_SHIP_DATE_FROM, :P_SCHEDULE_SHIP_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 859.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : onhand, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* =====================================================================
Critical Order by Item Report - OPTIMIZED
Syntax: Oracle (+) outer join notation only
===================================================================== */
WITH
/*+ MATERIALIZE */
-- 1. Base filters: resolve BU once, reuse everywhere
org_filter AS
(
       SELECT
              iop.organization_id
            , iop.organization_code
            , houf.name
            , iop.organization_code
              ||' - '
              ||houf.name AS code_name
       FROM   inv_org_parameters iop
            , hr_organization_units_f_tl houf
       WHERE  houf.organization_id (+) = iop.organization_id
       AND    houf.language (+) = userenv('LANG')
       AND    houf.effective_start_date (+) <= sysdate
       AND    houf.effective_end_date (+) >= sysdate
       AND    iop.organization_code = :p_org_name ),
-- 2. Item filter: materialize valid items for this BU
item_filter AS
(
       SELECT
              esib.inventory_item_id
            , esib.organization_id
            , esib.item_number
            , esib.description
            , esib.primary_uom_code
       FROM   egp_system_items_b esib
       WHERE  esib.organization_id =
              (
                     SELECT
                            organization_id
                     FROM   org_filter)
       AND    (
                esib.item_number IN (:p_item)
                OR :p_item IS NULL) ),
-- 3. Onhand: single pass with conditional aggregation
onhand_base AS
(
         SELECT
                  inventory_item_id
                , organization_id
                , SUM(
                    CASE
                    WHEN
                      subinventory_code != 'UNAVAIL'
                    THEN
                      nvl(primary_transaction_quantity, 0)
                    ELSE
                      0
                    END) AS onhand_qty
                , SUM(
                    CASE
                    WHEN
                      subinventory_code = 'UNAVAIL'
                    THEN
                      nvl(primary_transaction_quantity, 0)
                    ELSE
                      0
                    END) AS onhold_qty
         FROM     inv_onhand_quantities_detail
         WHERE    organization_id =
                  (
                         SELECT
                                organization_id
                         FROM   org_filter)
         AND      (
                    :p_item IS NULL
                    OR inventory_item_id IN
                    (
                           SELECT
                                  inventory_item_id
                           FROM   item_filter))
         GROUP BY inventory_item_id
                , organization_id ),
-- 4. Status lookup
line_status AS
(
       SELECT
              status_code
            , display_name
       FROM   doo_statuses_vl
       WHERE  orchestration_application_id = 10008 ),
-- 5. Exclude shipped/closed orders using NOT EXISTS (avoids NULL issues with NOT IN)
shipped_headers AS
(
                SELECT DISTINCT
                                dla.header_id
                FROM            doo_lines_all dla
                              , doo_fulfill_lines_all dfla
                              , line_status dsv
                WHERE           dfla.line_id = dla.line_id
                AND             dsv.status_code = dfla.status_code
                AND             dfla.fulfill_org_id =
                                (
                                       SELECT
                                              organization_id
                                       FROM   org_filter)
                AND             dsv.display_name = 'Shipped'
                AND             dla.open_flag = 'Y' ),
closed_headers AS
(
                SELECT DISTINCT
                                dla.header_id
                FROM            doo_lines_all dla
                              , doo_fulfill_lines_all dfla
                              , line_status dsv
                WHERE           dfla.line_id = dla.line_id
                AND             dsv.status_code = dfla.status_code
                AND             dfla.fulfill_org_id =
                                (
                                       SELECT
                                              organization_id
                                       FROM   org_filter)
                AND             dsv.display_name = 'Closed'
                AND             dla.open_flag = 'Y' ),
-- 6. Valid demand orders: inner joins + anti-semi-joins
valid_demand_orders AS
(
                SELECT DISTINCT
                                dha.order_number
                FROM            doo_headers_all dha
                              , doo_lines_all dla
                              , doo_fulfill_lines_all dfla
                              , line_status dsv
                WHERE           dla.header_id = dha.header_id
                AND             dfla.line_id = dla.line_id
                AND             dsv.status_code = dfla.status_code
                AND             dfla.fulfill_org_id =
                                (
                                       SELECT
                                              organization_id
                                       FROM   org_filter)
                AND             dha.open_flag = 'Y'
                AND             dha.submitted_flag = 'Y'
                AND             dha.status_code <> 'CANCELED'
                AND             dsv.display_name NOT IN ('Shipped'
                                                       , 'Closed')
                AND             NOT EXISTS
                                (
                                       SELECT
                                              1
                                       FROM   shipped_headers sh
                                       WHERE  sh.header_id = dha.header_id)
                AND             NOT EXISTS
                                (
                                       SELECT
                                              1
                                       FROM   closed_headers ch
                                       WHERE  ch.header_id = dha.header_id)
                AND             EXISTS
                                (
                                       SELECT
                                              1
                                       FROM   doo_lines_all dla2
                                            , doo_fulfill_lines_all dfla2
                                            , line_status dsv2
                                       WHERE  dla2.header_id = dha.header_id
                                       AND    dfla2.line_id = dla2.line_id
                                       AND    dsv2.status_code = dfla2.status_code
                                       AND    dfla2.fulfill_org_id =
                                              (
                                                     SELECT
                                                            organization_id
                                                     FROM   org_filter)
                                       AND    dfla2.schedule_ship_date IS NOT NULL
                                       AND    dfla2.actual_ship_date IS NULL
                                       AND    dla2.open_flag = 'Y' ) ),
-- 7. Demand CTEs: pre-aggregated by type
so_demand AS
(
         SELECT
                  SUM(demand_quantity) AS demand_quantity
                , demand_source_header_number
                , inventory_item_id
                , organization_id
                , demand_source_type_name
         FROM     inv_reservations_demand_v
         WHERE    organization_id =
                  (
                         SELECT
                                organization_id
                         FROM   org_filter)
         AND      demand_source_type_id = 2
         AND      (
                    :p_item IS NULL
                    OR inventory_item_id IN
                    (
                           SELECT
                                  inventory_item_id
                           FROM   item_filter))
         GROUP BY demand_source_header_number
                , inventory_item_id
                , organization_id
                , demand_source_type_name ),
to_demand AS
(
         SELECT
                  SUM(demand_quantity) AS demand_quantity
                , demand_source_header_number
                , inventory_item_id
                , organization_id
                , demand_source_type_name
         FROM     inv_reservations_demand_v
         WHERE    organization_id =
                  (
                         SELECT
                                organization_id
                         FROM   org_filter)
         AND      demand_source_type_id = 10
         AND      (
                    :p_item IS NULL
                    OR inventory_item_id IN
                    (
                           SELECT
                                  inventory_item_id
                           FROM   item_filter))
         GROUP BY demand_source_header_number
                , inventory_item_id
                , organization_id
                , demand_source_type_name ),
-- 8. Lookups
freight_terms AS
(
       SELECT
              mxm.target_value
            , rl.meaning
       FROM   msc_xref_mapping mxm
            , rcs_lookups rl
       WHERE  rl.lookup_code = mxm.source_value
       AND    mxm.entity_name = 'WSH_FREIGHT_CHARGE_TERMS'
       AND    rl.lookup_type = 'WSH_FREIGHT_CHARGE_TERMS' ),
region_value AS
(
       SELECT
              description
            , flex_value
       FROM   fnd_flex_values_vl
       WHERE  value_category = 'REGION' ),
-- 9. MAIN_SO: Sales Orders
main_so AS
(
       SELECT
              inv.organization_code
            , inv.code_name
            , esib.item_number AS item_name
            , esib.description
            , esib.primary_uom_code
            , oh.onhand_qty AS onhand_quantity
            , NULL AS onhold
            , dha.order_number
            , dha.customer_po_number AS po_number
            , rv.description AS region
            , hps.party_site_name AS ship_to_site_name
            , hzl.city
            , hzl.state
            , dsv.display_name AS line_status
            , CAST(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE) AS schedule_ship_date
            , mxm.meaning AS freight_terms_code
            , dfla.request_arrival_date
            , 0 AS inbound
            , nvl(irdv.demand_quantity, 0) AS outbound
            , nvl(oh.onhand_qty, 0) AS available_qty
            , irdv.demand_source_type_name AS document_type
            , NULL AS supply_date
            , CAST(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE) AS date_order
            , 2 AS sort_order
       FROM   doo_headers_all dha
            , doo_headers_eff_b dhe
            , doo_lines_all dla
            , doo_fulfill_lines_all dfla
            , line_status dsv
            , item_filter esib
            , org_filter inv
            , onhand_base oh
            , so_demand irdv
            , doo_order_addresses doa
            , hz_party_sites hps
            , hz_locations hzl
            , hz_cust_acct_sites_all hcas
            , hz_cust_site_uses_all hcsua
            , freight_terms mxm
            , region_value rv
       WHERE  dhe.header_id = dha.header_id
       AND    dhe.context_code = 'Generic_Header'
       AND    dla.header_id = dha.header_id
       AND    dla.open_flag = 'Y'
       AND    dfla.line_id = dla.line_id
       AND    dfla.fulfill_org_id = inv.organization_id
       AND    dfla.schedule_ship_date >= CAST(from_tz(CAST(nvl(:p_schedule_ship_date_from, dfla.schedule_ship_date) AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE)
       AND    dfla.schedule_ship_date <= CAST(from_tz(CAST(nvl(:p_schedule_ship_date_to, dfla.schedule_ship_date) AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE)
       AND    dsv.status_code = dfla.status_code
       AND    dsv.display_name != 'Closed'
       AND    esib.inventory_item_id = dla.inventory_item_id
       AND    inv.organization_id = dfla.fulfill_org_id
       AND    oh.inventory_item_id (+) = esib.inventory_item_id
       AND    oh.organization_id (+) = esib.organization_id
       AND    irdv.inventory_item_id (+) = esib.inventory_item_id
       AND    irdv.organization_id (+) = esib.organization_id
       AND    irdv.demand_source_header_number (+) = dha.order_number
       AND    doa.header_id (+) = dha.header_id
       AND    doa.address_use_type (+) = 'SHIP_TO'
       AND    hps.party_site_id (+) = doa.party_site_id
       AND    hzl.location_id (+) = hps.location_id
       AND    hcas.party_site_id (+) = hps.party_site_id
       AND    hcsua.cust_acct_site_id (+) = hcas.cust_acct_site_id
       AND    hcsua.site_use_code (+) = 'SHIP_TO'
       AND    mxm.target_value (+) = dfla.freight_terms_code
       AND    rv.flex_value (+) = hcsua.attribute3
       AND    dha.open_flag = 'Y'
       AND    dha.submitted_flag = 'Y'
       AND    dha.status_code <> 'CANCELED'
       AND    EXISTS
              (
                     SELECT
                            1
                     FROM   valid_demand_orders vdo
                     WHERE  vdo.order_number = dha.order_number) ),
-- 10. MAIN_WO: Work Orders
main_wo AS
(
       SELECT
              mp.organization_code
            , mp.organization_code
              ||' - '
              ||mp.organization_name AS code_name
            , msi.item_name
            , msi.description
            , msi.uom_code AS primary_uom_code
            , NULL AS onhand_quantity
            , NULL AS onhold
            , ms.order_number
            , NULL AS po_number
            , NULL AS region
            , NULL AS ship_to_site_name
            , NULL AS city
            , NULL AS state
            , NULL AS line_status
            , NULL AS schedule_ship_date
            , NULL AS freight_terms_code
            , NULL AS request_arrival_date
            , ms.start_quantity AS inbound
            , 0 AS outbound
            , nvl(oh.onhand_qty, 0) AS available_qty
            , 'Work order' AS document_type
            , wwob.planned_completion_date AS supply_date
            , wwob.planned_completion_date AS date_order
            , 2 AS sort_order
       FROM   msc_supplies ms
            , msc_parameters mp
            , msc_system_items msi
            , onhand_base oh
            , wie_work_orders_b wwob
       WHERE  ms.organization_id = mp.organization_id
       AND    mp.organization_code = :p_org_name
       AND    ms.plan_id = -1
       AND    ms.plan_id = msi.plan_id
       AND    ms.organization_id = msi.organization_id
       AND    ms.inventory_item_id = msi.inventory_item_id
       AND    ms.uom_code = msi.uom_code
       AND    oh.inventory_item_id (+) = ms.inventory_item_id
       AND    oh.organization_id (+) = ms.organization_id
       AND    ms.order_number = wwob.work_order_number (+)
       AND    wwob.actual_completion_date IS NULL
       AND    (
                :p_schedule_ship_date_from IS NULL
                OR wwob.planned_completion_date >= CAST(from_tz(CAST(:p_schedule_ship_date_from AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE)
                OR wwob.work_order_number IS NULL)
       AND    (
                :p_schedule_ship_date_to IS NULL
                OR wwob.planned_completion_date <= CAST(from_tz(CAST(:p_schedule_ship_date_to AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE)
                OR wwob.work_order_number IS NULL)
       AND    ms.order_type IN ('3'
                              , '7')
       AND    (
                :p_item IS NULL
                OR msi.item_name IN (:p_item))
       AND    EXISTS
              (
                     SELECT
                            1
                     FROM   item_filter fi
                     WHERE  fi.inventory_item_id = ms.inventory_item_id) ),
-- 11. MAIN_OH: On Hand
main_oh AS
(
       SELECT
              inv.organization_code
            , inv.code_name
            , esib.item_number AS item_name
            , esib.description
            , esib.primary_uom_code
            , oh.onhand_qty AS onhand_quantity
            , oh.onhold_qty AS onhold
            , NULL AS order_number
            , NULL AS po_number
            , NULL AS region
            , NULL AS ship_to_site_name
            , NULL AS city
            , NULL AS state
            , NULL AS line_status
            , NULL AS schedule_ship_date
            , NULL AS freight_terms_code
            , NULL AS request_arrival_date
            , 0 AS inbound
            , 0 AS outbound
            , nvl(oh.onhand_qty, 0) AS available_qty
            , 'On hand' AS document_type
            , SYSDATE AS supply_date
            , SYSDATE AS date_order
            , 1 AS sort_order
       FROM   item_filter esib
            , org_filter inv
            , onhand_base oh
       WHERE  esib.organization_id = inv.organization_id
       AND    oh.inventory_item_id (+) = esib.inventory_item_id
       AND    oh.organization_id (+) = esib.organization_id ),
-- 12. MAIN_TO: Transfer Orders
main_to AS
(
       SELECT
              inv.organization_code
            , inv.code_name
            , esib.item_number AS item_name
            , esib.description
            , esib.primary_uom_code
            , oh.onhand_qty AS onhand_quantity
            , NULL AS onhold
            , dha.order_number
            , NULL AS po_number
            , NULL AS region
            , NULL AS ship_to_site_name
            , NULL AS city
            , NULL AS state
            , dsv.display_name AS line_status
            , CAST(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE) AS schedule_ship_date
            , NULL AS freight_terms_code
            , dfla.request_arrival_date
            , 0 AS inbound
            , nvl(irdv.demand_quantity, 0) AS outbound
            , nvl(oh.onhand_qty, 0) AS available_qty
            , 'Transfer order shipment line' AS document_type
            , NULL AS supply_date
            , CAST(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE) AS date_order
            , 2 AS sort_order
       FROM   doo_headers_all dha
            , doo_lines_all dla
            , doo_fulfill_lines_all dfla
            , line_status dsv
            , item_filter esib
            , org_filter inv
            , onhand_base oh
            , to_demand irdv
       WHERE  dha.source_document_type_code = 'TO'
       AND    dha.submitted_flag = 'Y'
       AND    dha.header_id = dla.header_id
       AND    dfla.line_id = dla.line_id
       AND    dfla.fulfill_org_id = inv.organization_id
       AND    dfla.schedule_ship_date >= CAST(from_tz(CAST(nvl(:p_schedule_ship_date_from, dfla.schedule_ship_date) AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE)
       AND    dfla.schedule_ship_date <= CAST(from_tz(CAST(nvl(:p_schedule_ship_date_to, dfla.schedule_ship_date) AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE)
       AND    dsv.status_code = dfla.status_code
       AND    dsv.display_name != 'Closed'
       AND    esib.inventory_item_id = dfla.inventory_item_id
       AND    inv.organization_id = dfla.fulfill_org_id
       AND    oh.inventory_item_id (+) = esib.inventory_item_id
       AND    oh.organization_id (+) = esib.organization_id
       AND    irdv.inventory_item_id (+) = esib.inventory_item_id
       AND    irdv.organization_id (+) = esib.organization_id
       AND    irdv.demand_source_header_number (+) = dha.order_number ),
-- 13. MAIN_IT: In Transit (Material Txns)
main_it AS
(
       SELECT
              inv.organization_code
            , inv.code_name
            , esib.item_number AS item_name
            , esib.description
            , esib.primary_uom_code
            , oh.onhand_qty AS onhand_quantity
            , NULL AS onhold
            , TO_CHAR(imt.trx_source_line_id) AS order_number
            , NULL AS po_number
            , NULL AS region
            , NULL AS ship_to_site_name
            , NULL AS city
            , NULL AS state
            , NULL AS line_status
            , CAST(from_tz(CAST(imt.transaction_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE) AS schedule_ship_date
            , NULL AS freight_terms_code
            , NULL AS request_arrival_date
            , 0 AS inbound
            , nvl(imt.primary_quantity, 0) AS outbound
            , nvl(oh.onhand_qty, 0) AS available_qty
            , 'In transit shipment line' AS document_type
            , NULL AS supply_date
            , CAST(from_tz(CAST(imt.transaction_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE) AS date_order
            , 2 AS sort_order
       FROM   inv_material_txns imt
            , item_filter esib
            , org_filter inv
            , onhand_base oh
       WHERE  imt.transaction_type_id = 61
       AND    imt.organization_id = inv.organization_id
       AND    imt.inventory_item_id = esib.inventory_item_id
       AND    imt.organization_id = esib.organization_id
       AND    oh.inventory_item_id (+) = esib.inventory_item_id
       AND    oh.organization_id (+) = esib.organization_id
       AND    imt.transaction_date >= CAST(from_tz(CAST(nvl(:p_schedule_ship_date_from, imt.transaction_date) AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE)
       AND    imt.transaction_date <= CAST(from_tz(CAST(nvl(:p_schedule_ship_date_to, imt.transaction_date) AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE) ),
-- 14. MAIN_ITI: In Transit Inbound (Shipments)
main_iti AS
(
         SELECT
                  inv.organization_code
                , inv.code_name
                , esib.item_number AS item_name
                , esib.description
                , esib.primary_uom_code
                , oh.onhand_qty AS onhand_quantity
                , NULL AS onhold
                , isp.transfer_order_header_number AS order_number
                , NULL AS po_number
                , NULL AS region
                , NULL AS ship_to_site_name
                , NULL AS city
                , NULL AS state
                , NULL AS line_status
                , CAST(from_tz(CAST(isp.shipped_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE) AS schedule_ship_date
                , NULL AS freight_terms_code
                , NULL AS request_arrival_date
                , nvl(sum(isp.quantity), 0) AS inbound
                , 0 AS outbound
                , nvl(oh.onhand_qty, 0) AS available_qty
                , 'In transit shipment line' AS document_type
                , NULL AS supply_date
                , CAST(from_tz(CAST(isp.shipped_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE) AS date_order
                , 2 AS sort_order
         FROM     inv_supply isp
                , item_filter esib
                , org_filter inv
                , onhand_base oh
         WHERE    isp.supply_type_code = 'SHIPMENT'
         AND      isp.item_id = esib.inventory_item_id
         AND      isp.to_organization_id = esib.organization_id
         AND      isp.to_organization_id = inv.organization_id
         AND      oh.inventory_item_id (+) = esib.inventory_item_id
         AND      oh.organization_id (+) = esib.organization_id
         AND      isp.shipped_date >= CAST(from_tz(CAST(nvl(:p_schedule_ship_date_from, isp.shipped_date) AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE)
         AND      isp.shipped_date <= CAST(from_tz(CAST(nvl(:p_schedule_ship_date_to, isp.shipped_date) AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE)
         GROUP BY inv.organization_code
                , inv.code_name
                , esib.item_number
                , esib.description
                , esib.primary_uom_code
                , oh.onhand_qty
                , isp.transfer_order_header_number
                , isp.shipped_date
                , oh.onhand_qty ),
-- 15. MAIN_TOS: Transfer Order Supply
main_tos AS
(
       SELECT
              inv.organization_code
            , inv.code_name
            , esib.item_number AS item_name
            , esib.description
            , esib.primary_uom_code
            , oh.onhand_qty AS onhand_quantity
            , NULL AS onhold
            , isp.transfer_order_header_number AS order_number
            , NULL AS po_number
            , NULL AS region
            , NULL AS ship_to_site_name
            , NULL AS city
            , NULL AS state
            , NULL AS line_status
            , CAST(from_tz(CAST(isp.need_by_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE) AS schedule_ship_date
            , NULL AS freight_terms_code
            , NULL AS request_arrival_date
            , nvl(isp.quantity, 0) AS inbound
            , 0 AS outbound
            , nvl(oh.onhand_qty, 0) AS available_qty
            , 'Transfer order supply' AS document_type
            , NULL AS supply_date
            , CAST(from_tz(CAST(isp.need_by_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE) AS date_order
            , 2 AS sort_order
       FROM   inv_supply isp
            , item_filter esib
            , org_filter inv
            , onhand_base oh
       WHERE  isp.supply_type_code = 'TRANSFER_ORDER'
       AND    isp.item_id = esib.inventory_item_id
       AND    isp.to_organization_id = esib.organization_id
       AND    isp.to_organization_id = inv.organization_id
       AND    oh.inventory_item_id (+) = esib.inventory_item_id
       AND    oh.organization_id (+) = esib.organization_id
       AND    isp.need_by_date >= CAST(from_tz(CAST(nvl(:p_schedule_ship_date_from, isp.need_by_date) AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE)
       AND    isp.need_by_date <= CAST(from_tz(CAST(nvl(:p_schedule_ship_date_to, isp.need_by_date) AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS DATE) )
-- 16. FINAL ASSEMBLY
SELECT
         b.*
       ,
         CASE
         WHEN
           lag(b.new_qty) OVER
                               (
                                 PARTITION BY b.item_name
                                 ORDER BY b.organization_code
                                 , b.item_name
                                 , b.sort_order
                                 , b.date_order
                                 , b.order_number
                               )
           IS NULL
         THEN
           b.available_qty
         ELSE
           lag(b.new_qty) OVER
                               (
                                 PARTITION BY b.item_name
                                 ORDER BY b.organization_code
                                 , b.item_name
                                 , b.sort_order
                                 , b.date_order
                                 , b.order_number
                               )
         END AS lag_qty
FROM     (
                SELECT
                       a.*
                     , a.available_qty + SUM(a.inbound - a.outbound) OVER
                                                                          (
                                                                            PARTITION BY a.item_name
                                                                            ORDER BY a.organization_code
                                                                            , a.item_name
                                                                            , a.sort_order
                                                                            , a.date_order
                                                                            , a.order_number ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
                                                                          )
                       AS new_qty
                FROM   (
                              SELECT
                                     organization_code
                                   , code_name
                                   , item_name
                                   , description
                                   , primary_uom_code
                                   , onhand_quantity
                                   , onhold
                                   , order_number
                                   , po_number
                                   , region
                                   , ship_to_site_name
                                   , city
                                   , state
                                   , line_status
                                   , schedule_ship_date
                                   , freight_terms_code
                                   , request_arrival_date
                                   , inbound
                                   , outbound
                                   , available_qty
                                   , document_type
                                   , supply_date
                                   , date_order
                                   , sort_order
                              FROM   main_so
                              
                              UNION ALL
                              
                              SELECT
                                     organization_code
                                   , code_name
                                   , item_name
                                   , description
                                   , primary_uom_code
                                   , onhand_quantity
                                   , onhold
                                   , order_number
                                   , po_number
                                   , region
                                   , ship_to_site_name
                                   , city
                                   , state
                                   , line_status
                                   , schedule_ship_date
                                   , freight_terms_code
                                   , request_arrival_date
                                   , inbound
                                   , outbound
                                   , available_qty
                                   , document_type
                                   , supply_date
                                   , date_order
                                   , sort_order
                              FROM   main_wo
                              
                              UNION ALL
                              
                              SELECT
                                     organization_code
                                   , code_name
                                   , item_name
                                   , description
                                   , primary_uom_code
                                   , onhand_quantity
                                   , onhold
                                   , order_number
                                   , po_number
                                   , region
                                   , ship_to_site_name
                                   , city
                                   , state
                                   , line_status
                                   , schedule_ship_date
                                   , freight_terms_code
                                   , request_arrival_date
                                   , inbound
                                   , outbound
                                   , available_qty
                                   , document_type
                                   , supply_date
                                   , date_order
                                   , sort_order
                              FROM   main_oh
                              
                              UNION ALL
                              
                              SELECT
                                     organization_code
                                   , code_name
                                   , item_name
                                   , description
                                   , primary_uom_code
                                   , onhand_quantity
                                   , onhold
                                   , order_number
                                   , po_number
                                   , region
                                   , ship_to_site_name
                                   , city
                                   , state
                                   , line_status
                                   , schedule_ship_date
                                   , freight_terms_code
                                   , request_arrival_date
                                   , inbound
                                   , outbound
                                   , available_qty
                                   , document_type
                                   , supply_date
                                   , date_order
                                   , sort_order
                              FROM   main_to
                              
                              UNION ALL
                              
                              SELECT
                                     organization_code
                                   , code_name
                                   , item_name
                                   , description
                                   , primary_uom_code
                                   , onhand_quantity
                                   , onhold
                                   , order_number
                                   , po_number
                                   , region
                                   , ship_to_site_name
                                   , city
                                   , state
                                   , line_status
                                   , schedule_ship_date
                                   , freight_terms_code
                                   , request_arrival_date
                                   , inbound
                                   , outbound
                                   , available_qty
                                   , document_type
                                   , supply_date
                                   , date_order
                                   , sort_order
                              FROM   main_it
                              
                              UNION ALL
                              
                              SELECT
                                     organization_code
                                   , code_name
                                   , item_name
                                   , description
                                   , primary_uom_code
                                   , onhand_quantity
                                   , onhold
                                   , order_number
                                   , po_number
                                   , region
                                   , ship_to_site_name
                                   , city
                                   , state
                                   , line_status
                                   , schedule_ship_date
                                   , freight_terms_code
                                   , request_arrival_date
                                   , inbound
                                   , outbound
                                   , available_qty
                                   , document_type
                                   , supply_date
                                   , date_order
                                   , sort_order
                              FROM   main_iti
                              
                              UNION ALL
                              
                              SELECT
                                     organization_code
                                   , code_name
                                   , item_name
                                   , description
                                   , primary_uom_code
                                   , onhand_quantity
                                   , onhold
                                   , order_number
                                   , po_number
                                   , region
                                   , ship_to_site_name
                                   , city
                                   , state
                                   , line_status
                                   , schedule_ship_date
                                   , freight_terms_code
                                   , request_arrival_date
                                   , inbound
                                   , outbound
                                   , available_qty
                                   , document_type
                                   , supply_date
                                   , date_order
                                   , sort_order
                              FROM   main_tos ) a ) b
WHERE    (
           :p_item IS NULL
           OR b.item_name IN (:p_item))
AND      b.organization_code = :p_org_name
ORDER BY b.organization_code
       , b.item_name
       , b.sort_order
       , b.date_order
       , b.order_number;