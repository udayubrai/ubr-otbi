-- ============================================================
-- REPORT  : Shipments Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : DOO_FULFILL_LINES_ALL, EGO_ITEM_EFF_B, EGP_COMPONENTS_B, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_VL, HZ_CUST_ACCOUNTS, HZ_PARTIES, INV_ORG_PARAMETERS, MSC_DEMANDS, POZ_SUPPLIER_SITES_ALL_M, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : :P_CALENDAR_DATE_FROM, :P_CALENDAR_DATE_TO, :P_ITEM_NUMBER, :P_ORGANIZATION_CODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1115.sql (last saved 2026-11-25)
-- FAMILY  : F323 (variant)
-- TAGS    : shipments, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* ================================================================
Krusteaz – RSPO Forecast Report
BIP Data Model Query
Procurement Track – Project Boost Release 1
References: RSPO Mass Balance Report logic (reference query)
================================================================ */
WITH
/* ─── FORECAST DATE RANGE PARAMETER ────────────────────────────── */
forecast_period AS
(
       SELECT
              CASE
              WHEN
                :P_CALENDAR_DATE_FROM IS NOT NULL
              THEN
                TO_DATE(:P_CALENDAR_DATE_FROM, 'MM/DD/YYYY')
              ELSE
                TRUNC(SYSDATE + 1, 'MM')
              END AS period_start_date
            ,
              CASE
              WHEN
                :P_CALENDAR_DATE_TO IS NOT NULL
              THEN
                TO_DATE(:P_CALENDAR_DATE_TO, 'MM/DD/YYYY')
              ELSE
                ADD_MONTHS(TRUNC(SYSDATE, 'MM'), 24) - 1
              END AS period_end_date
       FROM   dual ),
/* ─── IMO MASTER ORG ─────────────────────────────────────────────
The BOM explosion (ingredient palm factor, FG ingredient usage)
is driven from the master org 'IMO'. Plant-level BOMs are
inherited from IMO. Flag 3: confirm organization_code = 'IMO'.   */
imo_org AS
(
       SELECT
              organization_id
            , organization_code
       FROM   inv_org_parameters
       WHERE  organization_code = 'IMO' ),
/* ─── SUSTAINABILITY EFF ITEMS ───────────────────────────────────
Flag 1: EGO_ITEM_EFF_B EFF columns (ATTRIBUTE_CHAR1,
ATTRIBUTE_CHAR3, CATEGORY_CODE) are dynamic and not in
reference metadata CSVs. Pattern confirmed from reference query.
context_code = 'RegulatoryClaims'
attribute_char1 = 'Sustainability' (type filter)
attribute_char3 = sustainability claim value               */
sustainability_items AS
(
                SELECT DISTINCT
                                eie.inventory_item_id
                              , eie.organization_id
                              , eie.attribute_char3 AS sustainability_claim
                              , eie.category_code
                FROM            ego_item_eff_b eie
                WHERE           eie.context_code    = 'RegulatoryClaims'
                AND             eie.attribute_char1 = 'Sustainability' ),
/* ─── RSPO + CONVENTIONAL PALM QUALIFYING INGREDIENTS ───────────
Spec (Report Fields and Parameters) includes 'Conventional Palm'
in the ingredient inclusion list — added vs reference query.    */
qualifying_ingredients AS
(
                SELECT DISTINCT
                                si.inventory_item_id
                              , si.sustainability_claim
                FROM            sustainability_items si
                WHERE           si.category_code = 'Ingredient'
                AND             si.sustainability_claim IN ( 'RSPO Seggregated'
                                                           , 'RSPO Segregated'
                                                           , 'RSPO MB (KCO Mass Balance Required)'
                                                           , 'RSPO MB (KCO Mass Balance Not Required)'
                                                           , 'Conventional Palm' ) ),
/* ─── RSPO FINISHED GOODS ────────────────────────────────────────
Only FG items tagged 'RSPO MB (KCO Mass Balance Required)'.
Flag 1: category_code for FG vs Ingredient — confirm values.   */
rspo_finished_goods AS
(
                SELECT DISTINCT
                                si.inventory_item_id
                FROM            sustainability_items si
                WHERE           si.sustainability_claim = 'RSPO MB (KCO Mass Balance Required)'
                AND             si.category_code        <> 'Ingredient' ),
/* ─── BOM RELATIONSHIPS (unchanged from reference query) ────────
Handles the /100 conversion for palm substances SB000665/
SB010097 (PERCENT_FORMULA stored as 0-100, normalised to 0-1). */
bom_rel AS
(
       SELECT
              TO_NUMBER(bs.pk1_value) AS parent_item_id
            , TO_NUMBER(bs.pk2_value) AS parent_org_id
            , TO_NUMBER(bc.pk1_value) AS child_item_id
            , TO_NUMBER(bc.pk2_value) AS child_org_id
            , bc.component_quantity
            , NVL(bc.component_yield_factor, 1) AS component_yield_factor
            ,
              CASE
              WHEN
                child_item.item_number IN ('SB000665'
                                         , 'SB010097')
              THEN
                (bc.component_quantity / 100) / NULLIF(NVL(bc.component_yield_factor, 1), 0)
              ELSE
                bc.component_quantity / NULLIF(NVL(bc.component_yield_factor, 1), 0)
              END              AS effective_component_factor
       FROM   egp_structures_b bs
       JOIN   egp_components_b bc
       ON     bc.bill_sequence_id = bs.bill_sequence_id
       JOIN   egp_system_items_vl child_item
       ON     child_item.inventory_item_id = TO_NUMBER(bc.pk1_value)
       AND    child_item.organization_id   = TO_NUMBER(bc.pk2_value)
       WHERE  bs.obj_name                  = 'EGO_ITEM'
       AND    bc.implementation_date IS NOT NULL ),
/* ─── INGREDIENT-LEVEL BOM EXPLOSION (IMO) ──────────────────────
Determines palm factor (SB000665 / SB010097 fraction) within
each qualifying ingredient. Logic unchanged from reference query. */
ingredient_roots AS
(
                SELECT DISTINCT
                                qi.inventory_item_id AS root_ingredient_item_id
                              , imo.organization_id  AS root_bom_org_id
                              , qi.sustainability_claim
                FROM            qualifying_ingredients qi
                CROSS JOIN      imo_org imo
                JOIN            bom_rel br
                ON              br.parent_item_id = qi.inventory_item_id
                AND             br.parent_org_id  = imo.organization_id ),
ingredient_bom_explosion ( root_ingredient_item_id, root_bom_org_id, sustainability_claim, parent_item_id, parent_org_id, child_item_id, child_org_id, bom_level, cumulative_factor, bom_path ) AS
(
       SELECT
              ir.root_ingredient_item_id
            , ir.root_bom_org_id
            , ir.sustainability_claim
            , br.parent_item_id
            , br.parent_org_id
            , br.child_item_id
            , br.child_org_id
            , 1
            , br.effective_component_factor
            , '/'
              ||TO_CHAR(br.parent_item_id)
              ||':'
              ||TO_CHAR(br.parent_org_id)
              ||'/'
              ||TO_CHAR(br.child_item_id)
              ||':'
              ||TO_CHAR(br.child_org_id)
              ||'/'
       FROM   ingredient_roots ir
       JOIN   bom_rel br
       ON     br.parent_item_id = ir.root_ingredient_item_id
       AND    br.parent_org_id  = ir.root_bom_org_id
       
       UNION ALL
       
       SELECT
              ibe.root_ingredient_item_id
            , ibe.root_bom_org_id
            , ibe.sustainability_claim
            , br.parent_item_id
            , br.parent_org_id
            , br.child_item_id
            , br.child_org_id
            , ibe.bom_level         + 1
            , ibe.cumulative_factor * br.effective_component_factor
            , ibe.bom_path
              ||TO_CHAR(br.child_item_id)
              ||':'
              ||TO_CHAR(br.child_org_id)
              ||'/'
       FROM   ingredient_bom_explosion ibe
       JOIN   bom_rel br
       ON     br.parent_item_id = ibe.child_item_id
       AND    br.parent_org_id  = ibe.child_org_id
       WHERE  ibe.bom_level     < 25
       AND    INSTR(ibe.bom_path, '/'
              ||TO_CHAR(br.child_item_id)
              ||':'
              ||TO_CHAR(br.child_org_id)
              ||'/') = 0 ),
/* Palm oil fraction within each qualifying ingredient (from IMO BOM) */
ingredient_palm_factor AS
(
         SELECT
                  ibe.root_ingredient_item_id                AS ingredient_item_id
                , ROUND(SUM(ibe.cumulative_factor) * 100, 6) AS palm_percentage
                , SUM(ibe.cumulative_factor)                 AS palm_factor
         FROM     ingredient_bom_explosion                   ibe
         JOIN     egp_system_items_vl palm_item
         ON       palm_item.inventory_item_id = ibe.child_item_id
         AND      palm_item.organization_id   = ibe.child_org_id
         WHERE    palm_item.item_number IN ('SB000665'
                                          , 'SB010097')
         GROUP BY ibe.root_ingredient_item_id ),
/* ─── FG-LEVEL BOM EXPLOSION (IMO) ─────────────────────────────
Derives ingredient qty per 1 unit of each RSPO FG at IMO level.
Flag 3: BOM is at IMO org — confirm plant BOMs inherit from IMO. */
fg_roots AS
(
                SELECT DISTINCT
                                fg.inventory_item_id AS root_fg_item_id
                              , imo.organization_id  AS root_fg_org_id
                FROM            rspo_finished_goods  fg
                CROSS JOIN      imo_org imo
                JOIN            bom_rel br
                ON              br.parent_item_id = fg.inventory_item_id
                AND             br.parent_org_id  = imo.organization_id ),
fg_bom_explosion ( root_fg_item_id, root_fg_org_id, parent_item_id, parent_org_id, child_item_id, child_org_id, bom_level, cumulative_factor, bom_path ) AS
(
       SELECT
              fr.root_fg_item_id
            , fr.root_fg_org_id
            , br.parent_item_id
            , br.parent_org_id
            , br.child_item_id
            , br.child_org_id
            , 1
            , br.effective_component_factor
            , '/'
              ||TO_CHAR(br.parent_item_id)
              ||':'
              ||TO_CHAR(br.parent_org_id)
              ||'/'
              ||TO_CHAR(br.child_item_id)
              ||':'
              ||TO_CHAR(br.child_org_id)
              ||'/'
       FROM   fg_roots fr
       JOIN   bom_rel br
       ON     br.parent_item_id = fr.root_fg_item_id
       AND    br.parent_org_id  = fr.root_fg_org_id
       
       UNION ALL
       
       SELECT
              fbe.root_fg_item_id
            , fbe.root_fg_org_id
            , br.parent_item_id
            , br.parent_org_id
            , br.child_item_id
            , br.child_org_id
            , fbe.bom_level         + 1
            , fbe.cumulative_factor * br.effective_component_factor
            , fbe.bom_path
              ||TO_CHAR(br.child_item_id)
              ||':'
              ||TO_CHAR(br.child_org_id)
              ||'/'
       FROM   fg_bom_explosion fbe
       JOIN   bom_rel br
       ON     br.parent_item_id = fbe.child_item_id
       AND    br.parent_org_id  = fbe.child_org_id
       WHERE  fbe.bom_level     < 25
       AND    INSTR(fbe.bom_path, '/'
              ||TO_CHAR(br.child_item_id)
              ||':'
              ||TO_CHAR(br.child_org_id)
              ||'/') = 0 ),
/* Ingredient qty per 1 FG unit and palm fraction per 1 FG unit */
fg_ingredient_usage AS
(
         SELECT
                  fbe.root_fg_item_id
                , fbe.child_item_id          AS ingredient_item_id
                , SUM(fbe.cumulative_factor) AS ingredient_qty_per_one_fg
         FROM     fg_bom_explosion           fbe
         JOIN     qualifying_ingredients qi
         ON       qi.inventory_item_id = fbe.child_item_id
         GROUP BY fbe.root_fg_item_id
                , fbe.child_item_id ),
fg_ingredient_palm_usage AS
(
          SELECT
                    fgiu.root_fg_item_id
                  , fgiu.ingredient_item_id
                  , fgiu.ingredient_qty_per_one_fg
                  , NVL(ipf.palm_factor, 0)                                  AS ingredient_palm_factor
                  , fgiu.ingredient_qty_per_one_fg * NVL(ipf.palm_factor, 0) AS palm_qty_per_one_fg
          FROM      fg_ingredient_usage                                      fgiu
          LEFT JOIN ingredient_palm_factor ipf
          ON        ipf.ingredient_item_id = fgiu.ingredient_item_id ),
/* ═══════════════════════════════════════════════════════════════
RSPO BALANCE — cumulative historical (Mass Balance report logic)
No date filter: sums all historical RSPO receipts and FG
shipments to produce the current running balance per ingredient
per org. Displayed as a static snapshot for the procurement team.
Flag 4: confirm whether balance should be cumulative-to-date
or period-specific matching the forecast calendar period.
═══════════════════════════════════════════════════════════════ */
eligible_receipt_transactions AS
(
          SELECT
                    rsl.item_id            AS ingredient_item_id
                  , rsl.to_organization_id AS receiving_organization_id
                  ,
                    CASE
                    WHEN
                      rt.transaction_type = 'RECEIVE'
                    THEN
                      NVL(rt.primary_quantity, rt.quantity)
                    WHEN
                      rt.transaction_type IN ('RETURN TO VENDOR'
                                            , 'RETURN TO RECEIVING')
                    THEN
                      -1 * NVL(rt.primary_quantity, rt.quantity)
                    ELSE
                      0
                    END              AS net_receipt_quantity
          FROM      rcv_transactions rt
          JOIN      rcv_shipment_lines rsl
          ON        rsl.shipment_line_id = rt.shipment_line_id
          JOIN      qualifying_ingredients qi
          ON        qi.inventory_item_id = rsl.item_id
          LEFT JOIN poz_supplier_sites_all_m pss
          ON        pss.vendor_site_id = rt.vendor_site_id
          WHERE     rt.transaction_type IN ('RECEIVE'
                                          , 'RETURN TO VENDOR'
                                          , 'RETURN TO RECEIVING')
          AND       rt.transaction_date <= SYSDATE
          AND       (
                      qi.sustainability_claim IN ( 'RSPO Seggregated'
                                                 , 'RSPO Segregated'
                                                 , 'RSPO MB (KCO Mass Balance Not Required)' )
                      OR (
                        qi.sustainability_claim                   = 'RSPO MB (KCO Mass Balance Required)'
                        AND UPPER(NVL(pss.vendor_site_code, ' ')) LIKE '%RSPO%' ) ) ),
ingredient_purchase_summary AS
(
         SELECT
                  ingredient_item_id
                , receiving_organization_id
                , SUM(net_receipt_quantity) AS total_ingredient_purchases
         FROM     eligible_receipt_transactions
         GROUP BY ingredient_item_id
                , receiving_organization_id ),
rspo_fg_shipments AS
(
         SELECT
                  dfl.inventory_item_id        AS fg_item_id
                , dfl.fulfill_org_id           AS shipping_organization_id
                , SUM(NVL(dfl.shipped_qty, 0)) AS shipped_qty
         FROM     doo_fulfill_lines_all        dfl
         JOIN     rspo_finished_goods rfg
         ON       rfg.inventory_item_id   = dfl.inventory_item_id
         WHERE    NVL(dfl.shipped_qty, 0) <> 0
         AND      dfl.actual_ship_date IS NOT NULL
         AND      dfl.actual_ship_date <= SYSDATE
         GROUP BY dfl.inventory_item_id
                , dfl.fulfill_org_id ),
ingredient_sales_summary AS
(
         SELECT
                  fgipu.ingredient_item_id
                , rfs.shipping_organization_id
                , SUM(rfs.shipped_qty * fgipu.palm_qty_per_one_fg) AS total_palm_consumed
         FROM     rspo_fg_shipments                                rfs
         JOIN     fg_ingredient_palm_usage fgipu
         ON       fgipu.root_fg_item_id = rfs.fg_item_id
         GROUP BY fgipu.ingredient_item_id
                , rfs.shipping_organization_id ),
/* Cumulative RSPO oil balance as of today per ingredient × org */
rspo_current_balance AS
(
         SELECT
                  ingredient_item_id
                , org_id
                , ROUND(SUM(rspo_in) - SUM(rspo_out), 6) AS rspo_balance
         FROM     (
                            SELECT
                                      ips.ingredient_item_id
                                    , ips.receiving_organization_id                            AS org_id
                                    , ips.total_ingredient_purchases * NVL(ipf.palm_factor, 0) AS rspo_in
                                    , 0                                                        AS rspo_out
                            FROM      ingredient_purchase_summary                              ips
                            LEFT JOIN ingredient_palm_factor ipf
                            ON        ipf.ingredient_item_id = ips.ingredient_item_id
                            
                            UNION ALL
                            
                            SELECT
                                   iss.ingredient_item_id
                                 , iss.shipping_organization_id AS org_id
                                 , 0                            AS rspo_in
                                 , iss.total_palm_consumed      AS rspo_out
                            FROM   ingredient_sales_summary     iss )
         GROUP BY ingredient_item_id
                , org_id ),
/* ═══════════════════════════════════════════════════════════════
FORECAST DEMAND — MSC_DEMANDS rolled up to monthly buckets
Flag 5: MSC plan filter — provide the MPS plan name in
:P_PLAN_NAME (COMPILE_DESIGNATOR). The subquery selects
the most-recently completed run of that named plan.
Flag 6: ORIGINATION_TYPE IN (6) is the typical code for
independent/forecast demand in Oracle SCP. Confirm
the correct ORIGINATION_TYPE values for your MPS plan.
═══════════════════════════════════════════════════════════════ */
fg_forecast_demand AS
(
           SELECT
                      md.inventory_item_id AS fg_item_id
                    , md.organization_id
                    , hp.party_name                                                   AS customer_name
                    , TO_CHAR( TRUNC(md.using_assembly_demand_date, 'MM'), 'YYYYMM' ) AS calendar_period
                    , SUM(md.ordered_quantity)                                        AS forecast_qty_primary_uom
           FROM       msc_demands                                                     md
           JOIN       rspo_finished_goods rfg
           ON         rfg.inventory_item_id = md.inventory_item_id
           JOIN       inv_org_parameters iop
           ON         iop.organization_id = md.organization_id
           AND        iop.organization_code IN ('WA105'
                                              , 'IL115'
                                              , 'IL120'
                                              , 'KY110')
           LEFT JOIN  hz_cust_accounts hca
           ON         hca.cust_account_id = md.customer_id
           LEFT JOIN  hz_parties hp
           ON         hp.party_id = hca.party_id
           CROSS JOIN forecast_period fp
           WHERE      1                             =1 --md.origination_type IN (6)  -- Flag 6: confirm forecast origination type(s)
           AND        md.using_assembly_demand_date > SYSDATE
           AND        (
                        fp.period_start_date IS NULL
                        OR md.using_assembly_demand_date >= fp.period_start_date)
           AND        (
                        fp.period_end_date IS NULL
                        OR md.using_assembly_demand_date < fp.period_end_date + 1)
           AND        (
                        least(:P_ORGANIZATION_CODE) IS NULL
                        OR iop.organization_code = :P_ORGANIZATION_CODE)
           AND        (
                        least(:P_ITEM_NUMBER) IS NULL
                        OR md.inventory_item_id IN
                        (
                               SELECT
                                      esiv.inventory_item_id
                               FROM   egp_system_items_vl esiv
                               WHERE  esiv.item_number = :P_ITEM_NUMBER ))
           GROUP BY   md.inventory_item_id
                    , md.organization_id
                    , hp.party_name
                    , TO_CHAR(TRUNC(md.using_assembly_demand_date, 'MM'), 'YYYYMM') )
/* ─── MAIN SELECT ─────────────────────────────────────────────── */
SELECT
          fd.calendar_period
        , fg_item.item_number  AS cm_item_name
        , fg_item.description  AS item_description
        , ing_item.item_number AS palm_ingredient
        ,
          /*
          * %RSPO = (ingredient fraction in FG) × (palm fraction in ingredient)
          * = palm_qty_per_one_fg expressed as a percentage.
          * Flag 7: confirm that BOM COMPONENT_QUANTITY for shortening
          * is stored as 0-100 (percent) so the /100 normalisation in
          * bom_rel produces the correct fraction.
          */
          ROUND(fgipu.palm_qty_per_one_fg * 100, 4) AS pct_rspo
        , NVL(fd.customer_name, 'Unassigned')       AS customer
        , iop.organization_code
        ,
          /*
          * Forecast Lbs = forecast qty in primary UOM × net weight (lbs).
          * Source: EGP_SYSTEM_ITEMS_VL.UNIT_WEIGHT.
          * Flag 2: confirm WEIGHT_UOM_CODE = 'LB' for all FG items.
          * If not, a UOM conversion step is required.
          */
          ROUND( fd.forecast_qty_primary_uom * NVL(fg_item.unit_weight, 0), 2 ) AS forecast_lbs
        ,
          /*
          * Forecast RSPO Lbs = Forecast Lbs × palm fraction in FG.
          */
          ROUND( fd.forecast_qty_primary_uom * NVL(fg_item.unit_weight, 0) * fgipu.palm_qty_per_one_fg, 4 ) AS forecast_rspo_lbs
        ,
          /*
          * RSPO Balance = cumulative historical RSPO oil purchased minus
          * RSPO oil consumed in actual FG shipments, as of today.
          * This is the same logic as the RSPO Mass Balance report but
          * collapsed to a single cumulative value per ingredient × org.
          * Flag 4: confirm whether the balance should be period-matched
          * to the forecast calendar period or cumulative-to-date.
          */
          ROUND(NVL(rcb.rspo_balance, 0), 4) AS rspo_balance
FROM      fg_forecast_demand                 fd
LEFT JOIN fg_ingredient_palm_usage fgipu
ON        fgipu.root_fg_item_id = fd.fg_item_id
          /* No org join — BOM is at IMO level, applies to all plant orgs */
LEFT JOIN egp_system_items_vl fg_item
ON        fg_item.inventory_item_id = fd.fg_item_id
AND       fg_item.organization_id   = fd.organization_id
LEFT JOIN egp_system_items_vl ing_item
ON        ing_item.inventory_item_id = fgipu.ingredient_item_id
          --AND ing_item.organization_id   = (SELECT organization_id FROM imo_org)
LEFT JOIN inv_org_parameters iop
ON        iop.organization_id = fd.organization_id
LEFT JOIN rspo_current_balance rcb
ON        rcb.ingredient_item_id      = fgipu.ingredient_item_id
AND       rcb.org_id                  = fd.organization_id
WHERE     NVL(fg_item.unit_weight, 0) > 0 -- exclude FGs with no net weight configured
ORDER BY  fg_item.item_number
        , ing_item.item_number
        , iop.organization_code
        ,
    fd.calendar_period