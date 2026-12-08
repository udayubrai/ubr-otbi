-- ============================================================
-- REPORT  : Onhand Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, DOO_STATUSES_VL, EGP_SYSTEM_ITEMS_V, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTY_SITES, INV_ORG_PARAMETERS, INV_RESERVATIONS_DEMAND_V, MSC_XREF_MAPPING
-- PARAMS  : :P_ITEM, :P_ORG_NAME, :P_SCHEDULE_SHIP_DATE_FROM, :P_SCHEDULE_SHIP_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 759.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : onhand, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       inv.organization_code
     , esib.item_number item_name
     , esib.description
     , esib.primary_uom_code
     , ioqd.onhand_qty onhand_quantity
     , null onhold
     , dha.order_number
     , dha.customer_po_number po_number
     , hcas.attribute3 region
     , hps.party_site_name ship_to_site_name
     , hzl.city
     , hzl.state
     , dsv.display_name line_status
     , to_char(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP),'UTC') AT TIME ZONE 'PST','YYYY/MM/DD') schedule_ship_date
     , MXM.SOURCE_VALUE
     , to_char(from_tz(CAST(dfla.request_arrival_date AS TIMESTAMP),'UTC') AT TIME ZONE 'PST','YYYY/MM/DD') request_arrival_date
     , 0 inbound
     , nvl(irdv.DEMAND_QUANTITY,0) outbound
     , ioqd.onhand_qty Available_qty
     , irdv.DEMAND_SOURCE_TYPE_NAME document_type
     , to_char(irdv.due_date,'MM/DD/YYYY') supply_date
     , dfla.schedule_ship_date as Date_order
     , 2 sort_order
       ---
FROM   doo_headers_all dha
     , doo_headers_eff_b dhe
     , doo_lines_all dla
     , egp_system_items_v esib
     , doo_fulfill_lines_all dfla
     , doo_statuses_vl dsv
     , doo_order_addresses doa
     , hz_party_sites hps
     , hz_locations hzl
     , hz_cust_acct_sites_all hcas
     , hz_cust_site_uses_all hcsua
     , inv_org_parameters inv
     , onhand ioqd
     , inv_reservations_demand_v irdv
     , MSC_XREF_MAPPING MXM
WHERE  1 = 1
AND    dha.header_id IN
       (
              SELECT
                     header_id
              FROM   valid_demand_orders )
AND    dha.header_id = dhe.header_id
AND    dha.open_flag = 'Y'
AND    dha.submitted_flag = 'Y'
AND    dha.status_code <> 'CANCELED'
AND    dhe.context_code = 'Generic_Header' ----context code mentioned in  spec document
AND    dha.header_id = dla.header_id
AND    dla.open_flag = 'Y'
AND    dla.line_id = dfla.line_id
AND    dsv.status_code = dfla.status_code
AND    dsv.display_name IN ( 'Awaiting Shipping' )
AND    dla.inventory_item_id = esib.inventory_item_id
AND    dfla.fulfill_org_id = esib.organization_id
AND    dha.header_id = doa.header_id
AND    doa.address_use_type = 'SHIP_TO'
AND    doa.party_site_id = hps.party_site_id
and    hps.location_id = hzl.location_id
AND    hps.party_site_id = hcas.party_site_id
AND    hcas.cust_acct_site_id = hcsua.cust_acct_site_id
AND    hcsua.site_use_code = 'SHIP_TO'
AND    dfla.fulfill_org_id = inv.organization_id (+)
AND    esib.inventory_item_id = ioqd.inventory_item_id
AND    dfla.fulfill_org_id = ioqd.organization_id
AND    esib.inventory_item_id = irdv.inventory_item_id
AND    esib.organization_id = irdv.organization_id
AND    irdv.DEMAND_SOURCE_HEADER_NUMBER = dha.order_number
AND    DFLA.FREIGHT_TERMS_CODE= MXM.TARGET_VALUE(+)
AND    MXM.Entity_Name(+) = 'WSH_FREIGHT_CHARGE_TERMS'
AND    trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= nvl(:p_schedule_ship_date_from, trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
AND    trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_schedule_ship_date_to, trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
AND    (
         esib.item_number IN ( :p_item )
         OR least(:p_item) IS NULL )
AND    (
         inv.organization_code IN ( :p_org_name )
         OR least(:p_org_name) IS NULL )