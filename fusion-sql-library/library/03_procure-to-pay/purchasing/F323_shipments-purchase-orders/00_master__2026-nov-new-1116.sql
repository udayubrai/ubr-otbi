-- ============================================================
-- REPORT  : Shipments Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : DOO_FULFILL_LINES_ALL, EGO_ITEM_EFF_B, EGP_COMPONENTS_B, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_VL, HZ_CUST_ACCOUNTS, HZ_PARTIES, INV_ORG_PARAMETERS, MSC_DEMANDS, POZ_SUPPLIER_SITES_ALL_M, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : :P_CALENDAR_DATE_FROM, :P_CALENDAR_DATE_TO, :P_ITEM_NUMBER, :P_ORGANIZATION_CODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1116.sql (last saved 2026-11-25)
-- FAMILY  : F323 (master)
-- TAGS    : shipments, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* ================================================================
Krusteaz – RSPO Forecast Report
BIP Data Model Query  (Oracle (+) outer-join syntax version)
Procurement Track – Project Boost Release 1
Fusion 26C
================================================================ */
WITH
/* ===== CTE: forecast_period =====================================
Purpose: derive forecast window from optional bind parameters.   */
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
/* ===== CTE: imo_org =============================================
Purpose: master org 'IMO' that owns the BOMs (plants inherit).   */
imo_org AS
(
       SELECT
              iop.organization_id
            , iop.organization_code
       FROM   inv_org_parameters iop
       WHERE  iop.organization_code = 'IMO' ),
/* ===== CTE: sustainability_items ================================
Purpose: sustainability claims held in EGO_ITEM_EFF_B
(context RegulatoryClaims). EFF columns are dynamic.             */
sustainability_items AS
(
       SELECT
              /*+ MATERIALIZE PARALLEL */
              DISTINCT eie.inventory_item_id
            , eie.organization_id
            , eie.attribute_char3 AS sustainability_claim
            , eie.category_code
       FROM   ego_item_eff_b eie
       WHERE  eie.context_code    = 'RegulatoryClaims'
       AND    eie.attribute_char1 = 'Sustainability' ),
/* ===== CTE: qualifying_ingredients ==============================
Purpose: RSPO + Conventional Palm ingredients.                   */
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
/* ===== CTE: rspo_finished_goods =================================
Purpose: FGs tagged 'RSPO MB (KCO Mass Balance Required)'.       */
rspo_finished_goods AS
(
                SELECT DISTINCT
                                si.inventory_item_id
                FROM            sustainability_items si
                WHERE           si.sustainability_claim = 'RSPO MB (KCO Mass Balance Required)'
                AND             si.category_code        <> 'Ingredient' ),
/* ===== CTE: bom_rel =============================================
Purpose: parent->child BOM links with yield; normalises palm
substances SB000665 / SB010097 (stored 0-100) to 0-1.           */
bom_rel AS
(
       SELECT
              /*+ MATERIALIZE PARALLEL */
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
              END                 AS effective_component_factor
       FROM   egp_structures_b    bs
            , egp_components_b    bc
            , egp_system_items_vl child_item
       WHERE  bc.bill_sequence_id          = bs.bill_sequence_id     -- BOM header -> its components
       AND    child_item.inventory_item_id = TO_NUMBER(bc.pk1_value) -- component -> item master (item)
       AND    child_item.organization_id   = TO_NUMBER(bc.pk2_value) -- component -> item master (org)
       AND    bs.obj_name                  = 'EGO_ITEM'
       AND    bc.implementation_date IS NOT NULL ),
/* ===== CTE: ingredient_roots ====================================
Purpose: qualifying ingredients that have an IMO BOM.            */
ingredient_roots AS
(
                SELECT DISTINCT
                                qi.inventory_item_id AS root_ingredient_item_id
                              , imo.organization_id  AS root_bom_org_id
                              , qi.sustainability_claim
                FROM            qualifying_ingredients qi
                              , imo_org                imo
                              , -- cross join: single IMO row
                                bom_rel br
                WHERE           br.parent_item_id = qi.inventory_item_id -- ingredient is BOM parent
                AND             br.parent_org_id  = imo.organization_id  -- BOM held in IMO
),
/* ===== CTE: ingredient_bom_explosion (recursive) ================
Purpose: multi-level explosion of each ingredient to find palm.  */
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
            , bom_rel          br
       WHERE  br.parent_item_id = ir.root_ingredient_item_id -- level 1 components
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
            , bom_rel                  br
       WHERE  br.parent_item_id = ibe.child_item_id -- next level: child becomes parent
       AND    br.parent_org_id  = ibe.child_org_id
       AND    ibe.bom_level     < 25
       AND    INSTR(ibe.bom_path, '/'
              ||TO_CHAR(br.child_item_id)
              ||':'
              ||TO_CHAR(br.child_org_id)
              ||'/') = 0 -- cycle guard
),
/* ===== CTE: ingredient_palm_factor ==============================
Purpose: palm fraction inside each qualifying ingredient.        */
ingredient_palm_factor AS
(
         SELECT
                  ibe.root_ingredient_item_id                AS ingredient_item_id
                , ROUND(SUM(ibe.cumulative_factor) * 100, 6) AS palm_percentage
                , SUM(ibe.cumulative_factor)                 AS palm_factor
         FROM     ingredient_bom_explosion                   ibe
                , egp_system_items_vl                        palm_item
         WHERE    palm_item.inventory_item_id = ibe.child_item_id -- exploded child -> item master
         AND      palm_item.organization_id   = ibe.child_org_id
         AND      palm_item.item_number IN ('SB000665'
                                          , 'SB010097')
         GROUP BY ibe.root_ingredient_item_id ),
/* ===== CTE: fg_roots ============================================
Purpose: RSPO FGs that have an IMO BOM.                          */
fg_roots AS
(
                SELECT DISTINCT
                                fg.inventory_item_id AS root_fg_item_id
                              , imo.organization_id  AS root_fg_org_id
                FROM            rspo_finished_goods  fg
                              , imo_org              imo
                              , -- cross join: single IMO row
                                bom_rel br
                WHERE           br.parent_item_id = fg.inventory_item_id -- FG is BOM parent
                AND             br.parent_org_id  = imo.organization_id  -- BOM held in IMO
),
/* ===== CTE: fg_bom_explosion (recursive) ========================
Purpose: multi-level explosion of each RSPO FG.                  */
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
            , bom_rel  br
       WHERE  br.parent_item_id = fr.root_fg_item_id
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
            , bom_rel          br
       WHERE  br.parent_item_id = fbe.child_item_id
       AND    br.parent_org_id  = fbe.child_org_id
       AND    fbe.bom_level     < 25
       AND    INSTR(fbe.bom_path, '/'
              ||TO_CHAR(br.child_item_id)
              ||':'
              ||TO_CHAR(br.child_org_id)
              ||'/') = 0 -- cycle guard
),
/* ===== CTE: fg_ingredient_usage =================================
Purpose: ingredient qty per 1 unit of FG.                        */
fg_ingredient_usage AS
(
         SELECT
                  fbe.root_fg_item_id
                , fbe.child_item_id          AS ingredient_item_id
                , SUM(fbe.cumulative_factor) AS ingredient_qty_per_one_fg
         FROM     fg_bom_explosion           fbe
                , qualifying_ingredients     qi
         WHERE    qi.inventory_item_id = fbe.child_item_id -- keep only qualifying ingredients
         GROUP BY fbe.root_fg_item_id
                , fbe.child_item_id ),
/* ===== CTE: fg_ingredient_palm_usage ============================
Purpose: palm qty per 1 FG unit.                                 */
fg_ingredient_palm_usage AS
(
       SELECT
              fgiu.root_fg_item_id
            , fgiu.ingredient_item_id
            , fgiu.ingredient_qty_per_one_fg
            , NVL(ipf.palm_factor, 0)                                  AS ingredient_palm_factor
            , fgiu.ingredient_qty_per_one_fg * NVL(ipf.palm_factor, 0) AS palm_qty_per_one_fg
       FROM   fg_ingredient_usage                                      fgiu
            , ingredient_palm_factor                                   ipf
       WHERE  ipf.ingredient_item_id(+) = fgiu.ingredient_item_id -- ingredients without palm still kept (factor 0)
),
/* ===== CTE: eligible_receipt_transactions =======================
Purpose: net PO receipts of eligible ingredients (cumulative).   */
eligible_receipt_transactions AS
(
       SELECT
              /*+ PARALLEL */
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
              END                      AS net_receipt_quantity
       FROM   rcv_transactions         rt
            , rcv_shipment_lines       rsl
            , qualifying_ingredients   qi
            , poz_supplier_sites_all_m pss
       WHERE  rsl.shipment_line_id  = rt.shipment_line_id -- receipt txn -> shipment line
       AND    qi.inventory_item_id  = rsl.item_id         -- restrict to qualifying ingredients
       AND    pss.vendor_site_id(+) = rt.vendor_site_id   -- supplier site optional (RSPO site check)
       AND    rt.transaction_type IN ('RECEIVE'
                                    , 'RETURN TO VENDOR'
                                    , 'RETURN TO RECEIVING')
       AND    rt.transaction_date <= SYSDATE
       AND    (
                qi.sustainability_claim IN ( 'RSPO Seggregated'
                                           , 'RSPO Segregated'
                                           , 'RSPO MB (KCO Mass Balance Not Required)' )
                OR (
                  qi.sustainability_claim                   = 'RSPO MB (KCO Mass Balance Required)'
                  AND UPPER(NVL(pss.vendor_site_code, ' ')) LIKE '%RSPO%' ) ) ),
/* ===== CTE: ingredient_purchase_summary =========================
Purpose: purchases per ingredient x receiving org.               */
ingredient_purchase_summary AS
(
         SELECT
                  ert.ingredient_item_id
                , ert.receiving_organization_id
                , SUM(ert.net_receipt_quantity) AS total_ingredient_purchases
         FROM     eligible_receipt_transactions ert
         GROUP BY ert.ingredient_item_id
                , ert.receiving_organization_id ),
/* ===== CTE: rspo_fg_shipments ===================================
Purpose: historical shipped qty of RSPO FGs.                     */
rspo_fg_shipments AS
(
         SELECT
                  /*+ PARALLEL */
                  dfl.inventory_item_id        AS fg_item_id
                , dfl.fulfill_org_id           AS shipping_organization_id
                , SUM(NVL(dfl.shipped_qty, 0)) AS shipped_qty
         FROM     doo_fulfill_lines_all        dfl
                , rspo_finished_goods          rfg
         WHERE    rfg.inventory_item_id   = dfl.inventory_item_id -- only RSPO FGs
         AND      NVL(dfl.shipped_qty, 0) <> 0
         AND      dfl.actual_ship_date IS NOT NULL
         AND      dfl.actual_ship_date <= SYSDATE
         GROUP BY dfl.inventory_item_id
                , dfl.fulfill_org_id ),
/* ===== CTE: ingredient_sales_summary ============================
Purpose: palm consumed by shipments per ingredient x ship org.   */
ingredient_sales_summary AS
(
         SELECT
                  fgipu.ingredient_item_id
                , rfs.shipping_organization_id
                , SUM(rfs.shipped_qty * fgipu.palm_qty_per_one_fg) AS total_palm_consumed
         FROM     rspo_fg_shipments                                rfs
                , fg_ingredient_palm_usage                         fgipu
         WHERE    fgipu.root_fg_item_id = rfs.fg_item_id -- shipped FG -> its ingredient usage
         GROUP BY fgipu.ingredient_item_id
                , rfs.shipping_organization_id ),
/* ===== CTE: rspo_in_movements ===================================
Purpose: RSPO oil received (purchases x palm factor).            */
rspo_in_movements AS
(
       SELECT
              ips.ingredient_item_id
            , ips.receiving_organization_id                            AS org_id
            , ips.total_ingredient_purchases * NVL(ipf.palm_factor, 0) AS rspo_in
            , 0                                                        AS rspo_out
       FROM   ingredient_purchase_summary                              ips
            , ingredient_palm_factor                                   ipf
       WHERE  ipf.ingredient_item_id(+) = ips.ingredient_item_id -- keep purchases even with no palm factor
),
/* ===== CTE: rspo_out_movements ==================================
Purpose: RSPO oil consumed by shipments.                         */
rspo_out_movements AS
(
       SELECT
              iss.ingredient_item_id
            , iss.shipping_organization_id AS org_id
            , 0                            AS rspo_in
            , iss.total_palm_consumed      AS rspo_out
       FROM   ingredient_sales_summary     iss ),
/* ===== CTE: rspo_current_balance ================================
Purpose: cumulative RSPO balance per ingredient x org.           */
rspo_current_balance AS
(
         SELECT
                  mv.ingredient_item_id
                , mv.org_id
                , ROUND(SUM(mv.rspo_in) - SUM(mv.rspo_out), 6) AS rspo_balance
         FROM     (
                         SELECT
                                *
                         FROM   rspo_in_movements
                         
                         UNION ALL
                         
                         SELECT
                                *
                         FROM   rspo_out_movements ) mv
         GROUP BY mv.ingredient_item_id
                , mv.org_id ),
/* ===== CTE: fg_forecast_demand ==================================
Purpose: MSC forecast demand rolled to monthly buckets.
Flag: confirm origination_type / plan filter for your MPS plan.  */
fg_forecast_demand AS
(
         SELECT
                  /*+ PARALLEL */
                  md.inventory_item_id AS fg_item_id
                , md.organization_id
                , hp.party_name                                                 AS customer_name
                , TO_CHAR(TRUNC(md.using_assembly_demand_date, 'MM'), 'YYYYMM') AS calendar_period
                , SUM(md.ordered_quantity)                                      AS forecast_qty_primary_uom
         FROM     msc_demands                                                   md
                , rspo_finished_goods                                           rfg
                , inv_org_parameters                                            iop
                , hz_cust_accounts                                              hca
                , hz_parties                                                    hp
                , forecast_period                                               fp -- cross join: single-row parameter CTE
         WHERE    rfg.inventory_item_id = md.inventory_item_id                     -- only RSPO FGs
         AND      iop.organization_id   = md.organization_id                       -- demand org -> org code
         AND      iop.organization_code IN ('WA105'
                                          , 'IL115'
                                          , 'IL120'
                                          , 'KY110')
         AND      hca.cust_account_id(+) = md.customer_id  -- customer optional (Unassigned)
         AND      hp.party_id(        +) = hca.party_id(+) -- party name optional
                  -- AND md.origination_type IN (6)                    -- confirm forecast origination type(s)
         AND      md.using_assembly_demand_date > SYSDATE
         AND      (
                    fp.period_start_date IS NULL
                    OR md.using_assembly_demand_date >= fp.period_start_date)
         AND      (
                    fp.period_end_date IS NULL
                    OR md.using_assembly_demand_date < fp.period_end_date + 1)
         AND      (
                    least(:P_ORGANIZATION_CODE) IS NULL
                    OR iop.organization_code = :P_ORGANIZATION_CODE)
         AND      (
                    least(:P_ITEM_NUMBER) IS NULL
                    OR md.inventory_item_id IN
                    (
                           SELECT
                                  esiv.inventory_item_id
                           FROM   egp_system_items_vl esiv
                           WHERE  esiv.item_number = :P_ITEM_NUMBER ))
         GROUP BY md.inventory_item_id
                , md.organization_id
                , hp.party_name
                , TO_CHAR(TRUNC(md.using_assembly_demand_date, 'MM'), 'YYYYMM') ),
/* ===== CTE: forecast_ingredient_map =============================
Purpose: attach ingredient/palm usage to each forecast row.
Needed because (+) lets a table be outer-joined to only ONE
other table; the balance CTE needs both forecast org and
ingredient, so the two are combined here first.                  */
forecast_ingredient_map AS
(
       SELECT
              fd.fg_item_id
            , fd.organization_id
            , fd.customer_name
            , fd.calendar_period
            , fd.forecast_qty_primary_uom
            , fgipu.ingredient_item_id
            , fgipu.palm_qty_per_one_fg
       FROM   fg_forecast_demand       fd
            , fg_ingredient_palm_usage fgipu
       WHERE  fgipu.root_fg_item_id(+) = fd.fg_item_id -- BOM at IMO level, applies to all plant orgs
),
/* ===== CTE: fg_item_master ======================================
Purpose: FG item attributes (plant-level).                       */
fg_item_master AS
(
       SELECT
              fi.inventory_item_id
            , fi.organization_id
            , fi.item_number
            , fi.description
            , fi.unit_weight
       FROM   egp_system_items_vl fi ),
/* ===== CTE: ing_item_master =====================================
Purpose: ingredient item attributes at IMO (one row per item,
avoids duplicates across orgs).                                  */
ing_item_master AS
(
       SELECT
              ii.inventory_item_id
            , ii.item_number
       FROM   egp_system_items_vl ii
            , imo_org             imo
       WHERE  ii.organization_id = imo.organization_id ),
/* ===== CTE: org_master ==========================================
Purpose: org code lookup.                                        */
org_master AS
(
       SELECT
              iop.organization_id
            , iop.organization_code
       FROM   inv_org_parameters iop )
/* ===== MAIN SELECT (joins CTEs only) ============================ */
SELECT
         fim.calendar_period
       , fg_item.item_number  AS cm_item_name
       , fg_item.description  AS item_description
       , ing_item.item_number AS palm_ingredient
       ,
         /* %RSPO = ingredient fraction in FG x palm fraction in ingredient */
         ROUND(fim.palm_qty_per_one_fg * 100, 4) AS pct_rspo
       , NVL(fim.customer_name, 'Unassigned')    AS customer
       , om.organization_code
       ,
         /* Forecast Lbs = forecast qty x unit weight (confirm WEIGHT_UOM_CODE = 'LB') */
         ROUND(fim.forecast_qty_primary_uom * NVL(fg_item.unit_weight, 0), 2) AS forecast_lbs
       ,
         /* Forecast RSPO Lbs = Forecast Lbs x palm fraction in FG */
         ROUND(fim.forecast_qty_primary_uom * NVL(fg_item.unit_weight, 0) * fim.palm_qty_per_one_fg, 4) AS forecast_rspo_lbs
       ,
         /* Cumulative RSPO balance as of today per ingredient x org */
         ROUND(NVL(rcb.rspo_balance, 0), 4) AS rspo_balance
FROM     forecast_ingredient_map            fim
       , fg_item_master                     fg_item
       , ing_item_master                    ing_item
       , org_master                         om
       , rspo_current_balance               rcb
WHERE    fg_item.inventory_item_id( +) = fim.fg_item_id         -- forecast FG -> item master
AND      fg_item.organization_id(   +) = fim.organization_id    -- plant-level item record
AND      ing_item.inventory_item_id(+) = fim.ingredient_item_id -- ingredient name (IMO)
AND      om.organization_id(        +) = fim.organization_id    -- org code
AND      rcb.ingredient_item_id(    +) = fim.ingredient_item_id -- balance by ingredient...
AND      rcb.org_id(                +) = fim.organization_id    -- ...and org
AND      NVL(fg_item.unit_weight, 0)   > 0                      -- exclude FGs with no net weight
ORDER BY fg_item.item_number
       , ing_item.item_number
       , om.organization_code
       , fim.calendar_period