-- ============================================================
-- REPORT  : Accounting Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_TRIAL_BALANCES, GL_CODE_COMBINATIONS, GL_LEDGERS
-- PARAMS  : :P_AS_OF_DATE, :P_LEDGER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 65.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select distinct 
  NVL(ENTERED_CR,0)-NVL(ENTERED_DR,0)-nvl(invoice_amount,0) total
, segment1
, segment2
, segment5
, ledger_name
, currency_code
, combination_id
from
  (
    select 
      sum(APT.ENTERED_CR)     ENTERED_CR
    , sum(APT.ENTERED_DR)     ENTERED_DR
    , APT.code_combination_id combination_id
    , GL.segment1
    , GL.segment2
    , GL.segment5
    , ledger.name ledger_name
    , ledger.currency_code
	, aida.invoice_amount
    from
      AP_TRIAL_BALANCES    APT
    , GL_CODE_COMBINATIONS GL
    , GL_LEDGERS           ledger
	, (
        SELECT
          SUM(d.amount) invoice_amount
        , d.invoice_id
        FROM
          ap_invoice_distributions_all d
		  ,AP_TRIAL_BALANCES    APTA
        WHERE
          d.accounting_date <= :p_as_of_date
          and d.POSTED_FLAG  ='Y'
		  and d.invoice_id = APTA.invoice_id
		  and APTA.ledger_id        =(:P_ledger)
        GROUP BY
          d.invoice_id
      )
      aida
    WHERE
      APT.code_combination_id  =gl.code_combination_id
      and APT.ledger_id        =ledger.ledger_id
      and GL.segment1          = '200'
      and GL.segment2          = '230010'
      and GL.segment5          = '000'
      and APT.accounting_date <= :p_as_of_date
      and APT.ledger_id        =(:P_ledger)
	  and aida.invoice_id = APT.invoice_id
    group by
      APT.code_combination_id
    , ledger.currency_code
    , ledger.name
    , GL.segment1
    , GL.segment2
    , GL.segment5
	, aida.invoice_amount
  )
WHERE
  NVL(ENTERED_CR,0)-NVL(ENTERED_DR,0) - nvl(invoice_amount,0) <>0
-- ORDER BY
  -- SEGMENT1
-- , SEGMENT2
-- , SEGMENT5
  -- 200.230022.0000.0000.000.0000.0000
  -- group by combination_id