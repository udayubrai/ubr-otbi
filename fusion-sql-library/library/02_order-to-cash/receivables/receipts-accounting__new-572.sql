-- ============================================================
-- REPORT  : Receipts Accounting (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPT_HISTORY_ALL, AR_CASH_RECEIPTS_ALL, AR_DISTRIBUTIONS_ALL, GL_CODE_COMBINATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 572.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
    select
      CashDistribution.*
    from
      AR_DISTRIBUTIONS_ALL        CashDistribution
    , AR_CASH_RECEIPT_HISTORY_ALL History
    , AR_CASH_RECEIPTS_ALL        Receipt
    where
      CashDistribution.SOURCE_ID  = History.CASH_RECEIPT_HISTORY_ID
      AND History.CASH_RECEIPT_ID = Receipt.CASH_RECEIPT_ID
      and Receipt.STATUS          = 'UNAPP'
      and RECEIPT_NUMBER          ='Jun-14'
	  
	  
	  
	  
	  SOURCE_DISTRIBUTION_ID_NUM_1= 300000179476132
	  
	  select * from GL_CODE_COMBINATIONS where CODE_COMBINATION_ID=300000595669964