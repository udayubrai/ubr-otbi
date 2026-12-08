-- ============================================================
-- REPORT  : Shipments Invoices (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_LOOKUPS, GL_LEDGER_LE_V, GL_LEDGERS, GL_PERIODS, HR_ORGANIZATION_UNITS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTY_SITES, INV_QTY, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_BRAND, :P_CARRIER, :P_CORPORATE_CUSTOMER, :P_FISCAL_YEAR, :P_FREIGHT_TERMS, :P_PRODUCT_LINE, :P_SALES_CHANNEL
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 808.sql (last saved 2026-11-25)
-- FAMILY  : F102 (variant)
-- TAGS    : shipments, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--Freight Terms - Trends Query
WITH period_range AS
     (
            SELECT
                   period_name
                 , start_date
                 , end_date
                 , period_num
                 , ROW_NUMBER() OVER (ORDER BY period_num) AS period_seq
                 , TO_CHAR(end_date, 'YYYYMM') AS period_label
            FROM   gl_periods
            WHERE  period_set_name = '4-4-5 Fiscal'
            AND    (
                     PERIOD_YEAR IN (:P_FISCAL_YEAR)
                     OR LEAST(:P_FISCAL_YEAR) IS NULL)
            AND    adjustment_period_flag = 'N' )
   , inv_qty AS
     (
              SELECT
                       TO_NUMBER(RL.INTERFACE_LINE_ATTRIBUTE5) FULFILL_LINE_ID
                     , MIN(RCT.TRX_DATE) INVOICE_DATE
                     , SUM(RL.QUANTITY_INVOICED) QUANTITY_INVOICED
              FROM     RA_CUSTOMER_TRX_ALL RCT
                     , RA_CUSTOMER_TRX_LINES_ALL RL
              WHERE    RCT.CUSTOMER_TRX_ID = RL.CUSTOMER_TRX_ID
              AND      RCT.COMPLETE_FLAG = 'Y'
              AND      RCT.TRX_CLASS IN ('INV'
                                       , 'CM'
                                       , 'ONACC')
              AND      RL.LINE_TYPE = 'LINE'
              AND      RL.INTERFACE_LINE_ATTRIBUTE5 IS NOT NULL
              GROUP BY TO_NUMBER(RL.INTERFACE_LINE_ATTRIBUTE5) )
   , base_data AS
     (
              SELECT
                       fnd.meaning freight_terms
                     , glp.period_name fiscal_period
                     , glp.period_year fiscal_year
                     , pr.period_seq
                     , pr.period_label
                     , eie_wms.attribute_number11
                     , ( SUM(
                         CASE
                         WHEN
                           dla.ordered_uom = 'PL'
                         THEN
                           esib.unit_weight * (eie_pc.attribute_number1 * eie_pc.attribute_number2) * INV_QTY.QUANTITY_INVOICED
                         ELSE
                           esib.unit_weight * INV_QTY.QUANTITY_INVOICED
                         END ) + SUM(
                         CASE
                         WHEN
                           dla.ordered_uom = 'PL'
                         THEN
                           INV_QTY.QUANTITY_INVOICED
                         ELSE
                           INV_QTY.QUANTITY_INVOICED / NULLIF((eie_pc.attribute_number1 * eie_pc.attribute_number2), 0)
                         END ) * NVL(eie_wms.attribute_number11, 0) ) shipped_lbs
              FROM     doo_headers_all dha
                     , doo_lines_all dla
                     , doo_fulfill_lines_all dfla
                     , egp_system_items_vl esib
                     , fnd_lookups fnd
                     , hr_organization_units hou
                     , gl_ledger_le_v gllev
                     , gl_ledgers gll
                     , gl_periods glp
                     , ego_item_eff_b eie_pc
                     , period_range pr
                     , ego_item_eff_b eie_wms
                     , inv_qty INV_QTY
                     , doo_order_addresses doa_ship
                     , hz_party_sites hps
                     , hz_cust_acct_sites_all hcasa
                     , hz_cust_site_uses_all hcsua
                     , (
                                SELECT
                                         dd.source_shipment_id
                                       , MAX(nd.attribute3) carrier
                                FROM     wsh_delivery_details dd
                                       , wsh_delivery_assignments da
                                       , wsh_new_deliveries nd
                                WHERE    dd.delivery_detail_id = da.delivery_detail_id
                                AND      nd.delivery_id = da.delivery_id
                                GROUP BY dd.source_shipment_id ) ship
              WHERE    1=1
              AND      dha.header_id = dla.header_id
              AND      dla.line_id = dfla.line_id
              AND      dfla.fulfill_line_id = INV_QTY.FULFILL_LINE_ID
              AND      dfla.freight_terms_code_f = fnd.lookup_code
              AND      fnd.lookup_type = 'WSH_FREIGHT_CHARGE_TERMS'
              AND      dfla.fulfill_org_id = hou.organization_id(+)
              AND      dla.inventory_item_id = esib.inventory_item_id
              AND      dla.inventory_organization_id = esib.organization_id
              AND      dha.legal_entity_id = gllev.legal_entity_id
              AND      gllev.ledger_id = gll.ledger_id
              AND      glp.period_set_name = gll.period_set_name
              AND      glp.period_type = gll.accounted_period_type
              AND      TRUNC(INV_QTY.INVOICE_DATE) BETWEEN glp.start_date AND glp.end_date
              AND      pr.period_name = glp.period_name
              AND      (
                         GLP.PERIOD_YEAR IN (:P_FISCAL_YEAR)
                         OR LEAST(:P_FISCAL_YEAR) IS NULL)
              AND      dha.status_code IN ('OPEN'
                                         , 'CLOSED'
                                         , 'PARTIAL_CLOSE')
              AND      esib.item_class_code = 'Finished_Good'
              AND      esib.inventory_item_id = eie_pc.inventory_item_id(+)
              AND      esib.organization_id = eie_pc.organization_id(+)
              AND      eie_pc.context_code(+) = 'PalletConfiguration'
              AND      esib.inventory_item_id = eie_wms.inventory_item_id(+)
              AND      esib.organization_id = eie_wms.organization_id(+)
              AND      eie_wms.context_code(+) = 'WMS Attributes'
              AND      dfla.fulfill_line_id = ship.source_shipment_id(+)
              AND      dha.header_id = doa_ship.header_id
              AND      doa_ship.address_use_type = 'SHIP_TO'
              AND      hps.party_site_id = doa_ship.party_site_id
              AND      hps.party_site_id = hcasa.party_site_id
              AND      hcasa.cust_acct_site_id = hcsua.cust_acct_site_id
              AND      hcsua.attribute16 IN ('DT'
                                           , 'NA')
              AND      (
                         COALESCE(:P_Sales_Channel, NULL) IS NULL
                         OR HCSUA.ATTRIBUTE16 IN (:P_Sales_Channel))
              AND      (
                         COALESCE(:P_Freight_Terms, NULL) IS NULL
                         OR FND.MEANING IN (:P_Freight_Terms))
              AND      (
                         COALESCE(:P_Carrier, NULL) IS NULL
                         OR SHIP.CARRIER IN (:P_Carrier))
              AND      (
                         COALESCE(:P_Corporate_Customer, NULL) IS NULL
                         OR TO_CHAR(HCSUA.ATTRIBUTE_NUMBER2) IN (:P_Corporate_Customer))
              AND      (
                         COALESCE(:P_Product_Line, NULL) IS NULL
                         OR EXISTS
                         (
                                SELECT
                                       1
                                FROM   EGO_ITEM_EFF_B EIE_PL
                                WHERE  EIE_PL.INVENTORY_ITEM_ID = ESIB.INVENTORY_ITEM_ID
                                AND    EIE_PL.ORGANIZATION_ID = ESIB.ORGANIZATION_ID
                                AND    EIE_PL.CONTEXT_CODE = 'Planning Attributes'
                                AND    EIE_PL.ATTRIBUTE_CHAR2 IN (:P_Product_Line) ) )
              AND      (
                         COALESCE(:P_Brand, NULL) IS NULL
                         OR EXISTS
                         (
                                SELECT
                                       1
                                FROM   EGO_ITEM_EFF_B EIE_BR
                                WHERE  EIE_BR.INVENTORY_ITEM_ID = ESIB.INVENTORY_ITEM_ID
                                AND    EIE_BR.ORGANIZATION_ID = ESIB.ORGANIZATION_ID
                                AND    EIE_BR.CONTEXT_CODE = 'Sales Attributes'
                                AND    EIE_BR.ATTRIBUTE_CHAR4 IN (:P_Brand) ) )
              GROUP BY fnd.meaning
                     , glp.period_name
                     , glp.period_year
                     , pr.period_seq
                     , pr.period_label
                     , eie_wms.attribute_number11 )
   , period_agg AS
     (
              SELECT
                       freight_terms
                     , fiscal_period
                     , fiscal_year
                     , period_seq
                     , period_label
                     , SUM(shipped_lbs) AS shipped_lbs
              FROM     base_data
              GROUP BY freight_terms
                     , fiscal_period
                     , fiscal_year
                     , period_seq
                     , period_label )
   , base_with_pct AS
     (
            SELECT
                   freight_terms
                 , fiscal_period
                 , fiscal_year
                 , period_seq
                 , period_label
                 , shipped_lbs
                 , shipped_lbs * 100 / NULLIF(SUM(shipped_lbs) OVER
                                                                    (
                                                                      PARTITION BY fiscal_period
                                                                    )
                 , 0) AS pct_within_period
                 , shipped_lbs * 100 / NULLIF(SUM(shipped_lbs) OVER
                                                                    (
                                                                      PARTITION BY freight_terms
                                                                    )
                 , 0) AS pct_within_freight_term
            FROM   period_agg )
   , pivoted AS
     (
              SELECT
                       freight_terms
                     , SUM(shipped_lbs) AS yearly_shipped
                     , (
                              SELECT
                                     MAX(period_label)
                              FROM   period_range
                              WHERE  period_seq = 1) AS p1_label
                     , (
                              SELECT
                                     MAX(period_label)
                              FROM   period_range
                              WHERE  period_seq = 2) AS p2_label
                     , (
                              SELECT
                                     MAX(period_label)
                              FROM   period_range
                              WHERE  period_seq = 3) AS p3_label
                     , (
                              SELECT
                                     MAX(period_label)
                              FROM   period_range
                              WHERE  period_seq = 4) AS p4_label
                     , (
                              SELECT
                                     MAX(period_label)
                              FROM   period_range
                              WHERE  period_seq = 5) AS p5_label
                     , (
                              SELECT
                                     MAX(period_label)
                              FROM   period_range
                              WHERE  period_seq = 6) AS p6_label
                     , (
                              SELECT
                                     MAX(period_label)
                              FROM   period_range
                              WHERE  period_seq = 7) AS p7_label
                     , (
                              SELECT
                                     MAX(period_label)
                              FROM   period_range
                              WHERE  period_seq = 8) AS p8_label
                     , (
                              SELECT
                                     MAX(period_label)
                              FROM   period_range
                              WHERE  period_seq = 9) AS p9_label
                     , (
                              SELECT
                                     MAX(period_label)
                              FROM   period_range
                              WHERE  period_seq = 10) AS p10_label
                     , (
                              SELECT
                                     MAX(period_label)
                              FROM   period_range
                              WHERE  period_seq = 11) AS p11_label
                     , (
                              SELECT
                                     MAX(period_label)
                              FROM   period_range
                              WHERE  period_seq = 12) AS p12_label
                     , NVL(ROUND(MAX(
                         CASE
                         WHEN
                           period_seq = 1
                         THEN
                           pct_within_period
                         END), 1), 0) AS apr1
                     , NVL(ROUND(MAX(
                         CASE
                         WHEN
                           period_seq = 2
                         THEN
                           pct_within_period
                         END), 1), 0) AS may1
                     , NVL(ROUND(MAX(
                         CASE
                         WHEN
                           period_seq = 3
                         THEN
                           pct_within_period
                         END), 1), 0) AS jun1
                     , NVL(ROUND(MAX(
                         CASE
                         WHEN
                           period_seq = 4
                         THEN
                           pct_within_period
                         END), 1), 0) AS jul1
                     , NVL(ROUND(MAX(
                         CASE
                         WHEN
                           period_seq = 5
                         THEN
                           pct_within_period
                         END), 1), 0) AS aug1
                     , NVL(ROUND(MAX(
                         CASE
                         WHEN
                           period_seq = 6
                         THEN
                           pct_within_period
                         END), 1), 0) AS sep1
                     , NVL(ROUND(MAX(
                         CASE
                         WHEN
                           period_seq = 7
                         THEN
                           pct_within_period
                         END), 1), 0) AS oct1
                     , NVL(ROUND(MAX(
                         CASE
                         WHEN
                           period_seq = 8
                         THEN
                           pct_within_period
                         END), 1), 0) AS nov1
                     , NVL(ROUND(MAX(
                         CASE
                         WHEN
                           period_seq = 9
                         THEN
                           pct_within_period
                         END), 1), 0) AS dec1
                     , NVL(ROUND(MAX(
                         CASE
                         WHEN
                           period_seq = 10
                         THEN
                           pct_within_period
                         END), 1), 0) AS jan1
                     , NVL(ROUND(MAX(
                         CASE
                         WHEN
                           period_seq = 11
                         THEN
                           pct_within_period
                         END), 1), 0) AS feb1
                     , NVL(ROUND(MAX(
                         CASE
                         WHEN
                           period_seq = 12
                         THEN
                           pct_within_period
                         END), 1), 0) AS mar1
              FROM     base_with_pct
              GROUP BY freight_terms )
   , grand_total AS
     (
            SELECT
                   SUM(yearly_shipped) AS grand_shipped
            FROM   pivoted )
SELECT
           ROUND(p.yearly_shipped * 100 / NULLIF(g.grand_shipped, 0), 1) AS total
         , p.freight_terms
         , p.p1_label
         , p.p2_label
         , p.p3_label
         , p.p4_label
         , p.p5_label
         , p.p6_label
         , p.p7_label
         , p.p8_label
         , p.p9_label
         , p.p10_label
         , p.p11_label
         , p.p12_label
         , p.apr1
         , p.may1
         , p.jun1
         , p.jul1
         , p.aug1
         , p.sep1
         , p.oct1
         , p.nov1
         , p.dec1
         , p.jan1
         , p.feb1
         , p.mar1
FROM       pivoted p
CROSS JOIN grand_total g
ORDER BY p.freight_terms