-- ============================================================
-- REPORT  : Tax Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_LOOKUPS, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, ZX_LINES_V, ZX_RATES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 706.sql (last saved 2026-11-25)
-- FAMILY  : F189 (master)
-- TAGS    : tax, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         to_char(sum(c.extended_amount),fnd_currency.get_format_mask(trx.invoice_currency_code,40)) extended_amount_Tax
       , c.tax_rate rate_Tax
       , v.tax_rate_code code_Tax
       , z.tax_full_name full_name_Tax
       , lkp.meaning inclusive_flag_Tax
       , c.sales_tax_id location_rate_id_Tax
       , c.tax_precedence tax_precedence
       , to_char(sum(c_line.extended_amount),fnd_currency.get_format_mask(trx.invoice_currency_code,40)) euro_taxable_amount_Tax
       , z.tax_registration_number regn_no_Tax
       , Decode(z.TAX_JURISDICTION_NAME
              , 'SPECIAL TAX JURISDICTION','JURISDICTION'
              , 'NEW YORK CITY','NEW YORK'
              , z.TAX_JURISDICTION_NAME)
         ||' '
         ||z.TAX
         ||' TAX' Breakup_Tax
       , c.customer_trx_id customer_trx_id_Tax
         -- , c.extended_amount
FROM     ra_customer_trx_lines_all c
       , zx_rates_vl v
       , ra_customer_trx_lines_all c_line
       , ar_lookups lkp
       , ra_customer_trx_all trx
       , zx_lines_v z
where    1=1
         -- AND      c.customer_trx_id = :customer_trx_id
and      z.trx_line_id = c_line.customer_trx_line_id
and      z.tax_line_id = c.tax_line_id
and      c.vat_tax_id = v.tax_rate_id(+)
and      c_line.customer_trx_line_id (+) = c.link_to_cust_trx_line_id
and      c.line_type = 'TAX'
and      lkp.lookup_type = 'YES/NO'
and      lkp.lookup_code = nvl(c.amount_includes_tax_flag,'N')
AND      trx.customer_trx_id = c.customer_trx_id
AND      trx.complete_flag = 'Y'
AND      c.extended_amount!=0
         -- AND      trx.trx_number='53000'
group by c.tax_rate
       , c.tax_exemption_id
       , c.sales_tax_id
       , lkp.meaning
       , c.tax_precedence
       , v.tax_rate_code
       , z.tax_full_name
       , trx.invoice_currency_code
       , z.tax_registration_number
       , Decode(z.TAX_JURISDICTION_NAME
              , 'SPECIAL TAX JURISDICTION','JURISDICTION'
              , 'NEW YORK CITY','NEW YORK'
              , z.TAX_JURISDICTION_NAME)
         ||' '
         ||z.TAX
         ||' TAX'
       , c.customer_trx_id
         -- , c.extended_amount
order by z.tax_full_name
       , c.tax_precedence
       , c.tax_rate