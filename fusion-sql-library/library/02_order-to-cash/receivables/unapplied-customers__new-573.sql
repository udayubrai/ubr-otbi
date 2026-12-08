-- ============================================================
-- REPORT  : Unapplied Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUSTOMER_TRX_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 573.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : unapplied, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
    select
      TransactionLineDistribution.*
    from
      RA_CUSTOMER_TRX_ALL          TransactionHeaderDist
    , RA_CUST_TRX_LINE_GL_DIST_ALL TransactionLineDistribution
    where
      1                                               =1
      AND TransactionLineDistribution.CUSTOMER_TRX_ID = TransactionHeaderDist.CUSTOMER_TRX_ID
      and TransactionHeaderDist.trx_number            ='200400043810'
	  AND TransactionLineDistribution.ACCOUNT_CLASS = 'REC'