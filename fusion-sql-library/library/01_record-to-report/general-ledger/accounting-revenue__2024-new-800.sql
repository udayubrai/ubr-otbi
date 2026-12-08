-- ============================================================
-- REPORT  : Accounting Revenue (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_CODE_COMBINATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 800.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting, revenue
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  REVENUE_ACCOUNT_CODE
  -- ,SUM(ACCTD_AMOUNT)REV_ACCTD_AMOUNT
  -- ,MAX(GL_DATE)GL_DATE
  -- ,customer_trx_line_id
from
  (
    select
      ( gcc.segment1 ||'.' ||gcc.segment2 ||'.' ||gcc.segment3 ||'.' ||gcc.segment4 ||'.' ||gcc.segment5 ||'.' ||gcc.segment6 ||'.' ||gcc.segment7 ||'.' ||gcc.segment8)REVENUE_ACCOUNT_CODE
      -- ,rctg.ACCTD_AMOUNT
      -- ,rctg.customer_trx_line_id
      -- , rctg.customer_trx_id
      -- ,rctg.GL_DATE
    from
      gl_code_combinations gcc
      -- ,ra_cust_trx_line_gl_dist_all rctg
    WHERE
      1 =1
      -- AND rctg.code_combination_id = gcc.code_combination_id
      -- AND RCTG.ACCOUNT_CLASS       ='REV'
    and gcc.segment3='325001' )
  -- GROUP BY
  -- REVENUE_ACCOUNT_CODE
  -- ,customer_trx_line_id