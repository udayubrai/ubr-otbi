-- ============================================================
-- REPORT  : Balances Journals (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FND_LOOKUP_VALUES_VL, GL_BALANCES, GL_CODE_COMBINATIONS, GL_JE_HEADERS, GL_JE_LINES, GL_LEDGERS_ALL_V, GL_LEGAL_ENTITIES_BSVS, GL_PERIOD_STATUSES, GL_PERIODS, HR_OPERATING_UNITS, XLE_ENTITY_PROFILES
-- PARAMS  : :P_BU, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 87@2024-09-18_204939 (last saved 2025-07-28)
-- FAMILY  : F026 (master)
-- TAGS    : balances, journals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  *
from
  (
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
      /* , (
        SELECT
          GL_JE_HEADERS.USER_JE_CATEGORY_NAME
        FROM --xle_entity_profiles XLE_ENTITY_PROFILES,
          gl_je_headers GL_JE_HEADERS
          , gl_je_lines GL_JE_LINES
		  -- , GL_JE_CATEGORIES GJC
        WHERE
          gl_je_lines.code_combination_id = gl_code_combinations.code_combination_id
        AND gl_je_lines.je_header_id      = gl_je_headers.je_header_id
          -- AND xle_entity_profiles.legal_entity_id = gl_je_headers.legal_entity_id
        and GL_JE_LINES.PERIOD_NAME = GL_BALANCES.PERIOD_NAME
        AND gl_je_lines.ledger_id   = gl_balances.ledger_id
		-- AND GJC.JE_CATEGORY_NAME = GL_JE_HEADERS.JE_CATEGORY
        and (
            GL_JE_HEADERS.JE_SOURCE ='Manual'
          and JE_CATEGORY           ='300000068388826'
          or GL_JE_HEADERS.JE_SOURCE='AutoCopy'
          and JE_CATEGORY           ='300000068388826'
          or GL_JE_HEADERS.JE_SOURCE='Spreadsheet'
          and JE_CATEGORY           ='300000068388826')) JECAT */
		/*   , (
        SELECT
          GL_JE_HEADERS.JE_SOURCE
        FROM --xle_entity_profiles XLE_ENTITY_PROFILES,
          gl_je_headers GL_JE_HEADERS
          , gl_je_lines GL_JE_LINES
        WHERE
          gl_je_lines.code_combination_id = gl_code_combinations.code_combination_id
        AND gl_je_lines.je_header_id      = gl_je_headers.je_header_id
          -- AND xle_entity_profiles.legal_entity_id = gl_je_headers.legal_entity_id
        and GL_JE_LINES.PERIOD_NAME = GL_BALANCES.PERIOD_NAME
        AND gl_je_lines.ledger_id   = gl_balances.ledger_id
        and (
            GL_JE_HEADERS.JE_SOURCE ='Manual'
          and JE_CATEGORY           ='300000068388826'
          or GL_JE_HEADERS.JE_SOURCE='AutoCopy'
          and JE_CATEGORY           ='300000068388826'
          or GL_JE_HEADERS.JE_SOURCE='Spreadsheet'
          and JE_CATEGORY           ='300000068388826')) JE_SOURCE */
      , GL_PERIOD_STATUSES.CLOSING_STATUS Period_status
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
      , GL_LEGAL_ENTITIES_BSVS GLE
      , HR_OPERATING_UNITS HOU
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
    and GLE.flex_segment_value         =GL_CODE_COMBINATIONS.segment1
    and GLE.LEGAL_ENTITY_ID            =HOU.default_legal_context_id
    AND Trunc(Sysdate) Between Trunc(hou.date_from)
    and Trunc(hou.date_to)
    and HOU.name=:P_BU
	/*  and not EXISTS
	
	(SELECT
          1
        FROM --xle_entity_profiles XLE_ENTITY_PROFILES,
          gl_je_headers GL_JE_HEADERS
          , gl_je_lines GL_JE_LINES
        WHERE
          gl_je_lines.code_combination_id = gl_code_combinations.code_combination_id
        AND gl_je_lines.je_header_id      = gl_je_headers.je_header_id
          -- AND xle_entity_profiles.legal_entity_id = gl_je_headers.legal_entity_id
        and GL_JE_LINES.PERIOD_NAME = GL_BALANCES.PERIOD_NAME
        AND gl_je_lines.ledger_id   = gl_balances.ledger_id
        and 
          
           JE_CATEGORY           ='300000068388826'
          )  */
      --and GL_JE_LINES.CODE_COMBINATION_ID = GL_CODE_COMBINATIONS.CODE_COMBINATION_ID
      --and GL_BALANCES.CODE_COMBINATION_ID = GL_JE_LINES.CODE_COMBINATION_ID
      --and GL_JE_LINES.JE_HEADER_ID = GL_JE_HEADERS.JE_HEADER_ID
      --and GL_JE_HEADERS.LEGAL_ENTITY_ID = XLE_ENTITY_PROFILES.LEGAL_ENTITY_ID
    -- and GL_PERIOD_STATUSES.application_id = 101
      AND gl_code_combinations.segment3='811201'
    and GL_BALANCES.CURRENCY_CODE ='SAR'
	) T
-- where
  -- T.JECAT is null