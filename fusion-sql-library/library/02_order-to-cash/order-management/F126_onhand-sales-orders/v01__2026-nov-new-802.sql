-- ============================================================
-- REPORT  : Onhand Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, DOO_STATUSES_VL, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_V, EGP_SYSTEM_ITEMS_VL, FND_FLEX_VALUE_SETS, FND_FLEX_VALUES, FND_FLEX_VALUES_TL, FND_VS_VALUE_SETS, FND_VS_VALUES_VL, HR_ORGANIZATION_UNITS, HR_ORGANIZATION_UNITS_F_TL, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTY_SITES, INV_MATERIAL_TXNS, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, MSC_SR_LOOKUP_VALUES_TL, MTL_TRANSACTION
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 802.sql (last saved 2026-11-25)
-- FAMILY  : F126 (variant)
-- TAGS    : onhand, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===================================================================================================*
|                         Open Order Item Availability Report                                      |
|--------------------------------------------------------------------------------------------------- |
|                                   MODIFICATION LOG                                                   |
|--------------------------------------------------------------------------------------------------- |
|   Date                |   Author          |   Description                                                        |
|--------------------- |------------------ |-------------------------------------------------------- |
|  16 March 2026              | Chinmayee K      | Creation of the report as per the   spec document   |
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
            AND    sysdate BETWEEN HOUF.EFFECTIVE_START_DATE( +) AND HOUF.EFFECTIVE_END_DATE(+) )
   , dfla_shipped AS
     (
            SELECT
                   header_id
            FROM   doo_fulfill_lines_all
            WHERE  status_code <> 'SHIPPED' )
   , wo AS
     (
            SELECT
                   'WO'                                                            AS Recordtype
                 , WORK_ORDER_NUMBER                                               AS order_number
                 , CAST(NULL AS NUMBER)                                            AS FULFILL_LINE_NUMBER
                 , ONM.organization_code                                           AS org_code
                 , ( wob.planned_start_quantity - nvl(wob.completed_quantity, 0) ) AS fulfillment_ordered_qty
                 , CAST(NULL AS VARCHAR2(100))                                     AS STATUS_CODE
                 , (
                          SELECT
                                 SUM(transaction_quantity)
                          FROM   inv_onhand_quantities_detail ioqd
                          WHERE  ioqd.inventory_item_id = wob.inventory_item_id
                          AND    ioqd.organization_id   = wob.organization_id )                                             AS current_onhand_qty
                 , CAST(NULL AS VARCHAR2(100))                                                                              AS customer_po_number
                 , to_char(from_tz(CAST(wob.planned_completion_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'YYYY/MM/DD') AS schedule_ship_date
                 , CAST(NULL AS VARCHAR2(100))                                                                              AS ship_to_site_name
                 , CAST(NULL AS VARCHAR2(100))                                                                              AS region
                 , CAST(NULL AS VARCHAR2(100))                                                                              AS corporate_customer
                 , CAST(NULL AS VARCHAR2(100))                                                                              AS csr
                 , CAST(NULL AS VARCHAR2(100))                                                                              AS sales_channel
                 , CAST(NULL AS VARCHAR2(100))                                                                              AS department
                 , ONM.CODE_NAME                                                                                            AS organization_code
                 , esib.item_number                                                                                         AS item_number
                 , esib.description                                                                                         AS Description
                 , CAST(NULL AS VARCHAR2(100))                                                                              AS attribute_char1
                 , CAST(NULL AS VARCHAR2(100))                                                                              AS dpg
                 , CAST(NULL AS VARCHAR2(100))                                                                              AS brand_code
                 , CAST(NULL AS NUMBER)                                                                                     AS ordered_qty
                 , CAST(NULL AS VARCHAR2(100))                                                                              AS freight_terms
                 , CAST(NULL AS NUMBER)                                                                                     AS shorted_units
                 , CAST(NULL AS NUMBER)                                                                                     AS inbound
                 , 'Work Order'                                                                                             AS document_type
                 , CAST(NULL AS NUMBER)                                                                                     AS fill_rate
            FROM   wie_work_orders_b                                                                                        wob
                 , wie_wo_statuses_vl                                                                                       wst
                 , egp_system_items_VL                                                                                      esib
                 , ORG_NAMES                                                                                                ONM
            WHERE  1 =1
                   -- AND    wob.organization_id      = iop.organization_id
            AND    wob.organization_id      = ONM.organization_id
            AND    wob.inventory_item_id    = esib.inventory_item_id
            AND    wob.organization_id      = esib.organization_id
            AND    wob.work_order_status_id = wst.wo_status_id
            AND    wst.wo_status_name NOT IN ( 'Canceled'
                                             , 'Closed'
                                             , 'Completed'
                                             , 'Aborted' ))
   , MTL_Transaction AS
     (
            SELECT
                   'IMT'                           AS Recordtype
                 , TO_CHAR(imt.tRX_source_line_ID) Order_number
                 , CAST(NULL AS NUMBER)            AS FULFILL_LINE_NUMBER
                 , INV.CODE_NAME                   AS org_code
                 , NVL(imt.PRIMARY_QUANTITY,0)     AS fulfillment_ordered_qt
                 , CAST(NULL AS VARCHAR2(100))     AS STATUS_CODE
                 , ioqd.onhand_qty                 AS current_onhand_qty
                   -----------
                 , CAST(NULL AS VARCHAR2(100))                                                                       AS customer_po_number
                 , to_char(from_tz(CAST(imt.TRANSACTION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'YYYY/MM/DD') AS schedule_ship_date
                 , CAST(NULL AS VARCHAR2(100))                                                                       AS ship_to_site_name
                 , CAST(NULL AS VARCHAR2(100))                                                                       AS region
                 , CAST(NULL AS VARCHAR2(100))                                                                       AS corporate_customer
                 , CAST(NULL AS VARCHAR2(100))                                                                       AS csr
                 , CAST(NULL AS VARCHAR2(100))                                                                       AS sales_channel
                 , CAST(NULL AS VARCHAR2(100))                                                                       AS department
                 , CAST(NULL AS VARCHAR2(100))                                                                       AS organization_code
                 , esib.item_number                                                                                  AS item_number
                 , esib.description                                                                                  AS Description
                 , CAST(NULL AS VARCHAR2(100))                                                                       AS attribute_char1
                 , CAST(NULL AS VARCHAR2(100))                                                                       AS dpg
                 , CAST(NULL AS VARCHAR2(100))                                                                       AS brand_code
                 , NVL(imt.PRIMARY_QUANTITY,0)                                                                       AS ordered_qty
                 , CAST(NULL AS VARCHAR2(100))                                                                       AS freight_terms
                 , CAST(NULL AS NUMBER)                                                                              AS shorted_units
                 , NVL(imt.PRIMARY_QUANTITY,0)                                                                       AS inbound
                 , 'In transit shipment line'                                                                        AS document_type
                 , CAST(NULL AS NUMBER)                                                                              AS fill_rate
                   -----------
            from   INV_MATERIAL_TXNS  IMT
                 , EGP_SYSTEM_ITEMS_V ESIB
                 , ORG_NAMES          INV
                 , onhand             ioqd
            where  1                       =1
            AND    IMT.TRANSACTION_TYPE_ID = 61
            AND    IMT.ORGANIZATION_ID     = inv.organization_id
            AND    IMT.inventory_item_id   = esib.inventory_item_id
            AND    IMT.ORGANIZATION_ID     = esib.organization_id
            AND    IMT.inventory_item_id   = ioqd.inventory_item_id
            AND    IMT.ORGANIZATION_ID     = ioqd.organization_id)
SELECT
       A.*
     , A.current_onhand_qty+ SUM(A.inbound) over
                                                 (
                                                   Partition by A.item_number
                                                   order by A.organization_code
                                                   , A.item_number
                                                   , A.Order_number ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
                                                 )
       New_Item_QTY
FROM   (
              SELECT
                     'SO' Recordtype
                   , dha.order_number
                   , dfla.FULFILL_LINE_NUMBER
                   , iop.organization_code org_code
                   , dfla.ordered_qty      AS fulfillment_ordered_qty
                     -- , dfla.fulfill_line_status
                   , dfla.STATUS_CODE
                   , (
                            SELECT
                                   SUM(transaction_quantity)
                            FROM   inv_onhand_quantities_detail ioqd
                            WHERE  ioqd.inventory_item_id = dfla.inventory_item_id
                            AND    ioqd.organization_id   = dfla.inventory_organization_id ) AS current_onhand_qty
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
                   , esi.item_number
                   , esi.description
                   , egf.attribute_char1
                   , ( dpg.value
                     ||' - '
                     ||dpg.description ) dpg
                   , ( brand.value
                     ||' - '
                     ||brand.description ) brand_code
                   , dfla.ordered_qty
                   , ft.meaning                                                                                    freight_terms
                   , nvl(dfla.canceled_qty,0)                                                                      shorted_units
                   , nvl(dfla.ordered_qty, 0)                                                                      inbound
                   , 'Sales Order'                                                                                 document_type
                   , ( nvl(dfla.ordered_qty, 0) - nvl(dfla.canceled_qty, 0) ) /nullif( nvl(dfla.ordered_qty,0) ,0) fill_rate
              FROM   fusion.doo_headers_all                                                                        dha
                   , fusion.doo_lines_all                                                                          dla
                   , fusion.doo_fulfill_lines_all                                                                  dfla
                   , fusion.egp_system_items_vl                                                                    esi
                   , fusion.inv_org_parameters                                                                     iop
                   , ft
                   , cs
                   , reg
                   , dep
                   , dpg
                   , brand
                   , cor
                   , sales
                   , dfla_shipped
                   , doo_headers_eff_b      dhe
                   , ego_item_eff_b         egf
                   , inv_org_parameters     inv
                   , hr_organization_units  hro
                   , doo_statuses_vl        dsv
                   , doo_order_addresses    doa
                   , hz_party_sites         hps
                   , hz_cust_acct_sites_all hcas
                   , hz_cust_site_uses_all  hcsua --,resord
              WHERE  1=1
                     /*    NOT EXISTS (
                     SELECT
                     1
                     FROM
                     resord
                     WHERE
                     dha.header_id = demand_source_header_id
                     ) */
              AND    dfla.inventory_organization_id           = iop.organization_id
              AND    nvl(dha.SOURCE_DOCUMENT_TYPE_CODE ,'SO') = 'SO'
              AND    dha.submitted_flag                       = 'Y'
              AND    dha.status_code NOT IN ( 'CANCELED'
                                            , 'CLOSED'
                                            , 'DOO_DRAFT' )
              AND    dha.order_type_code NOT IN ( 'RETURN'
                                                , 'BILL_ONLY' )
              AND    dla.status_code NOT IN ( 'CANCELED'
                                            , 'CLOSED' )
              AND    dfla.status_code NOT IN ( 'CANCELED'
                                             , 'CLOSED'
                                             , 'CANCEL_PENDING'
                                             , 'DOO_CANCEL_REQUESTED' )
              AND    dha.header_id                  = dfla_shipped.header_id
              AND    dha.header_id                  = dla.header_id
              AND    dfla.inventory_item_id         = esi.inventory_item_id
              AND    dfla.inventory_organization_id = esi.organization_id
              AND    dla.line_id                    = dfla.line_id
              AND    hcsua.attribute16              = sales.flex_value (+)
              AND    hcsua.attribute_number2        = cor.value (       +)
              AND    dhe.attribute_char3            = cs.value (        +)
              AND    hcsua.attribute3               = reg.value (       +)
              AND    hcsua.attribute15              = dep.value (       +)
              AND    esi.inventory_item_id          = egf.inventory_item_id
              AND    esi.inventory_organization_id  = egf.organization_id
              AND    egf.context_code               = 'Sales Attributes'
              AND    egf.attribute_char1            = dpg.value (  +)
              AND    egf.attribute_char4            = brand.value (+)
              AND    dfla.freight_terms_code        = ft.lookup_code
              AND    dha.header_id                  = dhe.header_id
              AND    dhe.context_code               = 'Generic_Header'
              AND    dfla.fulfill_org_id            = inv.organization_id (+)
              AND    inv.organization_id            = hro.organization_id (+)
              AND    dsv.status_code                = dfla.status_code
              AND    dha.header_id                  = doa.header_id
              AND    doa.address_use_type           = 'SHIP_TO' ----for ship to site name
              AND    doa.party_site_id              = hps.party_site_id
              AND    hps.party_site_id              = hcas.party_site_id
              AND    hcas.cust_acct_site_id         = hcsua.cust_acct_site_id
              AND    hcsua.site_use_code            = 'SHIP_TO' ----------for ship to site name
              
              UNION
              
              SELECT
                     'TO' Recordtype
                   , dha.order_number
                   , dfla.FULFILL_LINE_NUMBER
                   , iop.organization_code org_code
                   , dfla.ordered_qty      AS fulfillment_ordered_qty
                     -- , dfla.fulfill_line_status
                   , dfla.STATUS_CODE
                   , (
                            SELECT
                                   SUM(transaction_quantity)
                            FROM   inv_onhand_quantities_detail ioqd
                            WHERE  ioqd.inventory_item_id = dfla.inventory_item_id
                            AND    ioqd.organization_id   = dfla.inventory_organization_id ) AS current_onhand_qty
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
                   , esi.item_number
                   , esi.description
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
                     -- , nvl(ioqd.onhand_qty ,0) onhand_quantity
                     -- , nvl(ioqd.onhand_qty ,0) onhand_quantity
                     -- , nvl(su.order_quantity,0) inbound
                   , nvl(dfla.ordered_qty,0) inbound
                   , 'Transfer Order'        document_type
                     -- , ( nvl(ioqd.onhand_qty, 0) ) - ( nvl(dfla.ordered_qty, 0)  ) available
                   , ( nvl(dfla.ordered_qty, 0) - nvl(dfla.canceled_qty, 0) ) /nullif( nvl(dfla.ordered_qty,0) ,0) fill_rate
              FROM   fusion.doo_headers_all                                                                        dha
                   , fusion.doo_lines_all                                                                          dla
                   , fusion.doo_fulfill_lines_all                                                                  dfla
                   , fusion.egp_system_items_VL                                                                    esi
                   , fusion.inv_org_parameters                                                                     iop
                   , ft
                   , cs
                   , reg
                   , dep
                   , dpg
                   , brand
                   , cor
                   , sales
                   , dfla_shipped
                   , doo_headers_eff_b      dhe
                   , ego_item_eff_b         egf
                   , inv_org_parameters     inv
                   , hr_organization_units  hro
                   , doo_statuses_vl        dsv
                   , doo_order_addresses    doa
                   , hz_party_sites         hps
                   , hz_cust_acct_sites_all hcas
                   , hz_cust_site_uses_all  hcsua --,resord
              WHERE  1=1
                     /*    NOT EXISTS (
                     SELECT
                     1
                     FROM
                     resord
                     WHERE
                     dha.header_id = demand_source_header_id
                     ) */
              AND    dfla.inventory_organization_id           = iop.organization_id
              AND    nvl(dha.SOURCE_DOCUMENT_TYPE_CODE ,'SO') = 'TO'
              AND    dha.submitted_flag                       = 'Y'
              AND    dha.status_code NOT IN ( 'CANCELED'
                                            , 'CLOSED'
                                            , 'DOO_DRAFT' )
              AND    dha.order_type_code NOT IN ( 'RETURN'
                                                , 'BILL_ONLY' )
              AND    dla.status_code NOT IN ( 'CANCELED'
                                            , 'CLOSED' )
              AND    dfla.status_code NOT IN ( 'CANCELED'
                                             , 'CLOSED'
                                             , 'CANCEL_PENDING'
                                             , 'DOO_CANCEL_REQUESTED' )
              AND    dha.header_id                  = dfla_shipped.header_id
              AND    dha.header_id                  = dla.header_id
              AND    dfla.inventory_item_id         = esi.inventory_item_id
              AND    dfla.inventory_organization_id = esi.organization_id
              AND    dla.line_id                    = dfla.line_id
              AND    hcsua.attribute16              = sales.flex_value (+)
              AND    hcsua.attribute_number2        = cor.value (       +)
              AND    dhe.attribute_char3            = cs.value (        +)
              AND    hcsua.attribute3               = reg.value (       +)
              AND    hcsua.attribute15              = dep.value (       +)
              AND    esi.inventory_item_id          = egf.inventory_item_id
              AND    esi.inventory_organization_id  = egf.organization_id
              AND    egf.context_code               = 'Sales Attributes'
              AND    egf.attribute_char1            = dpg.value (  +)
              AND    egf.attribute_char4            = brand.value (+)
              AND    dfla.freight_terms_code        = ft.lookup_code
              AND    dha.header_id                  = dhe.header_id
              AND    dhe.context_code               = 'Generic_Header'
              AND    dfla.fulfill_org_id            = inv.organization_id (+)
              AND    inv.organization_id            = hro.organization_id (+)
              AND    dsv.status_code                = dfla.status_code
              AND    dha.header_id                  = doa.header_id
              AND    doa.address_use_type           = 'SHIP_TO' ----for ship to site name
              AND    doa.party_site_id              = hps.party_site_id
              AND    hps.party_site_id              = hcas.party_site_id
              AND    hcas.cust_acct_site_id         = hcsua.cust_acct_site_id
              AND    hcsua.site_use_code            = 'SHIP_TO' ----------for ship to site name
              
              UNION
              
              SELECT
                     *
              FROM   wo
              
              UNION
              
              SELECT
                     *
              FROM   MTL_Transaction )A