-- ============================================================
-- REPORT  : Balances Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SET_LEDGERS, GL_BALANCES, GL_CODE_COMBINATIONS, GL_DAILY_RATES, GL_LEDGERS, GL_PERIOD_STATUSES
-- PARAMS  : :P_LEDGER, :P_PERIOD_FROM, :P_PERIOD_TO, :P_RATE_DATE, :P_RATE_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 24.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : balances, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH ledger_data AS
     (
       SELECT
         /*+ MATERIALIZE */
         DISTINCT gl.ledger_id
         , gl.name
         , gl.currency_code
         , gl.chart_of_accounts_id
         , gl.period_set_name
         , gl.accounted_period_type
         , gl.ledger_category_code
       FROM
         gl_ledgers                    gl
         , gl_access_set_ledgers       gasl
         , fun_user_role_data_asgnmnts urda
       WHERE
         1=1
       AND (
           gl.ledger_id IN (:p_ledger)
           OR 'All'     IN (:p_ledger || 'All') )
       AND GL.OBJECT_TYPE_CODE = 'L'
       AND urda.active_flag    = 'Y'
       AND urda.user_guid      = FND_GLOBAL.USER_GUID
       AND (
           gasl.access_set_id = urda.access_set_id
           OR gasl.ledger_id  = urda.ledger_id)
       AND gl.ledger_id = gasl.ledger_id )
     , effective_period_from AS
     (
       SELECT DISTINCT
         effective_period_num
         , start_date
         , gps.ledger_id
       FROM
         gl_period_statuses gps
         , ledger_data
       WHERE
         application_id  = 101
       AND gps.ledger_id = ledger_data.ledger_id
       AND period_name   = :p_period_from )
     , effective_period_to AS
     (
       SELECT DISTINCT
         effective_period_num
         , end_date
         , gps.ledger_id
       FROM
         gl_period_statuses gps
         , ledger_data
       WHERE
         application_id  = 101
       AND gps.ledger_id = ledger_data.ledger_id
       AND period_name   = :p_period_to )
     , periods_data AS
     (
       SELECT DISTINCT
         gps.period_name
       FROM
         gl_period_statuses gps
         , ledger_data
         , effective_period_from epf
         , effective_period_to   ept
       WHERE
         gps.ledger_id           = ledger_data.ledger_id
       AND ledger_data.ledger_id = epf.ledger_id
       AND ledger_data.ledger_id = ept.ledger_id
       AND gps.effective_period_num BETWEEN epf.effective_period_num AND ept.effective_period_num
       AND application_id = 101 )
     , EXCHANGE_RATE_QRY AS
     (
       SELECT
         GDR.CONVERSION_RATE
         , GDR.FROM_CURRENCY
         , GDR.TO_CURRENCY
         , GDR.CONVERSION_DATE
         , GDR.CONVERSION_TYPE
       FROM
         GL_DAILY_RATES GDR
       WHERE
         1                                                                 =1
       AND TO_DATE(TO_CHAR(GDR.CONVERSION_DATE, 'MM-DD-YYYY'),'MM-DD-YYYY')= :P_RATE_DATE
       AND CONVERSION_TYPE                                                 = :P_RATE_TYPE )
select
  ledger_data.name            as ledger_name
  , gcc.segment1              as LE
  , gcc.segment2              as LMF
  , gcc.segment3              as NATURAL_ACCOUNT
  , gb.CURRENCY_CODE          balance_cur
  , ledger_data.currency_code as ledger_cur
  , SUM(
    case
    when
      GB.period_name = :p_period_from
    THEN
      (nvl(GB.BEGIN_BALANCE_DR,0)-nvl(GB.BEGIN_BALANCE_CR,0) )
    ELSE
      0
    END )                                                 BEG_BALANCE
  , SUM(nvl(GB.PERIOD_NET_DR,0)-nvl(GB.PERIOD_NET_CR,0) ) PERIOD_ACTIVITY
  , (SUM(
    case
    when
      GB.period_name = :p_period_from
    THEN
      (nvl(GB.BEGIN_BALANCE_DR,0)-nvl(GB.BEGIN_BALANCE_CR,0) )
    ELSE
      0
    END ) + SUM(nvl(GB.PERIOD_NET_DR,0)-nvl(GB.PERIOD_NET_CR,0) ) ) ENDING_BALANCE
  , SUM(
    case
    when
      GB.period_name = :p_period_from
    THEN
      (nvl(GB.BEGIN_BALANCE_DR,0)-nvl(GB.BEGIN_BALANCE_CR,0))
    ELSE
      0
    END ) * NVL(
  (
    SELECT
      CONVERSION_RATE
    FROM
      EXCHANGE_RATE_QRY
    WHERE
      FROM_CURRENCY = gb.currency_code
    AND TO_CURRENCY ='USD'),1) BEG_BALANCE_USD
  , (SUM(
    case
    when
      GB.period_name = :p_period_from
    THEN
      (nvl(GB.BEGIN_BALANCE_DR,0)-nvl(GB.BEGIN_BALANCE_CR,0))
    ELSE
      0
    END ) + SUM(nvl(GB.PERIOD_NET_DR,0)-nvl(GB.PERIOD_NET_CR,0) ) ) * NVL(
  (
    SELECT
      CONVERSION_RATE
    FROM
      EXCHANGE_RATE_QRY
    WHERE
      FROM_CURRENCY = gb.currency_code
    AND TO_CURRENCY ='USD'),1) ENDING_BALANCE_USD
from
  GL_BALANCES            GB
  , GL_CODE_COMBINATIONS GCC
  , periods_data
  , ledger_data
where
  1                        =1
and gb.CODE_COMBINATION_ID = GCC.CODE_COMBINATION_ID
and gb.PERIOD_NAME         = periods_data.period_name
and gb.ledger_id           = ledger_data.ledger_id
and gb.CURRENCY_CODE       = ledger_data.currency_code
AND gb.actual_flag         = 'A'
group BY
  ledger_data.name
  , gcc.segment1
  , gcc.segment2
  , gcc.segment3
  , gb.CURRENCY_CODE
  , ledger_data.currency_code