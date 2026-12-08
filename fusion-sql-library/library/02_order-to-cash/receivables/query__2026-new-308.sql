-- ============================================================
-- REPORT  : Query (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : IEX_DELINQ_SUMMARIES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 308.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
         cust_account_id
       , SUM(total_amount_due)
from     IEX_DELINQ_SUMMARIES_ALL
group by cust_account_id
having SUM(total_amount_due)>100000