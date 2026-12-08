-- ============================================================
-- REPORT  : Accounting Trial Balance (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_TRIAL_BALANCES_GT
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 49.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting, trial-balance
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  /*+ leading(atb) */
  &ACCOUNT ACCOUNT
, atb.AMOUNT
from
  (
    select
      code_combination_id
    , sum(accounted_rem_amount) AMOUNT
    from
      ap_trial_balances_gt
    group by
      code_combination_id
  )
                       atb
, gl_code_combinations gcc
where
  atb.code_combination_id = gcc.code_combination_id
order by
  &ACCOUNT
  
  
  
  200.'250100'.'0000'.'0000'.'405'.0000.0000
  
  where SEGMENT1 ='200'
  and SEGMENT2 ='250100'
  and SEGMENT5 ='405'