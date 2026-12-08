-- ============================================================
-- REPORT  : Tax Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_TERMS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 302.sql (last saved 2025-07-28)
-- FAMILY  : F215 (master)
-- TAGS    : tax, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
CREDIT_SALES AS
     (
             SELECT
                    SUM(TOTAL_SALE_AMOUNT) amount
                    ,customer_trx_id
                    , PREVIOUS_END_DATE
             FROM
                    (
                            select
                                   rct.trx_number trx_number
                                   ,rct.customer_trx_id
                                   ,(NVL((RCTLA.EXTENDED_AMOUNT),0)+nvl(to_char(((TAX.extended_amount)),fnd_currency.get_format_mask(RCT.invoice_currency_code,40)),0))TOTAL_SALE_AMOUNT
                                   , PP.PREVIOUS_END_DATE
                            from
                                   ra_customer_trx_all rct
                                   ,ra_customer_trx_lines_all rctla
                                   ,ra_customer_trx_lines_all TAX
                                   ,ra_terms rt
                                   -- , PREVIOUS_PERIOD 
                            where
                                   1                  =1
                            and    rct.customer_trx_id= rctla.customer_trx_id
                            and    rct.term_id        =rt.term_id
                            AND    RCT.complete_flag  = 'Y'
                            and    rt.name not in('IMMEDIATE'
                                                  ,'Prepayment')
                            and    rctla.line_type            ='LINE'
                            and    rctla.customer_trx_line_id = Tax.link_to_cust_trx_line_id(+)
                            and    tax.line_type(+)           ='TAX'
                            AND    TRUNC (rct.trx_date)       <= TRUNC(PP.PREVIOUS_END_DATE) )
             GROUP BY
                    customer_trx_id
                    , PREVIOUS_END_DATE )