-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_LOOKUPS, GL_LEDGER_LE_V, GL_LEDGERS, GL_PERIODS, HR_ORGANIZATION_UNITS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTY_SITES, INV_QTY, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_BRAND, :P_CARRIER, :P_CORPORATE_CUSTOMER, :P_FISCAL_YEAR, :P_FREIGHT_TERMS, :P_PRODUCT_LINE, :P_SALES_CHANNEL
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 809.sql (last saved 2026-11-25)
-- FAMILY  : F102 (variant)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--Bracket Trends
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
                   glp.period_name AS fiscal_period
                 , glp.period_year AS fiscal_year
                 , pr.period_seq
                 , dha.order_number
                 , fnd.meaning AS freight_terms
                 , fnd.lookup_code AS freight_terms_code
                 ,
                   CASE
                   WHEN
                     dla.ordered_uom = 'PL'
                   THEN
                     esib.unit_weight * (eie_pc.attribute_number1 * eie_pc.attribute_number2) * INV_QTY.QUANTITY_INVOICED
                   ELSE
                     esib.unit_weight * INV_QTY.QUANTITY_INVOICED
                   END AS line_gross_weight
            FROM   doo_headers_all dha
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
            WHERE  dha.header_id = dla.header_id
            AND    dla.line_id = dfla.line_id
            AND    dfla.fulfill_line_id = INV_QTY.FULFILL_LINE_ID
            AND    dfla.freight_terms_code_f = fnd.lookup_code
            AND    fnd.lookup_type = 'WSH_FREIGHT_CHARGE_TERMS'
            AND    dfla.fulfill_org_id = hou.organization_id(+)
            AND    dla.inventory_item_id = esib.inventory_item_id
            AND    dla.inventory_organization_id = esib.organization_id
            AND    dha.legal_entity_id = gllev.legal_entity_id
            AND    gllev.ledger_id = gll.ledger_id
            AND    glp.period_set_name = gll.period_set_name
            AND    glp.period_type = gll.accounted_period_type
            AND    TRUNC(INV_QTY.INVOICE_DATE) BETWEEN glp.start_date AND glp.end_date
            AND    pr.period_name = glp.period_name
            AND    (
                     GLP.PERIOD_YEAR IN (:P_FISCAL_YEAR)
                     OR LEAST(:P_FISCAL_YEAR) IS NULL)
            AND    dha.status_code IN ('OPEN'
                                     , 'CLOSED'
                                     , 'PARTIAL_CLOSE')
            AND    esib.item_class_code = 'Finished_Good'
            AND    esib.inventory_item_id = eie_pc.inventory_item_id(+)
            AND    esib.organization_id = eie_pc.organization_id(+)
            AND    eie_pc.context_code(+) = 'PalletConfiguration'
            AND    dfla.fulfill_line_id = ship.source_shipment_id(+)
            AND    dha.header_id = doa_ship.header_id
            AND    doa_ship.address_use_type = 'SHIP_TO'
            AND    hps.party_site_id = doa_ship.party_site_id
            AND    hps.party_site_id = hcasa.party_site_id
            AND    hcasa.cust_acct_site_id = hcsua.cust_acct_site_id
            AND    hcsua.attribute16 IN ('DT'
                                       , 'NA')
            AND    (
                     COALESCE(:P_Sales_Channel, NULL) IS NULL
                     OR HCSUA.ATTRIBUTE16 IN (:P_Sales_Channel))
            AND    (
                     COALESCE(:P_Freight_Terms, NULL) IS NULL
                     OR FND.MEANING IN (:P_Freight_Terms))
            AND    (
                     COALESCE(:P_Carrier, NULL) IS NULL
                     OR SHIP.CARRIER IN (:P_Carrier))
            AND    (
                     COALESCE(:P_Corporate_Customer, NULL) IS NULL
                     OR TO_CHAR(HCSUA.ATTRIBUTE_NUMBER2) IN (:P_Corporate_Customer))
            AND    (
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
            AND    (
                     COALESCE(:P_Brand, NULL) IS NULL
                     OR EXISTS
                     (
                            SELECT
                                   1
                            FROM   EGO_ITEM_EFF_B EIE_BR
                            WHERE  EIE_BR.INVENTORY_ITEM_ID = ESIB.INVENTORY_ITEM_ID
                            AND    EIE_BR.ORGANIZATION_ID = ESIB.ORGANIZATION_ID
                            AND    EIE_BR.CONTEXT_CODE = 'Sales Attributes'
                            AND    EIE_BR.ATTRIBUTE_CHAR4 IN (:P_Brand) ) ) )
   , order_totals AS
     (
              SELECT
                       fiscal_year
                     , fiscal_period
                     , period_seq
                     , order_number
                     , freight_terms_code
                     , SUM(line_gross_weight) AS order_total_weight
              FROM     base_data
              GROUP BY fiscal_year
                     , fiscal_period
                     , period_seq
                     , order_number
                     , freight_terms_code )
   , monthly_agg AS
     (
              SELECT
                       fiscal_year
                     , fiscal_period
                     , period_seq
                     , SUM(order_total_weight) AS total_weight
                     , SUM(
                         CASE
                         WHEN
                           freight_terms_code NOT IN ('CC'
                                                    , 'COLLECT'
                                                    , 'PU')
                           AND order_total_weight < 20000
                         THEN
                           order_total_weight
                         ELSE
                           0
                         END) AS lbs_10k
                     , SUM(
                         CASE
                         WHEN
                           freight_terms_code NOT IN ('CC'
                                                    , 'COLLECT'
                                                    , 'PU')
                           AND order_total_weight >= 20000
                           AND order_total_weight < 40000
                         THEN
                           order_total_weight
                         ELSE
                           0
                         END) AS lbs_20k
                     , SUM(
                         CASE
                         WHEN
                           freight_terms_code NOT IN ('CC'
                                                    , 'COLLECT'
                                                    , 'PU')
                           AND order_total_weight >= 40000
                         THEN
                           order_total_weight
                         ELSE
                           0
                         END) AS lbs_40k
                     , SUM(
                         CASE
                         WHEN
                           freight_terms_code IN ('CC'
                                                , 'COLLECT'
                                                , 'PU')
                         THEN
                           order_total_weight
                         ELSE
                           0
                         END) AS lbs_collect
              FROM     order_totals
              GROUP BY fiscal_year
                     , fiscal_period
                     , period_seq )
   , final_pivot AS
     (
            SELECT
                   fiscal_year
                 , '10k' AS CATEGORY
                 ,
                   CASE
                   WHEN
                     period_seq = 1
                   THEN
                     lbs_10k
                   ELSE
                     0
                   END AS p1
                 ,
                   CASE
                   WHEN
                     period_seq = 2
                   THEN
                     lbs_10k
                   ELSE
                     0
                   END AS p2
                 ,
                   CASE
                   WHEN
                     period_seq = 3
                   THEN
                     lbs_10k
                   ELSE
                     0
                   END AS p3
                 ,
                   CASE
                   WHEN
                     period_seq = 4
                   THEN
                     lbs_10k
                   ELSE
                     0
                   END AS p4
                 ,
                   CASE
                   WHEN
                     period_seq = 5
                   THEN
                     lbs_10k
                   ELSE
                     0
                   END AS p5
                 ,
                   CASE
                   WHEN
                     period_seq = 6
                   THEN
                     lbs_10k
                   ELSE
                     0
                   END AS p6
                 ,
                   CASE
                   WHEN
                     period_seq = 7
                   THEN
                     lbs_10k
                   ELSE
                     0
                   END AS p7
                 ,
                   CASE
                   WHEN
                     period_seq = 8
                   THEN
                     lbs_10k
                   ELSE
                     0
                   END AS p8
                 ,
                   CASE
                   WHEN
                     period_seq = 9
                   THEN
                     lbs_10k
                   ELSE
                     0
                   END AS p9
                 ,
                   CASE
                   WHEN
                     period_seq = 10
                   THEN
                     lbs_10k
                   ELSE
                     0
                   END AS p10
                 ,
                   CASE
                   WHEN
                     period_seq = 11
                   THEN
                     lbs_10k
                   ELSE
                     0
                   END AS p11
                 ,
                   CASE
                   WHEN
                     period_seq = 12
                   THEN
                     lbs_10k
                   ELSE
                     0
                   END AS p12
                 ,
                   CASE
                   WHEN
                     period_seq = 1
                   THEN
                     total_weight
                   ELSE
                     0
                   END AS p1_tot
                 ,
                   CASE
                   WHEN
                     period_seq = 2
                   THEN
                     total_weight
                   ELSE
                     0
                   END AS p2_tot
                 ,
                   CASE
                   WHEN
                     period_seq = 3
                   THEN
                     total_weight
                   ELSE
                     0
                   END AS p3_tot
                 ,
                   CASE
                   WHEN
                     period_seq = 4
                   THEN
                     total_weight
                   ELSE
                     0
                   END AS p4_tot
                 ,
                   CASE
                   WHEN
                     period_seq = 5
                   THEN
                     total_weight
                   ELSE
                     0
                   END AS p5_tot
                 ,
                   CASE
                   WHEN
                     period_seq = 6
                   THEN
                     total_weight
                   ELSE
                     0
                   END AS p6_tot
                 ,
                   CASE
                   WHEN
                     period_seq = 7
                   THEN
                     total_weight
                   ELSE
                     0
                   END AS p7_tot
                 ,
                   CASE
                   WHEN
                     period_seq = 8
                   THEN
                     total_weight
                   ELSE
                     0
                   END AS p8_tot
                 ,
                   CASE
                   WHEN
                     period_seq = 9
                   THEN
                     total_weight
                   ELSE
                     0
                   END AS p9_tot
                 ,
                   CASE
                   WHEN
                     period_seq = 10
                   THEN
                     total_weight
                   ELSE
                     0
                   END AS p10_tot
                 ,
                   CASE
                   WHEN
                     period_seq = 11
                   THEN
                     total_weight
                   ELSE
                     0
                   END AS p11_tot
                 ,
                   CASE
                   WHEN
                     period_seq = 12
                   THEN
                     total_weight
                   ELSE
                     0
                   END AS p12_tot
            FROM   monthly_agg
            
            UNION ALL
            
            SELECT
                   fiscal_year
                 , '30k' AS CATEGORY
                 ,
                   CASE
                   WHEN
                     period_seq = 1
                   THEN
                     lbs_20k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 2
                   THEN
                     lbs_20k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 3
                   THEN
                     lbs_20k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 4
                   THEN
                     lbs_20k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 5
                   THEN
                     lbs_20k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 6
                   THEN
                     lbs_20k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 7
                   THEN
                     lbs_20k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 8
                   THEN
                     lbs_20k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 9
                   THEN
                     lbs_20k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 10
                   THEN
                     lbs_20k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 11
                   THEN
                     lbs_20k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 12
                   THEN
                     lbs_20k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 1
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 2
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 3
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 4
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 5
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 6
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 7
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 8
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 9
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 10
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 11
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 12
                   THEN
                     total_weight
                   ELSE
                     0
                   END
            FROM   monthly_agg
            
            UNION ALL
            
            SELECT
                   fiscal_year
                 , '40k' AS CATEGORY
                 ,
                   CASE
                   WHEN
                     period_seq = 1
                   THEN
                     lbs_40k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 2
                   THEN
                     lbs_40k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 3
                   THEN
                     lbs_40k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 4
                   THEN
                     lbs_40k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 5
                   THEN
                     lbs_40k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 6
                   THEN
                     lbs_40k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 7
                   THEN
                     lbs_40k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 8
                   THEN
                     lbs_40k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 9
                   THEN
                     lbs_40k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 10
                   THEN
                     lbs_40k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 11
                   THEN
                     lbs_40k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 12
                   THEN
                     lbs_40k
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 1
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 2
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 3
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 4
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 5
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 6
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 7
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 8
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 9
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 10
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 11
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 12
                   THEN
                     total_weight
                   ELSE
                     0
                   END
            FROM   monthly_agg
            
            UNION ALL
            
            SELECT
                   fiscal_year
                 , 'FOB' AS CATEGORY
                 ,
                   CASE
                   WHEN
                     period_seq = 1
                   THEN
                     lbs_collect
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 2
                   THEN
                     lbs_collect
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 3
                   THEN
                     lbs_collect
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 4
                   THEN
                     lbs_collect
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 5
                   THEN
                     lbs_collect
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 6
                   THEN
                     lbs_collect
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 7
                   THEN
                     lbs_collect
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 8
                   THEN
                     lbs_collect
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 9
                   THEN
                     lbs_collect
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 10
                   THEN
                     lbs_collect
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 11
                   THEN
                     lbs_collect
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 12
                   THEN
                     lbs_collect
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 1
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 2
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 3
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 4
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 5
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 6
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 7
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 8
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 9
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 10
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 11
                   THEN
                     total_weight
                   ELSE
                     0
                   END
                 ,
                   CASE
                   WHEN
                     period_seq = 12
                   THEN
                     total_weight
                   ELSE
                     0
                   END
            FROM   monthly_agg )
SELECT
         fiscal_year
       , CATEGORY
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
       , NVL(ROUND(SUM(p1) / NULLIF(SUM(p1_tot), 0) * 100, 2), 0) AS apr
       , NVL(ROUND(SUM(p2) / NULLIF(SUM(p2_tot), 0) * 100, 2), 0) AS may
       , NVL(ROUND(SUM(p3) / NULLIF(SUM(p3_tot), 0) * 100, 2), 0) AS jun
       , NVL(ROUND(SUM(p4) / NULLIF(SUM(p4_tot), 0) * 100, 2), 0) AS jul
       , NVL(ROUND(SUM(p5) / NULLIF(SUM(p5_tot), 0) * 100, 2), 0) AS aug
       , NVL(ROUND(SUM(p6) / NULLIF(SUM(p6_tot), 0) * 100, 2), 0) AS sep
       , NVL(ROUND(SUM(p7) / NULLIF(SUM(p7_tot), 0) * 100, 2), 0) AS oct
       , NVL(ROUND(SUM(p8) / NULLIF(SUM(p8_tot), 0) * 100, 2), 0) AS nov
       , NVL(ROUND(SUM(p9) / NULLIF(SUM(p9_tot), 0) * 100, 2), 0) AS dec
       , NVL(ROUND(SUM(p10) / NULLIF(SUM(p10_tot), 0) * 100, 2), 0) AS jan
       , NVL(ROUND(SUM(p11) / NULLIF(SUM(p11_tot), 0) * 100, 2), 0) AS feb
       , NVL(ROUND(SUM(p12) / NULLIF(SUM(p12_tot), 0) * 100, 2), 0) AS mar
       , ROUND( SUM(p1+p2+p3+p4+p5+p6+p7+p8+p9+p10+p11+p12) / NULLIF(SUM(p1_tot+p2_tot+p3_tot+p4_tot+p5_tot+p6_tot+ p7_tot+p8_tot+p9_tot+p10_tot+p11_tot+p12_tot), 0) * 100 , 2) AS total1
FROM     final_pivot
GROUP BY fiscal_year
       , CATEGORY
ORDER BY fiscal_year
       ,
         CASE
           CATEGORY
         WHEN
           '10k'
         THEN
           1
         WHEN
           '30k'
         THEN
           2
         WHEN
           '40k'
         THEN
           3
         WHEN
           'FOB'
         THEN
           4
    END