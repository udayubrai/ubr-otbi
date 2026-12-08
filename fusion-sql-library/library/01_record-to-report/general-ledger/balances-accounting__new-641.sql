-- ============================================================
-- REPORT  : Balances Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_BALANCES, GL_CODE_COMBINATIONS
-- PARAMS  : :P_COMPANY, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 641.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : balances, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--'Acc Depreciation'
SELECT *
FROM
  (
    SELECT *
    FROM
      (
        SELECT
          SUM(ytd_balance)      balance
        , NVL(entity,'TOTAL')   entity
        , NVL(location,'TOTAL') location
        FROM
          (
            SELECT
              TO_CHAR (cc.segment2)                                                                                     location
            , TO_CHAR (cc.segment3)                                                                                     account
            , SUM ( ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq + gb.period_net_dr_beq - gb.period_net_cr_beq)) ytd_balance
            , 'Acc Depreciation'                                                                                        entity
            FROM
              gl_balances          gb
            , gl_code_combinations cc
            WHERE
              cc.code_combination_id = gb.code_combination_id
              AND gb.actual_flag     = 'A'
              AND gb.period_name     = NVL (:p_period, gb.period_name)
              AND cc.segment1        =NVL(:p_company,cc.segment1)
              AND cc.summary_flag    = 'N'
              AND cc.segment3 BETWEEN '1610' AND '1660'
            GROUP BY
              TO_CHAR (gb.period_name)
            , TO_CHAR (cc.segment2)
            , TO_CHAR (cc.segment3)
            UNION
            SELECT
              TO_CHAR (cc.segment2)                                                                                     location
            , TO_CHAR (cc.segment3)                                                                                     account
            , SUM ( ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq + gb.period_net_dr_beq - gb.period_net_cr_beq)) ytd_balance
            , 'Accounts Payable'                                                                                        entity
            FROM
              gl_balances          gb
            , gl_code_combinations cc
            WHERE
              cc.code_combination_id = gb.code_combination_id
              AND gb.actual_flag     = 'A'
              AND gb.period_name     = NVL (:p_period, gb.period_name)
              AND cc.segment1        =NVL(:p_company,cc.segment1)
              AND cc.summary_flag    = 'N'
              AND cc.segment3        ='2001'
            GROUP BY
              TO_CHAR (gb.period_name)
            , TO_CHAR (cc.segment2)
            , TO_CHAR (cc.segment3)
            UNION
            SELECT
              TO_CHAR (cc.segment2)                                                                                     location
            , TO_CHAR (cc.segment3)                                                                                     account
            , SUM ( ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq + gb.period_net_dr_beq - gb.period_net_cr_beq)) ytd_balance
            , 'Accounts Receivable'                                                                                     entity
            FROM
              gl_balances          gb
            , gl_code_combinations cc
            WHERE
              cc.code_combination_id = gb.code_combination_id
              AND gb.actual_flag     = 'A'
              AND gb.period_name     = NVL (:p_period, gb.period_name)
              AND cc.segment1        =NVL(:p_company,cc.segment1)
              AND cc.summary_flag    = 'N'
              AND cc.segment3        ='1201'
            GROUP BY
              TO_CHAR (gb.period_name)
            , TO_CHAR (cc.segment2)
            , TO_CHAR (cc.segment3)
            UNION
            SELECT
              TO_CHAR (cc.segment2)                                                                                     location
            , TO_CHAR (cc.segment3)                                                                                     account
            , SUM ( ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq + gb.period_net_dr_beq - gb.period_net_cr_beq)) ytd_balance
            , 'Accrued Expenses'                                                                                        entity
            FROM
              gl_balances          gb
            , gl_code_combinations cc
            WHERE
              cc.code_combination_id = gb.code_combination_id
              AND gb.actual_flag     = 'A'
              AND gb.period_name     = NVL (:p_period, gb.period_name)
              AND cc.segment1        =NVL(:p_company,cc.segment1)
              AND cc.summary_flag    = 'N'
              AND cc.segment3 BETWEEN '2020' AND '2176'
            GROUP BY
              TO_CHAR (gb.period_name)
            , TO_CHAR (cc.segment2)
            , TO_CHAR (cc.segment3)
            UNION
            SELECT
              TO_CHAR (cc.segment2)                                                                                     location
            , TO_CHAR (cc.segment3)                                                                                     account
            , SUM ( ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq + gb.period_net_dr_beq - gb.period_net_cr_beq)) ytd_balance
            , 'Building & Improv'                                                                                       entity
            FROM
              gl_balances          gb
            , gl_code_combinations cc
            WHERE
              cc.code_combination_id = gb.code_combination_id
              AND gb.actual_flag     = 'A'
              AND gb.period_name     = NVL (:p_period, gb.period_name)
              AND cc.segment1        =NVL(:p_company,cc.segment1)
              AND cc.summary_flag    = 'N'
              AND cc.segment3 BETWEEN '1510' AND '1515'
            GROUP BY
              TO_CHAR (gb.period_name)
            , TO_CHAR (cc.segment2)
            , TO_CHAR (cc.segment3)
            UNION
            SELECT
              TO_CHAR (cc.segment2)                                                                                     location
            , TO_CHAR (cc.segment3)                                                                                     account
            , SUM ( ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq + gb.period_net_dr_beq - gb.period_net_cr_beq)) ytd_balance
            , 'Cash'                                                                                                    entity
            FROM
              gl_balances          gb
            , gl_code_combinations cc
            WHERE
              cc.code_combination_id = gb.code_combination_id
              AND gb.actual_flag     = 'A'
              AND gb.period_name     = NVL (:p_period, gb.period_name)
              AND cc.segment1        =NVL(:p_company,cc.segment1)
              AND cc.summary_flag    = 'N'
              AND cc.segment3 BETWEEN '1001' AND '1050'
            GROUP BY
              TO_CHAR (gb.period_name)
            , TO_CHAR (cc.segment2)
            , TO_CHAR (cc.segment3)
            UNION
            SELECT
              TO_CHAR (cc.segment2)                                                                                     location
            , TO_CHAR (cc.segment3)                                                                                     account
            , SUM ( ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq + gb.period_net_dr_beq - gb.period_net_cr_beq)) ytd_balance
            , 'Customer Deposits'                                                                                       entity
            FROM
              gl_balances          gb
            , gl_code_combinations cc
            WHERE
              cc.code_combination_id = gb.code_combination_id
              AND gb.actual_flag     = 'A'
              AND gb.period_name     = NVL (:p_period, gb.period_name)
              AND cc.segment1        =NVL(:p_company,cc.segment1)
              AND cc.summary_flag    = 'N'
              AND cc.segment3        ='2010'
            GROUP BY
              TO_CHAR (gb.period_name)
            , TO_CHAR (cc.segment2)
            , TO_CHAR (cc.segment3)
            UNION
            SELECT
              TO_CHAR (cc.segment2)                                                                                     location
            , TO_CHAR (cc.segment3)                                                                                     account
            , SUM ( ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq + gb.period_net_dr_beq - gb.period_net_cr_beq)) ytd_balance
            , 'Distribution'                                                                                            entity
            FROM
              gl_balances          gb
            , gl_code_combinations cc
            WHERE
              cc.code_combination_id = gb.code_combination_id
              AND gb.actual_flag     = 'A'
              AND gb.period_name     = NVL (:p_period, gb.period_name)
              AND cc.segment1        =NVL(:p_company,cc.segment1)
              AND cc.summary_flag    = 'N'
              AND cc.segment3 BETWEEN '3201' AND '3203'
            GROUP BY
              TO_CHAR (gb.period_name)
            , TO_CHAR (cc.segment2)
            , TO_CHAR (cc.segment3)
            UNION
            SELECT
              TO_CHAR (cc.segment2)                                                                                     location
            , TO_CHAR (cc.segment3)                                                                                     account
            , SUM ( ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq + gb.period_net_dr_beq - gb.period_net_cr_beq)) ytd_balance
            , 'Equipment'                                                                                               entity
            FROM
              gl_balances          gb
            , gl_code_combinations cc
            WHERE
              cc.code_combination_id = gb.code_combination_id
              AND gb.actual_flag     = 'A'
              AND gb.period_name     = NVL (:p_period, gb.period_name)
              AND cc.segment1        =NVL(:p_company,cc.segment1)
              AND cc.summary_flag    = 'N'
              AND cc.segment3 BETWEEN '1520' AND '1590' -- 1520-1590
            GROUP BY
              TO_CHAR (gb.period_name)
            , TO_CHAR (cc.segment2)
            , TO_CHAR (cc.segment3)
            UNION
            SELECT
              TO_CHAR (cc.segment2)                                                                                     location
            , TO_CHAR (cc.segment3)                                                                                     account
            , SUM ( ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq + gb.period_net_dr_beq - gb.period_net_cr_beq)) ytd_balance
            , 'Intercompany'                                                                                            entity
            FROM
              gl_balances          gb
            , gl_code_combinations cc
            WHERE
              cc.code_combination_id = gb.code_combination_id
              AND gb.actual_flag     = 'A'
              AND gb.period_name     = NVL (:p_period, gb.period_name)
              AND cc.segment1        =NVL(:p_company,cc.segment1)
              AND cc.summary_flag    = 'N'
              AND cc.segment3 BETWEEN '1815' AND '1855'
            GROUP BY
              TO_CHAR (gb.period_name)
            , TO_CHAR (cc.segment2)
            , TO_CHAR (cc.segment3)
            UNION
            SELECT
              TO_CHAR (cc.segment2)                                                                                     location
            , TO_CHAR (cc.segment3)                                                                                     account
            , SUM ( ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq + gb.period_net_dr_beq - gb.period_net_cr_beq)) ytd_balance
            , 'Inventory-FG'                                                                                            entity
            FROM
              gl_balances          gb
            , gl_code_combinations cc
            WHERE
              cc.code_combination_id = gb.code_combination_id
              AND gb.actual_flag     = 'A'
              AND gb.period_name     = NVL (:p_period, gb.period_name)
              AND cc.segment1        =NVL(:p_company,cc.segment1)
              AND cc.summary_flag    = 'N'
              AND cc.segment3        ='1303'
            GROUP BY
              TO_CHAR (gb.period_name)
            , TO_CHAR (cc.segment2)
            , TO_CHAR (cc.segment3)
            UNION
            SELECT
              TO_CHAR (cc.segment2)                                                                                     location
            , TO_CHAR (cc.segment3)                                                                                     account
            , SUM ( ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq + gb.period_net_dr_beq - gb.period_net_cr_beq)) ytd_balance
            , 'Inventory-MCH'                                                                                           entity
            FROM
              gl_balances          gb
            , gl_code_combinations cc
            WHERE
              cc.code_combination_id = gb.code_combination_id
              AND gb.actual_flag     = 'A'
              AND gb.period_name     = NVL (:p_period, gb.period_name)
              AND cc.segment1        =NVL(:p_company,cc.segment1)
              AND cc.summary_flag    = 'N'
              AND cc.segment3 BETWEEN '1310' AND '1311' --1310-1311
            GROUP BY
              TO_CHAR (gb.period_name)
            , TO_CHAR (cc.segment2)
            , TO_CHAR (cc.segment3)
            UNION
            SELECT
              TO_CHAR (cc.segment2)                                                                                     location
            , TO_CHAR (cc.segment3)                                                                                     account
            , SUM ( ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq + gb.period_net_dr_beq - gb.period_net_cr_beq)) ytd_balance
            , 'Inventory-Sheets'                                                                                        entity
            FROM
              gl_balances          gb
            , gl_code_combinations cc
            WHERE
              cc.code_combination_id = gb.code_combination_id
              AND gb.actual_flag     = 'A'
              AND gb.period_name     = NVL (:p_period, gb.period_name)
              AND cc.segment1        =NVL(:p_company,cc.segment1)
              AND cc.summary_flag    = 'N'
              AND cc.segment3 BETWEEN '1302' AND '1304' --1302-1304
            GROUP BY
              TO_CHAR (gb.period_name)
            , TO_CHAR (cc.segment2)
            , TO_CHAR (cc.segment3)
            UNION
            SELECT
              TO_CHAR (cc.segment2)                                                                                     location
            , TO_CHAR (cc.segment3)                                                                                     account
            , SUM ( ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq + gb.period_net_dr_beq - gb.period_net_cr_beq)) ytd_balance
            , 'Line of Credit'                                                                                          entity
            FROM
              gl_balances          gb
            , gl_code_combinations cc
            WHERE
              cc.code_combination_id = gb.code_combination_id
              AND gb.actual_flag     = 'A'
              AND gb.period_name     = NVL (:p_period, gb.period_name)
              AND cc.segment1        =NVL(:p_company,cc.segment1)
              AND cc.summary_flag    = 'N'
              AND cc.segment3        = '2210' --1302-1304
            GROUP BY
              TO_CHAR (gb.period_name)
            , TO_CHAR (cc.segment2)
            , TO_CHAR (cc.segment3)
            UNION
            SELECT
              TO_CHAR (cc.segment2)                                                                                     location
            , TO_CHAR (cc.segment3)                                                                                     account
            , SUM ( ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq + gb.period_net_dr_beq - gb.period_net_cr_beq)) ytd_balance
            , 'Long Term Debt'                                                                                          entity
            FROM
              gl_balances          gb
            , gl_code_combinations cc
            WHERE
              cc.code_combination_id = gb.code_combination_id
              AND gb.actual_flag     = 'A'
              AND gb.period_name     = NVL (:p_period, gb.period_name)
              AND cc.segment1        =NVL(:p_company,cc.segment1)
              AND cc.summary_flag    = 'N'
              AND cc.segment3 BETWEEN '2520' AND '2530' --2520-2530
            GROUP BY
              TO_CHAR (gb.period_name)
            , TO_CHAR (cc.segment2)
            , TO_CHAR (cc.segment3)
            UNION
            SELECT
              TO_CHAR (cc.segment2)                                                                                     location
            , TO_CHAR (cc.segment3)                                                                                     account
            , SUM ( ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq + gb.period_net_dr_beq - gb.period_net_cr_beq)) ytd_balance
            , 'Other A/R'                                                                                               entity
            FROM
              gl_balances          gb
            , gl_code_combinations cc
            WHERE
              cc.code_combination_id = gb.code_combination_id
              AND gb.actual_flag     = 'A'
              AND gb.period_name     = NVL (:p_period, gb.period_name)
              AND cc.segment1        =NVL(:p_company,cc.segment1)
              AND cc.summary_flag    = 'N'
              AND cc.segment3 BETWEEN '1211' AND '1220' --1211-1220
            GROUP BY
              TO_CHAR (gb.period_name)
            , TO_CHAR (cc.segment2)
            , TO_CHAR (cc.segment3)
            UNION
            SELECT
              TO_CHAR (cc.segment2)                                                                                     location
            , TO_CHAR (cc.segment3)                                                                                     account
            , SUM ( ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq + gb.period_net_dr_beq - gb.period_net_cr_beq)) ytd_balance
            , 'Other Assets'                                                                                            entity
            FROM
              gl_balances          gb
            , gl_code_combinations cc
            WHERE
              cc.code_combination_id = gb.code_combination_id
              AND gb.actual_flag     = 'A'
              AND gb.period_name     = NVL (:p_period, gb.period_name)
              AND cc.segment1        =NVL(:p_company,cc.segment1)
              AND cc.summary_flag    = 'N'
              AND cc.segment3 BETWEEN '1910' AND '1995' --1910-1995
            GROUP BY
              TO_CHAR (gb.period_name)
            , TO_CHAR (cc.segment2)
            , TO_CHAR (cc.segment3)
            UNION
            SELECT
              TO_CHAR (cc.segment2)                                                                                     location
            , TO_CHAR (cc.segment3)                                                                                     account
            , SUM ( ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq + gb.period_net_dr_beq - gb.period_net_cr_beq)) ytd_balance
            , 'Roll Stock'                                                                                              entity
            FROM
              gl_balances          gb
            , gl_code_combinations cc
            WHERE
              cc.code_combination_id = gb.code_combination_id
              AND gb.actual_flag     = 'A'
              AND gb.period_name     = NVL (:p_period, gb.period_name)
              AND cc.segment1        =NVL(:p_company,cc.segment1)
              AND cc.summary_flag    = 'N'
              AND cc.segment3        ='1301'
            GROUP BY
              TO_CHAR (gb.period_name)
            , TO_CHAR (cc.segment2)
            , TO_CHAR (cc.segment3)
          )
        WHERE
          1=1
        GROUP BY
          cube(entity,location)
      )
      pivot ( SUM(balance) FOR location IN ( '000' "LOC 000"
                                          , '110' "LOC 110"
                                          , '120' "LOC 120"
                                          , '130' "LOC 130"
                                          , '210' "LOC 210"
                                          , '220' "LOC 220"
                                          , '230' "LOC 230"
                                          , '240' "LOC 240"
                                          , '250' "LOC 250"
                                          , '260' "LOC 260"
                                          , '270' "LOC 270"
                                          , '280' "LOC 280"
                                          , '290' "LOC 290"
                                          , '310' "LOC 310"
                                          , '510' "LOC 510"
                                          , '520' "LOC 520"
                                          , '530' "LOC 530"
                                          , '710' "LOC 710"
                                          , 'TOTAL' "GRAND TOTAL") ) piv
  )
  q
WHERE
  1          =1
  AND entity!='TOTAL'