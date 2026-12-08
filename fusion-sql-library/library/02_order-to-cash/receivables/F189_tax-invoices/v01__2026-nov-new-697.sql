-- ============================================================
-- REPORT  : Tax Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_LOOKUPS, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, ZX_LINES_V, ZX_RATES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 697.sql (last saved 2026-11-25)
-- FAMILY  : F189 (variant)
-- TAGS    : tax, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         customer_trx_id_Tax
       , SUM(Local_Tax)
       , SUM(State_tax)
FROM     (
                SELECT
                       -- to_char(sum(c.extended_amount),fnd_currency.get_format_mask(trx.invoice_currency_code,40)) extended_amount_Tax
                       v.tax_rate_code code_Tax
                       -- , z.tax_full_name full_name_Tax
                     , c.customer_trx_id customer_trx_id_Tax
                     , c_line.customer_trx_line_id
                     ,
                       Case
                       when
                         z.TAX_FULL_NAME = 'Provincial Sales Tax'
                       then
                         nvl(c.extended_amount,0)
                       end AS PST
                     ,
                       Case
                       when
                         z.TAX_FULL_NAME = 'Canada Goods and Services Tax'
                       then
                         nvl(c.extended_amount,0)
                       end AS GST
                     ,
                       Case
                       when
                         z.TAX_FULL_NAME = 'US State Sales and Use Tax'
                       then
                         nvl(c.extended_amount,0)
                       end AS State_tax
                     ,
                       Case
                       when
                         z.TAX_FULL_NAME in ('Harmonized Sales Tax'
                                           , 'Canada Harmonized Sales Tax')
                       then
                         nvl(c.extended_amount,0)
                       end AS HST
                     ,
                       Case
                       when
                         z.TAX_FULL_NAME in ('US Special Sales and Use Tax'
                                           , 'US County Sales and Use Tax'
                                           , 'US City Sales and Use Tax')
                       then
                         nvl(c.extended_amount,0)
                       end AS Local_Tax
                FROM   ra_customer_trx_lines_all c
                     , zx_rates_vl v
                     , ra_customer_trx_lines_all c_line
                     , ar_lookups lkp
                     , ra_customer_trx_all trx
                     , zx_lines_v z
                where  1=1
                       -- AND      c.customer_trx_id = :customer_trx_id
                and    z.trx_line_id = c_line.customer_trx_line_id
                and    z.tax_line_id = c.tax_line_id
                and    c.vat_tax_id = v.tax_rate_id(+)
                and    c_line.customer_trx_line_id (+) = c.link_to_cust_trx_line_id
                and    c.line_type = 'TAX'
                and    lkp.lookup_type = 'YES/NO'
                and    lkp.lookup_code = nvl(c.amount_includes_tax_flag,'N')
                AND    trx.customer_trx_id = c.customer_trx_id
                AND    trx.complete_flag = 'Y'
                AND    c.extended_amount!=0
                --AND      trx.trx_number='3000126'
         )
group by customer_trx_id_Tax