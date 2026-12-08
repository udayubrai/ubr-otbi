-- ============================================================
-- REPORT  : Adjustments Tax (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_SYSTEM_PARAMETERS_ALL, DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_CHARGE_COMPONENTS, DOO_ORDER_CHARGES, EGP_SYSTEM_ITEMS_VL, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTY_SITES, INV_UNITS_OF_MEASURE_VL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_TERMS_LINES_DISCOUNTS, RA_TERMS_VL
-- PARAMS  : :CUSTOMER_TRX_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 926.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : adjustments, tax
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/**=======================================****=====================================================*
|                          Transactions Print Data                                                  |
|---------------------------------------------------------------------------------------------------|
|                                MODIFICATION LOG                                         		     |
|---------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 |
|--------------------- |------------------ |--------------------------------------------------------|
| 15 Oct 2025    		| Somaiah G         | Update the report as per Bhanu’s suggested points      |
|						|					|	1.SEQUENCE                                           |
| 19 Dec 2025 			| Chinmayee K       | Updated the joins in where clause with                 |
|                      |                   |                                                        |
|  21 May 2026         |  Somaiah G        | Adj amount for Rate Column     						 |
|  06 Jul 2026         |  Somaiah G        | Added doo_headers_all for submitted flag = Y   		 |
**======================================****======================================================**/
WITH docc AS
     (
            SELECT
                   docc.*
                 , dha.source_order_system
                 , nvl(docc.order_charge_component_id,docc.reference_order_charge_comp_id) occ_id
                   /* 	CASE when dha.source_order_system='JDE' THEN  nvl(docc.reference_order_charge_comp_id,docc.order_charge_component_id)
                   	ELSE nvl(docc.order_charge_component_id,docc.reference_order_charge_comp_id)
                   	END occ_id */
            FROM   doo_headers_all             dha
                 , doo_lines_all               dla
                 , doo_fulfill_lines_all       dfl
                 , doo_order_charges           doc
                 , doo_order_charge_components docc
            WHERE  1                   = 1
            AND    dha.header_id       = dla.header_id
            AND    dla.line_id         = dfl.line_id
            AND    dfl.header_id       = dha.header_id
            AND    dfl.fulfill_line_id = doc.parent_entity_id
            AND    doc.order_charge_id = docc.order_charge_id
            AND    dha.submitted_flag  = 'Y'
                   --  AND dla.status_code = 'CLOSED'
            AND    docc.price_element_code != 'QP_NET_PRICE' )
SELECT
       base.*
     , TO_CHAR(ROWNUM)                              AS sequence_number
     , (extended_amount * (discount_percent / 100)) AS early_discount
     ,
       CASE
       WHEN
         discount_days IS NOT NULL
       THEN
         TO_CHAR(trx_date + discount_days, 'MM/DD/YYYY')
       ELSE
         NULL
       END AS termsDiscountDueDate
     ,
       CASE
       WHEN
         sales_order_source = 'JDE'
       THEN
         CASE
         WHEN
           percentage IS NULL
         THEN
           NULL
         ELSE
           '@ '
           ||TO_CHAR(percentage)
         END
       ELSE
         CASE
         WHEN
           base.name = 'Hundred Gross Weight'
         THEN
           CASE
           WHEN
             to_number(unformatted_extended_amount) < 0
           THEN
             '-'
             ||TO_CHAR(ABS(base.adjustment_amount), 'FM999990.0000')
             ||' per CWT'
           ELSE
             base.adjustment_amount
             ||' per CWT'
           END
         WHEN
           base.name IN ( 'List Price'
                        , 'Net List Price' )
         THEN
           CASE
           WHEN
             to_number(base.unformatted_extended_amount) < 0
           THEN
             '@ '
             ||'-'
             ||TO_CHAR(ABS(base.adjustment_amount), 'FM999990.0000')
             ||'%'
           ELSE
             '@ '
             ||to_char(base.adjustment_amount)
             ||'%'
           END
         ELSE
           CASE
           WHEN
             to_number(base.unformatted_extended_amount) < 0
           THEN
             '@ '
             ||'-'
             ||TO_CHAR(ABS(base.adjustment_amount), 'FM999990.0000')
             ||'%'
           ELSE
             '@ '
             ||to_char(base.adjustment_amount)
             ||'%'
           END
         END
       END AS adj_rate
FROM   (
                SELECT
                         c.customer_trx_id      AS customer_trx_id_line
                       , c.customer_trx_line_id AS customer_trx_line_id
                       , to_char(decode(c2.line_number
                                      , NULL, c.line_number
                                      , NULL))                                            AS line_number
                       , c.line_type                                                      AS line_type
                       , ar_bpa_utils_pkg.fn_get_line_description(c.customer_trx_line_id) AS line_description
                       ,
                         -- decode(c.line_type, 'TAX', NULL, nvl(c.quantity_invoiced, c.quantity_credited))             AS quantity,
                         CASE
                         WHEN
                           c.interface_line_attribute5 = c.interface_line_attribute6
                         THEN
                           ( to_number(decode(c.line_type
                                            , 'TAX', NULL
                                            , nvl(c.quantity_invoiced, c.quantity_credited))) )
                         ELSE
                           to_number(decode(c.line_type
                                          , 'TAX', NULL
                                          , nvl(c.quantity_invoiced, c.quantity_credited)))
                         END                 AS quantity
                       , uom.unit_of_measure AS unit_of_measure_name
                       , eitem.item_number   AS item_number
                       ,
                         CASE
                         WHEN
                           c.interface_line_attribute5 = c.interface_line_attribute6
                         THEN
                           c.unit_selling_price + nvl(
                           (
                                  SELECT
                                         SUM(l.unit_selling_price)
                                  FROM   ra_customer_trx_lines_all l
                                  JOIN   docc d2
                                  ON     (
                                           l.interface_line_attribute6    = d2.order_charge_component_id
                                           OR l.interface_line_attribute6 = d2.reference_order_charge_comp_id)
                                  WHERE  l.customer_trx_id               = c.customer_trx_id
                                         AND l.interface_line_attribute5 = c.interface_line_attribute5
                                         AND regexp_substr(d2.explanation, '[^~]+', 1, 2) BETWEEN '40' AND '49' ), 0) + nvl(
                           (
                                  SELECT
                                         SUM(l.unit_selling_price)
                                  FROM   ra_customer_trx_lines_all l
                                  JOIN   docc d2
                                  ON     (
                                           l.interface_line_attribute6 = d2.order_charge_component_id)
                                  WHERE  l.customer_trx_id               = c.customer_trx_id
                                         AND l.interface_line_attribute5 = c.interface_line_attribute5
                                         AND regexp_substr(d2.explanation, '[^~]+', 1, 2) IN(1
                                                                                           , 2
                                                                                           , 3) ), 0)
                         ELSE
                           c.unit_selling_price
                         END AS unit_price
                       , to_char(
                           CASE
                           WHEN
                             c.interface_line_attribute5 = c.interface_line_attribute6
                           THEN
                             c.extended_amount + nvl(
                             (
                                    SELECT
                                           SUM(l.extended_amount)
                                    FROM   ra_customer_trx_lines_all l
                                    JOIN   docc d2
                                    ON     (
                                             l.interface_line_attribute6    = d2.order_charge_component_id
                                             OR l.interface_line_attribute6 = d2.reference_order_charge_comp_id)
                                    WHERE  l.customer_trx_id               = c.customer_trx_id
                                           AND l.interface_line_attribute5 = c.interface_line_attribute5
                                           AND regexp_substr(d2.explanation, '[^~]+', 1, 2) BETWEEN '40' AND '49' ), 0) + nvl(
                             (
                                    SELECT
                                           SUM(l.extended_amount)
                                    FROM   ra_customer_trx_lines_all l
                                    JOIN   docc d2
                                    ON     (
                                             l.interface_line_attribute6 = d2.order_charge_component_id)
                                    WHERE  l.customer_trx_id               = c.customer_trx_id
                                           AND l.interface_line_attribute5 = c.interface_line_attribute5
                                           AND regexp_substr(d2.explanation, '[^~]+', 1, 2) IN(1
                                                                                             , 2
                                                                                             , 3) ), 0)
                           ELSE
                             c.extended_amount
                           END, fnd_currency.get_format_mask(trx.invoice_currency_code, 40)) AS extended_amount
                       ,
                         --  c.unit_selling_price                                                                        AS unit_price,
                         -- to_char(c.extended_amount, fnd_currency.get_format_mask(trx.invoice_currency_code, 40))     AS extended_amount,
                         c.sales_order AS line_sales_order
                       , c.uom_code
                       , trx.trx_number AS line_trx_number
                       , decode(c.line_type
                              , 'TAX', NULL
                              , ar_invoice_sql_func_pub.get_taxyn(c.customer_trx_line_id)) AS tax_exists_for_this_line_flag
                       , c.tax_rate                                                        AS line_tax_rate
                       , NULL                                                              AS line_tax_code
                       , NULL                                                              AS printed_tax_name
                       , (
                                SELECT
                                       party_site.party_site_name
                                FROM   hz_party_sites         party_site
                                     , hz_cust_site_uses_all  acct_uses
                                     , hz_cust_acct_sites_all acct_site
                                WHERE  party_site.party_site_id    = acct_site.party_site_id
                                AND    acct_site.cust_acct_site_id = acct_uses.cust_acct_site_id
                                AND    acct_uses.site_use_id       = c.ship_to_site_use_id ) AS ship_to_site_name
                       , c.interface_line_attribute1
                       , c.interface_line_attribute2
                       , c.interface_line_attribute3
                       , c.interface_line_attribute4
                       , c.interface_line_attribute5
                       , c.interface_line_attribute6
                       , c.interface_line_attribute7
                       , c.interface_line_attribute8
                       , c.interface_line_attribute9
                       , c.interface_line_attribute10
                       , c.interface_line_attribute11
                       , c.interface_line_attribute12
                       , c.interface_line_attribute13
                       , c.interface_line_attribute14
                       , c.interface_line_attribute15
                       , to_char(c.unit_selling_price)      AS unformatted_unit_price
                       , to_char(nvl(c.extended_amount, 0)) AS unformatted_extended_amount
                       , c.attribute1
                       , c.attribute2
                       , c.attribute3
                       , c.attribute4
                       , c.attribute5
                       , c.attribute6
                       , c.attribute7
                       , c.attribute8
                       , c.attribute9
                       , c.attribute10
                       , c.attribute11
                       , c.attribute12
                       , c.attribute13
                       , c.attribute14
                       , c.attribute15
                       , c.set_of_books_id
                       , c.reason_code
                       , c.quantity_ordered
                       , c.quantity_credited
                       , c.unit_standard_price
                       , c.sales_order_line
                       , to_char(c.sales_order_date, 'YYYY-MM-DD') AS sales_order_date
                       , c.accounting_rule_duration
                       , c.attribute_category
                       , to_char(c.rule_start_date, 'YYYY-MM-DD')           AS rule_start_date
                       , to_char(c.billing_period_start_date, 'YYYY-MM-DD') AS billing_period_start_date
                       , to_char(c.billing_period_end_date, 'YYYY-MM-DD')   AS billing_period_end_date
                       , c.interface_line_context
                       , c.sales_order_source
                       , c.revenue_amount
                       , c.default_ussgl_transaction_code
                       , c.default_ussgl_trx_code_context
                       , c.last_period_to_credit
                       , c.item_context
                       , c.tax_exempt_flag
                       , c.tax_exempt_number
                       , c.tax_exempt_reason_code
                       , c.tax_vendor_return_code
                       , c.global_attribute_category
                       , c.gross_unit_selling_price
                       , c.gross_extended_amount
                       , c.extended_acctd_amount
                       , c.mrc_extended_acctd_amount
                       , c.org_id AS line_org_id
                       , c.global_attribute1
                       , c.global_attribute2
                       , c.global_attribute3
                       , c.global_attribute4
                       , c.global_attribute5
                       , c.global_attribute6
                       , c.global_attribute7
                       , c.global_attribute8
                       , c.global_attribute9
                       , c.global_attribute10
                       , c.global_attribute11
                       , c.global_attribute12
                       , c.global_attribute13
                       , c.global_attribute14
                       , c.global_attribute15
                       , c.global_attribute16
                       , c.global_attribute17
                       , c.global_attribute18
                       , c.global_attribute19
                       , c.global_attribute20
                       ,
                         /*(select SUM(case when
                         lines.ATTRIBUTE_CATEGORY = 'ORDER_MANAGEMENT' then lines.ATTRIBUTE2 else null end)
                         from ra_customer_trx_lines_all lines
                         where c.customer_trx_id = lines.customer_trx_id
                         AND trx.customer_trx_id = lines.customer_trx_id) weight_dff_sum,*/
                         /* (
                         CASE
                         WHEN c.attribute_category = 'ORDER_MANAGEMENT' THEN
                         to_number(c.attribute2)
                         ELSE
                         0
                         END
                         )                                                                                           weight_dff,*/
                         /* CASE
                         WHEN c.interface_line_attribute5 = c.interface_line_attribute6 THEN
                         ( SELECT NVL(SUM(
                         CASE
                         WHEN l.attribute_category = 'ORDER_MANAGEMENT' THEN
                         TO_NUMBER(l.attribute2)
                         ELSE 0
                         END
                         ),0)
                         FROM ra_customer_trx_lines_all l,
                         doo_order_charge_components d2
                         WHERE l.customer_trx_id     = c.customer_trx_id
                         		  AND   l.interface_line_attribute6 = d2.order_charge_component_id
                         AND l.inventory_item_id   = c.inventory_item_id   -- ✅ item level match
                         )
                         ELSE	
                         0
                         END AS weight_dff,*/
                         /*   CASE
                         WHEN c.interface_line_attribute5 = c.interface_line_attribute6 THEN
                         nvl((
                         SELECT
                         SUM(
                         CASE
                         WHEN l.attribute_category = 'ORDER_MANAGEMENT' THEN
                         to_number(l.attribute2)
                         ELSE
                         0
                         END
                         )
                         FROM
                         ra_customer_trx_lines_all l
                         WHERE
                         l.customer_trx_id = c.customer_trx_id
                         AND l.inventory_item_id = c.inventory_item_id
                         AND EXISTS(
                         SELECT
                         1
                         FROM
                         doo_order_charge_components d2
                         WHERE
                         l.interface_line_attribute6 = d2.order_charge_component_id
                         OR l.interface_line_attribute6 = d2.reference_order_charge_comp_id
                         )
                         ),(
                         SELECT
                         SUM(
                         CASE
                         WHEN l.attribute_category = 'ORDER_MANAGEMENT' THEN
                         to_number(l.attribute2)
                         ELSE
                         0
                         END
                         )
                         FROM
                         ra_customer_trx_lines_all l
                         WHERE
                         l.customer_trx_id = c.customer_trx_id
                         AND l.inventory_item_id = c.inventory_item_id
                         ))
                         ELSE
                         0
                         END                                                                                         AS weight_dff,*/
                         CASE
                         WHEN
                           c.interface_line_attribute5 = c.interface_line_attribute6
                         THEN
                           CASE
                           WHEN
                             REGEXP_SUBSTR(docc.explanation, '[^~]+', 1, 2) IS NULL
                             OR NOT (
                               REGEXP_LIKE( REGEXP_SUBSTR(docc.explanation, '[^~]+', 1, 2), '^\d+$' )
                               AND TO_NUMBER( REGEXP_SUBSTR(docc.explanation, '[^~]+', 1, 2) ) BETWEEN 1 AND 550 )
                           THEN
                             NVL(TO_NUMBER(c.attribute2), 0)
                           ELSE
                             COALESCE(
                             (
                                    SELECT
                                           SUM(
                                             CASE
                                             WHEN
                                               l.attribute_category = 'ORDER_MANAGEMENT'
                                             THEN
                                               TO_NUMBER(l.attribute2)
                                             ELSE
                                               0
                                             END )
                                    FROM   ra_customer_trx_lines_all l
                                    WHERE  l.customer_trx_id       = c.customer_trx_id
                                           AND l.inventory_item_id = c.inventory_item_id
                                           AND EXISTS
                                           (
                                                  SELECT
                                                         1
                                                  FROM   docc d2
                                                  WHERE  l.interface_line_attribute6    = d2.order_charge_component_id
                                                         OR l.interface_line_attribute6 = d2.reference_order_charge_comp_id ) ), (
                                    SELECT
                                           SUM(
                                             CASE
                                             WHEN
                                               l.attribute_category = 'ORDER_MANAGEMENT'
                                             THEN
                                               TO_NUMBER(l.attribute2)
                                             ELSE
                                               0
                                             END )
                                    FROM   ra_customer_trx_lines_all l
                                    WHERE  l.customer_trx_id       = c.customer_trx_id
                                           AND l.inventory_item_id = c.inventory_item_id ) )
                           END
                         ELSE
                           0
                         END AS weight_dff
                       ,
                         CASE
                         WHEN
                           c.attribute_category = 'JDE'
                         THEN
                           to_number(c.attribute3)
                         ELSE
                           0
                         END AS item_number_dff
                       , payment_terms.discount_percent
                       , payment_terms.discount_days
                       , trx.trx_date
                       , nvl(
                           CASE
                           WHEN
                             REGEXP_LIKE(regexp_substr(docc.explanation, '[^~]+', 1, 2), '^\d+$')
                           THEN
                             to_number(regexp_substr(docc.explanation, '[^~]+', 1, 2))
                           ELSE
                             NULL
                           END, 0) AS sequence_num
                       ,
                         -- 500  to 550
                         CASE
                         WHEN
                           REGEXP_LIKE ( regexp_substr(docc.explanation, '[^~]+', 1, 2), '^\d+$' )
                           AND to_number(regexp_substr(docc.explanation, '[^~]+', 1, 2)) BETWEEN 500 AND 550
                         THEN
                           c.unit_selling_price
                         ELSE
                           NULL
                         END AS fiveh_selling_price
                       ,
                         CASE
                         WHEN
                           REGEXP_LIKE ( regexp_substr(docc.explanation, '[^~]+', 1, 2), '^\d+$' )
                           AND to_number(regexp_substr(docc.explanation, '[^~]+', 1, 2)) BETWEEN 500 AND 550
                         THEN
                           c.extended_amount
                         ELSE
                           NULL
                         END AS fiveh_extended_amt
                       , (
                                SELECT
                                       abs(round((docomp.charge_currency_unit_price / ral.unit_selling_price) * 100, 4))
                                FROM   doo_order_charge_components docomp
                                     , ra_customer_trx_lines_all   rctla
                                     , (
                                              SELECT
                                                     ra.unit_selling_price
                                                   , ra.quantity_invoiced
                                                   , ra.customer_trx_id
                                                   , ra.interface_line_attribute5
                                                   , ra.interface_line_attribute6
                                                   , ra.extended_amount
                                                   , ra.customer_trx_line_id
                                              FROM   ra_customer_trx_lines_all ra
                                              WHERE  ra.interface_line_attribute6 = ra.interface_line_attribute5 ) ral
                                WHERE  rctla.customer_trx_id                     = c.customer_trx_id
                                AND    ral.customer_trx_id                       = rctla.customer_trx_id
                                AND    rctla.interface_line_attribute6           != ral.interface_line_attribute5
                                AND    rctla.interface_line_attribute5           = ral.interface_line_attribute5
                                AND    to_char(docomp.order_charge_component_id) = rctla.interface_line_attribute6
                                AND    rctla.interface_line_attribute5           = c.interface_line_attribute5
                                AND    rctla.interface_line_attribute6           = c.interface_line_attribute6 -- important
                                AND    (
                                         regexp_substr(docomp.explanation, '[^~]+', 1, 2) BETWEEN 500 AND 550 ) ) AS rate
                       , TRIM(to_char(to_number(
                           CASE
                           WHEN
                             qmr.attribute_1 = 'Adjustment Amount'
                             AND REGEXP_LIKE(TRIM(qmr.attribute_value_1), '^\-?\d*\.?\d+$')
                           THEN
                             nvl(TRIM(qmr.attribute_value_1), '0')
                           WHEN
                             qmr.attribute_2 = 'Adjustment Amount'
                             AND REGEXP_LIKE(TRIM(qmr.attribute_value_2), '^\-?\d*\.?\d+$')
                           THEN
                             nvl(TRIM(qmr.attribute_value_2), '0')
                           WHEN
                             qmr.attribute_3 = 'Adjustment Amount'
                             AND REGEXP_LIKE(TRIM(qmr.attribute_value_3), '^\-?\d*\.?\d+$')
                           THEN
                             nvl(TRIM(qmr.attribute_value_3), '0')
                           WHEN
                             qmr.attribute_4 = 'Adjustment Amount'
                             AND REGEXP_LIKE(TRIM(qmr.attribute_value_4), '^\-?\d*\.?\d+$')
                           THEN
                             nvl(TRIM(qmr.attribute_value_4), '0')
                           WHEN
                             qmr.attribute_5 = 'Adjustment Amount'
                             AND REGEXP_LIKE(TRIM(qmr.attribute_value_5), '^\-?\d*\.?\d+$')
                           THEN
                             nvl(TRIM(qmr.attribute_value_5), '0')
                           WHEN
                             qmr.attribute_6 = 'Adjustment Amount'
                             AND REGEXP_LIKE(TRIM(qmr.attribute_value_6), '^\-?\d*\.?\d+$')
                           THEN
                             nvl(TRIM(qmr.attribute_value_6), '0')
                           WHEN
                             qmr.attribute_7 = 'Adjustment Amount'
                             AND REGEXP_LIKE(TRIM(qmr.attribute_value_7), '^\-?\d*\.?\d+$')
                           THEN
                             nvl(TRIM(qmr.attribute_value_7), '0')
                           WHEN
                             qmr.attribute_8 = 'Adjustment Amount'
                             AND REGEXP_LIKE(TRIM(qmr.attribute_value_8), '^\-?\d*\.?\d+$')
                           THEN
                             nvl(TRIM(qmr.attribute_value_8), '0')
                           WHEN
                             qmr.attribute_9 = 'Adjustment Amount'
                             AND REGEXP_LIKE(TRIM(qmr.attribute_value_9), '^\-?\d*\.?\d+$')
                           THEN
                             nvl(TRIM(qmr.attribute_value_9), '0')
                           WHEN
                             qmr.attribute_10 = 'Adjustment Amount'
                             AND REGEXP_LIKE(TRIM(qmr.attribute_value_10), '^\-?\d*\.?\d+$')
                           THEN
                             nvl(TRIM(qmr.attribute_value_10), '0')
                           ELSE
                             '0'
                           END ), '999990D9999')) AS adjustment_amount
                       , qmr.adjustment_basis_id
                       , qpb.name
                       , docc.explanation
                       ,
                         --     REGEXP_SUBSTR(docc.EXPLANATION, '[^~]+', 1, 3) AS PERCENTAGE
                         CASE
                         WHEN
                           REGEXP_SUBSTR(docc.explanation, '[^~]+', 1, 1) = 'FYPROMO'
                         THEN
                           REGEXP_SUBSTR(docc.explanation, '[^~]+', 1, 4)
                         ELSE
                           REGEXP_SUBSTR(docc.explanation, '(.*?~){3}([^~]*)', 1, 1, NULL, 2)
                         END                       AS PERCENTAGE
                FROM     ra_customer_trx_lines_all c
                       , ra_customer_trx_lines_all c2
                       , inv_units_of_measure_vl   uom
                       , ra_customer_trx_all       trx
                       , egp_system_items_vl       eitem
                       , ar_system_parameters_all  sysp
                       , (
                                SELECT
                                       arp.customer_trx_id
                                     , arp.due_date
                                     , rav.name
                                     , rad.discount_days
                                     , rad.discount_percent
                                     , rav.description
                                FROM   ar_payment_schedules_all arp
                                     , ra_terms_vl              rav
                                     , ra_terms_lines_discounts rad
                                WHERE  1           = 1
                                AND    arp.term_id = rav.term_id
                                AND    rav.term_id = rad.term_id (+)
                                -- AND rav.name NOT LIKE '%DNU%'
                         ) payment_terms
                       ,
                         /*     (
                         SELECT
                         nvl(order_charge_component_id, reference_order_charge_comp_id) occ_id,
                         explanation,
                         pricing_source_id
                         FROM
                         doo_order_charge_components
                         )                         docc, */
                         docc
                       , -- UAT1
                         (
                                SELECT
                                       q.*
                                     , to_number(
                                         CASE
                                         WHEN
                                           q.attribute_1 = 'Adjustment Basis'
                                           AND REGEXP_LIKE(q.attribute_value_1, '^\d+$')
                                         THEN
                                           q.attribute_value_1
                                         WHEN
                                           q.attribute_2 = 'Adjustment Basis'
                                           AND REGEXP_LIKE(q.attribute_value_2, '^\d+$')
                                         THEN
                                           q.attribute_value_2
                                         WHEN
                                           q.attribute_3 = 'Adjustment Basis'
                                           AND REGEXP_LIKE(q.attribute_value_3, '^\d+$')
                                         THEN
                                           q.attribute_value_3
                                         WHEN
                                           q.attribute_4 = 'Adjustment Basis'
                                           AND REGEXP_LIKE(q.attribute_value_4, '^\d+$')
                                         THEN
                                           q.attribute_value_4
                                         WHEN
                                           q.attribute_5 = 'Adjustment Basis'
                                           AND REGEXP_LIKE(q.attribute_value_5, '^\d+$')
                                         THEN
                                           q.attribute_value_5
                                         WHEN
                                           q.attribute_6 = 'Adjustment Basis'
                                           AND REGEXP_LIKE(q.attribute_value_6, '^\d+$')
                                         THEN
                                           q.attribute_value_6
                                         WHEN
                                           q.attribute_7 = 'Adjustment Basis'
                                           AND REGEXP_LIKE(q.attribute_value_7, '^\d+$')
                                         THEN
                                           q.attribute_value_7
                                         WHEN
                                           q.attribute_8 = 'Adjustment Basis'
                                           AND REGEXP_LIKE(q.attribute_value_8, '^\d+$')
                                         THEN
                                           q.attribute_value_8
                                         WHEN
                                           q.attribute_9 = 'Adjustment Basis'
                                           AND REGEXP_LIKE(q.attribute_value_9, '^\d+$')
                                         THEN
                                           q.attribute_value_9
                                         WHEN
                                           q.attribute_10 = 'Adjustment Basis'
                                           AND REGEXP_LIKE(q.attribute_value_10, '^\d+$')
                                         THEN
                                           q.attribute_value_10
                                         END )            AS adjustment_basis_id
                                FROM   qp_matrix_rules_vl q ) qmr
                       , qp_pricing_basis_vl qpb
                         --ar_vat_tax_all_vl          v
                WHERE    c.customer_trx_id          = :customer_trx_id
                AND      trx.customer_trx_id        = c.customer_trx_id
                AND      trx.org_id                 = c.org_id
                AND      trx.complete_flag          = 'Y'
                AND      c.link_to_cust_trx_line_id = c2.customer_trx_line_id (+)
                AND      c.org_id                   = c2.org_id (              +)
                AND      c.uom_code                 = uom.uom_code (           +)
                AND      c.inventory_item_id        = eitem.inventory_item_id (+)
                AND      c.org_id                   = sysp.org_id
                AND      (
                           (
                             c.inventory_item_id IS NOT NULL
                             AND sysp.item_validation_org_id = eitem.organization_id )
                           OR c.inventory_item_id IS NULL )
                AND      payment_terms.customer_trx_id (+) = trx.customer_trx_id
                AND      (
                           -- keep NULLs
                           regexp_substr(docc.explanation, '[^~]+', 1, 2) IS NULL
                           -- keep "0" safely (string compare)
                           OR regexp_substr(docc.explanation, '[^~]+', 1, 2) = '0'
                           -- keep non-numerics
                           OR NOT REGEXP_LIKE ( regexp_substr(docc.explanation, '[^~]+', 1, 2), '^\d+$' )
                           -- keep numerics outside 40–49
                           OR (
                             REGEXP_LIKE ( regexp_substr(docc.explanation, '[^~]+', 1, 2), '^\d+$' )
                             AND to_number(regexp_substr(docc.explanation, '[^~]+', 1, 2)) NOT BETWEEN 40 AND 49
                             AND to_number(regexp_substr(docc.explanation, '[^~]+', 1, 2)) NOT IN ( 1
                                                                                                  , 2
                                                                                                  , 3 ) ) )
                AND      c.interface_line_attribute6 = docc.occ_id (               +)
                AND      docc.pricing_source_id      = qmr.dynamic_matrix_rule_id (+)
                AND      qmr.adjustment_basis_id     = qpb.pricing_basis_id (      +)
                         &WHERE_LINE_TYPE
                AND      c.extended_amount !='0.00' -- as functional suggest if the amount is Zero, don't print the line
                         --and      c.vat_tax_id =  v.vat_tax_id(+)
                         --and       c.org_id     = v.org_id(+)
                         --and         c.line_type in ('LINE', 'TAX', 'CB')
                order by decode( c2.line_number
                               , null, decode( c.line_type
                                             , 'LINE', c.line_number*10000+0
                                             , 'TAX' , c.line_number*10000+8000
                                             , 100000000000)
                               , decode( c2.line_type
                                       , 'LINE', c2.line_number*10000+0
                                       , 'TAX' , c2.line_number*10000+8000
                                       , c2.line_number        *10000+9000) + decode( c.line_type
                                                                            , 'LINE'   , 0
                                                                            , 'CB'     , 0
                                                                            , 'TAX'    , 8000
                                                                            , 'FREIGHT', 9000 ) + c.line_number )) base