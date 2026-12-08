-- ============================================================
-- REPORT  : Balances (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 28.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : balances
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
gb.begin_balance_dr - gb.begin_balance_cr

NVL(gb.begin_balance_dr - gb.begin_balance_cr) + SUM(NVL(gb.period_net_dr - gb.period_net_cr, 0)) Ending_Balance_AUD