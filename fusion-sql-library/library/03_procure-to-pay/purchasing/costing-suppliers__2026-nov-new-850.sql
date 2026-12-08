-- ============================================================
-- REPORT  : Costing Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : CST_COST_ELEMENTS_B, CST_SCENARIOS, CST_STD_COST_DETAILS, CST_STD_COSTS, EGP_COMPONENTS_B, EGP_ITEM_CLASSES_VL, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_B, MSC_DEMANDS, MSC_PLANS, PO_HEADERS_ALL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIERS_V, RCV_TRANSACTIONS
-- PARAMS  : :P_MRP_PLAN_NAME, :P_START_FISCAL_MONTH
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 850.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : costing, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH time_horizon AS
     (
            SELECT
                   level AS month_offset
                 , ADD_MONTHS(TO_DATE(:p_start_fiscal_month
                   ||'-01', 'YYYY-MM-DD'), level - 1) AS period_date
                 , TO_CHAR(ADD_MONTHS(TO_DATE(:p_start_fiscal_month
                   ||'-01', 'YYYY-MM-DD'), level - 1), 'MON-YY') AS period_name
                 , TO_CHAR(ADD_MONTHS(TO_DATE(:p_start_fiscal_month
                   ||'-01', 'YYYY-MM-DD'), level - 1), 'YYYY') AS fiscal_year
            FROM   DUAL CONNECT BY level <= 24 )
     -- 2. Retrieve Latest PO Receipt Date, Price, and Supplier Name
   , po_receipts AS
     (
              SELECT
                       pla.item_id
                     , POS.INVENTORY_ORGANIZATION_ID
                     , MAX(rt.transaction_date) AS last_used_date
                     , MAX(pla.unit_price) KEEP (DENSE_RANK LAST ORDER BY rt.transaction_date, rt.transaction_id) AS last_in_cost
                     , MAX(aps.vendor_name) KEEP (DENSE_RANK LAST ORDER BY rt.transaction_date, rt.transaction_id) AS primary_supplier
              FROM     fusion.rcv_transactions rt
                     , fusion.po_lines_all pla
                     , fusion.po_headers_all pha
                     , fusion.POZ_SUPPLIERS_V aps
                     , PO_SYSTEM_PARAMETERS_ALL POS
              WHERE    rt.po_line_id = pla.po_line_id
              AND      pla.po_header_id = pha.po_header_id
              AND      pha.vendor_id = aps.vendor_id
              AND      PHA.PRC_BU_ID = POS.PRC_BU_ID
              AND      rt.transaction_type = 'RECEIPT'
              GROUP BY pla.item_id
                     , POS.INVENTORY_ORGANIZATION_ID )
     -- 3. Retrieve Child Items from Item Structure for 'Die Specification' and 'Pkg Specification'
   , item_structures AS
     (
              SELECT
                       esb.pk1_value AS parent_item_id
                     , esb.pk2_value AS organization_id
                     , LISTAGG(
                         CASE
                         WHEN
                           eicb.item_class_name = 'Die Specification'
                         THEN
                           child_esi.item_number
                         END, ', ') WITHIN GROUP (ORDER BY child_esi.item_number) AS die_line
                     , LISTAGG(
                         CASE
                         WHEN
                           eicb.item_class_name = 'Pkg Specification'
                         THEN
                           child_esi.item_number
                         END, ', ') WITHIN GROUP (ORDER BY child_esi.item_number) AS pkg_number
              FROM     fusion.egp_structures_b esb
                     , fusion.egp_components_b ecb
                     , fusion.egp_system_items_b child_esi
                     , fusion.EGP_ITEM_CLASSES_VL eicb
              WHERE    esb.bill_sequence_id = ecb.bill_sequence_id
                       -- AND      ecb.component_item_id = child_esi.inventory_item_id
              AND      ecb.pk1_value = child_esi.inventory_item_id
              AND      child_esi.organization_id = esb.pk2_value
              AND      child_esi.ITEM_CATALOG_GROUP_ID = eicb.item_class_id
              AND      eicb.item_class_name IN ('Die Specification'
                                              , 'Pkg Specification')
              GROUP BY esb.pk1_value
                     , esb.pk2_value )
     -- 4. Standard Costs  Freight Overheads
   , standard_costs AS
     (
              SELECT
                       csc.inventory_item_id
                     , csc.organization_id
                       -- , cic.TOTAL_COST AS standard_cost
                     , SUM(NVL(cicd.UNIT_COST, 0)) AS freight_overhead
              FROM     fusion.cst_scenarios ccs
                     , cst_std_costs csc
                     , cst_std_cost_details cicd
                     , fusion.cst_cost_elements_b cce
              WHERE    csc.scenario_id = ccs.scenario_id
              AND      csc.std_cost_id = cicd.std_cost_id
              AND      ccs.status_code = 'IN_SUCCESS'
                       -- AND      csc.inventory_item_id = cicd.inventory_item_id (+)
                       -- AND      csc.organization_id = cicd.organization_id (+)
                       -- AND      cic.scenario_id = cicd.scenario_id (+)
              AND      cicd.cost_element_id = cce.cost_element_id (+)
              AND      cce.cost_element_code (+) = 'Freight'
              GROUP BY csc.inventory_item_id
                     , csc.organization_id )
     -- 5. Forecast Volume Data (MRP Dependent Demand in Planning Schema)
   , volume_forecasts AS
     (
              SELECT
                       md.inventory_item_id
                     , md.organization_id
                       -- , th.month_offset
                     , SUM(NVL(md.using_requirement_quantity, 0)) AS volume
              FROM     fusion.msc_demands md
                     , fusion.msc_plans mp
                       , time_horizon th
              WHERE    md.plan_id = mp.plan_id
              AND      mp.compile_designator = :p_mrp_plan_name
                       AND      TRUNC(md.using_assembly_demand_date, 'MM') = th.period_date
              GROUP BY md.inventory_item_id
                     , md.organization_id
                     , th.month_offset )
     -- 6. Monthly Published Cost Scenarios (Forecast Costing)

   , monthly_forecast_costs AS
     (
              SELECT
                       cic.inventory_item_id
                     , cic.organization_id
                     , th.month_offset
                     , th.fiscal_year
                     , AVG(cicd.UNIT_COST)          AS forecast_cost
              FROM     fusion.CST_STD_COSTS        cic
                     , fusion.CST_STD_COST_DETAILS cicd
                     , fusion.cst_scenarios   ccs
                     , time_horizon                th
              WHERE    cic.scenario_id                       = ccs.scenario_id
              AND      cic.STD_COST_ID                       = cicd.STD_COST_ID(+)
              AND      TO_CHAR(ccs.EFFECTIVE_START_DATE, 'MON-YY') = th.period_name
              AND      ccs.status_code                       = 'IN_SUCCESS'
              GROUP BY cic.inventory_item_id
                     , cic.organization_id
                     , th.month_offset
                     , th.fiscal_year )
					 SELECT * FROM monthly_forecast_costs