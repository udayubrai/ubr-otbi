-- ============================================================
-- REPORT  : Balances Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_CODE_COMBINATIONS, GL_JE_LINES
-- PARAMS  : :P_ACCOUNT, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1257.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : balances, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select  
sum(gl.ENTERED_DR) ENTERED_DR,
sum(gl.ENTERED_CR)ENTERED_CR,
sum(gl.ACCOUNTED_DR)period_net_dr,
sum(gl.ACCOUNTED_CR)period_net_cr,
gl.CODE_COMBINATION_ID,
gl.LEDGER_ID,
gl.PERIOD_NAME ,
gl.currency_code
from 
GL_JE_LINES gl,
gl_code_combinations gcc

where 1=1
and gl.CODE_COMBINATION_ID = gcc.CODE_COMBINATION_ID
and gcc.SEGMENT3 =:p_ACCOUNT
and gl.PERIOD_NAME =:p_period
-- and gl.STATUS='P'
group by
gl.CODE_COMBINATION_ID,
gl.LEDGER_ID,
gl.PERIOD_NAME,
gl.currency_code