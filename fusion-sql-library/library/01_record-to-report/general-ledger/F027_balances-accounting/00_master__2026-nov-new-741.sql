-- ============================================================
-- REPORT  : Balances Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FND_LOOKUP_VALUES_VL, GL_BALANCES, GL_CODE_COMBINATIONS, GL_JE_HEADERS, GL_JE_LINES, GL_LEDGERS, GL_PERIOD_STATUSES, XLE_ENTITY_PROFILES
-- PARAMS  : :P_ACCOUNT, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 741.sql (last saved 2026-11-25)
-- FAMILY  : F027 (master)
-- TAGS    : balances, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With Balances as
     (
              select 
                       sum(gl.ENTERED_DR)  ENTERED_DR
                     , sum(gl.ENTERED_CR)  ENTERED_CR
                     , sum(gl.ACCOUNTED_DR)period_net_dr
                     , sum(gl.ACCOUNTED_CR)period_net_cr
                     , gl.CODE_COMBINATION_ID
                     , gl.LEDGER_ID
                     , gl.PERIOD_NAME
                     , gl.currency_code
              from
                       GL_JE_LINES          gl
                     , gl_code_combinations gcc
              where
                       1                          =1
                       and gl.CODE_COMBINATION_ID = gcc.CODE_COMBINATION_ID
                       -- and gcc.SEGMENT3 =:p_ACCOUNT
                       and gl.PERIOD_NAME =:p_period
                       and gl.STATUS      ='P'
                       AND
                       (
                                gcc.SEGMENT3 IN (:p_ACCOUNT)
                                OR Coalesce(:p_ACCOUNT, NULL) IS NULL
                       )
              group by
                       gl.CODE_COMBINATION_ID
                     , gl.LEDGER_ID
                     , gl.PERIOD_NAME
                     , gl.currency_code
     )
select
         A.JOURNAL_BATCH_NAME
       , A.BATCH_DESCRIPTION
       , A.BALANCE_TYPE
       , A.ACCOUNTING_PERIOD
       , A.SOURCE
       , A.JOURNAL_NAME
       , A.LEDGER
       , A.ACCOUNTING_DATE
       , A.CATEGORY
       , A.CURRENCY
       , A.COMPANY
       , A.COST_CENTER
       , A.MAIN_ACCOUNT
       , A.SUB_ACCOUNT
       , A.PROJECT
       , A.REGION
       -- , A.ENTERED_DEBIT
       -- , A.ENTERED_CREDIT
       , A.LINE_DESCRIPTION
       , A.CLOSING_STATUS
       , A.UNIQID
       , A.SEGMENT1
       , A.SEGMENT2
       , A.SEGMENT3
       , A.SEGMENT4
       , A.SEGMENT5
       , A.SEGMENT6
       , A.SEGMENT7
       , A.SEGMENT8
       , A.SEGMENT9
       , A.FUSION_SEGS
       -- , A.period_net_cr
       -- , A.period_net_dr
       , A.period_net_cr_1
       , A.period_net_dr_1
       , A.Begin_Balances
       , A.End_bal
         -- , sum(a.begin_balance_dr - a.begin_balance_cr)                                         Begin_Balances
         -- , sum((a.begin_balance_dr - a.begin_balance_cr) + (a.period_net_dr_1 - a.period_net_cr_1))  End_bal
         -- , round((sum(a.begin_balance_dr - a.begin_balance_cr) * A.Conversion_rate),2)                                          Begin_Balances
         -- , round((sum((a.begin_balance_dr - a.begin_balance_cr) + (a.period_net_dr_1 - a.period_net_cr_1)) * A.Conversion_rate),2)  End_bal
       ,(A.COMPANY
                  ||'.'
                  ||A.COST_CENTER
                  ||'.'
                  ||A.MAIN_ACCOUNT
                  ||'.'
                  ||A.SUB_ACCOUNT
                  ||'.'
                  ||A.PROJECT
                  ||'.'
                  ||A.REGION)Oracle_EBs
       , A.Amount
       
from
         (
                select
                       'SFC Fusion GL' as JOURNAL_BATCH_NAME
                     , 'PTD Balance for the month of '
                              ||GL_BALANCES.PERIOD_NAME BATCH_DESCRIPTION
                     , 'Actual'                         BALANCE_TYPE
                     , GL_BALANCES.PERIOD_NAME          ACCOUNTING_PERIOD
                     , 'SFC Fusion'                     SOURCE
                     , 'SFC Fusion'
                              ||'-'
                              ||
                       (
                              select
                                     meaning
                              from
                                     fnd_lookup_values_vl
                              where
                                     lookup_type    ='SFC_COM_VALUE'
                                     and lookup_code=GL_CODE_COMBINATIONS.segment1
                       )
                                                                           JOURNAL_NAME
                     , GL_LEDGERS_ALL_V.NAME                               LEDGER
                     , TO_CHAR (GL_PERIOD_STATUSES.end_date, 'YYYY-MM-DD') ACCOUNTING_DATE
                     , 'Monthly Balances'                                  CATEGORY
                     , GL_BALANCES.CURRENCY_CODE                           CURRENCY
                     , (
                              select
                                     meaning
                              from
                                     fnd_lookup_values_vl
                              where
                                     lookup_type    ='SFC_COM_VALUE'
                                     and lookup_code=GL_CODE_COMBINATIONS.segment1
                       )
                       COMPANY
                     , (
                              select
                                     (substr(meaning,1,instr(meaning,'.',1)-1))
                              from
                                     fnd_lookup_values_vl
                              where
                                     lookup_type    ='SFC_COST_CENTER_VALUE'
                                     and lookup_code=GL_CODE_COMBINATIONS.segment2
                       )
                       COST_CENTER
                     , (
                              SELECT
                                     regexp_substr(meaning, '[^.]+', 1, 1)
                              from
                                     fnd_lookup_values_vl
                              where
                                     lookup_type    ='SFC_ACCOUNT_VALUE'
                                     and lookup_code=GL_CODE_COMBINATIONS.segment3
                       )
                       MAIN_ACCOUNT
                     , (
                              SELECT
                                     regexp_substr(meaning, '[^.]+', 1, 2)
                              from
                                     fnd_lookup_values_vl
                              where
                                     lookup_type    ='SFC_ACCOUNT_VALUE'
                                     and lookup_code=GL_CODE_COMBINATIONS.segment3
                       )
                                     SUB_ACCOUNT
                     , '000'         PROJECT
                     , '00'          REGION
                     -- , BL.ENTERED_DR ENTERED_DEBIT
                     -- , BL.ENTERED_CR ENTERED_CREDIT
                       -- , GL_BALANCES.PERIOD_NET_DR ENTERED_DEBIT
                       -- , GL_BALANCES.PERIOD_NET_CR ENTERED_CREDIT
                     , null LINE_DESCRIPTION
                     , GL_PERIOD_STATUSES.CLOSING_STATUS
                     , GL_BALANCES.PERIOD_NAME
                              ||':'
                              ||
                       (
                              select distinct
                                     XLE_ENTITY_PROFILES.NAME
                              from
                                     XLE_ENTITY_PROFILES XLE_ENTITY_PROFILES
                                   , GL_JE_HEADERS       GL_JE_HEADERS
                                   , GL_JE_LINES         GL_JE_LINES
                              where
                                     GL_JE_LINES.CODE_COMBINATION_ID         = GL_CODE_COMBINATIONS.CODE_COMBINATION_ID
                                     and GL_JE_LINES.JE_HEADER_ID            = GL_JE_HEADERS.JE_HEADER_ID
                                     and XLE_ENTITY_PROFILES.LEGAL_ENTITY_ID = GL_JE_HEADERS.LEGAL_ENTITY_ID
                                     and GL_JE_LINES.LEDGER_ID               = GL_BALANCES.LEDGER_ID
                       )
                              ||':'
                              ||GL_CODE_COMBINATIONS.CODE_COMBINATION_ID
                              ||':'
                              ||GL_BALANCES.LAST_UPDATE_DATE UNIQID
                     , GL_CODE_COMBINATIONS.SEGMENT1
                     , GL_CODE_COMBINATIONS.SEGMENT2
                     , GL_CODE_COMBINATIONS.SEGMENT3
                     , GL_CODE_COMBINATIONS.SEGMENT4
                     , GL_CODE_COMBINATIONS.SEGMENT5
                     , GL_CODE_COMBINATIONS.SEGMENT6
                     , GL_CODE_COMBINATIONS.SEGMENT7
                     , GL_CODE_COMBINATIONS.SEGMENT8
                     , GL_CODE_COMBINATIONS.SEGMENT9
                     , (GL_CODE_COMBINATIONS.SEGMENT1
                              ||'.'
                              ||GL_CODE_COMBINATIONS.SEGMENT2
                              ||'.'
                              ||GL_CODE_COMBINATIONS.SEGMENT3
                              ||'.'
                              ||GL_CODE_COMBINATIONS.SEGMENT4
                              ||'.'
                              ||GL_CODE_COMBINATIONS.SEGMENT5
                              ||'.'
                              ||GL_CODE_COMBINATIONS.SEGMENT6
                              ||'.'
                              ||GL_CODE_COMBINATIONS.SEGMENT7
                              ||'.'
                              ||GL_CODE_COMBINATIONS.SEGMENT8
                              ||'.'
                              ||GL_CODE_COMBINATIONS.SEGMENT9) AS FUSION_SEGS
                     , NVL(GL_BALANCES.begin_balance_dr,0)        begin_balance_dr
                     , NVL(GL_BALANCES.begin_balance_cr,0)        begin_balance_cr
                     -- , NVL(BL.period_net_dr,0)                    period_net_dr
                     -- , NVL(BL.period_net_cr,0)                    period_net_cr
                     , NVL(GL_BALANCES.period_net_dr,0)           period_net_dr_1
                     , NVL(GL_BALANCES.period_net_cr,0)           period_net_cr_1
                     , (
                              select
                                     PERIOD_NET_DR
                              from
                                     GL_BALANCES GB
                              where
                                     1                         =1
                                     AND GB.CURRENCY_CODE     <>'SAR'
                                     and GB.LEDGER_ID          =GL_LEDGERS_ALL_V.LEDGER_ID
                                     and GB.CODE_COMBINATION_ID=GL_CODE_COMBINATIONS.CODE_COMBINATION_ID
                                     and GB.PERIOD_NAME        =GL_PERIOD_STATUSES.PERIOD_NAME
                                     and rownum                =1
                       )
                                           Amount
                     -- , BL.CURRENCY_CODE as LOCAL_CURRENCY
                     , (
                              select
                                     sum((a.begin_balance_dr - a.begin_balance_cr) + (a.period_net_dr - a.period_net_cr))
                              from
                                     GL_BALANCES A
                              where
                                     1                         =1
                                     and currency_code         = 'SAR'
                                     and A.CODE_COMBINATION_ID = GL_CODE_COMBINATIONS.CODE_COMBINATION_ID
                                     and A.PERIOD_NAME         =:p_period
                                     and A.LEDGER_ID           =GL_LEDGERS_ALL_V.LEDGER_ID
                       )
                       End_bal
                     , (
                              select
                                     sum(A.begin_balance_dr - A.begin_balance_cr)
                              from
                                     GL_BALANCES A
                              where
                                     1                         =1
                                     and currency_code         = 'SAR'
                                     and A.CODE_COMBINATION_ID = GL_CODE_COMBINATIONS.CODE_COMBINATION_ID
                                     and A.PERIOD_NAME         =:p_period
                                     and A.LEDGER_ID           =GL_LEDGERS_ALL_V.LEDGER_ID
                       )
                       Begin_Balances
                       -- , NVL(SUM(NVL(GL_BALANCES.begin_balance_dr,0) - (NVL(GL_BALANCES.begin_balance_cr,0)) + (NVL(GL_BALANCES.period_net_dr,0) - NVL(GL_BALANCES.period_net_cr,0))),0) egp_end_bal
                       -- ,  NVL(SUM(NVL(GL_BALANCES.begin_balance_dr,0) - NVL(GL_BALANCES.begin_balance_cr,0)),0) beg_balance
                from
                       -- GL_PERIODS           GL_PERIODS
                       GL_CODE_COMBINATIONS GL_CODE_COMBINATIONS
                     , GL_LEDGERS           GL_LEDGERS_ALL_V
                     , GL_BALANCES          GL_BALANCES
                     , GL_PERIOD_STATUSES   GL_PERIOD_STATUSES
                     -- , Balances             BL
                where
                       1=1
                       -- and  GL_BALANCES.LEDGER_ID  = BL.LEDGER_ID
                       -- and GL_BALANCES.currency_code      = bl.currency_code(+)
                       -- and GL_BALANCES.CODE_COMBINATION_ID=BL.CODE_COMBINATION_ID(+)
                       -- and GL_BALANCES.PERIOD_NAME        =BL.PERIOD_NAME(+)
                       and GL_BALANCES.LEDGER_ID          =GL_LEDGERS_ALL_V.LEDGER_ID
                       and GL_BALANCES.CODE_COMBINATION_ID=GL_CODE_COMBINATIONS.CODE_COMBINATION_ID
                       -- and GL_LEDGERS_ALL_V.NAME IN
                       -- (
                              -- select
                                     -- lookup_code
                              -- from
                                     -- fnd_lookup_values_vl
                              -- where
                                     -- lookup_type    ='SFC_LEDGER_NAME'
                                     -- and lookup_code=GL_LEDGERS_ALL_V.NAME
                       -- )
                       and GL_PERIOD_STATUSES.PERIOD_NAME =:p_period
                       -- and GL_PERIOD_STATUSES.PERIOD_NAME  = GL_PERIODS.PERIOD_NAME
                       and GL_BALANCES.PERIOD_NAME           =GL_PERIOD_STATUSES.PERIOD_NAME
                       and GL_BALANCES.LEDGER_ID             =GL_PERIOD_STATUSES.LEDGER_ID
                       and GL_LEDGERS_ALL_V.LEDGER_ID        = GL_PERIOD_STATUSES.LEDGER_ID
                       and GL_PERIOD_STATUSES.PERIOD_TYPE    = GL_BALANCES.PERIOD_TYPE
                       and GL_PERIOD_STATUSES.PERIOD_NUM     = GL_BALANCES.PERIOD_NUM
                       -- and GL_PERIOD_STATUSES.application_id = 101
                       and GL_LEDGERS_ALL_V.LEDGER_ID        = GL_PERIOD_STATUSES.LEDGER_ID
					   -- AND GL_BALANCES.TRANSLATED_FLAG is null
					   -- and GL_CODE_COMBINATIONS.SEGMENT3='762001'
                       -- and GL_BALANCES.CURRENCY_CODE         ='SAR'
         )
         A
where
         1 =1
         -- and A.SEGMENT3='762001'
		 and a.segment1='151'
		 -- and a.segment4='15905'
        
GROUP BY
         A.JOURNAL_BATCH_NAME
       , A.BATCH_DESCRIPTION
       , A.BALANCE_TYPE
       , A.ACCOUNTING_PERIOD
       , A.SOURCE
       , A.JOURNAL_NAME
       , A.LEDGER
       , A.ACCOUNTING_DATE
       , A.CATEGORY
       , A.CURRENCY
       , A.COMPANY
       , A.COST_CENTER
       , A.MAIN_ACCOUNT
       , A.SUB_ACCOUNT
       , A.PROJECT
       , A.REGION
       -- , A.ENTERED_DEBIT
       -- , A.ENTERED_CREDIT
       , A.LINE_DESCRIPTION
       , A.CLOSING_STATUS
       , A.UNIQID
       , A.SEGMENT1
       , A.SEGMENT2
       , A.SEGMENT3
       , A.SEGMENT4
       , A.SEGMENT5
       , A.SEGMENT6
       , A.SEGMENT7
       , A.SEGMENT8
       , A.SEGMENT9
       , A.FUSION_SEGS
       -- , A.period_net_cr
       -- , A.period_net_dr
       , A.period_net_cr_1
       , A.period_net_dr_1
       , A.Begin_Balances
       , A.End_bal
       , A.Amount
       