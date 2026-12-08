-- ============================================================
-- REPORT  : Tax Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_SYSTEM_PARAMETERS_ALL, DOO_FULFILL_LINES_EFF_B, DOO_ORDER_PRICING_DETAILS_V, EGP_SYSTEM_ITEMS_VL, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTY_SITES, INV_UNITS_OF_MEASURE_VL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : :CUSTOMER_TRX_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 709.sql (last saved 2026-11-25)
-- FAMILY  : F162 (master)
-- TAGS    : tax, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===================================================================================================================*
|                   			Transactions Print Report -- Lines			                     	 				|
|------------------------------------------------------------------------------------------------------------------ |
|                           		MODIFICATION LOG                                         		 				|
|------------------------------------------------------------------------------------------------------------------ |
|   Date         		|   Author          |   Description                    						 				|
|---------------------  |------------------ |-----------------------------------------------------------------------|
| 28 Jan 2026    		| Uday Bhasker      | Added Dicount, Ext Price and xx_item for Freight, Tariff and Discount |
| 25 FEB 2026    		| Uday Bhasker      | Added Line level RMA EFF Details										|
| 14 APR 2026    		| Uday Bhasker      | Added Line level Tariff logic. 										|
*===================================================================================================================*
*/
WITH RMA_FULFILL_LINE_DFF AS
     (
            SELECT
                   DFLE.ATTRIBUTE_CHAR1 RMA_Serial_Number
                 , DFLE.ATTRIBUTE_CHAR2 RMA_Lot_Number
                 , DFLE.ATTRIBUTE_DATE1 RMA_Warranty_Expiry_Date
                 , DFLE.FULFILL_LINE_ID
            FROM   DOO_FULFILL_LINES_EFF_B DFLE
            WHERE  1                        =1
            AND    UPPER(DFLE.CONTEXT_CODE) ='RMA LINE INFO')
SELECT
       base.*
     , to_char(ROWNUM) AS sequence_number
FROM   (
                SELECT
                         c.customer_trx_id      customer_trx_id_line
                       , c.customer_trx_line_id customer_trx_line_id
                       , (decode(c2.line_number
                               , NULL, c.line_number
                               , NULL)) line_number
                       , c.line_type    line_type
                       ,
                         CASE
                         WHEN
                           c.ATTRIBUTE1 is NULL
                         THEN
                           c.Description
                         ELSE
                           c.Description
                           ||'-'
                           ||c.ATTRIBUTE1
                         END line_description
                       , decode(c.line_type
                              , 'TAX', NULL
                              , nvl(c.quantity_invoiced, c.quantity_credited)) quantity
                       , uom.unit_of_measure                                   unit_of_measure_name
                       , eitem.item_number                                     item_number
                         /* ,
                         Case
                         when
                         UPPER(ar_bpa_utils_pkg.fn_get_line_description(c.customer_trx_line_id)) like '%FREIGHT%'
                         then
                         'FREIGHT'
                         when
                         eitem.item_number like '%FREIGHT%'
                         then
                         'FREIGHT'
                         						   when
                         eitem.item_number like '%TARIFF%'
                         then
                         'TARIFF'
                         when
                         UPPER(ar_bpa_utils_pkg.fn_get_line_description(c.customer_trx_line_id)) like '%TARIFF%'
                         then
                         'TARIFF'
                         when
                         UPPER(ar_bpa_utils_pkg.fn_get_line_description(c.customer_trx_line_id)) like '%DISCOUNT%'
                         then
                         'DISCOUNT'
                         when
                         UPPER(ar_bpa_utils_pkg.fn_get_line_description(c.customer_trx_line_id)) like '%PRICE%ADJUSTMENT%'
                         then
                         'DISCOUNT'
                         when
                         UPPER(ar_bpa_utils_pkg.fn_get_line_description(c.customer_trx_line_id)) like '%ADJUSTMENT%'
                         then
                         'DISCOUNT'
                         else
                         eitem.item_number
                         END XX_Item_Number -- Added on 28-Jan-2026 */
                       ,
                         Case
                         when
                           eitem.item_number = 'FREIGHT'
                         then
                           'FREIGHT'
                         when
                           eitem.item_number = 'TARIFF'
                         then
                           'TARIFF'
                         when
                           UPPER(c.description) like '%PRICE ADJUSTMENT%'
                         then
                           'DISCOUNT'
                         when
                           UPPER(c.description) like '%ADJUSTMENT%PRICE OVERRIDE%'
                         then
                           'DISCOUNT'
                         else
                           eitem.item_number
                         END XX_Item_Number -- Added on 17-Apr-2026
                         --null unit_of_measure_name,
                       , c.unit_selling_price                                                                    unit_price
                       , to_char(c.extended_amount, fnd_currency.get_format_mask(trx.invoice_currency_code, 40)) extended_amount
                       , c.sales_order                                                                           line_sales_order
                       , c.uom_code
                       ,
                         --null uom_code,
                         trx.trx_number line_trx_number
                       , decode(c.line_type
                              , 'TAX', NULL
                              , ar_invoice_sql_func_pub.get_taxyn(c.customer_trx_line_id)) tax_exists_for_this_line_flag
                       , c.tax_rate                                                        AS line_tax_rate
                       ,
                         --decode(c.line_type, 'TAX', v.tax_code, null) as line_tax_code,
                         NULL line_tax_code
                       , NULL printed_tax_name
                       ,
                         --decode(c.line_type, 'TAX', v.printed_tax_name, null) as line_printed_tax_name,
                         (
                                SELECT
                                       party_site.party_site_name
                                FROM   hz_party_sites         party_site
                                     , hz_cust_site_uses_all  acct_uses
                                     , hz_cust_acct_sites_all acct_site
                                WHERE  party_site.party_site_id    = acct_site.party_site_id
                                AND    acct_site.cust_acct_site_id = acct_uses.cust_acct_site_id
                                AND    acct_uses.site_use_id       = c.ship_to_site_use_id ) ship_to_site_name
                       , --Bug: 18705899	
                         c.interface_line_attribute1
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
                       , to_char(c.unit_selling_price)      unformatted_unit_price
                       , to_char(nvl(c.extended_amount, 0)) unformatted_extended_amount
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
                       , to_char(c.sales_order_date, 'YYYY-MM-DD') sales_order_date
                       , c.accounting_rule_duration
                       , c.attribute_category
                       , to_char(c.rule_start_date, 'YYYY-MM-DD')           rule_start_date
                       , to_char(c.billing_period_start_date, 'YYYY-MM-DD') billing_period_start_date
                       , to_char(c.billing_period_end_date, 'YYYY-MM-DD')   billing_period_end_date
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
                       , c.org_id line_org_id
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
                       , nvl(eitem.description,c.description) item_description
                       , c.TRANSLATED_DESCRIPTION
                       , NVL(
                         (
                                SELECT
                                       DOP.HEADER_CURRENCY_EXT_AMOUNT
                                FROM   doo_order_pricing_details_v DOP
                                WHERE  DOP.fulfill_line_id         = TO_NUMBER(c.INTERFACE_LINE_ATTRIBUTE6)
                                AND    DOP.PRICE_ELEMENT_USAGE_CODE= 'PRICE_ADJUSTMENT'
                                AND    c.INTERFACE_LINE_CONTEXT    = 'DOO'
                                AND    DOP.CHARGE_DEFINITION_CODE  = 'QP_SALE_PRICE'),0) Discount_Amt -- Added on 28-Jan-2026
                       ,
                         CASE
                         WHEN
                           c.interface_line_attribute6 is not null
                           AND c.INTERFACE_LINE_CONTEXT = 'DOO'
                         then
                           NVL(
                           (
                                  SELECT
                                         to_char(DOP.HEADER_CURRENCY_EXT_AMOUNT, fnd_currency.get_format_mask(trx.invoice_currency_code, 40))
                                  FROM   doo_order_pricing_details_v DOP
                                  WHERE  DOP.fulfill_line_id             = TO_NUMBER(c.INTERFACE_LINE_ATTRIBUTE6)
                                         AND DOP.PRICE_ELEMENT_USAGE_CODE= 'NET_PRICE'
                                         AND c.INTERFACE_LINE_CONTEXT    = 'DOO'
                                         AND DOP.CHARGE_DEFINITION_CODE  = 'QP_SALE_PRICE'),0)
                         else
                           to_char(c.extended_amount, fnd_currency.get_format_mask(trx.invoice_currency_code, 40))
                         END Net_Amt                   -- Added on 28-Jan-2026
                       , RFLD.RMA_Serial_Number        -- Added on 25-FEB-2026
                       , RFLD.RMA_Lot_Number           -- Added on 25-FEB-2026
                       , RFLD.RMA_Warranty_Expiry_Date -- Added on 25-FEB-2026
                FROM     ra_customer_trx_lines_all c
                       , ra_customer_trx_lines_all c2
                       , inv_units_of_measure_vl   uom
                       , ra_customer_trx_all       trx
                       , egp_system_items_vl       eitem
                       , ar_system_parameters_all  sysp
                       , RMA_FULFILL_LINE_DFF      RFLD
                         --ar_vat_tax_all_vl       v
                WHERE    c.customer_trx_id           = :customer_trx_id
                AND      trx.customer_trx_id         = c.customer_trx_id
                AND      trx.org_id                  = c.org_id
                AND      trx.complete_flag           = 'Y'
                AND      c.link_to_cust_trx_line_id  = c2.customer_trx_line_id ( +)
                AND      c.org_id                    = c2.org_id (               +)
                AND      c.uom_code                  = uom.uom_code (            +)
                AND      c.inventory_item_id         = eitem.inventory_item_id ( +)
                AND      c.INTERFACE_LINE_ATTRIBUTE5 = RFLD.FULFILL_LINE_ID (    +)
                AND      c.org_id                    = sysp.org_id
                AND      (
                           (
                             c.inventory_item_id IS NOT NULL
                             AND sysp.item_validation_org_id = eitem.organization_id )
                           OR c.inventory_item_id IS NULL )
                         --and c.vat_tax_id =  v.vat_tax_id(+)
                         --and c.org_id     = v.org_id(+)
                         --and c.line_type in ('LINE', 'TAX', 'CB')
                         &WHERE_LINE_TYPE
                ORDER BY decode(c2.line_number
                              , NULL, decode(c.line_type
                                           , 'LINE', c.line_number * 10000 + 0
                                           , 'TAX' , c.line_number * 10000 + 8000
                                           , 100000000000)
                              , decode(c2.line_type
                                     , 'LINE', c2.line_number * 10000 + 0
                                     , 'TAX' , c2.line_number * 10000 + 8000
                                     , c2.line_number         * 10000 + 9000) + decode(c.line_type
                                                                             , 'LINE'   , 0
                                                                             , 'CB'     , 0
                                                                             , 'TAX'    , 8000
                                                                             , 'FREIGHT', 9000) + c.line_number) ) base