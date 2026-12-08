-- ============================================================
-- REPORT  : Accounting (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 747.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  PO_HEADER_ID
  , DOCUMENT_STATUS
  , TYPE_LOOKUP_CODE
  , LAST_UPDATE_DATE
  , SEGMENT1
from
  HZ_CUST_ACCOUNTS CUST_ACCT
  , HZ_CUST_ACCT_SITES_ALL HCAS
where
  1                      =1
AND HCAS.CUST_ACCOUNT_ID = HCAS.CUST_ACCOUNT_ID