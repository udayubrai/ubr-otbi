-- ============================================================
-- REPORT  : Sales Orders Customers (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, FND_VS_VALUE_SETS, FND_VS_VALUES_VL, MSC_CUSTOMER_SITES, MSC_DEMANDS, MSC_EXCEPTION_DETAILS, MSC_EXCEPTION_VL, MSC_FULL_PEGGING, MSC_PARAMETERS, MSC_PLAN_DEFINITIONS, MSC_SUPPLIES, MSC_SYSTEM_ITEMS
-- PARAMS  : :P_DEMAND_TYPE, :P_FROM_DEMAND_DATE, :P_ORG, :P_PLAN_NAME, :P_SALES_DES, :P_TO_DEMAND_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1037.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===================================================================================================*
|                   	Solver Dropped Demand Report                  	 |
|--------------------------------------------------------------------------------------------------- |
|                           		MODIFICATION LOG                                         		 |
|--------------------------------------------------------------------------------------------------- |
|   Date         		|   Author          |   Description                    						 |
|--------------------- |------------------ |-------------------------------------------------------- |
|  22 May 2026    		| Samuel           | Creation of the report as per the   spec document	     |
|  28 Jul 2026    		| Sagar          | Added net_weight and dropped_qty_in_lbs columns          |
*===================================================================================================*
*/
WITH
/*=============================================================
1. Item Attributes
=============================================================*/
sales_attributes AS
(
       SELECT
              inventory_item_id
            , organization_id
            , attribute_char1
            , attribute_char3
       FROM   ego_item_eff_b
       WHERE  context_code = 'Sales Attributes' ),
planning_attributes AS
(
       SELECT
              inventory_item_id
            , organization_id
            , attribute_char1
            , attribute_char8
       FROM   ego_item_eff_b
       WHERE  context_code = 'Planning Attributes' ),
plan_anchor AS
(
       SELECT
              plan_id
            , compile_designator
            , plan_type
       FROM   msc_plan_definitions
       WHERE  compile_designator = :P_PLAN_NAME --:P_PLAN_NAME   -- single edit point
),
/*=============================================================
2. Value Set Descriptions -
=============================================================*/
sales_channel_desc AS
(
       SELECT
              vb.value
            , vb.description
       FROM   fnd_vs_value_sets vs
            , fnd_vs_values_vl  vb
       WHERE  vs.value_set_id   = vb.value_set_id
       AND    vb.enabled_flag   = 'Y'
       AND    vs.value_set_code = 'SALES_CHANNEL' ),
dpg_desc AS
(
       SELECT
              vb.value
            , vb.description
       FROM   fnd_vs_value_sets vs
            , fnd_vs_values_vl  vb
       WHERE  vs.value_set_id   = vb.value_set_id
       AND    vb.enabled_flag   = 'Y'
       AND    vs.value_set_code = 'KCO DPG' ),
/*=============================================================
3. Eligible demands from mafo -
=============================================================*/
demands AS
(
       SELECT
              *
       FROM   (
                     SELECT
                            d.plan_id
                          , d.inventory_item_id
                          , d.organization_id
                          , d.demand_id                                                                                                                                                                                         AS order_id
                          , msc_get_name.demand_order_number_new(d.origination_type,d.order_number,d.plan_id,d.disposition_id,d.wip_entity_name, d.orch_order_number,d.schedule_designator_id,d.SALES_ORDER_NUMBER,d.demand_id) As Order_Number
                          , msc_get_name.lookup_meaning('MSC_ORDER_TYPE', d.origination_type)                                                                                                                                   AS ORDER_TYPE_TEXT
                          , TRUNC(TO_DATE(d.USING_ASSEMBLY_DEMAND_DATE))                                                                                                                                                        As order_date
                          ,
                            --  mafo.material_avlbl_date,
                            d.using_requirement_quantity                  As Order_Quantity
                          , d.customer_site_id                            As customer_site_id
                          , d.customer_id                                 As customer_id
                          , msc_get_name.customer_site(d.ship_to_site_id) As Ship_to
                          , d.FIRM_QUANTITY                               As FIRM_QUANTITY
                          , DECODE(d.supply_id
                                 , NULL, DECODE(d.origination_type
                                              , 1006, DECODE( msc_get_name.order_type(d.plan_id, d.disposition_id )
                                                            , 2, NULL
                                                            , msc_get_name.org_code(d.source_organization_id))
                                              , 1030, DECODE(msc_get_name.order_type( d.plan_id, d.disposition_id)
                                                           , 2, NULL
                                                           , msc_get_name.org_code(d.source_organization_id))
                                              , 1001, DECODE(mp.plan_type
                                                           , 5, NULL
                                                           , msc_get_name.org_code(d.source_organization_id))
                                              , msc_get_name.org_code( d.source_organization_id))
                                 , NULL ) As Source_Organization
                          , mp.compile_designator
                     FROM   msc_demands d
                          , plan_anchor mp
                     WHERE  1          = 1
                     AND    mp.plan_id = d.plan_id ) dem
       WHERE  1 = 1
       and    dem.order_type_text IN ('Sales order'
                                    , 'Forecast'
                                    , 'Planned order demand')
       AND    dem.order_date BETWEEN NVL(:p_from_demand_date, dem.order_date) AND NVL(:p_to_demand_date, dem.order_date)
       AND    (
                dem.order_type_text IN (:p_demand_type)
                OR COALESCE(:p_demand_type, NULL) IS NULL)
       AND    dem.order_quantity <> 0 ),
/*=============================================================
4. Pegging split for FORECAST
demand_id = order_number
=============================================================*/
pegging_split AS
(
         SELECT
                  fp.plan_id
                , fp.inventory_item_id
                , fp.organization_id
                , fp.demand_id
                , SUM(
                    CASE
                    WHEN
                      TRUNC(fp.supply_date) <= TRUNC(d.order_date)
                    THEN
                      NVL(fp.allocated_quantity, 0)
                    ELSE
                      0
                    END ) AS current_pegged_qty
                , SUM(
                    CASE
                    WHEN
                      TRUNC(fp.supply_date) > TRUNC(d.order_date)
                    THEN
                      NVL(fp.allocated_quantity, 0)
                    ELSE
                      0
                    END )                         AS future_pegged_qty
                , MAX(NVL(fp.demand_quantity, 0)) AS demand_qty
         FROM     msc_full_pegging                fp
                , demands                         d
         WHERE    fp.demand_id      = d.order_number
         AND      fp.plan_id        = d.plan_id
         AND      d.order_type_text = 'Forecast'
         GROUP BY fp.plan_id
                , fp.inventory_item_id
                , fp.organization_id
                , fp.demand_id ),
/*=============================================================
5. Pegging split for SALES ORDER
demand_id = order_id
=============================================================*/
so_split AS
(
         SELECT
                  fp.plan_id
                , fp.inventory_item_id
                , fp.organization_id
                , fp.demand_id
                , SUM(
                    CASE
                    WHEN
                      TRUNC(fp.supply_date) <= TRUNC(d.order_date)
                    THEN
                      NVL(fp.allocated_quantity, 0)
                    ELSE
                      0
                    END ) AS current_pegged_qty
                , SUM(
                    CASE
                    WHEN
                      TRUNC(fp.supply_date) > TRUNC(d.order_date)
                    THEN
                      NVL(fp.allocated_quantity, 0)
                    ELSE
                      0
                    END )               AS future_pegged_qty
                , MAX(d.order_quantity) AS demand_qty
         FROM     msc_full_pegging      fp
                , demands               d
         WHERE    fp.demand_id         = d.order_id
         AND      fp.plan_id           = d.plan_id
         AND      fp.inventory_item_id = d.inventory_item_id
         AND      fp.organization_id   = d.organization_id
         AND      d.order_type_text    = 'Sales order'
         GROUP BY fp.plan_id
                , fp.inventory_item_id
                , fp.organization_id
                , fp.demand_id ),
/*=============================================================
5. Pegging split for Planned Order Demand
transaction_id = order_number
=============================================================*/
pod_split AS
(
         SELECT
                  fp.plan_id
                , fp.inventory_item_id
                ,
                  -- fp.organization_id,
                  fp.transaction_id
                , SUM(
                    CASE
                    WHEN
                      TRUNC(ms.material_avail_date) <= TRUNC(d.order_date)
                    THEN
                      NVL(fp.allocated_quantity, 0)
                    ELSE
                      0
                    END ) AS current_pegged_qty
                , SUM(
                    CASE
                    WHEN
                      TRUNC(ms.material_avail_date) > TRUNC(d.order_date)
                    THEN
                      NVL(fp.allocated_quantity, 0)
                    ELSE
                      0
                    END )               AS future_pegged_qty
                , MAX(d.order_quantity) AS demand_qty
         FROM     msc_full_pegging      fp
                , demands               d
                , msc_supplies          ms
         WHERE    fp.transaction_id    = d.order_number
         AND      fp.plan_id           = d.plan_id
         AND      fp.inventory_item_id = d.inventory_item_id
         AND      ms.transaction_id    = fp.transaction_id
                  --  AND  fp.organization_id    = d.organization_id
         AND      d.order_type_text = 'Planned order demand'
         GROUP BY fp.plan_id
                , fp.inventory_item_id
                ,
                  --  fp.organization_id,
                  fp.transaction_id ),
/*=============================================================
6. End Pegging - FORECAST
demand_id = order_number
=============================================================*/
end_pegging_fc AS
(
       SELECT
              fp1.demand_id
            , fp1.plan_id
            , fp1.inventory_item_id
            , ms.source_organization_id
            , ms.alternate_routing_designator AS prod_resource
            , mp.organization_code            AS source_org_code
       FROM   demands                         d
            , msc_full_pegging                fp1
            , msc_full_pegging                fp2
            , msc_supplies                    ms
            , msc_parameters                  mp
       WHERE  d.order_type_text        = 'Forecast'
       AND    fp1.demand_id            = d.order_number -- driven by demand
       AND    fp1.plan_id              = d.plan_id
       AND    fp1.inventory_item_id    = d.inventory_item_id
       AND    fp1.organization_id      = d.organization_id
       AND    fp2.end_pegging_id       = fp1.end_pegging_id
       AND    fp2.plan_id              = fp1.plan_id
       AND    fp2.inventory_item_id    = fp1.inventory_item_id
       AND    fp2.item_structure_level =
              (
                     SELECT
                            MAX(fp3.item_structure_level)
                     FROM   msc_full_pegging fp3
                     WHERE  fp3.end_pegging_id    = fp1.end_pegging_id
                     AND    fp3.plan_id           = fp1.plan_id
                     AND    fp3.inventory_item_id = fp1.inventory_item_id )
       AND    ms.transaction_id  = fp2.transaction_id
       AND    ms.plan_id         = fp1.plan_id
       AND    mp.organization_id = ms.source_organization_id ),
/*=============================================================
7. End Pegging - SALES ORDER
demand_id = order_id
=============================================================*/
end_pegging_so AS
(
       SELECT
              fp1.demand_id
            , fp1.plan_id
            , fp1.inventory_item_id
            , ms.source_organization_id
            , ms.alternate_routing_designator AS prod_resource
            , mp.organization_code            AS source_org_code
       FROM   demands                         d
            , msc_full_pegging                fp1
            , msc_full_pegging                fp2
            , msc_supplies                    ms
            , msc_parameters                  mp
       WHERE  d.order_type_text        = 'Sales order'
       AND    fp1.demand_id            = d.order_id -- driven by demand
       AND    fp1.plan_id              = d.plan_id
       AND    fp1.inventory_item_id    = d.inventory_item_id
       AND    fp1.organization_id      = d.organization_id
       AND    fp2.end_pegging_id       = fp1.end_pegging_id
       AND    fp2.plan_id              = fp1.plan_id
       AND    fp2.inventory_item_id    = fp1.inventory_item_id
       AND    fp2.item_structure_level =
              (
                     SELECT
                            MAX(fp3.item_structure_level)
                     FROM   msc_full_pegging fp3
                     WHERE  fp3.end_pegging_id    = fp1.end_pegging_id
                     AND    fp3.plan_id           = fp1.plan_id
                     AND    fp3.inventory_item_id = fp1.inventory_item_id )
       AND    ms.transaction_id  = fp2.transaction_id
       AND    ms.plan_id         = fp1.plan_id
       AND    mp.organization_id = ms.source_organization_id ),
/*=============================================================
6. End Pegging - PLANNED ORDER DEMAND
transaction_id = order_number
=============================================================*/
/*end_pegging_pod AS (
SELECT
fp1.transaction_id,
fp1.plan_id,
fp1.inventory_item_id,
ms.source_organization_id,
ms.alternate_routing_designator  AS prod_resource,
mp.organization_code             AS source_org_code
FROM
demands           d,
msc_full_pegging  fp1,
msc_full_pegging  fp2,
msc_supplies      ms,
msc_parameters    mp
WHERE  d.order_type_text     = 'Planned order demand'
AND  fp1.transaction_id    = d.order_number      -- driven by demand
AND  fp1.plan_id           = d.plan_id
AND  fp1.inventory_item_id = d.inventory_item_id
AND  fp1.organization_id   = d.organization_id
AND  fp2.end_pegging_id    = fp1.end_pegging_id
AND  fp2.plan_id           = fp1.plan_id
AND  fp2.inventory_item_id = fp1.inventory_item_id
AND  fp2.item_structure_level = (
SELECT MAX(fp3.item_structure_level)
FROM   msc_full_pegging fp3
WHERE  fp3.end_pegging_id    = fp1.end_pegging_id
AND  fp3.plan_id           = fp1.plan_id
AND  fp3.inventory_item_id = fp1.inventory_item_id
)
AND  ms.transaction_id     = fp2.transaction_id
AND  ms.plan_id            = fp1.plan_id
AND  mp.organization_id    = ms.source_organization_id
),
*/
/*=============================================================
8. Dropped Exception
=============================================================*/
/*=============================================================
8a. Dropped Exception - FORECAST
matched via med.demand_id = d.order_number
=============================================================*/
dropped_exception_fc AS
(
         SELECT
                  med.demand_id
                , LISTAGG(DISTINCT mev.name, ' | ') WITHIN GROUP (ORDER BY mev.name) AS exception_name
         FROM     msc_exception_details                                              med
                , msc_exception_vl                                                   mev
                , msc_plan_definitions                                               mpd
         WHERE    mpd.plan_id            = med.plan_id
         AND      mpd.compile_designator = :P_PLAN_NAME --'MPS Plan - Test'
         AND      mev.exception_id       = med.exception_type
         GROUP BY med.demand_id ),
/*=============================================================
8b. Dropped Exception - SALES ORDER
matched via med.demand_id = d.order_id
=============================================================*/
dropped_exception_so AS
(
         SELECT
                  med.demand_id
                , LISTAGG(DISTINCT mev.name, ' | ') WITHIN GROUP (ORDER BY mev.name) AS exception_name
         FROM     msc_exception_details                                              med
                , msc_exception_vl                                                   mev
                , msc_plan_definitions                                               mpd
         WHERE    mpd.plan_id            = med.plan_id
         AND      mpd.compile_designator = :P_PLAN_NAME --'MPS Plan - Test'
         AND      mev.exception_id       = med.exception_type
         GROUP BY med.demand_id ),
/*=============================================================
8c. Dropped Exception - PLANNED ORDER DEMAND
matched via msc_full_pegging.transaction_id = d.order_number
then linked to med.demand_id
=============================================================*/
dropped_exception_pod AS
(
         SELECT
                  fp.transaction_id
                , LISTAGG(DISTINCT mev.name, ' | ') WITHIN GROUP (ORDER BY mev.name) AS exception_name
         FROM     msc_full_pegging                                                   fp
                , msc_exception_details                                              med
                , msc_exception_vl                                                   mev
                , msc_plan_definitions                                               mpd
         WHERE    mpd.plan_id            = med.plan_id
         AND      mpd.compile_designator = :P_PLAN_NAME --'MPS Plan - Test'
         AND      mev.exception_id       = med.exception_type
         AND      med.demand_id          = fp.demand_id
         GROUP BY fp.transaction_id ),
/*=============================================================
9. Customer Ship To
=============================================================*/
customer_ship_to AS
(
       SELECT
              TO_CHAR(mcs.tp_site_code) AS tp_site_code
            , mcs.partner_name
       FROM   msc_customer_sites mcs ),
/*=============================================================
10. esib dedup - fixes SELECT DISTINCT fanout
=============================================================*/
esib_dedup AS
(
       SELECT
              inventory_item_id
            , organization_id
            , item_number
       FROM   (
                     SELECT
                            inventory_item_id
                          , organization_id
                          , item_number
                          , ROW_NUMBER() OVER
                                              (
                                                PARTITION BY item_number
                                                ORDER BY organization_id
                                              )
                            AS rn
                     FROM   egp_system_items_b )
       WHERE  rn = 1 ),
/*=============================================================
11. Fully pegged FORECAST demands to exclude
=============================================================*/
fully_pegged_fc AS
(
         SELECT
                  fp.plan_id
                , fp.inventory_item_id
                , fp.organization_id
                , fp.demand_id
         FROM     msc_full_pegging fp
                , demands          d
         WHERE    fp.plan_id            = d.plan_id
         AND      fp.inventory_item_id  = d.inventory_item_id
         AND      fp.organization_id    = d.organization_id
         AND      fp.demand_id          = d.order_number
         AND      TRUNC(fp.supply_date) <= TRUNC(d.order_date)
         AND      d.order_type_text     = 'Forecast'
         GROUP BY fp.plan_id
                , fp.inventory_item_id
                , fp.organization_id
                , fp.demand_id
                , TRUNC(fp.demand_date)
         HAVING   SUM(NVL(fp.allocated_quantity, 0)) >= MAX(NVL(fp.demand_quantity, 0)) ),
/*=============================================================
12. Fully pegged SALES ORDER demands to exclude
=============================================================*/
fully_pegged_so AS
(
         SELECT
                  fp.plan_id
                , fp.inventory_item_id
                , fp.organization_id
                , fp.demand_id
         FROM     msc_full_pegging fp
                , demands          d
         WHERE    fp.plan_id            = d.plan_id
         AND      fp.inventory_item_id  = d.inventory_item_id
         AND      fp.organization_id    = d.organization_id
         AND      fp.demand_id          = d.order_id
         AND      TRUNC(fp.supply_date) <= TRUNC(d.order_date)
         AND      d.order_type_text     = 'Sales order'
         GROUP BY fp.plan_id
                , fp.inventory_item_id
                , fp.organization_id
                , fp.demand_id
                , TRUNC(fp.demand_date)
         HAVING   SUM(NVL(fp.allocated_quantity, 0)) >= MAX(NVL(d.order_quantity, 0)) ),
/*=============================================================
11. Fully pegged Planned Order demands to exclude
=============================================================*/
fully_pegged_pod AS
(
         SELECT
                  fp.plan_id
                , fp.inventory_item_id
                ,
                  --  fp.organization_id,
                  fp.transaction_id
         FROM     msc_full_pegging fp
                , demands          d
                , msc_supplies     ms
         WHERE    fp.plan_id           = d.plan_id
         AND      fp.inventory_item_id = d.inventory_item_id
                  -- AND  fp.organization_id   = d.organization_id
         AND      fp.transaction_id             = d.order_number
         AND      ms.transaction_id             = fp.transaction_id
         AND      TRUNC(ms.material_avail_date) <= TRUNC(d.order_date)
         AND      d.order_type_text             = 'Planned order demand'
         GROUP BY fp.plan_id
                , fp.inventory_item_id
                ,
                  --    fp.organization_id,
                  fp.transaction_id
                  --    TRUNC(fp.demand_date)
         HAVING   SUM(NVL(fp.allocated_quantity, 0)) >= MAX(NVL(d.order_quantity, 0)) )
/*=============================================================
MAIN SELECT
=============================================================*/
SELECT DISTINCT
                sc.description         AS sales_channel
              , msi.item_name          AS item
              , msi.description        AS item_description
              , mp.organization_code   AS organization
              , mpd.compile_designator AS plan_name
              , d.order_number
              , d.order_type_text                    AS demand_type
              , to_char(d.order_date , 'YYYY-MM-DD') AS demand_date
              ,
                -- d.material_avlbl_date                        AS mat_avail_date,
                d.order_quantity
              , ag.attribute_char1                                                        AS asset_group
              , ag.attribute_char8                                                        AS item_priority
              , dpg.description                                                           AS dpg_code
              , dpg.value                                                                 AS dpg_value
              , COALESCE(efc.source_org_code, eso.source_org_code, d.source_organization) AS source_organization
              , COALESCE(efc.source_org_code, eso.source_org_code, d.source_organization) AS prod_location
              ,
                -- planned_qty
                /*NVL(
                (ps.demand_qty  - ps.future_pegged_qty),
                NVL(
                (ss.demand_qty  - ss.future_pegged_qty),
                (pds.demand_qty - pds.future_pegged_qty)
                )
                )                                              AS planned_qty,*/
                NVL( (ps.current_pegged_qty), NVL( (ss.current_pegged_qty), (pds.current_pegged_qty) ) ) AS planned_qty
              , msi.inventory_item_id
              , msi.organization_id
              , d.customer_site_id
              , d.customer_id
              , TO_CHAR( TO_TIMESTAMP_TZ(d.order_date, 'YYYY-MM-DD"T"HH24:MI:SS.FF TZH:TZM'), 'YYYYMM' ) AS fyperiod
              , d.order_id                                                                               AS transaction_id
              , msi.plan_id
              , d.ship_to
              , cst.partner_name                                                                 AS customer_ship_to
              , COALESCE( dex_fc.exception_name, dex_so.exception_name, dex_pod.exception_name ) AS dropped_exception
              ,
                -- dropped_qty
                /*NVL(
                CASE
                WHEN NVL(ps.future_pegged_qty,  0) > 0 THEN ps.future_pegged_qty
                WHEN NVL(ss.future_pegged_qty,  0) > 0 THEN ss.future_pegged_qty
                WHEN NVL(pds.future_pegged_qty, 0) > 0 THEN pds.future_pegged_qty
                ELSE NULL
                END,
                0
                )                                              AS dropped_qty, */
                NVL( (ps.demand_qty - ps.current_pegged_qty), NVL( (ss.demand_qty - ss.current_pegged_qty), (pds.demand_qty - pds.current_pegged_qty) ) ) AS dropped_qty
              , COALESCE(
                  CASE
                  WHEN
                    efc.prod_resource IS NOT NULL
                  THEN
                    'Line_'
                    ||efc.prod_resource
                  END,
                  CASE
                  WHEN
                    eso.prod_resource IS NOT NULL
                  THEN
                    'Line_'
                    ||eso.prod_resource
                  END
                  -- CASE WHEN epp.prod_resource IS NOT NULL THEN 'Line_' || epp.prod_resource END
                ) AS prod_resource
              , NVL( (ps.demand_qty - ps.current_pegged_qty), NVL( (ss.demand_qty - ss.current_pegged_qty), (pds.demand_qty - pds.current_pegged_qty) ) ) *
                (
                       SELECT
                              MIN(eie2.ATTRIBUTE_NUMBER1)
                       FROM   ego_item_eff_b      eie2
                            , egp_system_items_vl egp
                       WHERE  eie2.inventory_item_id = egp.inventory_item_id
                       AND    eie2.context_code      = 'NetWeightDetails'
                       AND    egp.item_number        = msi.item_name ) AS dropped_qty_in_lbs
FROM            demands                                                d
              , msc_system_items                                       msi
              , msc_parameters                                         mp
              , msc_plan_definitions                                   mpd
              , esib_dedup                                             esib
              , sales_attributes                                       egf
              , planning_attributes                                    ag
              , sales_channel_desc                                     sc
              , dpg_desc                                               dpg
              , pegging_split                                          ps
              , so_split                                               ss
              , pod_split                                              pds
              , end_pegging_fc                                         efc
              , end_pegging_so                                         eso
              ,
                --	end_pegging_pod          epp,
                customer_ship_to      cst
              , dropped_exception_fc  dex_fc
              , dropped_exception_so  dex_so
              , dropped_exception_pod dex_pod
WHERE           1 = 1
                -- core joins
AND             msi.plan_id            = d.plan_id
AND             msi.inventory_item_id  = d.inventory_item_id
AND             msi.organization_id    = d.organization_id
AND             mp.organization_id     = msi.organization_id
AND             mpd.plan_id            = msi.plan_id
AND             mpd.compile_designator = :P_PLAN_NAME --'MPS Plan - Test'   --'MPS Supply Plan'
                --  AND msi.plan_id              = 300000014806151
                -- esib
AND             esib.item_number = msi.item_name
                -- egf (sales attributes)
AND             egf.inventory_item_id = esib.inventory_item_id
AND             egf.organization_id   = esib.organization_id
                -- ag (planning attributes)
AND             ag.inventory_item_id = esib.inventory_item_id
AND             ag.organization_id   = esib.organization_id
                -- value set lookups
AND             sc.value  = egf.attribute_char3
AND             dpg.value = egf.attribute_char1
                -- org filter param
AND             (
                  mp.organization_code IN (:p_org)
                  OR COALESCE(:p_org, NULL) IS NULL)
AND             (
                  sc.description IN (:p_sales_des)
                  OR COALESCE(:p_sales_des, NULL) IS NULL)
                -- pegging splits (outer)
AND             ps.plan_id(          +) = msi.plan_id
AND             ps.inventory_item_id(+) = msi.inventory_item_id
AND             ps.organization_id(  +) = msi.organization_id
AND             ps.demand_id(        +) = d.order_number
AND             ss.plan_id(          +) = msi.plan_id
AND             ss.inventory_item_id(+) = msi.inventory_item_id
AND             ss.organization_id(  +) = msi.organization_id
AND             ss.demand_id(        +) = d.order_id
                --pod_split
AND             pds.plan_id(          +) = msi.plan_id
AND             pds.inventory_item_id(+) = msi.inventory_item_id
                -- AND pds.organization_id(+)    = msi.organization_id
AND             pds.transaction_id(+) = d.order_number
                -- end pegging (outer)
AND             efc.demand_id(        +) = d.order_number
AND             efc.plan_id(          +) = msi.plan_id
AND             efc.inventory_item_id(+) = msi.inventory_item_id
AND             eso.demand_id(        +) = d.order_id
AND             eso.plan_id(          +) = msi.plan_id
AND             eso.inventory_item_id(+) = msi.inventory_item_id
                -- end pegging POD
                /*AND epp.transaction_id(+)    = d.order_number
                AND epp.plan_id(+)           = msi.plan_id
                AND epp.inventory_item_id(+) = msi.inventory_item_id*/
                -- customer ship to (outer)
AND             cst.tp_site_code(+) = TO_CHAR(d.ship_to)
                -- dropped exception (outer)
AND             dex_fc.demand_id(+) =
                CASE
                WHEN
                  d.order_type_text = 'Forecast'
                THEN
                  d.order_number
                END
AND             dex_so.demand_id(+) =
                CASE
                WHEN
                  d.order_type_text = 'Sales order'
                THEN
                  d.order_id
                END
AND             dex_pod.transaction_id(+)=
                CASE
                WHEN
                  d.order_type_text = 'Planned order demand'
                THEN
                  d.order_number
                END
                -- AND dex.inventory_item_id(+) = msi.inventory_item_id
                -- AND dex.organization_id(+)   = msi.organization_id
                -- exclude fully pegged forecast
AND             NOT EXISTS
                (
                       SELECT
                              1
                       FROM   fully_pegged_fc fpx
                       WHERE  fpx.plan_id           = msi.plan_id
                       AND    fpx.inventory_item_id = msi.inventory_item_id
                       AND    fpx.organization_id   = msi.organization_id
                       AND    fpx.demand_id         = d.order_number )
                -- exclude fully pegged sales orders
AND             NOT EXISTS
                (
                       SELECT
                              1
                       FROM   fully_pegged_so fps
                       WHERE  fps.plan_id           = msi.plan_id
                       AND    fps.inventory_item_id = msi.inventory_item_id
                       AND    fps.organization_id   = msi.organization_id
                       AND    fps.demand_id         = d.order_id )
                -- exclude fully pegged planned order demands
AND             NOT EXISTS
                (
                       SELECT
                              1
                       FROM   fully_pegged_pod fpp
                       WHERE  fpp.plan_id           = msi.plan_id
                       AND    fpp.inventory_item_id = msi.inventory_item_id
                              --  AND  fpp.organization_id   = msi.organization_id
                       AND    fpp.transaction_id = d.order_number )
                --AND d.order_number      = '38478969'
                --AND msi.item_name       = '732-6132'
                --AND mp.organization_code = 'WA105'