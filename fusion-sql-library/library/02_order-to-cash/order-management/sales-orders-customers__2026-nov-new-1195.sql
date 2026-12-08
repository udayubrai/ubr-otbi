-- ============================================================
-- REPORT  : Sales Orders Customers (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, DOO_ORDER_CHARGE_COMPONENTS, DOO_ORDER_CHARGES, EGO_ITEM_EFF_B, EGP_ITEM_RELATIONSHIPS_B, EGP_SYSTEM_ITEMS_VL, FND_FLEX_VALUE_SETS, FND_FLEX_VALUES, FND_FLEX_VALUES_TL, GL_PERIODS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTIES, HZ_PARTY_SITES, INV_ORG_PARAMETERS
-- PARAMS  : :P_BRAND, :P_BROKER, :P_CORPORATE_CUSTOMER, :P_CSR, :P_DBG, :P_DEPARTMENT, :P_FISCAL_MONTH, :P_FISCAL_WEEK, :P_FROM_DATE, :P_ORGANIZATION_ID, :P_SALES_CHANNEL, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1195.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/**=======================================****=====================================================*
 |                        Shipped and Cancelled Orders Report                                  |
 |---------------------------------------------------------------------------------------------------|
 |                                MODIFICATION LOG                                         		 |
 |---------------------------------------------------------------------------------------------------|
 |   Date         		|   Author          |   Description                    						 |
 |--------------------- |------------------ |--------------------------------------------------------|
 | 12 Feb 2026    		| Sravanthi      | Creation of the report as per the specification document	 |   
 **======================================****======================================================**/WITH order_header_dff AS (
    SELECT
        attribute_char1 department,
        attribute_char3 csr,
        attribute_char2 broker,
        header_id
    FROM
        doo_headers_eff_b dheb
    WHERE
        context_code = 'Generic_Header'
), item_eff_brand AS (
    SELECT
        attribute_char4 brand,
        inventory_item_id,
        (
            SELECT
                ffvt.description value_description
            FROM
                fnd_flex_value_sets ffvs,
                fnd_flex_values     ffv,
                fnd_flex_values_tl  ffvt
            WHERE
                    ffvs.flex_value_set_id = ffv.flex_value_set_id
                AND ffv.flex_value_id = ffvt.flex_value_id
                AND ffvt.language = userenv('LANG')
                AND flex_value_set_name = 'KCO DPG'
                AND ffv.flex_value = attribute_char1
                AND ROWNUM = 1
        )               dpg,
        attribute_char3 sales_channel
    FROM
        ego_item_eff_b     eieb,
        inv_org_parameters iop
    WHERE
            context_code = 'Sales Attributes'
        AND eieb.organization_id = iop.organization_id
        AND iop.organization_code = 'IMO'
), item_cross AS (
    SELECT
        inventory_item_id,
        cross_reference
    FROM
        egp_item_relationships_b eieb
    WHERE
            1 = 1
        AND eieb.item_relationship_type = 'ITEM_XREF'
        AND eieb.sub_type = 'UPC'
      --  AND eieb.attribute_category = 'XREF_DFFs'
)
SELECT
    b.*
FROM
    (
        SELECT
            a.*,
            trunc(((gross_sale_shipped / ordered_quantity) * 100), 2) fill_rate
        FROM
            (
                SELECT
                    dha.order_number,
                    dha.customer_po_number,
                    esiv.item_number,
                    hp.party_name                                customer_name,
                    (
                        SELECT
                            dpg
                        FROM
                            item_eff_brand
                        WHERE
                                inventory_item_id = dfla.inventory_item_id
                            AND ROWNUM = 1
                    )                                            dpg,
                    (
                        SELECT
                            sales_channel
                        FROM
                            item_eff_brand
                        WHERE
                                inventory_item_id = dfla.inventory_item_id
                            AND ROWNUM = 1
                    )                                            sales_channel,
                    esiv.description,
                    dfla.shipped_qty,
                    to_char(dfla.actual_ship_date, 'MM/DD/YYYY') last_ship_date,
                    to_char(nvl(dfla.request_cancel_date, dha.request_cancel_date),
                            'MM/DD/YYYY')                        canceled_date,
                    CASE
                        WHEN dfla.comments = 'Fill and Kill' THEN
                            NULL
                        ELSE
                            dfla.canceled_qty
                    END                                          canceled_qty,
                    CASE
                        WHEN dfla.comments = 'Fill and Kill' THEN
                            dfla.canceled_qty
                        ELSE
                            NULL
                    END                                          shorted_qty,
                    (
                        SELECT
                            brand
                        FROM
                            item_eff_brand
                        WHERE
                                inventory_item_id = dfla.inventory_item_id
                            AND ROWNUM = 1
                    )                                            brand,
                    (
                        SELECT
                            department
                        FROM
                            order_header_dff
                        WHERE
                                header_id = dha.header_id
                            AND ROWNUM = 1
                    )                                            department,
                    (
                        SELECT
                            csr
                        FROM
                            order_header_dff
                        WHERE
                                header_id = dha.header_id
                            AND ROWNUM = 1
                    )                                            csr,
                    (
                        SELECT
                            broker
                        FROM
                            order_header_dff
                        WHERE
                                header_id = dha.header_id
                            AND ROWNUM = 1
                    )                                            broker,
                    (
                        SELECT
                            cross_reference
                        FROM
                            item_cross
                        WHERE
                                inventory_item_id = dfla.inventory_item_id
                            AND ROWNUM = 1
                    )                                            upc,
                    iop.organization_code                        warehouse,
/* Added subquery to get overall shipped_qty, canceled_qty since we have individual column as well) */
/*(select sum(dfla1.shipped_qty) from doo_fulfill_lines_all dfla1
where 1=1
and dfla1.header_id = dha.header_id
)*/
                    CASE
                        WHEN dfla.shipped_qty IS NOT NULL and dfla.SOURCE_ORDER_SYSTEM<>'JDE' THEN 
--dfla.extended_amount
                            trunc((dfla.unit_list_price * dfla.ordered_qty), 2) + nvl((
                                SELECT
                                    SUM(docc.header_currency_ext_amount)
                                FROM
                                    doo_order_charge_components docc,
                                    doo_order_charges           doc
                                WHERE
                                        docc.order_charge_id = doc.order_charge_id
                                    AND doc.parent_entity_id = dfla.fulfill_line_id
                                    AND regexp_substr(explanation, '[^~]+', 1, 2) BETWEEN 1 AND 49
                            ),0)
						When dfla.shipped_qty IS NOT NULL and dfla.SOURCE_ORDER_SYSTEM='JDE' THEN 	
						 nvl((
                                SELECT
                                    SUM(docc.header_currency_ext_amount)
                                FROM
                                    doo_order_charge_components docc,
                                    doo_order_charges           doc
                                WHERE
                                        docc.order_charge_id = doc.order_charge_id
                                    AND doc.parent_entity_id = dfla.fulfill_line_id
                                    --AND explanation<>'NET_PRICE'
									AND regexp_substr(explanation, '[^~]+', 1, 2) BETWEEN 1 AND 49
                            ),0) 
                    END                                          gross_sale_shipped,
                    CASE
                        WHEN dfla.comments = 'Fill and Kill' THEN
                            NULL
                        WHEN dfla.canceled_qty IS NOT NULL
                             AND nvl(dfla.comments, 'X') <> 'Fill and Kill' and dfla.SOURCE_ORDER_SYSTEM<>'JDE' THEN
                            trunc((dfla.unit_list_price + nvl((
                                SELECT
                                    SUM(header_currency_unit_price)
                                FROM
                                    doo_order_charge_components docc,
                                    doo_order_charges           doc
                                WHERE
                                        docc.order_charge_id = doc.order_charge_id
                                    AND doc.parent_entity_id = dfla.fulfill_line_id
                                    AND regexp_substr(explanation, '[^~]+', 1, 2) BETWEEN 1 AND 49
                            ),
                                                              0)) * dfla.canceled_qty,
                                  2)
						 WHEN dfla.canceled_qty IS NOT NULL
                             AND nvl(dfla.comments, 'X') <> 'Fill and Kill' and dfla.SOURCE_ORDER_SYSTEM='JDE' THEN
                             nvl((
                                SELECT
                                    SUM(docc.header_currency_ext_amount)
                                FROM
                                    doo_order_charge_components docc,
                                    doo_order_charges           doc
                                WHERE
                                        docc.order_charge_id = doc.order_charge_id
                                    AND doc.parent_entity_id = dfla.fulfill_line_id
								--	AND explanation<>'NET_PRICE'
                                   AND regexp_substr(explanation, '[^~]+', 1, 2) BETWEEN 1 AND 49
                            ),0) 	  
                        ELSE
                            NULL
                    END                                          gross_sale_canceled,
                    CASE
                        WHEN dfla.comments = 'Fill and Kill' and dfla.SOURCE_ORDER_SYSTEM<>'JDE' THEN
                            trunc((dfla.unit_list_price + nvl((
                                SELECT
                                    SUM(header_currency_unit_price)
                                FROM
                                    doo_order_charge_components docc,
                                    doo_order_charges           doc
                                WHERE
                                        docc.order_charge_id = doc.order_charge_id
                                    AND doc.parent_entity_id = dfla.fulfill_line_id
                                    AND regexp_substr(explanation, '[^~]+', 1, 2) BETWEEN 1 AND 49
                            ),
                                                              0)) * dfla.canceled_qty,
                                  2)
						 WHEN dfla.comments = 'Fill and Kill' and dfla.SOURCE_ORDER_SYSTEM='JDE' THEN
                            nvl((
                                SELECT
                                    SUM(docc.header_currency_ext_amount)
                                FROM
                                    doo_order_charge_components docc,
                                    doo_order_charges           doc
                                WHERE
                                        docc.order_charge_id = doc.order_charge_id
                                    AND doc.parent_entity_id = dfla.fulfill_line_id
								--	AND explanation<>'NET_PRICE'
                                   AND regexp_substr(explanation, '[^~]+', 1, 2) BETWEEN 1 AND 49
                            ),0) 		  
                        ELSE
                            NULL
                    END                                          gross_shorted,
                    CASE
                        WHEN nvl(dfla.request_cancel_date, dha.request_cancel_date) IS NOT NULL THEN
                            ( floor((trunc(nvl(dfla.request_cancel_date, dha.request_cancel_date)) -
                                     CASE
                                         WHEN EXTRACT(MONTH FROM nvl(dfla.request_cancel_date, dha.request_cancel_date)) >= 4 THEN
                                             TO_DATE(EXTRACT(YEAR FROM nvl(dfla.request_cancel_date, dha.request_cancel_date))
                                                     || '-04-01',
                                                     'YYYY-MM-DD')
                                         ELSE
                                             TO_DATE((EXTRACT(YEAR FROM nvl(dfla.request_cancel_date, dha.request_cancel_date)) - 1)
                                                     || '-04-01',
                                                     'YYYY-MM-DD')
                                     END
                            ) / 7) + 1 )
                        ELSE
                            ( floor((trunc(dfla.actual_ship_date) -
                                     CASE
                                         WHEN EXTRACT(MONTH FROM dfla.actual_ship_date) >= 4 THEN
                                             TO_DATE(EXTRACT(YEAR FROM dfla.actual_ship_date)
                                                     || '-04-01',
                                                     'YYYY-MM-DD')
                                         ELSE
                                             TO_DATE((EXTRACT(YEAR FROM dfla.actual_ship_date) - 1)
                                                     || '-04-01',
                                                     'YYYY-MM-DD')
                                     END
                            ) / 7) + 1 )
                    END                                          fiscal_week,
                    mod(EXTRACT(MONTH FROM ordered_date) - 4 + 12,
                        12) + 1                                  AS fiscal_month,
   /* CASE 
        WHEN EXTRACT(MONTH FROM SYSDATE) >= 4 
            THEN EXTRACT(YEAR FROM SYSDATE)
        ELSE 
            EXTRACT(YEAR FROM SYSDATE) - 1
    END AS fiscal_year,*/

                   /* CASE
                        WHEN TO_NUMBER(to_char(ordered_date, 'MM')) >= 4 THEN
                            TO_NUMBER(to_char(ordered_date, 'YYYY')) + 1
                        ELSE
                            TO_NUMBER(to_char(ordered_date, 'YYYY'))
                    END    */ 
(select distinct FISCAL_YEAR from gl_periods 
where 1=1 
and PERIOD_YEAR=TO_CHAR(ordered_date,'YYYY') 
and rownum=1)					fiscal_year,
                    hcsu.attribute_number2                       corporate_customer,
                    (
                        SELECT
                            SUM(ordered_qty)
                        FROM
                            doo_fulfill_lines_all
                        WHERE
                            header_id = dha.header_id
                    )                                            ordered_quantity,
                    dfla.line_id,dla.line_number
                FROM
                    doo_headers_all        dha,
                    doo_lines_all          dla,
                    doo_fulfill_lines_all  dfla,
                    egp_system_items_vl    esiv,
                    hz_cust_accounts       hca,
                    hz_parties             hp,
                    hz_party_sites         hps,
                    inv_org_parameters     iop,
                    hz_cust_acct_sites_all hcas,
                    hz_cust_site_uses_all  hcsu,
                    doo_order_addresses    doa
                WHERE
                        1 = 1
          --       AND dha.order_number IN ( '8000303' )
                    AND dha.header_id = dla.header_id
                    AND dla.line_id = dfla.line_id
                    AND dha.header_id = dfla.header_id
                    AND dfla.inventory_item_id = esiv.inventory_item_id
                    AND dfla.fulfill_org_id = esiv.organization_id
                    AND dfla.fulfill_org_id = iop.organization_id
                    AND dha.sold_to_party_id = hp.party_id
                    AND hp.party_id = hca.party_id
                    AND dha.header_id = doa.header_id (+)
                    AND ( doa.address_use_type = 'SHIP_TO'
                          OR doa.address_use_type IS NULL )
                    AND doa.party_site_id = hps.party_site_id (+)
                    AND hcas.party_site_id (+) = hps.party_site_id
                    AND hcas.cust_account_id = hca.cust_account_id
                    AND hcas.cust_acct_site_id = hcsu.cust_acct_site_id (+)
                    AND dha.submitted_flag = 'Y'
					AND dha.order_number='8006778'
                    AND dha.ordered_date BETWEEN :p_from_date AND :p_to_date
                    AND iop.organization_code = nvl(:p_organization_id, iop.organization_code)
                    AND ( dfla.status_code IN ( 'CLOSED', 'CANCELED', 'SHIPPED' )
                          OR dfla.actual_ship_date IS NOT NULL )
                    AND dha.order_type_code <> 'RETURN'
--and dfla.SHIPPED_QTY is not null
                ORDER BY
                    dha.order_number,
                    dfla.line_id ASC
            ) a
        WHERE
                1 = 1
            AND ( nvl(dpg, 'X') IN ( :p_dbg )
                  OR least(:p_dbg) IS NULL )
            AND ( nvl(brand, 'X') IN ( :p_brand )
                  OR least(:p_brand) IS NULL )
            AND ( nvl(department, 'X') IN ( :p_department )
                  OR least(:p_department) IS NULL )
            AND ( nvl(csr, 'X') IN ( :p_csr )
                  OR least(:p_csr) IS NULL )
            AND ( nvl(broker, 'X') IN ( :p_broker )
                  OR least(:p_broker) IS NULL )
            AND ( nvl(sales_channel, 'X') IN ( :p_sales_channel )
                  OR least(:p_sales_channel) IS NULL )
            AND ( nvl(fiscal_week, - 1) IN ( :p_fiscal_week )
                  OR least(:p_fiscal_week) IS NULL )
            AND ( nvl(fiscal_year, - 1) IN ( :p_fiscal_month )
                  OR least(:p_fiscal_month) IS NULL )
            AND ( nvl(corporate_customer, - 1) IN ( :p_corporate_customer )
                  OR least(:p_corporate_customer) IS NULL )
    ) b
WHERE
    1 = 1
 /*  AND (:p_operator = '=' AND fill_rate = :p_fill_rate)
   OR (:p_operator = '<'  AND fill_rate <  :p_fill_rate)
   OR (:p_operator = '<=' AND fill_rate <= :p_fill_rate) */
--AND fill_rate = 
--(:p_fill_rate = 100 OR :p_fill_rate < 100 OR :p_fill_rate <= 100)