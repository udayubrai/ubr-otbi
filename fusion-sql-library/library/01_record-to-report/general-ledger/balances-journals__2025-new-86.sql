-- ============================================================
-- REPORT  : Balances Journals (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FND_LOOKUP_VALUES_VL, GL_BALANCES, GL_CODE_COMBINATIONS, GL_JE_HEADERS, GL_JE_LINES, GL_LEDGERS_ALL_V, GL_PERIOD_STATUSES, GL_PERIODS, XLE_ENTITY_PROFILES
-- PARAMS  : :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 86@2024-09-18_204225 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : balances, journals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  'SFC Fusion GL' as JOURNAL_BATCH_NAME
  , 'PTD Balance for the month of  '||GL_BALANCES.PERIOD_NAME BATCH_DESCRIPTION
  , 'Actual' BALANCE_TYPE
  , GL_BALANCES.PERIOD_NAME ACCOUNTING_PERIOD
  , 'SFC Fusion' SOURCE
  , 'SFC Fusion'||'-'||
  (
    select
      meaning
    from
      fnd_lookup_values_vl
    where
      lookup_type  ='SFC_COM_VALUE'
    and lookup_code=GL_CODE_COMBINATIONS.segment1) JOURNAL_NAME
  , (
    select
      meaning
    from
      fnd_lookup_values_vl
    where
      lookup_type  ='SFC_LEDGER_NAME'
    and lookup_code=GL_LEDGERS_ALL_V.LEDGER_NAME) LEDGER
  , TO_CHAR (GL_PERIODS.end_date, 'YYYY-MM-DD') ACCOUNTING_DATE
  , 'Monthly Balances' CATEGORY
  , GL_BALANCES.CURRENCY_CODE CURRENCY
  , (
    select
      meaning
    from
      fnd_lookup_values_vl
    where
      lookup_type  ='SFC_COM_VALUE'
    and lookup_code=GL_CODE_COMBINATIONS.segment1)COMPANY
  , (
    select
      (substr(meaning,1,instr(meaning,'.',1)-1))
    from
      fnd_lookup_values_vl
    where
      lookup_type  ='SFC_COST_CENTER_VALUE'
    and lookup_code=GL_CODE_COMBINATIONS.segment2) COST_CENTER
  , (
    SELECT
      regexp_substr(meaning, '[^.]+', 1, 1)
    from
      fnd_lookup_values_vl
    where
      lookup_type  ='SFC_ACCOUNT_VALUE'
    and lookup_code=GL_CODE_COMBINATIONS.segment3)MAIN_ACCOUNT
  , (
    SELECT
      regexp_substr(meaning, '[^.]+', 1, 2)
    from
      fnd_lookup_values_vl
    where
      lookup_type  ='SFC_ACCOUNT_VALUE'
    and lookup_code=GL_CODE_COMBINATIONS.segment3)SUB_ACCOUNT
  , '000' PROJECT
  , '00' REGION
  , GL_BALANCES.PERIOD_NET_DR ENTERED_DEBIT
  , GL_BALANCES.PERIOD_NET_CR ENTERED_CREDIT
  , null LINE_DESCRIPTION
  , GL_PERIOD_STATUSES.CLOSING_STATUS
  , GL_BALANCES.PERIOD_NAME ||':'||
  (
    select distinct
      XLE_ENTITY_PROFILES.NAME
    from
      XLE_ENTITY_PROFILES XLE_ENTITY_PROFILES
      , GL_JE_HEADERS GL_JE_HEADERS
      , GL_JE_LINES GL_JE_LINES
    where
      GL_JE_LINES.CODE_COMBINATION_ID       = GL_CODE_COMBINATIONS.CODE_COMBINATION_ID
    and GL_JE_LINES.JE_HEADER_ID            = GL_JE_HEADERS.JE_HEADER_ID
    and XLE_ENTITY_PROFILES.LEGAL_ENTITY_ID = GL_JE_HEADERS.LEGAL_ENTITY_ID
      --and GL_JE_LINES.PERIOD_NAME = GL_BALANCES.PERIOD_NAME
    and GL_JE_LINES.LEDGER_ID = GL_BALANCES.LEDGER_ID )||':'||GL_CODE_COMBINATIONS.CODE_COMBINATION_ID ||':'||GL_BALANCES.LAST_UPDATE_DATE UNIQID
  , (GL_CODE_COMBINATIONS.SEGMENT1||'.'||GL_CODE_COMBINATIONS.SEGMENT2||'.'||GL_CODE_COMBINATIONS.SEGMENT3||'.'||GL_CODE_COMBINATIONS.SEGMENT4||'.'||GL_CODE_COMBINATIONS.SEGMENT5||'.'||GL_CODE_COMBINATIONS.SEGMENT6||'.'||GL_CODE_COMBINATIONS.SEGMENT7) AS FUSION_SEGS
from
  GL_PERIODS GL_PERIODS
  , GL_CODE_COMBINATIONS GL_CODE_COMBINATIONS
  , GL_LEDGERS_ALL_V GL_LEDGERS_ALL_V
  , GL_BALANCES GL_BALANCES
  , GL_PERIOD_STATUSES GL_PERIOD_STATUSES
  --GL_JE_HEADERS GL_JE_HEADERS,
  --GL_JE_LINES GL_JE_LINES,
  --XLE_ENTITY_PROFILES XLE_ENTITY_PROFILES
where
  GL_BALANCES.LEDGER_ID            =GL_LEDGERS_ALL_V.LEDGER_ID
and GL_BALANCES.CODE_COMBINATION_ID=GL_CODE_COMBINATIONS.CODE_COMBINATION_ID
and GL_BALANCES.PERIOD_NAME        =GL_PERIODS.PERIOD_NAME
and GL_PERIODS.PERIOD_SET_NAME     ='SFC Calendar'
and GL_LEDGERS_ALL_V.LEDGER_NAME IN
  (
    select
      lookup_code
    from
      fnd_lookup_values_vl
    where
      lookup_type  ='SFC_LEDGER_NAME'
    and lookup_code=GL_LEDGERS_ALL_V.LEDGER_NAME)
and GL_PERIODS.PERIOD_NAME=:p_period
and GL_PERIOD_STATUSES.PERIOD_NAME = GL_PERIODS.PERIOD_NAME
and GL_BALANCES.PERIOD_NAME        =GL_PERIOD_STATUSES.PERIOD_NAME
and GL_BALANCES.LEDGER_ID          =GL_PERIOD_STATUSES.LEDGER_ID
and GL_LEDGERS_ALL_V.LEDGER_ID     = GL_PERIOD_STATUSES.LEDGER_ID
and GL_PERIOD_STATUSES.PERIOD_TYPE = GL_BALANCES.PERIOD_TYPE
and GL_PERIOD_STATUSES.PERIOD_NUM  = GL_BALANCES.PERIOD_NUM
  --and GL_JE_LINES.CODE_COMBINATION_ID = GL_CODE_COMBINATIONS.CODE_COMBINATION_ID
  --and GL_BALANCES.CODE_COMBINATION_ID = GL_JE_LINES.CODE_COMBINATION_ID
  --and GL_JE_LINES.JE_HEADER_ID = GL_JE_HEADERS.JE_HEADER_ID
  --and GL_JE_HEADERS.LEGAL_ENTITY_ID = XLE_ENTITY_PROFILES.LEGAL_ENTITY_ID
and GL_PERIOD_STATUSES.application_id = 101
and GL_BALANCES.CURRENCY_CODE         ='SAR'
and gl_code_combinations.segment3     ='811201'