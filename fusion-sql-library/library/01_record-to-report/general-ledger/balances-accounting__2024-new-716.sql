-- ============================================================
-- REPORT  : Balances Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FND_FLEX_VALUES, FND_FLEX_VALUES_VL, FND_TREE_VERSION_VL, GL_BALANCES, GL_CODE_COMBINATIONS, GL_LEDGERS
-- PARAMS  : :P_COMPANY, :P_PERIOD_NUM, :P_STATUS
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 716.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : balances, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH parent as
  (
    SELECT
      account_det.child_account
      , child_ffvv.description child_account_description
      , listagg(account_det.parent_account,',')parent_account
      , listagg(parent_ffvv.description,',') parent_account_description
      --account_det.parent_account,
      --parent_ffvv.description parent_account_description
    FROM
      FND_FLEX_VALUES child_ffv
      , FND_FLEX_VALUES_VL child_ffvv
      , FND_FLEX_VALUES parent_ffv
      , FND_FLEX_VALUES_VL parent_ffvv
      , (
        SELECT
          tree.ancestor_pk1_value parent_account
          , tree.pk1_value child_account
        FROM
          gl_seg_val_hier_rf tree
        WHERE
          tree.tree_structure_code = 'GL_ACCT_FLEX'
        AND tree.tree_code IN ('Account Hierarchy'
                              , 'Account PL Hierarchy')
        AND tree_node_id <> ancestor_tree_node_id
        AND distance     = 1
        AND EXISTS
          (
            SELECT
              1
            FROM
              fnd_tree_version_vl ftv
            WHERE
              ftv.tree_code IN('Account Hierarchy'
                               , 'Account PL Hierarchy')
            AND ftv.tree_version_name = 'Current'
            AND ftv.tree_version_id   = tree.tree_version_id
            AND ftv.tree_code         = tree.tree_code ) )account_det
    WHERE
      1                            = 1
    AND account_det.child_account  = child_ffv.flex_value
    AND child_ffv.flex_value_id    = child_ffvv.flex_value_id
    AND account_det.parent_account = parent_ffv.flex_value
    AND parent_ffv.flex_value_id   = parent_ffvv.flex_value_id
    AND child_ffv.enabled_flag     = 'Y'
    AND parent_ffv.enabled_flag    = 'Y'
      --AND parent_account = 'A11000'
    GROUP BY
      account_det.child_account
      , child_ffvv.description )
--------------------Main Query-------------------------------
SELECT
  parent_account
  , parent_account_desc
  , account
  , description
  , currency_code
  , egp_beg_balance
  , --Local Currency
  sar_beg_balance
  , --Corporate Currency (SAR)
  egp_dbt_amount
  , --Local Currency
  sar_dbt_amount
  , --Corporate Currency (SAR)
  cr_egp_amount
  , --Local Currency
  cr_sar_amount
  , --Corporate Currency (SAR)
  egp_end_bal
  , --Local Currency
  sar_end_bal
  ,                          --Corporate Currency (SAR)
  calculated_rate_adjustment --Corporate Currency (SAR)
FROM
  (
    SELECT
      parent.parent_account
       , gb.period_name
      , parent.parent_account_description parent_account_desc
      , gcc.segment3 account
      , (
        SELECT
          child_ffvv.description parent_account_description
        FROM
          FND_FLEX_VALUES child_ffv
          , FND_FLEX_VALUES_VL child_ffvv
        WHERE
          1                         = 1
        AND gcc.segment3            = child_ffv.flex_value
        AND child_ffv.flex_value_id = child_ffvv.flex_value_id
        AND child_ffv.enabled_flag  = 'Y' )description
      , gb.currency_code
      ,
      ---------------Begin Balance---------------------
      NVL(SUM(NVL(gb.begin_balance_dr,0) - NVL(gb.begin_balance_cr,0)),0) egp_beg_balance
      , --Local Currency
      SUM(
        CASE
        WHEN
          gl.currency_code <> 'SAR'
        THEN
          (NVL(gb.begin_balance_dr,0) - NVL(gb.begin_balance_cr,0))
        ELSE
          NULL
        END )sar_beg_balance
      , --Corporate Currency (SAR)
      ---------------Period DR--------------------- 	
      NVL(SUM(period_net_dr),0) egp_dbt_amount
      , --Local Currency
      SUM(
        CASE
        WHEN
          gl.currency_code <> 'SAR'
        THEN
          NVL(period_net_dr,0)
        ELSE
          NULL
        END )sar_dbt_amount
      , --Corporate Currency (SAR)
      ---------------Period CR--------------------- 	
      NVL(SUM(period_net_cr),0)cr_egp_amount
      , --Local Currency
      SUM(
        CASE
        WHEN
          gl.currency_code <> 'SAR'
        THEN
          NVL(period_net_cr,0)
        ELSE
          NULL
        END )cr_sar_amount
      , --Corporate Currency (SAR)
      ---------------Ending Balance------------------- 	
      NVL(SUM(NVL(gb.begin_balance_dr,0) - (NVL(gb.begin_balance_cr,0)) + (NVL(period_net_dr,0) - NVL(period_net_cr,0))),0) egp_end_bal
      , --Local Currency
      SUM(
        CASE
        WHEN
          gl.currency_code <> 'SAR'
        THEN
          (NVL(gb.begin_balance_dr,0) - NVL(gb.begin_balance_cr,0)) + (NVL(period_net_dr,0) - NVL(period_net_cr,0))
        ELSE
          NULL
        END ) sar_end_bal
      , --Corporate Currency (SAR)
      -------------calculated_rate_adjustment----------------
      NVL(SUM(
        CASE
        WHEN
          gl.currency_code = 'SAR'
        THEN
          ((NVL(gb.begin_balance_dr,0) - NVL(gb.begin_balance_cr,0)) + (NVL(period_net_dr,0) - NVL(period_net_cr,0)) - ((NVL(gb.begin_balance_dr,0) - NVL(gb.begin_balance_cr,0))+(NVL(period_net_dr,0)-NVL(period_net_cr,0))))
        ELSE
          0
        END),0) calculated_rate_adjustment --Corporate Currency (SAR)
      -------------------------------------------------------
    FROM
      GL_BALANCES gb
      , GL_CODE_COMBINATIONS gcc
      , GL_LEDGERS gl
      , PARENT
    WHERE
      1                        = 1
    AND gb.code_combination_id = gcc.code_combination_id
    AND gb.ledger_id           = gl.ledger_id
    AND gcc.segment3           = parent.child_account(+)
    AND gb.actual_flag         = 'A'
    AND :P_status              = 'Summary'
    AND (
        gb.translated_flag NOT IN('R'
                                  ,'N')
      OR gb.TRANSLATED_FLAG IS NULL)
      --AND (gl.name IN (:P_Ledger_num)OR COALESCE(:P_Ledger_num, NULL) IS NULL)
    AND (
        gb.period_name IN (:P_period_num)
      OR COALESCE(:P_period_num, NULL) IS NULL)
    AND (
        gcc.segment1 IN (:P_Company)
      OR COALESCE(:P_Company, NULL) IS NULL)
    -- 
	
    GROUP BY
      parent.parent_account
      , parent.parent_account_description
       , gcc.segment3
      , gb.currency_code
      , gb.period_name
    
    UNION ALL
    
    SELECT
      parent.parent_account
      , gb.period_name
      , parent.parent_account_description parent_account_desc
      , (gcc.segment1||'-'||gcc.segment2||'-'||gcc.segment3||'-'||gcc.segment4||'-'|| gcc.segment5||'-'||gcc.segment6||'-'|| gcc.segment7||'-'|| gcc.segment8) account
      , (
        SELECT
          child_ffvv.description parent_account_description
        FROM
          FND_FLEX_VALUES child_ffv
          , FND_FLEX_VALUES_VL child_ffvv
        WHERE
          1                         = 1
        AND gcc.segment3            = child_ffv.flex_value
        AND child_ffv.flex_value_id = child_ffvv.flex_value_id
        AND child_ffv.enabled_flag  = 'Y' )description
      , gb.currency_code
      ,
      ---------------Begin Balance---------------------
      NVL(SUM(NVL(gb.begin_balance_dr,0) - NVL(gb.begin_balance_cr,0)),0) egp_beg_balance
      , --Local Currency
      SUM(
        CASE
        WHEN
          gl.currency_code <> 'SAR'
        THEN
          (NVL(gb.begin_balance_dr,0) - NVL(gb.begin_balance_cr,0))
        ELSE
          NULL
        END )sar_beg_balance
      , --Corporate Currency (SAR)
      ---------------Period DR--------------------- 	
      NVL(SUM(period_net_dr),0) egp_dbt_amount
      , --Local Currency
      SUM(
        CASE
        WHEN
          gl.currency_code <> 'SAR'
        THEN
          NVL(period_net_dr,0)
        ELSE
          NULL
        END )sar_dbt_amount
      , --Corporate Currency (SAR)
      ---------------Period CR--------------------- 	
      NVL(SUM(period_net_cr),0)cr_egp_amount
      , --Local Currency
      SUM(
        CASE
        WHEN
          gl.currency_code <> 'SAR'
        THEN
          NVL(period_net_cr,0)
        ELSE
          NULL
        END )cr_sar_amount
      , --Corporate Currency (SAR)
      ---------------Ending Balance------------------- 	
      NVL(SUM(NVL(gb.begin_balance_dr,0) - (NVL(gb.begin_balance_cr,0)) + (NVL(period_net_dr,0) - NVL(period_net_cr,0))),0) egp_end_bal
      , --Local Currency
      SUM(
        CASE
        WHEN
          gl.currency_code <> 'SAR'
        THEN
          (NVL(gb.begin_balance_dr,0) - NVL(gb.begin_balance_cr,0)) + (NVL(period_net_dr,0) - NVL(period_net_cr,0))
        ELSE
          NULL
        END ) sar_end_bal
      , --Corporate Currency (SAR)
      -------------calculated_rate_adjustment----------------
      NVL(SUM(
        CASE
        WHEN
          gl.currency_code = 'SAR'
        THEN
          ((NVL(gb.begin_balance_dr,0) - NVL(gb.begin_balance_cr,0)) + (NVL(period_net_dr,0) - NVL(period_net_cr,0)) - ((NVL(gb.begin_balance_dr,0) - NVL(gb.begin_balance_cr,0))+(NVL(period_net_dr,0)-NVL(period_net_cr,0))))
        ELSE
          0
        END),0) calculated_rate_adjustment --Corporate Currency (SAR) 	
      -------------------------------------------------------
    FROM
      GL_BALANCES gb
      , GL_CODE_COMBINATIONS gcc
      , GL_LEDGERS gl
      , PARENT
    WHERE
      1                        = 1
    AND gb.code_combination_id = gcc.code_combination_id
    AND gb.ledger_id           = gl.ledger_id
    AND gcc.segment3           = parent.child_account(+)
    AND gb.actual_flag         = 'A'
    AND :P_status              = 'Details'
    AND (
        gb.translated_flag NOT IN('R'
                                  ,'N')
      OR gb.TRANSLATED_FLAG IS NULL)
      --AND (gl.name IN (:P_Ledger_num)OR COALESCE(:P_Ledger_num, NULL) IS NULL)
    AND (
        gb.period_name IN (:P_period_num)
      OR COALESCE(:P_period_num, NULL) IS NULL)
    AND (
        gcc.segment1 IN (:P_Company)
      OR COALESCE(:P_Company, NULL) IS NULL)
    -- AND EXISTS
      -- (
        -- SELECT
          -- 1
        -- FROM
          -- GL_LEDGER_SET_NORM_ASSIGN gls
          -- , gl_ledgers gl1
          -- , gl_ledgers gl2
        -- WHERE
          -- gls.ledger_set_id = gl1.ledger_id
        -- AND gls.ledger_id   = gl2.ledger_id
        -- AND (
            -- gl1.name      = :P_Ledger_num
          -- OR gl2.name     = :P_Ledger_num)
        -- AND gls.ledger_id = gl.ledger_id )
    GROUP BY
      parent.parent_account
      , parent.parent_account_description
      , gcc.segment3
      , gb.currency_code
      , gb.period_name
      , (gcc.segment1||'-'||gcc.segment2||'-'||gcc.segment3||'-'||gcc.segment4||'-'|| gcc.segment5||'-'||gcc.segment6||'-'|| gcc.segment7||'-'|| gcc.segment8) )
WHERE
  (
    NVL(egp_beg_balance,0)            <> 0
  OR NVL(sar_beg_balance,0)           <> 0
  OR NVL(egp_dbt_amount,0)            <> 0
  OR NVL(sar_dbt_amount,0)            <> 0
  OR NVL(cr_egp_amount,0)             <> 0
  OR NVL(cr_sar_amount,0)             <> 0
  OR NVL(egp_end_bal,0)               <> 0
  OR NVL(sar_end_bal,0)               <> 0
  OR NVL(calculated_rate_adjustment,0)<> 0)
ORDER BY
  1
  , 3