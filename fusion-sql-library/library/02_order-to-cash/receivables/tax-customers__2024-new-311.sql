-- ============================================================
-- REPORT  : Tax Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_TERMS_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 311.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : tax, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH  CREDIT_SALES AS
  (
    -- SELECT
    -- SUM(TOTAL_SALE_AMOUNT) amount
    -- , customer_trx_id
    -- , trx_date
    -- FROM
    -- (
    select
      rct.trx_number trx_number
      ,rct.customer_trx_id
      ,sum(NVL(RCTLA.EXTENDED_AMOUNT,0)+nvl(TAX.extended_amount,0)) TOTAL_SALE_AMOUNT
      -- , DRR.THEDATE
      , rct.trx_date
    FROM
      RA_CUSTOMER_TRX_ALL RCT
      , RA_CUSTOMER_TRX_LINES_ALL RCTLA
      , RA_CUSTOMER_TRX_LINES_ALL TAX
      , RA_TERMS_TL RT
      -- , DATERANGE DRR
    where
      1                    =1
    and rct.customer_trx_id= rctla.customer_trx_id
    and rct.term_id        =rt.term_id
    AND RCT.complete_flag  = 'Y'
    AND RT.NAME NOT IN('IMMEDIATE'
                              ,'Prepayment')
    and rctla.line_type                                              ='LINE'
    and rctla.customer_trx_line_id                                   = Tax.link_to_cust_trx_line_id(+)
    and tax.line_type(                                            +) ='TAX'
    group by
      rct.trx_number
      ,rct.customer_trx_id
      , rct.trx_date )
-- GROUP BY
-- customer_trx_id
-- , trx_date )
SELECT
  *
FROM
  CREDIT_SALES CS
WHERE
  1 =1