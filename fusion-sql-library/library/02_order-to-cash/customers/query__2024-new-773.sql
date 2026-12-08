-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CUST_ACCOUNTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 773.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT ROWNUM AS LOV_ID, ACCOUNT_NUMBER FROM (
SELECT 'ALL' ACCOUNT_NUMBER FROM DUAL 
UNION ALL
SELECT DISTINCT ACCOUNT_NUMBER FROM HZ_CUST_ACCOUNTS) ORDER BY 1