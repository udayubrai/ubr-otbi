-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_PARTIES, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_SALESREPS
-- PARAMS  : :P_AS_OF_DATE, :P_BU, :P_SUMMARY_BY
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 733.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH TOTAL_AMOUNT AS
  (
    SELECT
      SUM(TOTAL_SALE_AMOUNT) amount
      ,customer_trx_id
    FROM
      (
        select
          rct.trx_number trx_number
          ,rct.customer_trx_id
          ,(NVL((RCTLA.EXTENDED_AMOUNT),0)+nvl(to_char(((TAX.extended_amount)),fnd_currency.get_format_mask(RCT.invoice_currency_code,40)),0))TOTAL_SALE_AMOUNT
        from
          ra_customer_trx_all rct
          ,ra_customer_trx_lines_all rctla
          ,ra_customer_trx_lines_all TAX
        where
          1                                                             =1
        and rct.customer_trx_id                                         = rctla.customer_trx_id
        and rctla.line_type                                             ='LINE'
        and rctla.customer_trx_line_id                                  = Tax.link_to_cust_trx_line_id(+)
        and tax.line_type(                                            +)='TAX'
        -- AND rct.trx_number                                              ='11001'
      )
    GROUP BY
      customer_trx_id)
SELECT
  *
from
  (
    SELECT
      hp.party_name name
      , sum(ta.amount) total_invoice_amt
      , hca.account_number
      , 'Customer' Report_Type
    FROM
      ra_customer_trx_all rct
      , hz_cust_accounts hca
      , total_amount ta
      , hz_parties hp
      , FUN_ALL_BUSINESS_UNITS_V FUN
    WHERE
      1                         =1
    AND rct.bill_to_customer_id = hca.cust_account_id
    AND rct.customer_trx_id     = ta.customer_trx_id
    AND hca.status              = 'A'
    AND hp.party_id             = hca.party_id
    AND RCT.ORG_ID              = FUN.BU_ID
    AND FUN.BU_NAME             =(:P_BU)
    AND TRUNC(rct.trx_date)     <=TRUNC(:P_AS_OF_DATE)
    GROUP BY
      hp.party_name
      , hca.account_number
      , 'Customer'
    
    UNION ALL
    
    SELECT
      SALES.name name
      , sum(ta.amount) total_invoice_amt
      , null as account_number
      , 'Salesperson' Report_Type
    FROM
      ra_customer_trx_all rct
      , RA_SALESREPS sales
      , total_amount ta
      , FUN_ALL_BUSINESS_UNITS_V FUN
    WHERE
      1                            =1
    AND sales.RESOURCE_SALESREP_ID = rct.PRIMARY_RESOURCE_SALESREP_ID
    AND rct.customer_trx_id        = ta.customer_trx_id
    AND RCT.ORG_ID                 = FUN.BU_ID
    AND FUN.BU_NAME                =(:P_BU)
    AND TRUNC(rct.trx_date)        <=TRUNC(:P_AS_OF_DATE)
    GROUP BY
      SALES.name
      , 'Salesperson'
    
    UNION ALL
    
    SELECT
      HCAS.ATTRIBUTE1 name
      , sum(ta.amount) total_invoice_amt
      , null as account_number
      , 'Customer Category' Report_Type
    FROM
      ra_customer_trx_all rct
      , hz_cust_accounts hca
      , HZ_CUST_ACCT_SITES_ALL HCAS
      , total_amount ta
      , hz_parties hp
      , FUN_ALL_BUSINESS_UNITS_V FUN
    WHERE
      1                         =1
    AND rct.bill_to_customer_id = hca.cust_account_id
    AND HCAS.CUST_ACCOUNT_ID    = HCA.CUST_ACCOUNT_ID
    AND HCAS.status             = 'A'
    AND rct.customer_trx_id     = ta.customer_trx_id
    AND hca.status              = 'A'
    AND HCAS.BILL_TO_FLAG       = 'P'
      -- AND hp.party_id             = hca.party_id
    AND RCT.ORG_ID          = FUN.BU_ID
    AND FUN.BU_NAME         =(:P_BU)
    AND TRUNC(rct.trx_date) <=TRUNC(:P_AS_OF_DATE)
    GROUP BY
      HCAS.ATTRIBUTE1
      , 'Customer Category' )
WHERE
  1             =1
AND Report_Type IN  (:P_Summary_By)
order by name