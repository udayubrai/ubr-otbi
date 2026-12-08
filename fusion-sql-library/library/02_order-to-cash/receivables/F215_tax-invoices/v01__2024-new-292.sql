-- ============================================================
-- REPORT  : Tax Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_TERMS
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 292.sql (last saved 2025-07-28)
-- FAMILY  : F215 (variant)
-- TAGS    : tax, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with Daterange as
        (
                SELECT
                        (:P_AS_OF_DATE) - (LEVEL-1) THEDATE
                FROM
                        DUAL
                CONNECT BY LEVEL < 400)
				
				, CREDIT_AMOUNT_Current AS
        (
                SELECT
                        SUM(TOTAL_SALE_AMOUNT) amount
                        ,customer_trx_id
                        , thedate
                FROM
                        (
                                select
                                        rct.trx_number trx_number
                                        ,rct.customer_trx_id
                                        ,NVL(RCTLA.EXTENDED_AMOUNT,0)+nvl(TAX.extended_amount,0)TOTAL_SALE_AMOUNT
                                        , drr.thedate
                                from
                                        ra_customer_trx_all rct
                                        ,ra_customer_trx_lines_all rctla
                                        ,ra_customer_trx_lines_all TAX
                                        ,ra_terms rt
                                        , Daterange drr
                                where
                                        1                  =1
                                and     rct.customer_trx_id= rctla.customer_trx_id
                                and     rct.term_id        =rt.term_id
								AND     RCT.complete_flag  = 'Y'
                                and     rt.name not in('IMMEDIATE'
                                                       ,'Prepayment')
                                and     rctla.line_type                                             ='LINE'
                                and     rctla.customer_trx_line_id                                  = Tax.link_to_cust_trx_line_id(+)
                                and     tax.line_type(                                            +)='TAX'
                                AND     TRUNC (rct.trx_date)                                        <= TRUNC(drr.thedate) )
                GROUP BY
                        customer_trx_id
                        , thedate )
						
						select * from CREDIT_AMOUNT_Current where thedate = (:P_AS_OF_DATE)