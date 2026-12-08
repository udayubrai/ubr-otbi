-- ============================================================
-- REPORT  : Accounting (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_DISTRIBUTION_LINES, GL_CODE_COMBINATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 336@2025-02-19_110939 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With GL_Code AS
  (
    select distinct
      segment1
    , segment2
    , segment3
    , segment5
    , distribution_id
    from
      CST_COST_DISTRIBUTION_LINES CCDL
    , GL_code_combinations        GCC
    where
      1                               =1
      -- and ccdl.ACCOUNTING_LINE_TYPE   ='WIP_VALUATION'
      and ccdl.ACCOUNTING_LINE_TYPE   ='INVENTORY_VALUATION'
      AND ccdl.SLA_CODE_COMBINATION_ID=gcc.code_combination_id
      -- and gcc.segment1                ='200'
      -- and gcc.segment2 IN ('132050'
                         -- ,'132080' )
  )