-- ============================================================
-- REPORT  : Onhand Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, DOO_STATUSES_VL, EGP_SYSTEM_ITEMS_V, FND_FLEX_VALUES_VL, HR_ORGANIZATION_UNITS_F_TL, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTY_SITES, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_RESERVATIONS_DEMAND_V, MSC_XREF_MAPPING
-- PARAMS  : :P_SCHEDULE_SHIP_DATE_FROM, :P_SCHEDULE_SHIP_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 765.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : onhand, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH onhand AS
     (
              SELECT
                       IODL.inventory_item_id
                     , IODL.organization_id
                     , SUM(nvl(IODL.PRIMARY_TRANSACTION_QUANTITY , 0)) onhand_qty
              FROM     inv_onhand_quantities_detail                    IODL
              WHERE    1 = 1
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
              AND      esib.item_number      = '758-0026'
              AND      inv.organization_code ='KS125'
              GROUP BY IODL.inventory_item_id
                     , IODL.organization_id
                     , inv.organization_code
                     , ESIB.item_number )
   ,
     -- CTE to identify valid  orders
     valid_demand_orders AS
     (
                     SELECT DISTINCT
                                     dha.header_id
                                   , dha.order_number
                     FROM            doo_lines_all         dla
                                   , doo_fulfill_lines_all dfla
                                   , doo_statuses_vl       dsv
                                   , Doo_headers_all       DHA
                     WHERE           dla.line_id     = dfla.line_id
                     AND             DHA.header_id   = dla.header_id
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
                                                     AND             dsv_inner2.display_name NOT IN ( 'Awaiting Shipping'
                                                                                                    , 'Canceled' ) )
                                     -- At least one line must be in Awaiting Shipping
                     AND             EXISTS
                                     (
                                            SELECT
                                                   1
                                            FROM   doo_lines_all         dla_check
                                                 , doo_fulfill_lines_all dfla_check
                                                 , doo_statuses_vl       dsv_check
                                            WHERE  dla_check.header_id    = dla.header_id
                                            AND    dla_check.line_id      = dfla_check.line_id
                                            AND    dsv_check.status_code  = dfla_check.status_code
                                            AND    dsv_check.display_name = 'Awaiting Shipping'
                                            AND    dla_check.open_flag    = 'Y' ) )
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
              GROUP BY DEMAND_SOURCE_HEADER_NUMBER
                     , inventory_item_id
                     , organization_id
                     , DEMAND_SOURCE_TYPE_NAME )
SELECT 
                inv.organization_code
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
              , dsv.display_name                                                                                     line_status
              , to_char(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP),'UTC') AT TIME ZONE 'PST','YYYY/MM/DD')   schedule_ship_date
              , MXM.MEANING                                                                                          freight_terms_code
              , to_char(from_tz(CAST(dfla.request_arrival_date AS TIMESTAMP),'UTC') AT TIME ZONE 'PST','YYYY/MM/DD') request_arrival_date
              , 0                                                                                                    inbound
              , nvl(irdv.DEMAND_QUANTITY,0)                                                                          outbound
              , nvl(ioqd.onhand_qty,0)                                                                               Available_qty
              , irdv.DEMAND_SOURCE_TYPE_NAME                                                                         document_type
              , NULL                                                                                                 AS supply_date
              , dfla.schedule_ship_date                                                                              as Date_order
              , 2                                                                                                    sort_order
              , dha.open_flag
                ---
FROM            doo_headers_all        dha
              , doo_headers_eff_b      dhe
              , doo_lines_all          dla
              , egp_system_items_v     esib
              , doo_fulfill_lines_all  dfla
              , doo_statuses_vl        dsv
              , doo_order_addresses    doa
              , hz_party_sites         hps
              , hz_locations           hzl
              , hz_cust_acct_sites_all hcas
              , hz_cust_site_uses_all  hcsua
              , inv_org_parameters     inv
              , onhand                 ioqd
              , SO_demand              irdv
              , Freight_terms          MXM
              , Region_Value           RV
WHERE           1 = 1
AND             dha.order_number IN
                (
                       SELECT
                              order_number
                       FROM   valid_demand_orders )
AND             dha.header_id = dhe.header_id
                -- AND    dha.open_flag      = 'Y'
AND             dha.submitted_flag = 'Y'
AND             dha.status_code    <> 'CANCELED'
AND             dhe.context_code   = 'Generic_Header' ----context code mentioned in  spec document
AND             dha.header_id      = dla.header_id
AND             dla.open_flag      = 'Y'
AND             dla.line_id        = dfla.line_id
AND             dsv.status_code    = dfla.status_code
                -- AND    dsv.display_name IN ( 'Awaiting Shipping' )
                -------
AND             dla.inventory_item_id            = esib.inventory_item_id
AND             dfla.fulfill_org_id              = esib.organization_id
AND             dha.header_id                    = doa.header_id
AND             doa.address_use_type             = 'SHIP_TO'
AND             doa.party_site_id                = hps.party_site_id
and             hps.location_id                  = hzl.location_id
AND             hps.party_site_id                = hcas.party_site_id
AND             hcas.cust_acct_site_id           = hcsua.cust_acct_site_id
AND             hcsua.site_use_code              = 'SHIP_TO'
AND             dfla.fulfill_org_id              = inv.organization_id (+)
AND             esib.inventory_item_id           = ioqd.inventory_item_id
AND             dfla.fulfill_org_id              = ioqd.organization_id
AND             esib.inventory_item_id           = irdv.inventory_item_id
AND             esib.organization_id             = irdv.organization_id
AND             irdv.DEMAND_SOURCE_HEADER_NUMBER = dha.order_number
AND             DFLA.FREIGHT_TERMS_CODE          = MXM.TARGET_VALUE(+)
AND             hcsua.ATTRIBUTE3                 = RV.FLEX_VALUE(   +)
                -------
AND             trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= nvl(:p_schedule_ship_date_from, trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
AND             trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_schedule_ship_date_to, trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
AND             esib.item_number                                                                     = '758-0026'
AND             inv.organization_code                                                                ='KS125'
AND             dha.order_number                                                                     ='60000078'

       -------