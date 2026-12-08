-- ============================================================
-- REPORT  : Tax Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : GL_PERIODS, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_TERMS
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 312.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : tax, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with Daterange as
        (
                SELECT
                        (:P_AS_OF_DATE) - (LEVEL-1) THEDATE
                FROM
                        DUAL
                CONNECT BY LEVEL < 400) , PREVIOUS_PERIOD AS
        (
                SELECT
                        PERIOD_NAME PREVIOUS_PERIOD_NAME
                        , START_DATE PREVIOUS_START_DATE
                        , END_DATE PREVIOUS_END_DATE
                FROM
                        GL_PERIODS
                WHERE
                        UPPER(PERIOD_SET_NAME)='MD FISCAL'
                AND     START_DATE            <= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-3)
                AND     END_DATE              >= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-3)) , CREDIT_AMOUNT_Current AS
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
                                        , PREVIOUS_PERIOD pp
                                where
                                        1                  =1
                                and     rct.customer_trx_id= rctla.customer_trx_id
                                and     rct.term_id        =rt.term_id
                                and     rt.name not in('IMMEDIATE'
                                                       ,'Prepayment')
                                and     rctla.line_type                                             ='LINE'
                                and     rctla.customer_trx_line_id                                  = Tax.link_to_cust_trx_line_id(+)
                                and     tax.line_type(                                            +)='TAX'
                                AND     TRUNC (rct.trx_date)                                        <= TRUNC(PP.PREVIOUS_END_DATE)
                                -- AND     rct.trx_number                                              ='24295968' 
								)
                GROUP BY
                        customer_trx_id
                        , PREVIOUS_END_DATE )
        select
                *
        from
                CREDIT_AMOUNT_Current