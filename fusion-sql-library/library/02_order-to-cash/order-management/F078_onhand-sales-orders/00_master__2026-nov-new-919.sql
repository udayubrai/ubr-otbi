-- ============================================================
-- REPORT  : Onhand Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, DOO_STATUSES_VL, EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, FND_FLEX_VALUE_SETS, FND_FLEX_VALUES, FND_FLEX_VALUES_TL, FND_VS_VALUE_SETS, FND_VS_VALUES_VL, HR_ORGANIZATION_UNITS_F_TL, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTY_SITES, INV_MATERIAL_TXNS, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_RESERVATIONS_DEMAND_V, MSC_SR_LOOKUP_VALUES_TL, MSC_SUPPLIES, MSC_SUPPLY
-- PARAMS  : :P_BRAND, :P_CORP_CUST, :P_CSR, :P_DEPT, :P_DOC_TYPE, :P_DPG, :P_FREIGHT, :P_ITEM, :P_ORG_NAME, :P_SALES_CHANNEL, :P_SCHEDULE_SHIP_DATE_FROM, :P_SCHEDULE_SHIP_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 919.sql (last saved 2026-11-25)
-- FAMILY  : F078 (master)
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
   , onhand1 AS
     (
              SELECT
                       inventory_item_id
                     , organization_id
                     , SUM(nvl(transaction_quantity, 0)) onhand_qty
              FROM     inv_onhand_quantities_detail
              GROUP BY inventory_item_id
                     , organization_id )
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
   , Line_Status AS
     (
            select
                   STATUS_CODE
                 , DISPLAY_NAME
            from   DOO_STATUSES_VL
            where  ORCHESTRATION_APPLICATION_ID = 10008)
   , sales AS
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
   , cor AS
     (
            SELECT
                   ds.value
                 , ds.description
            FROM   attribute_description ds
            WHERE  1                 = 1
            AND    ds.value_set_code = 'CORPORATE_CUSTOMER' )
   , cs AS
     (
            SELECT
                   ds.value
                 , ds.description
            FROM   attribute_description ds
            WHERE  1                 = 1
            AND    ds.value_set_code = 'CSR_CODE' )
   , reg AS
     (
            SELECT
                   ds.value
                 , ds.description
            FROM   attribute_description ds
            WHERE  1                 = 1
            AND    ds.value_set_code = 'REGION' )
   , dep AS
     (
            SELECT
                   ds.value
                 , ds.description
            FROM   attribute_description ds
            WHERE  1                 = 1
            AND    ds.value_set_code = 'GL_COA_DEPT' )
   , dpg AS
     (
            SELECT
                   ds.value
                 , ds.description
            FROM   attribute_description ds
            WHERE  1                 = 1
            AND    ds.value_set_code = 'KCO DPG' )
   , brand AS
     (
            SELECT
                   ds.value
                 , ds.description
            FROM   attribute_description ds
            WHERE  1                 = 1
            AND    ds.value_set_code = 'KCO Formula Brands' )
   , ft AS
     (
            SELECT
                   sr.meaning
                 , sr.lookup_code
            FROM   msc_sr_lookup_values_tl sr
            WHERE  sr.lookup_type = 'WSH_FREIGHT_CHARGE_TERMS' )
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
            AND    sysdate BETWEEN HOUF.EFFECTIVE_START_DATE( +) AND HOUF.EFFECTIVE_END_DATE(+)
                   /* AND    (
                   IOP.organization_code
                   ||' - '
                   ||HOUF.name IN ( :p_org_name )
                   OR least(:p_org_name) IS NULL ) */
            AND    (
                     IOP.ORGANIZATION_ID IN ( :p_org_name )
                     OR least(:p_org_name) IS NULL ) )
   , dfla_shipped AS
     (
                     SELECT distinct
                                     header_id
                     FROM            doo_fulfill_lines_all
                     WHERE           status_code <> 'SHIPPED' )
   , Sales_Attributes AS
     (
            SELECT
                   egf.inventory_item_id
                 , egf.organization_id
                 , egf.attribute_char1
                 , egf.attribute_char4
            FROM   ego_item_eff_b egf
            WHERE  1                =1
            AND    egf.context_code = 'Sales Attributes')
   , Line_Status AS
     (
            select
                   STATUS_CODE
                 , DISPLAY_NAME
            from   DOO_STATUSES_VL
            where  ORCHESTRATION_APPLICATION_ID = 10008)
   , MSC_SUPPLY AS
     (
            SELECT
                   ORDER_NUMBER
                 , NEW_ORDER_QUANTITY
                 , START_QUANTITY
            FROM   MSC_SUPPLIES
            WHERE  PLAN_ID =-1
            AND    ORDER_TYPE IN ('3'
                                , '7'))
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
              and      organization_id IN
                       (
                              SELECT
                                     organization_id
                              FROM   ORG_NAMES )
                       -- AND      (
                       -- item_name IN (:p_item)
                       -- OR COALESCE (:p_item,NULL) IS NULL )
                       -- AND      (
                       -- organization_code IN (:p_org_name) )
              GROUP BY DEMAND_SOURCE_HEADER_NUMBER
                     , inventory_item_id
                     , organization_id
                     , DEMAND_SOURCE_TYPE_NAME )
   , SHIPPED_ORDERS AS
     (
                     SELECT DISTINCT
                                     dla_inner.header_id
                     FROM            doo_lines_all         dla_inner
                                   , doo_fulfill_lines_all dfla_inner
                                   , Line_Status           dsv_inner
                                   , ORG_NAMES             inv
                     WHERE           dla_inner.line_id         = dfla_inner.line_id
                     AND             dsv_inner.status_code     = dfla_inner.status_code
                     AND             dfla_inner.fulfill_org_id = inv.organization_id
                                     /* AND             (
                                     inv.CODE_NAME IN ( :p_org_name )
                                     OR least(:p_org_name) IS NULL ) */
                     AND             (
                                       inv.organization_id IN ( :p_org_name )
                                       OR least(:p_org_name) IS NULL )
                     AND             dsv_inner.display_name = 'Shipped'
                     AND             dla_inner.open_flag    = 'Y')
   , CLosed_Order AS
     (
                     SELECT DISTINCT
                                     dla_inner2.header_id
                     FROM            doo_lines_all         dla_inner2
                                   , doo_fulfill_lines_all dfla_inner2
                                   , Line_Status           dsv_inner2
                                   , ORG_NAMES             inv
                     WHERE           dla_inner2.line_id         = dfla_inner2.line_id
                     AND             dsv_inner2.status_code     = dfla_inner2.status_code
                     AND             dla_inner2.open_flag       = 'Y'
                     AND             dfla_inner2.fulfill_org_id = inv.organization_id
                                     /* AND ( inv.CODE_NAME IN ( :p_org_name )
                                     OR least(:p_org_name) IS NULL ) */
                     AND             (
                                       inv.organization_id IN ( :p_org_name )
                                       OR least(:p_org_name) IS NULL )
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
                                   , Line_Status           dsv
                                   , doo_headers_all       dha
                                   , ORG_NAMES             inv
                     WHERE           dla.line_id         = dfla.line_id
                     AND             dha.header_id       = dla.header_id
                     AND             dsv.status_code     = dfla.status_code
                     AND             dfla.fulfill_org_id = inv.organization_id
                                     /*   AND             (
                                     inv.CODE_NAME IN ( :p_org_name )
                                     OR least(:p_org_name) IS NULL )  */
                     AND             (
                                       inv.organization_id IN ( :p_org_name )
                                       OR least(:p_org_name) IS NULL )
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
                                                 , Line_Status           dsv_check
                                                 , ORG_NAMES             inv
                                            WHERE  dla_check.header_id   = dla.header_id
                                            AND    dla_check.line_id     = dfla_check.line_id
                                            AND    dsv_check.status_code = dfla_check.status_code
                                            and    dfla_check.schedule_ship_date is not null
                                            AND    dfla_check.actual_ship_date is null
                                            AND    dfla_check.fulfill_org_id = inv.organization_id
                                                   /*   AND
                                                   -- inv.CODE_NAME = (:p_org_name)
                                                   (
                                                   inv.CODE_NAME IN ( :p_org_name )
                                                   OR least(:p_org_name) IS NULL ) */
                                            AND
                                                   -- inv.CODE_NAME = (:p_org_name)
                                                   (
                                                     inv.organization_id IN ( :p_org_name )
                                                     OR least(:p_org_name) IS NULL )
                                            AND    dla_check.open_flag = 'Y' ) )
   , SO_ITEMS AS
     (
              SELECT
                       ESIV.item_number
                     , esiv.inventory_item_id
              FROM     egp_system_items_b    esiv
                     , ORG_NAMES             iop
                     , DOO_FULFILL_LINES_ALL DFLA
                     , egp_item_classes_vl   ICV
                     , doo_headers_all       dha
              WHERE    1=1 --iop.CODE_NAME = (:p_org_name)
                       /*   AND      (
                       iop.CODE_NAME IN ( :p_org_name )
                       OR least(:p_org_name) IS NULL ) */
              AND      (
                         iop.organization_id IN ( :p_org_name )
                         OR least(:p_org_name) IS NULL )
                       -- AND      (
                       -- ESIV.item_number IN (:p_item)
                       -- OR COALESCE (:p_item,NULL) IS NULL )
              AND      esiv.organization_id       = iop.organization_id
              AND      dfla.inventory_item_id     = esiv.inventory_item_id
              AND      dfla.fulfill_org_id        = esiv.organization_id
              AND      ICV.ITEM_CLASS_CODE        ='Finished_Good'
              AND      esiv.item_catalog_group_id = icv.item_class_id
              AND      dfla.actual_ship_date IS NULL
              and      dfla.CANCELED_QTY is null
              AND      dha.header_id      = dfla.header_id
              and      dha.submitted_flag ='Y'
              group by ESIV.item_number
                     , esiv.inventory_item_id )
   , FG_ITEMS AS
     (
            SELECT
                   esiv.item_number
                 , esiv.description
                 , esiv.inventory_item_id
                 , esiv.organization_id
            FROM   egp_item_classes_vl ICV
                 , egp_system_items_VL esiv
                 , ORG_NAMES           iop
            WHERE  1 =1
                   -- AND    iop.CODE_NAME              IN (:p_org_name)
                   /* AND ( iop.CODE_NAME IN ( :p_org_name )
                   OR least(:p_org_name) IS NULL ) */
            AND    (
                     iop.organization_id IN ( :p_org_name )
                     OR least(:p_org_name) IS NULL )
            AND    esiv.organization_id       = iop.organization_id
            AND    ICV.ITEM_CLASS_CODE        = 'Finished_Good'
            AND    esiv.item_catalog_group_id = icv.item_class_id)
   , Main_SO AS
     (
            SELECT
                   'SO' Recordtype
                 , dha.order_number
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
                 , inv.CODE_NAME     organization_code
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
                 , ft.meaning freight_terms
                   -- , nvl(dfla.canceled_qty,0) shorted_units
                 , nvl(ioqd.onhand_qty ,0) onhand_quantity
                 , CAST(NULL AS NUMBER)    inbound
                 , 'Sales Order'           AS document_type
                   -- , ( nvl(ioqd.onhand_qty, 0) )                              - ( nvl(dfla.ordered_qty, 0) )       available
                   -- , ( nvl(dfla.ordered_qty, 0) - nvl(dfla.canceled_qty, 0) ) /nullif( nvl(dfla.ordered_qty,0) ,0) fill_rate
            FROM   doo_headers_all        dha
                 , doo_headers_eff_b      dhe
                 , doo_lines_all          dla
                 , FG_ITEMS               esib
                 , ego_item_eff_b         egf
                 , doo_fulfill_lines_all  dfla
                 , Line_Status            dsv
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
                 , onhand                                                      ioqd
                 , ORG_NAMES                                                   inv
                 , SO_demand                                                   irdv
            WHERE  1 = 1
                   /*  AND    EXISTS
                   (
                   SELECT
                   1
                   FROM   SO_ITEMS SI
                   where  SI.inventory_item_id=esib.inventory_item_id) */
            AND    EXISTS
                   (
                          SELECT
                                 1
                          FROM   valid_demand_orders VDO
                          WHERE  dha.order_number = VDO.order_number )
            AND    dha.header_id      = dhe.header_id
            AND    dha.submitted_flag = 'Y'
            AND    dha.order_type_code NOT IN ( 'RETURN'
                                              , 'BILL_ONLY' )
            AND    dhe.context_code                 = 'Generic_Header' ----context code mentioned in  spec document
            AND    dha.header_id                    = dla.header_id
            AND    dha.status_code                  <> 'CANCELED'
            AND    dla.line_id                      = dfla.line_id
            AND    dsv.status_code                  = dfla.status_code
            AND    dla.inventory_item_id            = esib.inventory_item_id
            AND    dfla.fulfill_org_id              = esib.organization_id
            AND    dla.inventory_item_id            = egf.inventory_item_id
            AND    dfla.inventory_organization_id   = egf.organization_id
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
            AND    esib.inventory_item_id           = ioqd.inventory_item_id
            AND    dfla.fulfill_org_id              = ioqd.organization_id
            AND    esib.inventory_item_id           = irdv.inventory_item_id
            AND    esib.organization_id             = irdv.organization_id
            AND    irdv.DEMAND_SOURCE_HEADER_NUMBER = dha.order_number
                   -------------
            AND    trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= nvl(:p_schedule_ship_date_from, trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
            AND    trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_schedule_ship_date_to, trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
            AND    (
                     esib.item_number IN (:p_item)
                     OR COALESCE (:p_item,NULL) IS NULL )
                   /*   AND    (
                   inv.CODE_NAME IN ( :p_org_name )
                   OR least(:p_org_name) IS NULL ) */
            AND    (
                     inv.organization_id IN ( :p_org_name )
                     OR least(:p_org_name) IS NULL ) )
   , MAIN_TO AS
     (
            SELECT
                   'TO' Recordtype
                 , dha.order_number
                 , dha.customer_po_number
                 , to_char(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'YYYY/MM/DD') AS schedule_ship_date
                   -------
                 , NULL                       AS ship_to_site_name
                 , NULL                       AS region
                 , NVL(:p_corp_cust, '.')     AS corporate_customer
                 , NVL(:p_csr, '.')           AS csr
                 , NVL(:p_sales_channel, '.') AS sales_channel
                 , NVL(:p_dept, '.')          AS department
                 , INV.CODE_NAME              AS organization_code
                 , esi.item_number
                 , esi.description
                 , NULL               AS attribute_char1
                 , NVL(:p_dpg, '.')   AS dpg
                 , NVL(:p_brand, '.') AS brand_code
                 , dfla.ordered_qty
                 , NVL(:p_freight, '.') AS freight_terms
                   -- , nvl(dfla.canceled_qty,0) AS shorted_units
                 , nvl(ioqd.onhand_qty, 0) AS onhand_quantity
                 , CAST(NULL AS NUMBER)    AS inbound
                   --------
                 , 'Transfer Order' document_type
                   ---------
                   -- , ( nvl(ioqd.onhand_qty, 0) ) - ( nvl(dfla.ordered_qty, 0) ) available
                   --------
                   -- , ( nvl(dfla.ordered_qty, 0) - nvl(dfla.canceled_qty, 0) ) /nullif( nvl(dfla.ordered_qty,0) ,0) fill_rate
                   ---------
            FROM   doo_headers_all       dha
                 , doo_lines_all         dla
                 , doo_fulfill_lines_all dfla
                 , FG_ITEMS              esi
                 , Line_Status           DSV
                 , ORG_NAMES             INV
                 , dfla_shipped
                 , onhand ioqd
            WHERE  1 =1
                   /* AND    EXISTS
                   (
                   SELECT
                   1
                   FROM   SO_ITEMS SI
                   where  SI.inventory_item_id=esi.inventory_item_id) */
            AND    dha.SOURCE_DOCUMENT_TYPE_CODE = 'TO'
            AND    dha.submitted_flag            = 'Y'
            AND    dha.header_id                 = dfla_shipped.header_id
            AND    dha.header_id                 = dla.header_id
            AND    dfla.inventory_item_id        = esi.inventory_item_id
            AND    dfla.fulfill_org_id           = esi.organization_id
            AND    dla.line_id                   = dfla.line_id
            AND    dfla.fulfill_org_id           = inv.organization_id
            AND    dfla.inventory_item_id        = ioqd.inventory_item_id
            AND    dfla.fulfill_org_id           = ioqd.organization_id
            AND    dsv.display_name              <> 'Closed'
            AND    dsv.status_code               = dfla.status_code
                   /*    AND    (
                   inv.CODE_NAME IN ( :p_org_name )
                   OR least(:p_org_name) IS NULL ) */
            AND    (
                     inv.organization_id IN ( :p_org_name )
                     OR least(:p_org_name) IS NULL )
            AND    (
                     esi.item_number IN (:p_item)
                     OR COALESCE (:p_item,NULL) IS NULL )
            AND    trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= nvl(:p_schedule_ship_date_from, trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
            AND    trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_schedule_ship_date_to, trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
            ---
     )
   , main_wo AS
     (
            SELECT
                   'WO'                        AS Recordtype
                 , WORK_ORDER_NUMBER           AS order_number
                 , CAST(NULL AS VARCHAR2(100)) AS customer_po_number
                   -----
                 , to_char(from_tz(CAST(wob.planned_completion_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'YYYY/MM/DD') AS schedule_ship_date
                   ------
                 , CAST(NULL AS VARCHAR2(100)) AS ship_to_site_name
                 , CAST(NULL AS VARCHAR2(100)) AS region
                 , NVL(:p_corp_cust, '.')      AS corporate_customer
                 , NVL(:p_csr, '.')            AS csr
                 , NVL(:p_sales_channel, '.')  AS sales_channel
                 , NVL(:p_dept, '.')           AS department
                 , ONM.CODE_NAME               AS organization_code
                 , esib.item_number            AS item_number
                 , esib.description            AS Description
                 , CAST(NULL AS VARCHAR2(100)) AS attribute_char1
                 , NVL(:p_dpg, '.')            AS dpg
                 , NVL(:p_brand, '.')          AS brand_code
                 , CAST(NULL AS NUMBER)        AS ordered_qty
                 , NVL(:p_freight, '.')        AS freight_terms
                   -- , CAST(NULL AS NUMBER)        AS shorted_units
                 , ( nvl(ioqd.onhand_qty, 0) ) AS onhand_quantity
                   -- , ms.new_order_quantity       AS inbound Comment as this was picking Demand WO(KY1101159- partial WO--Item- 741-4000)
                 , ms.START_QUANTITY AS inbound
                 , 'Work Order'      AS document_type
                   ----------
                   -- , ( nvl(ioqd.onhand_qty, 0) ) - ( NVL(wob.planned_start_quantity,0) - nvl(wob.completed_quantity, 0) ) AS available
                   -------
                   -- , CAST(NULL AS NUMBER) AS fill_rate
            FROM   wie_work_orders_b  wob
                 , wie_wo_statuses_vl wst
                 , FG_ITEMS           esib
                 , ORG_NAMES          ONM
                 , onhand             ioqd
                 , MSC_SUPPLY         MS
            WHERE  1 =1
                   /*  AND    EXISTS
                   (
                   SELECT
                   1
                   FROM   SO_ITEMS SI
                   where  SI.inventory_item_id=esib.inventory_item_id) */
            AND    WOB.ACTUAL_COMPLETION_DATE is null
            AND    wob.organization_id      = ONM.organization_id
            AND    wob.inventory_item_id    = esib.inventory_item_id
            AND    wob.organization_id      = esib.organization_id
            AND    wob.work_order_status_id = wst.wo_status_id
            AND    wob.inventory_item_id    = ioqd.inventory_item_id
            AND    wob.organization_id      = ioqd.organization_id
            AND    MS.order_number          = wob.WORK_ORDER_NUMBER
            AND    wst.wo_status_name NOT IN ( 'Canceled'
                                             , 'Closed'
                                             , 'Completed'
                                             , 'Aborted' )
                   /*    AND    (
                   ONM.CODE_NAME IN ( :p_org_name )
                   OR least(:p_org_name) IS NULL ) */
            AND    (
                     ONM.organization_id IN ( :p_org_name )
                     OR least(:p_org_name) IS NULL )
            AND    (
                     esib.item_number IN (:p_item)
                     OR COALESCE (:p_item,NULL) IS NULL )
            AND    trunc(from_tz(CAST(wob.planned_completion_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= nvl(:p_schedule_ship_date_from, trunc(from_tz(CAST(wob.planned_completion_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
            AND    trunc(from_tz(CAST(wob.planned_completion_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_schedule_ship_date_to, trunc(from_tz(CAST(wob.planned_completion_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
            ---
     )
   , Main_MTL AS
     (
            SELECT
                   'IMT'                           AS Recordtype
                 , TO_CHAR(imt.tRX_source_line_ID) Order_number
                   -----------
                 , CAST(NULL AS VARCHAR2(100)) AS customer_po_number
                   -------
                 , to_char(from_tz(CAST(imt.TRANSACTION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'YYYY/MM/DD') AS schedule_ship_date
                   ----------
                 , CAST(NULL AS VARCHAR2(100)) AS ship_to_site_name
                 , CAST(NULL AS VARCHAR2(100)) AS region
                 , NVL(:p_corp_cust, '.')      AS corporate_customer
                 , NVL(:p_csr, '.')            AS csr
                 , NVL(:p_sales_channel, '.')  AS sales_channel
                 , NVL(:p_dept, '.')           AS department
                 , INV.CODE_NAME               AS organization_code
                 , esib.item_number            AS item_number
                 , esib.description            AS Description
                 , CAST(NULL AS VARCHAR2(100)) AS attribute_char1
                 , NVL(:p_dpg, '.')            AS dpg
                 , NVL(:p_brand, '.')          AS brand_code
                 , NVL(imt.PRIMARY_QUANTITY,0) AS ordered_qty
                 , NVL(:p_freight, '.')        AS freight_terms
                   -- , CAST(NULL AS NUMBER)        AS shorted_units
                 , ioqd.onhand_qty             AS onhand_quantity
                 , NVL(imt.PRIMARY_QUANTITY,0) AS inbound
                 , 'In transit shipment line'  AS document_type
                   -- , ( nvl(ioqd.onhand_qty, 0) ) - ( nvl(imt.PRIMARY_QUANTITY, 0) ) AS available
                   -- , CAST(NULL AS NUMBER) AS fill_rate
                   -----------
            from   INV_MATERIAL_TXNS IMT
                 , FG_ITEMS          ESIB
                 , ORG_NAMES         INV
                 , onhand            ioqd
            where  1 =1
                   /* AND    EXISTS
                   (
                   SELECT
                   1
                   FROM   SO_ITEMS SI
                   where  SI.inventory_item_id=esib.inventory_item_id) */
            AND    IMT.TRANSACTION_TYPE_ID = 61
            AND    IMT.ORGANIZATION_ID     = inv.organization_id
            AND    IMT.inventory_item_id   = esib.inventory_item_id
            AND    IMT.ORGANIZATION_ID     = esib.organization_id
            AND    IMT.inventory_item_id   = ioqd.inventory_item_id
            AND    IMT.ORGANIZATION_ID     = ioqd.organization_id
                   /*    AND    (
                   inv.CODE_NAME IN ( :p_org_name )
                   OR least(:p_org_name) IS NULL ) */
            AND    (
                     inv.organization_id IN ( :p_org_name )
                     OR least(:p_org_name) IS NULL )
            AND    (
                     esib.item_number IN (:p_item)
                     OR COALESCE (:p_item,NULL) IS NULL )
            AND    trunc(from_tz(CAST(imt.TRANSACTION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= nvl(:p_schedule_ship_date_from, trunc(from_tz(CAST(imt.TRANSACTION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
            AND    trunc(from_tz(CAST(imt.TRANSACTION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_schedule_ship_date_to, trunc(from_tz(CAST(imt.TRANSACTION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
            --
     )
SELECT
         C.*
       , ( nvl(C.ordered_qty, 0) - ABS(nvl(C.shorted_units, 0)) ) /nullif( nvl(C.ordered_qty,0) ,0) Fill_Rate
FROM     (
                SELECT
                       B.*
                     ,
                       Case
                       WHEN
                         B.Short_qty>0
                       then
                         0
                       else
                         B.Short_qty
                       END shorted_units
                     ,
                       case
                       when
                         B.available_qty<0
                       then
                         0
                       else
                         b.available_qty
                       end available
                       /* ,
                       Case
                       WHEN
                       LAG(B.available) over
                       (
                       Partition by B.item_number
                       order by B.organization_code
                       , B.schedule_ship_date
                       , B.Order_number
                       , B.item_number
                       )
                       - B.ORDERED_QTY > 0
                       then
                       0
                       else
                       LAG(B.available) over
                       (
                       Partition by B.item_number
                       order by B.organization_code
                       , B.schedule_ship_date
                       , B.Order_number
                       , B.item_number
                       )
                       - B.ORDERED_QTY
                       END shorted_units */
                FROM   (
                              SELECT
                                     A.*
                                   , NVL(A.onhand_quantity,0)+ SUM(NVL(A.inbound,0)-NVL(A.ordered_qty,0)) over
                                                                                                               (
                                                                                                                 Partition by A.item_number
                                                                                                                 order by A.organization_code
                                                                                                                 , A.schedule_ship_date
                                                                                                                 , A.Order_number
                                                                                                                 , A.item_number ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
                                                                                                               )
                                     available_qty
                                     -- , NVL(A.onhand_quantity,0) + NVL(A.inbound,0)-NVL(A.ordered_qty,0) available
                                   ,
                                     CASE
                                     WHEN
                                       NVL(A.onhand_quantity,0)+ SUM(NVL(A.inbound,0)-NVL(A.ordered_qty,0)) over
                                                                                                                 (
                                                                                                                   Partition by A.item_number
                                                                                                                   order by A.organization_code
                                                                                                                   , A.schedule_ship_date
                                                                                                                   , A.Order_number
                                                                                                                   , A.item_number ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
                                                                                                                 )
                                       >0
                                     THEN
                                       (NVL(A.onhand_quantity,0)+ SUM(NVL(A.inbound,0)-NVL(A.ordered_qty,0)) over
                                                                                                                  (
                                                                                                                    Partition by A.item_number
                                                                                                                    order by A.organization_code
                                                                                                                    , A.schedule_ship_date
                                                                                                                    , A.Order_number
                                                                                                                    , A.item_number ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
                                                                                                                  )
                                       )- (NVL(A.ordered_qty,0))
                                     ELSE
                                       0-(NVL(A.ordered_qty,0))
                                     END Short_qty
                                     -- , NVL(A.onhand_quantity,0) + NVL(A.inbound,0)-NVL(A.ordered_qty,0) -(NVL(A.ordered_qty,0)) AS Short_qty
                              FROM   (
                                            SELECT
                                                   *
                                            FROM   Main_SO
                                            
                                            UNION ALL
                                            
                                            SELECT
                                                   *
                                            FROM   Main_TO
                                            
                                            UNION ALL
                                            
                                            SELECT
                                                   *
                                            FROM   Main_MTL
                                            
                                            UNION ALL
                                            
                                            SELECT
                                                   *
                                            FROM   Main_WO
                                            ----
                                     )A
                              where  1=1
                              -----
                       ) B
                where  1=1---
         )C
where    1=1
AND      (
           c.csr IN ( :p_csr )
           OR least(:p_csr) IS NULL )
AND      (
           c.dpg IN ( :p_dpg )
           OR least(:p_dpg) IS NULL )
AND      (
           c.corporate_customer IN ( :p_corp_cust )
           OR least(:p_corp_cust) IS NULL )
AND      (
           c.document_type IN ( :p_doc_type )
           OR least(:p_doc_type) IS NULL )
AND      (
           c.brand_code IN ( :p_brand )
           OR least(:p_brand) IS NULL )
AND      (
           c.sales_channel IN ( :p_sales_channel )
           OR least(:p_sales_channel) IS NULL )
AND      (
           c.department IN ( :p_dept )
           OR least(:p_dept) IS NULL )
AND      (
           c.freight_terms IN ( :p_freight )
           OR least(:p_freight) IS NULL )
order by schedule_ship_date
       , Order_number
       , item_number