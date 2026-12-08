-- ============================================================
-- REPORT  : Balances (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_BALANCES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1240.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : balances
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       ( NVL(GL_BALANCES.PERIOD_NET_DR, 0) - NVL(GL_BALANCES.PERIOD_NET_CR, 0) ) + ( NVL(GL_BALANCES.BEGIN_BALANCE_DR, 0) - NVL(GL_BALANCES.BEGIN_BALANCE_CR, 0) ) test
     , GL_BALANCES.PERIOD_NET_DR
     , GL_BALANCES.PERIOD_NET_CR
     , GL_BALANCES.BEGIN_BALANCE_DR
     , GL_BALANCES.BEGIN_BALANCE_CR
     , ( NVL(GL_BALANCES.PERIOD_NET_DR_BEQ, 0) - NVL(GL_BALANCES.PERIOD_NET_CR_BEQ, 0) ) + ( NVL(GL_BALANCES.BEGIN_BALANCE_DR_BEQ, 0) - NVL(GL_BALANCES.BEGIN_BALANCE_CR_BEQ, 0) ) test2
FROM GL_BALANCES