-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 487.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
    select RCT.TRX_NUMBER,RCTL.INTERFACE_LINE_ATTRIBUTE5  FROM
      RA_CUSTOMER_TRX_ALL RCT
      , RA_CUSTOMER_TRX_LINES_ALL RCTL
	  where 
	  RCT.TRX_NUMBER = '23107001'