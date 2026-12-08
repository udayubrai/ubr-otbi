-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CUST_ACCOUNTS, HZ_PARTIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 63.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
        distinct (Hp.Party_Name||'-'||'('||hc.account_number||')')
FROM
        Hz_Parties Hp
      , Hz_Cust_Accounts Hc
WHERE
        1           =1
AND     Hp.Party_Id = Hc.Party_Id

Order By
        1