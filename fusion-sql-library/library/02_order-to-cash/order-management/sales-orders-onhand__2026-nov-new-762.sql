-- ============================================================
-- REPORT  : Sales Orders Onhand (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_V, FND_FLEX_VALUE_SETS, FND_FLEX_VALUES, FND_FLEX_VALUES_TL, FND_VS_VALUE_SETS, FND_VS_VALUES_VL, HR_ORGANIZATION_UNITS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTY_SITES, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_RESERVATIONS_DEMAND_V, MSC_SR_LOOKUP_VALUES_TL
-- PARAMS  : :P_CSR, :P_ORG_NAME, :P_SCHEDULE_SHIP_DATE_FROM, :P_SCHEDULE_SHIP_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 762.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, onhand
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
   , DEP AS
     (
            SELECT
                   ds.value
                 , ds.description
            FROM   attribute_description ds
            WHERE  1                 = 1
            AND    ds.value_set_code = 'GL_COA_DEPT' )
   , dpg as
     (
            SELECT
                   ds.value
                 , ds.description
            FROM   attribute_description ds
            WHERE  1                 = 1
            AND    ds.value_set_code = 'KCO DPG' ) 
   , BRAND AS
     (
            SELECT
                   ds.value
                 , ds.description
            FROM   attribute_description ds
            WHERE  1                 = 1
            AND    ds.value_set_code = 'KCO Formula Brands' )
   , FT AS
     (
            SELECT
                   sr.meaning
                 , sr.lookup_code
            FROM   msc_sr_lookup_values_tl sr
            WHERE  sr.lookup_type = 'WSH_FREIGHT_CHARGE_TERMS' )
   , reg as
     (
            SELECT
                   ds.value
                 , ds.description
            FROM   attribute_description ds
            WHERE  1                 = 1
            AND    ds.value_set_code = 'REGION' )
   , CS AS
     (
            SELECT
                   ds.value
                 , ds.description
            FROM   attribute_description ds
            WHERE  1                 = 1
            AND    ds.value_set_code = 'CSR_CODE' )
   , COR AS
     (
            SELECT
                   ds.value
                 , ds.description
            FROM   attribute_description ds
            WHERE  1                 = 1
            AND    ds.value_set_code = 'CORPORATE_CUSTOMER' )
   , SALES AS
     (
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
            AND    ffv.enabled_flag         = 'Y' )
   , onhand AS
     (
              SELECT
                       inventory_item_id
                     , organization_id
                     , SUM(nvl(transaction_quantity, 0)) onhand_qty
              FROM     inv_onhand_quantities_detail
              GROUP BY inventory_item_id
                     , organization_id )
   , SO_Demand AS
     (
              SELECT
                       ms.item_name
                     , ms.organization_code
                     , ms.demand_source_type_name                                               order_type
                     , SUM(ms.demand_quantity)                                                  order_quantity
                     , trunc(from_tz(CAST(ms.due_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') ship_date
                     , ms.demand_source_header_number                                           Order_number
                     , hro.name                                                                 org_name
                       ---
              FROM     inv_reservations_demand_v ms
                     , hr_organization_units     hro
              WHERE    1                          = 1
              AND      ms.demand_source_type_name = 'Sales order'---salesorder type
              AND      ms.organization_id         = hro.organization_id
              AND      (
                         MS.organization_code
                         ||' - '
                         ||hro.name IN ( :p_org_name )
                         OR least(:p_org_name) IS NULL )
              GROUP BY item_name
                     , organization_code
                     , demand_source_type_name
                     , trunc(from_tz(CAST(ms.due_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST')
                     , ms.demand_source_header_number
                     , hro.name )
   , WO_supply AS
     (
              SELECT
                       item_name
                     , organization_code
                     , order_type
                     , ship_date
                     , SUM(nvl(order_quantity, 0)) order_quantity
                     , Order_number
                     , org_name
              FROM     (
                              SELECT
                                     esib.item_number item_name
                                   , iop.organization_code
                                   , 'Work Order'                                                                             order_type
                                   , ( wob.planned_start_quantity - nvl(wob.completed_quantity, 0) )                          order_quantity
                                   , trunc(from_tz(CAST(wob.planned_completion_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') ship_date
                                   , wob.WORK_ORDER_NUMBER                                                                    Order_number
                                   , hro.name                                                                                 org_name
                              FROM   wie_work_orders_b                                                                        wob
                                   , wie_wo_statuses_vl                                                                       wst
                                   , inv_org_parameters                                                                       iop
                                   , egp_system_items_b                                                                       esib
                                   , hr_organization_units                                                                    hro
                              WHERE  wob.organization_id      = iop.organization_id
                              AND    wob.inventory_item_id    = esib.inventory_item_id
                              AND    wob.organization_id      = esib.organization_id
                              AND    wob.organization_id      = hro.organization_id
                              AND    wob.work_order_status_id = wst.wo_status_id
                              AND    wst.wo_status_name NOT IN ( 'Canceled'
                                                               , 'Closed'
                                                               , 'Completed'
                                                               , 'Aborted' ) )
              where    1=1
              AND      (
                         organization_code
                         ||' - '
                         ||org_name IN ( :p_org_name )
                         OR least(:p_org_name) IS NULL )
                       -- AND      item_name='714-5000'
                       /*AND organization_code='KY110'*/
              GROUP BY item_name
                     , organization_code
                     , order_type
                     , ship_date
                     , Order_number
                     , org_name)
     --
   , SALES_ORDER_Details AS
     (
            SELECT
                   -- SU.order_number SU_order
                   dha.order_number
                 , dha.customer_po_number
                 , to_char(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'YYYY/MM/DD') schedule_ship_date
                   -- , to_char(from_tz(CAST(SU.ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'YYYY/MM/DD')            ship_date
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
                   ||cs.description      csr
                 , sales.description     sales_channel
                 , dep.description       department
                 , inv.organization_code org_code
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
                   -- , nvl(su.order_quantity,0) inbound
                   -- , su.order_type document_type
                   -- , ( nvl(ioqd.onhand_qty, 0) ) - ( nvl(dfla.ordered_qty, 0) + nvl(su.order_quantity,0) ) available
                 , ( nvl(dfla.ordered_qty, 0) - nvl(dfla.canceled_qty, 0) ) /nullif( nvl(dfla.ordered_qty,0) ,0) fill_rate
                 , dfla.status_code
                 , dha.header_id
            FROM   doo_headers_all       dha
                 , doo_headers_eff_b     dhe
                 , doo_lines_all         dla
                 , egp_system_items_v    esib
                 , ego_item_eff_b        egf
                 , doo_fulfill_lines_all dfla
                   -- , doo_statuses_vl dsv
                 , doo_order_addresses    doa
                 , hz_party_sites         hps
                 , hz_cust_acct_sites_all hcas
                 , hz_cust_site_uses_all  hcsua
                 , sales
                 , cor
                 , cs
                 , reg
                 , dep
                 , dpg
                 , brand
                 , ft
                 , inv_org_parameters    inv
                 , hr_organization_units hro
                 , onhand                ioqd
                 , SO_Demand                su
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
                   -- AND    dla.status_code NOT IN ( 'CANCELED'
                   -- , 'CLOSED' )
            AND    dla.line_id = dfla.line_id
                   -- AND      dsv.status_code = dfla.status_code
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
            AND    dla.inventory_item_id            = esib.inventory_item_id
            AND    dla.inventory_organization_id    = esib.organization_id
            AND    dla.inventory_item_id            = egf.inventory_item_id
            AND    dla.inventory_organization_id    = egf.organization_id
            AND    egf.context_code                 = 'Sales Attributes'
            AND    dha.header_id                    = doa.header_id
            AND    doa.address_use_type             = 'SHIP_TO' ----for ship to site name
            AND    doa.party_site_id                = hps.party_site_id
            AND    hps.party_site_id                = hcas.party_site_id
            AND    hcas.cust_acct_site_id           = hcsua.cust_acct_site_id
            AND    hcsua.site_use_code              = 'SHIP_TO' ----------for ship to site name
            AND    hcsua.attribute16                = sales.flex_value (+)
            AND    hcsua.attribute_number2          = cor.value (       +)
            AND    dhe.attribute_char3              = cs.value (        +)
            AND    hcsua.attribute3                 = reg.value (       +)
            AND    hcsua.attribute15                = dep.value (       +)
            AND    egf.attribute_char1              = dpg.value (       +)
            AND    egf.attribute_char4              = brand.value (     +)
            AND    dfla.freight_terms_code          = ft.lookup_code
            AND    dfla.fulfill_org_id              = inv.organization_id (+)
            AND    inv.organization_id              = hro.organization_id (+)
            AND    esib.inventory_item_id           = ioqd.inventory_item_id
            AND    dfla.fulfill_org_id              = ioqd.organization_id
            AND    esib.item_number                 = su.item_name
            AND    inv.organization_code            = su.organization_code
            AND    to_char(dfla.schedule_ship_date) = to_char(su.ship_date(+))
            AND    dha.order_number                 = SU.order_number
                   -- AND      trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') = su.ship_date
                   --AND dha.order_number IN ( '3763670' )
                   -- AND    esib.item_number='714-5000'
                   -- AND      inv.organization_code='KY110'
                   -- AND  dha.order_number='3748633'
            AND    trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= nvl(:p_schedule_ship_date_from, trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
            AND    trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_schedule_ship_date_to, trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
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
         SOD.ORGANIZATION_CODE
       -- , NVL(SU.ORDER_NUMBER, SW.ORDER_NUMBER)
	   , SOD.ORDER_NUMBER
       , SOD.CUSTOMER_PO_NUMBER
       , SOD.SCHEDULE_SHIP_DATE
       , SOD.SHIP_TO_SITE_NAME
       , SOD.REGION
       , SOD.CORPORATE_CUSTOMER
       , SOD.CSR
       , SOD.SALES_CHANNEL
       , SOD.DEPARTMENT
       , SOD.ITEM_NUMBER
       , SOD.DESCRIPTION
       , SOD.ATTRIBUTE_CHAR1
       , SOD.DPG
       , SOD.BRAND_CODE
       , SOD.ORDERED_QTY
       , SOD.FREIGHT_TERMS
       , SOD.SHORTED_UNITS
       , SOD.ONHAND_QUANTITY
       , SOD.FILL_RATE
       , SOD.STATUS_CODE
       , SOD.HEADER_ID
       -- , NVL(su.order_quantity, NVL(SW.order_quantity,0))                                                                    inbound
       -- , NVL( su.order_type,sw.order_type)                                                                                   document_type
       -- , (nvl(SOD.onhand_quantity, 0)) - (nvl(SOD.ordered_qty, 0) + NVL(nvl(su.order_quantity,0),NVL(SW.order_quantity,0) )) available
         ---
from     SALES_ORDER_DETAILS SOD
         -- , SO_Demand           SU
         -- , WO_supply           SW
WHERE    1 = 1
         -- AND      SOD.item_number        = su.item_name
         -- AND      SOD.org_code           = su.organization_code
         -- AND      SOD.schedule_ship_date = su.ship_date
         -- AND      SOD.item_number        = SW.item_name
         -- AND      SOD.org_code           = SW.organization_code
         -- AND      SOD.ORDER_NUMBER = SU.ORDER_NUMBER
AND      SOD.item_number ='714-5000'
ORDER BY SOD.ORDER_NUMBER
-- ORDER BY NVL(SU.order_number, SW.ORDER_NUMBER)