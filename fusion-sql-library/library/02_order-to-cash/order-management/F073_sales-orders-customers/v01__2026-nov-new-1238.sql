-- ============================================================
-- REPORT  : Sales Orders Customers (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGO_ITEM_EFF_B, FND_FLEX_VALUE_SETS, FND_FLEX_VALUES, FND_FLEX_VALUES_TL, FND_VS_VALUE_SETS, FND_VS_VALUES_VL, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTY_SITES
-- PARAMS  : :P_ACTUAL_SHIP_DATE_TO, :P_ACTUAL_SHIP_DATEFROM, :P_BROKER, :P_CORPORATE_CUSTOMER, :P_CSR, :P_ITEM, :P_REGION, :P_SALES_CHANNEL, :P_WAREHOUSE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1238.sql (last saved 2026-11-25)
-- FAMILY  : F073 (variant)
-- TAGS    : sales-orders, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===================================================================================================*
|                   	            Order and Product Fill Report                	                 |
|--------------------------------------------------------------------------------------------------- |
|                           		MODIFICATION LOG                                         		 |
|--------------------------------------------------------------------------------------------------- |
|   Date         		|   Author          |   Description                    						 |
|--------------------- |------------------ |-------------------------------------------------------- |
|  04 FEB 2026    		| Chinmayee K      | Creation of the report as per the spec document	     |
|  10 FEB 2026    		| Chinmayee K      | Added Calculation  columns                              |
|  21 OCT 2026    		| -                | Actual Ship Date filter fix (see CHANGE 1 to 4)         |
*===================================================================================================*
*/
WITH base AS (
    SELECT
        sales.description             sales_channel,
        inv.organization_code
        || '-'
        || hro.name                   warehouse,
        dep.description               department,
        bill.bill_to_site_number,
        ship.ship_to_site_number,
        ship.ship_to_site_name,
        SUM( CASE
                WHEN order_stats.has_shipped_line = 'Y'
                     AND dha.status_code != 'CANCELLED' THEN nvl(dfla.ordered_qty, 0) else 0 END + ( CASE
                        WHEN dfla.comments = 'Fill and Kill' THEN
                            dfla.canceled_qty
                        ELSE
                            0
                    END  )) ordered_qty,
        -- CHANGE 3: shipped_qty now respects the Actual Ship Date window.
        --           ordered_qty stays complete (not filtered by date).
        SUM( CASE
               WHEN ( :p_actual_ship_datefrom IS NULL AND :p_actual_ship_date_to IS NULL )
                    OR trunc(dfla.actual_ship_date)
                       BETWEEN nvl(:p_actual_ship_datefrom, trunc(dfla.actual_ship_date))
                           AND nvl(:p_actual_ship_date_to,  trunc(dfla.actual_ship_date))
               THEN nvl(dfla.shipped_qty, 0)
               ELSE 0
             END )                    shipped_qty,
    -- Total Orders: Count distinct orders that are Open or Closed (excluding fully cancelled)
        COUNT(DISTINCT
            CASE
                WHEN dha.status_code != 'CANCELLED'
                     AND order_stats.has_shipped_line = 'Y'-- only shipped lines should be counted
					 
					 AND NOT(
					 -- dha.status_code = 'OPEN'
                             -- AND 
							 order_stats.all_lines_cancelled = 'Y') THEN 
                    dha.header_id
            END
        )                             AS total_orders,
    -- Completed Orders: Count distinct orders with at least one shipped line
        COUNT(DISTINCT
            CASE
                WHEN order_stats.has_shipped_line = 'Y'
                     AND dha.status_code != 'CANCELLED'   THEN
                    dha.header_id
            END
        )                             AS completed_orders
    -- , dfla.actual_ship_date
	FROM
        doo_headers_all       dha,
        doo_headers_eff_b     dhe,
        doo_lines_all         dla,
        doo_fulfill_lines_all dfla,
        (
            SELECT
                doa.header_id,
                hps.party_site_number ship_to_site_number,
                hps.party_site_name   ship_to_site_name,
                hcsua.attribute16,
                hcsua.attribute3,
                hcsua.attribute_number2
            FROM
                doo_order_addresses    doa,
                hz_party_sites         hps,
                hz_cust_acct_sites_all hcas,
                hz_cust_site_uses_all  hcsua
            WHERE
                    1 = 1
                AND doa.address_use_type = 'SHIP_TO'
                AND doa.party_site_id = hps.party_site_id
                AND hps.party_site_id = hcas.party_site_id
                AND hcas.cust_acct_site_id = hcsua.cust_acct_site_id
                AND hcsua.site_use_code = 'SHIP_TO'
        )                     ship,
        (
            SELECT
                doa.header_id,
                hps.party_site_number bill_to_site_number,
                doa.party_site_id
            FROM
                doo_order_addresses    doa,
                hz_cust_accounts       hca,
                hz_cust_acct_sites_all hcas,
                hz_party_sites         hps,
                hz_cust_site_uses_all  hcsua
            WHERE
                    1 = 1
                AND doa.address_use_type = 'BILL_TO'
                AND doa.cust_acct_id = hca.cust_account_id
                AND hca.cust_account_id = hcas.cust_account_id
                AND hcas.party_site_id = hps.party_site_id
                AND hcas.cust_acct_site_id = hcsua.cust_acct_site_id
                AND hcsua.site_use_code = 'BILL_TO'
        )                     bill,
        (
            SELECT
                ffv.flex_value,
                (ffv.flex_value
                || ' - '
                || ffvt.description) description
            FROM
                fnd_flex_value_sets ffvs,
                fnd_flex_values     ffv,
                fnd_flex_values_tl  ffvt
            WHERE
                    ffv.flex_value_id = ffvt.flex_value_id
                AND ffv.flex_value_set_id = ffvs.flex_value_set_id
                AND ffvt.language = 'US'
                AND ffvs.flex_value_set_name = 'SALES_CHANNEL'
                AND ffv.enabled_flag = 'Y'
        )                     sales,
        (
            SELECT
                vb.value,
                vb.value
                || '   '
                || vb.description description
            FROM
                fnd_vs_values_vl vb
            WHERE
                    1 = 1
                AND vb.attribute_category = 'GL_COA_DEPT'
                AND vb.enabled_flag = 'Y'
        )                     dep,
        inv_org_parameters    inv,
        egp_system_items_b    esib,
        hr_organization_units hro,
    -- Subquery to determine order-level statistics
        (
            SELECT
                dla2.header_id,
                CASE
                    WHEN MAX(
                        CASE
                            WHEN dfla2.shipped_qty > 0 THEN
                                1
                            ELSE
                                0
                        END
                    ) = 1 THEN
                        'Y'
                    ELSE
                        'N'
                END AS has_shipped_line,
                CASE
                    WHEN COUNT(
                        CASE
                            WHEN dla2.status_code != 'CANCELLED' THEN
                                1
                        END
                    ) = 0 THEN
                        'Y'
                    ELSE
                        'N'
                END AS all_lines_cancelled
            FROM
                doo_lines_all         dla2,
                doo_fulfill_lines_all dfla2
            WHERE
                dla2.line_id = dfla2.line_id (+)
                -- CHANGE 1: removed the leftover date block from order_stats.
                --           Order-level flags are now computed over ALL lines of the order.
                --           The date filter is applied only in the main WHERE (CHANGE 2).
            GROUP BY
                dla2.header_id
        )                     order_stats,
        (
            SELECT
                ( vb.value
                  || '-'
                  || vb.description ) broker,
                vb.value
            FROM
                fnd_vs_value_sets vs,
                fnd_vs_values_vl  vb
            WHERE
                    1 = 1
                AND vs.value_set_code = 'BROKER_CODE'
                AND vs.value_set_id = vb.value_set_id
                AND vb.enabled_flag = 'Y'
        )                     brk,
		(
        SELECT
            (vb.value||'-'||
            vb.description)csr,
			vb.value
        FROM
            fnd_vs_value_sets vs,
            fnd_vs_values_vl  vb
        WHERE
                1 = 1
            AND vs.value_set_code = 'CSR_CODE'
            AND vs.value_set_id = vb.value_set_id
            AND vb.enabled_flag = 'Y'
    )                      cs,
        (
            SELECT
                ( vb.value
                  || '-'
                  || vb.description ) corporate_customer,
                vb.value
            FROM
                fnd_vs_value_sets vs,
                fnd_vs_values_vl  vb
            WHERE
                    1 = 1
                AND vs.value_set_code = 'CORPORATE_CUSTOMER'
                AND vs.value_set_id = vb.value_set_id
                AND vb.enabled_flag = 'Y'
        )                     cor,
        (
            SELECT
                ( vb.value
                  || '-'
                  || vb.description ) region,
                vb.value
            FROM
                fnd_vs_value_sets vs,
                fnd_vs_values_vl  vb
            WHERE
                    1 = 1
                AND vs.value_set_code = 'REGION'
                AND vs.value_set_id = vb.value_set_id
                AND vb.enabled_flag = 'Y'
        )                     reg,
        (
            SELECT
                eff.inventory_item_id,
                eff.organization_id,
                eff.attribute_char5
            FROM
                ego_item_eff_b eff
            WHERE
                    1 = 1
                AND eff.context_code = 'Sales Attributes'
        )                     label
    WHERE
            1 = 1
			-- AND dha.order_number='8006778'
        AND dha.header_id = dhe.header_id
        AND dhe.context_code = 'Generic_Header'  ----context code mentioned in  spec document
        AND dha.status_code NOT IN ( 'CANCELED', 'DOO_DRAFT' )
        AND dha.on_hold = 'N'
        AND dha.header_id = dla.header_id
        AND dla.line_id = dfla.line_id
        AND dha.header_id = ship.header_id (+)
        AND dha.header_id = bill.header_id (+)
        AND dha.header_id = order_stats.header_id
		AND DHA.SUBMITTED_FLAG='Y'------ ADDED on 13-10-2026
		AND DHA.SOURCE_DOCUMENT_TYPE_CODE is null------ ADDED on 22-10-2026
		AND DHA.ORDER_TYPE_CODE IN ('STANDARD','PASSIVE')------ ADDED on 22-10-2026
		
		-- AND dfla.shipped_qty > 0 ------ ADDED on 15-10-2026
        AND ship.attribute16 = sales.flex_value (+)
        AND dhe.attribute_char1 = dep.value (+)
        AND dhe.attribute_char2 = brk.value (+)
		AND dhe.attribute_char3 = cs.value(+)
        AND ship.attribute_number2 = cor.value (+)
        AND ship.attribute3 = reg.value (+)
        AND dfla.fulfill_org_id = inv.organization_id
        AND dla.inventory_item_id = esib.inventory_item_id
        AND dla.inventory_organization_id = esib.organization_id
        AND inv.organization_id = hro.organization_id
        AND esib.inventory_item_id = label.inventory_item_id (+)
        AND esib.organization_id = label.organization_id (+)
      -- AND dha.order_number IN ( '60035184' )
     -- AND  ship.ship_to_site_number  ='2188'
        AND ( sales.description IN ( :p_sales_channel )
              OR least(:p_sales_channel) IS NULL )
		AND ( cs.csr IN ( :p_csr )
              OR least(:p_csr) IS NULL )	  
        AND ( inv.organization_code
              || '-'
              || hro.name IN ( :p_warehouse )
              OR least(:p_warehouse) IS NULL )
        AND ( brk.broker IN ( :p_broker )
              OR least(:p_broker) IS NULL )
        AND ( cor.corporate_customer IN ( :p_corporate_customer )
              OR least(:p_corporate_customer) IS NULL )
        AND ( reg.region IN ( :p_region )
              OR least(:p_region) IS NULL )
        AND ( esib.item_number IN ( :p_item )
              OR least(:p_item) IS NULL )
        -- AND ( label.attribute_char5 IN ( :p_private_label )
              -- OR least(:p_private_label) IS NULL )
        -- CHANGE 2: Actual Ship Date now decides which ORDERS qualify (EXISTS),
        --           instead of removing individual lines. Unshipped lines (NULL ship date)
        --           of a qualifying order are kept, so ordered_qty stays complete (e.g. 30).
        AND (
              ( :p_actual_ship_datefrom IS NULL AND :p_actual_ship_date_to IS NULL )
              OR EXISTS (
                    SELECT 1
                    FROM   doo_lines_all         l3,
                           doo_fulfill_lines_all f3
                    WHERE  l3.header_id = dha.header_id
                      AND  l3.line_id   = f3.line_id
                      AND  f3.shipped_qty > 0
                      AND  trunc(f3.actual_ship_date)
                           BETWEEN nvl(:p_actual_ship_datefrom, trunc(f3.actual_ship_date))
                               AND nvl(:p_actual_ship_date_to,  trunc(f3.actual_ship_date))
                  )
            )
    GROUP BY
        sales.description,
        inv.organization_code
        || '-'
        || hro.name,
        dep.description,
        bill.bill_to_site_number,
        ship.ship_to_site_number,
        ship.ship_to_site_name
		-- ,		dfla.actual_ship_date
)
SELECT
    b.sales_channel,
    b.warehouse,
    b.department,
    b.bill_to_site_number,
    b.ship_to_site_number,
    b.ship_to_site_name,
    b.ordered_qty,
    b.shipped_qty,
    b.total_orders,
	-- b.actual_ship_date,
    (CASE WHEN b.ordered_qty != b.shipped_qty then 0 else b.completed_orders end) completed_orders,
    (
        CASE
            WHEN b.ordered_qty = 0 THEN
                0
            ELSE
                round((b.shipped_qty / b.ordered_qty), 2)
        END
    ) unit_pct_fill,
    (
        CASE
            WHEN b.total_orders = 0 or b.ordered_qty != b.shipped_qty THEN
                0
            ELSE
                round((b.completed_orders / b.total_orders), 2)
        END
    ) AS pct_order_fill
FROM
    base b
	WHERE b.shipped_qty>0
	-- CHANGE 4: removed debug filter 
	-- AND b.ship_to_site_number='9357'
ORDER BY
    b.sales_channel,
    b.warehouse