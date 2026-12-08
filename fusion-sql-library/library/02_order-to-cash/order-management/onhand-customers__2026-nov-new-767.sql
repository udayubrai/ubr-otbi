-- ============================================================
-- REPORT  : Onhand Customers (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, DOO_STATUSES_VL, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_CAL_DAY, HZ_PARTIES, HZ_PARTY_SITES, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_ORGANIZATION_DEFINITIONS_V
-- PARAMS  : :P_BRAND_CODE, :P_CUSTOMER_NAME, :P_FROM_DT, :P_TO_DT
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 767.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : onhand, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH onhand AS (
    SELECT --nvl(substr(:p_from_dt, 1, 10),to_char(sysdate,'mm/dd/yy')) ordered_date,
        inventory_item_id,
        party_number                                        customer_num,
        customer_name                                       customer_name,
        item,
        item_description,
        SUM(ordered_qty_dfla)                               ordered_qty_dfla,
        to_char(formatted_schedule_ship_date, 'yyyy-mm-dd') ordered_date,
        party_site_name,
        party_site_number,
        brand_code
    FROM
        (
            SELECT
                esib.inventory_item_id,
                CASE
                    WHEN to_date(to_char(from_tz(CAST(dfla.schedule_ship_date + 3 / 24 AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'yyyy-mm-dd'),
                    'yyyy-mm-dd') < to_date(substr(:p_from_dt, 1, 10), 'yyyy-mm-dd') THEN
                        to_date(substr(:p_from_dt, 1, 10), 'yyyy-mm-dd')
                    ELSE
                        to_date(to_char(from_tz(CAST(dfla.schedule_ship_date + 3 / 24 AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'yyyy-mm-dd'),
                        'yyyy-mm-dd')
                END                                                                                                  formatted_schedule_ship_date,
                to_char(from_tz(CAST(dha.ordered_date + 3 / 24 AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'mm/dd/yy') ordered_date,
                hp.party_name                                                                                        customer_name,
                hp.party_number,
                esib.item_number                                                                                     item,
                esib.description                                                                                     item_description,
                dfla.ordered_qty                                                                                     ordered_qty_dfla,
                hps.party_site_name,
                hps.party_site_number,
                (
                    SELECT DISTINCT
                        eff.attribute_char5
                    FROM
                        ego_item_eff_b eff
                    WHERE
                            context_code = 'ITEM_CLASSIFICATION'
                        AND esib.organization_id = eff.organization_id
                        AND esib.inventory_item_id = eff.inventory_item_id
                )                                                                                                    brand_code
            FROM
                doo_headers_all       dha,
                doo_lines_all         dla,
                doo_fulfill_lines_all dfla,
				doo_order_addresses   doa,
                doo_statuses_vl       dsv,
                hz_parties            hp,
                hz_party_sites        hps,
                egp_system_items_vl   esib,
                inv_org_parameters    iop
	-----------------------------------------

            WHERE
                    1 = 1
            --AND esib.item_number = '711'
		 --AND dha.order_number = '10047'
                AND dha.header_id = dla.header_id
                AND dla.line_id = dfla.line_id
                AND hp.party_id = dha.sold_to_party_id
                AND dla.inventory_item_id = esib.inventory_item_id
                AND dla.inventory_organization_id = esib.organization_id
                AND iop.organization_id = esib.organization_id
                AND dsv.status_code = dfla.status_code
                AND dsv.display_name IN ( 'Awaiting Shipping', 'Scheduled' )
                AND dha.submitted_flag = 'Y'
                AND esib.primary_uom_code = 'CS'
				AND dha.header_id = doa.header_id
				AND hp.party_id = hps.party_id
AND doa.address_use_type = 'SHIP_TO'
                AND doa.party_site_id = hps.party_site_id
	------------------------------------------
               -- AND ( TRIM(hp.party_name) = :p_customer_name or :p_customer_name is null)
          /* AND to_date(to_char(from_tz(CAST(dfla.schedule_ship_date + 3 / 24 AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'yyyy-mm-dd'),
            'yyyy-mm-dd') >= to_date(substr(:p_from_dt, 1, 10), 'yyyy-mm-dd')*/
                AND ( :p_to_dt IS NULL
                      AND ( to_date(to_char(from_tz(CAST(dfla.schedule_ship_date + 3 / 24 AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'yyyy-mm-dd'),
                      'yyyy-mm-dd') <= to_date(substr(:p_from_dt, 1, 10), 'yyyy-mm-dd') + 6 )
                      OR to_date(to_char(from_tz(CAST(dfla.schedule_ship_date + 3 / 24 AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'yyyy-mm-dd'),
                      'yyyy-mm-dd') <= to_date(substr(:p_to_dt, 1, 10), 'yyyy-mm-dd') )
			AND ( ( coalesce(NULL, :p_brand_code) IS NULL )
					OR ( (
                    SELECT DISTINCT
                        eff.attribute_char5
                    FROM
                        ego_item_eff_b eff
                    WHERE
                            context_code = 'ITEM_CLASSIFICATION'
                        AND esib.organization_id = eff.organization_id
                        AND esib.inventory_item_id = eff.inventory_item_id
                ) IN ( :p_brand_code ) )  ) 
		AND ( ( coalesce(NULL, :p_customer_name) IS NULL )
          OR ( TRIM(hp.party_name) IN ( :p_customer_name ) ) )
				/*AND( (
                    SELECT DISTINCT
                        eff.attribute_char5
                    FROM
                        ego_item_eff_b eff
                    WHERE
                            context_code = 'ITEM_CLASSIFICATION'
                        AND esib.organization_id = eff.organization_id
                        AND esib.inventory_item_id = eff.inventory_item_id
                ) = :p_brand_code or :p_brand_code is null )*/
        ) a
    WHERE
        1 = 1

	--and to_date(formatted_schedule_ship_date, 'MM/DD/YYYY') between :p_from_dt and :p_to_dt
    GROUP BY
        party_number,
        customer_name,
        item,
        item_description,
        formatted_schedule_ship_date,
        inventory_item_id,
        party_site_name,
        party_site_number,
        brand_code
), days AS (
    SELECT
        item,
        customer_name,
        customer_num,
        item_description,
        update_dt,
        AVG(expected_production_qty) expected_production_qty,
        AVG(nvl(onhand_qty1, 0))     onhand_qty,
        party_site_name,
        party_site_number,
        brand_code
    FROM
        (
            SELECT
		--c.inventory_item_id,
                c.item,
                c.customer_name,
                c.customer_num,
                c.item_description,
                to_date(to_char(from_tz(CAST(gp.report_date + 3 / 24 AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'yyyy-mm-dd'), 'yyyy-mm-dd') update_dt,
                nvl((
                    SELECT
                        SUM(wo.quantity)--  nvl(SUM(primary_transaction_quantity), 0)--SUM(wo.quantity)
                    FROM
			--inv_onhand_quantities_detail ioqd,
                        wie_wo_operation_materials     wo, wie_work_orders_b              workorderpeo, wie_wo_statuses_vl             workorderstatuspeo,
                        inv_organization_definitions_v orgorganizationdefinitions
                    WHERE
                            1 = 1
                        AND wo.work_order_id = workorderpeo.work_order_id
                        AND workorderpeo.work_order_status_id = workorderstatuspeo.wo_status_id(+)
                        AND workorderpeo.organization_id = orgorganizationdefinitions.organization_id
                        AND workorderstatuspeo.wo_status_name = 'Released'
                        AND c.inventory_item_id = wo.inventory_item_id
                        AND workorderpeo.inventory_item_id = wo.inventory_item_id
                        AND to_date(to_char(from_tz(CAST(workorderpeo.planned_completion_date + 3 / 24 AS TIMESTAMP), 'UTC') AT TIME ZONE
                        'PST', 'yyyy-mm-dd'), 'yyyy-mm-dd') = to_date(to_char(from_tz(CAST(gp.report_date + 3 / 24 AS TIMESTAMP), 'UTC')
                        AT TIME ZONE 'PST', 'yyyy-mm-dd'), 'yyyy-mm-dd')
                ), 0)                                                                                                                       expected_production_qty,
                (
                    SELECT
                        nvl(SUM(transaction_quantity), 0)
                    FROM
                        inv_onhand_quantities_detail
                    WHERE
                        inventory_item_id = c.inventory_item_id
                   -- AND organization_id(+) = esib.organization_id
				 /*  AND  to_date(to_char(from_tz(CAST(dha.ordered_date + 3 / 24 AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'mm/dd/yy'), 'mm/dd/yy') = to_date(to_char(from_tz(CAST(sysdate + 3 / 24 AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'mm/dd/yy'), 'mm/dd/yy')*/
                )                                                                                                                           onhand_qty1,
                c.party_site_name,
                c.party_site_number,
                c.brand_code
            FROM
                fnd_cal_day gp,
                (
                    SELECT DISTINCT
                        inventory_item_id,
                        item,
                        customer_name,
                        customer_num,
                        item_description,
                        party_site_name,
                        party_site_number,
                        brand_code
                    FROM
                        onhand
                )           c
		--,gl_calendars gc
            WHERE
                    1 = 1
                AND to_date(to_char(from_tz(CAST(gp.report_date + 3 / 24 AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'yyyy-mm-dd'), 'yyyy-mm-dd') >=
                to_date(substr(:p_from_dt, 1, 10), 'yyyy-mm-dd')
                AND to_date(to_char(from_tz(CAST(gp.report_date + 3 / 24 AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'yyyy-mm-dd'), 'yyyy-mm-dd') <=
                nvl(to_date(substr(:p_to_dt, 1, 10), 'yyyy-mm-dd'), to_date(substr(:p_from_dt, 1, 10), 'yyyy-mm-dd') + 6)
	--	AND  c.item = '780'
        )
    WHERE
        1 = 1
    GROUP BY
        item,
        customer_name,
        customer_num,
        item_description,
        update_dt,
        party_site_name,
        party_site_number,
        brand_code
), available AS (
    SELECT
        b.item,
        b.item_description,
        b.customer_name,
        b.customer_num,
        b.party_site_name,
        b.party_site_number,
        b.brand_code,
        b.update_dt                       ordered_date,
        nvl(a.ordered_qty_dfla, 0)        ordered_qty_dfla,
        CASE
            WHEN update_dt = to_date(substr(:p_from_dt, 1, 10), 'yyyy-mm-dd') THEN
                b.onhand_qty
            ELSE
                0
        END                               onhand_qty,
        nvl(b.expected_production_qty, 0) expected_production_qty,
        CASE
            WHEN to_char(b.update_dt, 'yyyy-mm-dd') = to_date(substr(:p_from_dt, 1, 10), 'yyyy-mm-dd') THEN
                    CASE
                        WHEN ( b.onhand_qty - nvl(a.ordered_qty_dfla, 0) ) <= 0 THEN
                            0
                        ELSE
                            b.onhand_qty - nvl(a.ordered_qty_dfla, 0)
                    END
            ELSE
                0 - nvl(a.ordered_qty_dfla, 0)
        END                               remaining_qty,
        --a.remaining_qty,
        nvl(
            CASE
                WHEN b.update_dt = to_date(substr(:p_from_dt, 1, 10), 'yyyy-mm-dd') THEN
                    b.expected_production_qty + nvl((
                        CASE
                            WHEN to_char(b.update_dt, 'yyyy-mm-dd') = to_date(substr(:p_from_dt, 1, 10), 'yyyy-mm-dd') THEN
                                    CASE
                                        WHEN(b.onhand_qty - nvl(a.ordered_qty_dfla, 0)) <= 0 THEN
                                            0
                                        ELSE
                                            b.onhand_qty - nvl(a.ordered_qty_dfla, 0)
                                    END
                            ELSE
                                0 - nvl(a.ordered_qty_dfla, 0)
                        END
                    ), 0)
                ELSE
                    b.expected_production_qty + nvl((
                        CASE
                            WHEN to_char(b.update_dt, 'yyyy-mm-dd') = to_date(substr(:p_from_dt, 1, 10), 'yyyy-mm-dd') THEN
                                    CASE
                                        WHEN(b.onhand_qty - nvl(a.ordered_qty_dfla, 0)) <= 0 THEN
                                            0
                                        ELSE
                                            b.onhand_qty - nvl(a.ordered_qty_dfla, 0)
                                    END
                            ELSE
                                0 - nvl(a.ordered_qty_dfla, 0)
                        END
                    ), 0)
            END, 0)                              availablity
    FROM
        onhand a,
        days   b
    WHERE
            1 = 1
        --AND b.item = '780'
        AND b.item = a.item (+)
        AND b.item_description = a.item_description (+)
        AND b.customer_name = a.customer_name (+)
        AND b.customer_num = a.customer_num (+)
        AND b.update_dt = a.ordered_date (+)
        AND b.party_site_name = a.party_site_name (+)
        AND b.party_site_number = a.party_site_number (+)
        AND b.brand_code = a.brand_code (+)
), final_table AS (
    SELECT DISTINCT
        to_char(a.ordered_date, 'MM/DD/YY') ordered_date,
        a.item,
        a.item_description,
        a.customer_name,
        a.customer_num,
        a.party_site_name,
        a.party_site_number,
        a.brand_code,
        a.ordered_qty_dfla,
        a.onhand_qty                        fusion_onhand,
        a.expected_production_qty,
        b.availablity,
        a.remaining_qty,
        CASE
            WHEN a.onhand_qty > 0 THEN
                a.onhand_qty
        /*WHEN A.ONHAND_QTY IS NULL THEN
		
         ( SELECT  SUM(D.remaining_qty)
            
				FROM available D
				WHERE A.ordered_date -1= D.ORDERED_DATE
				 )*/

            ELSE
                CASE
                    WHEN nvl(b.availablity, 0) <= 0 THEN
                            0
                    ELSE
                        nvl(b.availablity, 0)
                END
        END                                 onhand_qty,
        nvl(b.availablity, 0)               availble_qty
    FROM
        available a,
        (
            SELECT
                ordered_date + 1 ordered_date,
                item,
                item_description,
                customer_name,
                customer_num,
                party_site_name,
                party_site_number,
                brand_code,
--	remaining_qty,
--ordered_qty_dfla,
--expected_production_qty,
--onhand_qty,
                ( SUM(availablity)
                  OVER(PARTITION BY party_site_number, item, customer_num
                    ORDER BY
                        ordered_date, customer_num, customer_name
                    ROWS UNBOUNDED PRECEDING
                  ) )              availablity
            FROM
                available d
            WHERE
                1 = 1
        )         b
    WHERE
            1 = 1
	--AND a.item IN ('780' ) -- '4351')	
	--AND  a.party_site_number = '45956'
        AND b.item (+) = a.item
        AND b.item_description (+) = a.item_description
        AND b.customer_name (+) = a.customer_name
        AND b.customer_num (+) = a.customer_num
   AND b.ordered_date (+) = a.ordered_date
        --AND a.ordered_date + 1 = b.ordered_date (+)
        AND a.party_site_name = b.party_site_name (+)
        AND a.party_site_number = b.party_site_number (+)
        AND a.brand_code = b.brand_code (+) 
--and a. item = '4450'
--and a. item = '4605'

    GROUP BY
        a.ordered_date,
        a.item,
        a.item_description,
        a.customer_name,
        a.customer_num,
        a.party_site_name,
        a.party_site_number,
        a.brand_code,
        a.ordered_qty_dfla,
        a.onhand_qty,
        a.expected_production_qty,
        a.remaining_qty,
        b.availablity
    ORDER BY
        6,
        7,
        8,
        2,
        3,
        4,
        5,
        1
)
SELECT
    a.customer_name,
    a.customer_num,
    a.item,
    a.item_description,
    a.party_site_name,
    a.party_site_number,
    a.brand_code,
    a.ordered_date,
    a.ordered_qty_dfla,
    a.onhand_qty,
    a.expected_production_qty,
    CASE
        WHEN ( onhand_qty - ordered_qty_dfla ) > 0 THEN
            ( onhand_qty  - ordered_qty_dfla )
        ELSE
            0
    END new_avail
FROM
    final_table a
ORDER BY
    5,
    6,
    7,
    3,
    4,
    1,
    2,
    8