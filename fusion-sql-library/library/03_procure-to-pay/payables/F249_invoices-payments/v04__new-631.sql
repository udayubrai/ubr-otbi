-- ============================================================
-- REPORT  : Invoices Payments (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_LOOKUP_CODES, AP_PAYMENT_SCHEDULES_ALL, GL_CODE_COMBINATIONS, GL_DATE, GL_LEDGERS, HR_OPERATING_UNITS, HZ_PARTIES
-- PARAMS  : :P_AS_OF_DATE, :P_LEDGER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 631.sql (last saved 2025-07-28)
-- FAMILY  : F249 (variant)
-- TAGS    : invoices, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  -- Rec_Accout,
   -- bu_name,
   ledger  LEDGER_NAME
, segment1 ENTITY
,
   -- segment2 ,
   segment2 ACCOUNT
,
   -- segment4,
   segment5                       COST_CENTER
, ROUND(SUM(amt_due_remaining),2 )FUNCTIONAL_AMOUNT
, led_currcode                    FUNCTIONAL_CURRENCY
  -- vendor_name
from
  (
    SELECT
      supp.party_name vendor_name
    , aia.invoice_id
    , aia.invoice_num invoice_number
    , aia.invoice_currency_code
    , aia.payment_currency_code
    , aia.payment_status_flag
    , aia.invoice_type_lookup_code invoice_type
    , aia.invoice_date             invoice_date
    , aia.gl_date                  gl_date
    , ps.due_date                  due_date
    , aia.approval_status
    , ceil(TO_DATE(TO_CHAR(:p_as_of_date, 'DD-MON-RRRR'), 'DD-MON-RRRR') - ps.due_date)                                past_due_days
    , nvl(aia.exchange_rate, 1)                                                                                        exchange_rate
    , ( ( nvl(aida.invoice_amount, aia.invoice_amount) - nvl(aipa.invoice_amt_paid, 0) ) * nvl(aia.exchange_rate, 1) ) amt_due_remaining
    , ps.amount_remaining
    , aia.amount_paid
    , aia.invoice_amount
    , gcc.segment1
    , gcc.segment2
    , gcc.segment3
    , gcc.segment4
    , gcc.segment5
    ,
       -- AP_INVOICES_PKG.GET_POSTING_STATUS(aia.invoice_id) status,
       -- ‘P’, ‘Partial’,
       -- ‘N’, ‘Unaccounted’,
       -- ‘Y’, ‘Accounted’) status
      -- nvl((
      -- SELECT
      -- gcc.segment1
      -- || '.'
      -- ||gcc.segment2
      -- || '.'
      -- || gcc.segment3
      -- || '.'
      -- || gcc.segment4
      -- || '.'
      -- || gcc.segment5
      -- || '.'
      -- || gcc.segment6
      -- || '.'
      -- || gcc.segment7
      -- FROM
      -- xla_transaction_entities   xte,
       -- xla_events                 xev,
       -- xla_ae_headers             xah,
       -- xla_ae_lines               xal,
       -- gl_code_combinations       gcc
      -- WHERE
      -- 1 = 1
      -- AND ROWNUM = 1
      -- AND aia.invoice_id = xte.source_id_int_1
      -- AND xev.entity_id = xte.entity_id
      -- AND xah.event_id = xev.event_id
      -- AND xah.ae_header_id = xal.ae_header_id
      -- AND xah.je_category_name = 'Purchase Invoices'
      -- AND xah.gl_transfer_status_code = 'Y'
      -- AND xah.ledger_id = substr(:p_ledger, 1, 15)
      -- AND xah.ledger_id = (:p_ledger)
      -- AND xah.ledger_id = xal.ledger_id
      -- AND xal.accounting_class_code = 'LIABILITY'
      -- AND xal.code_combination_id = gcc.code_combination_id
      -- and gcc.segment1='200'
      -- and gcc.segment2='230010'
      -- and gcc.segment3='0000'
      -- and gcc.segment4='0000'
      -- and gcc.segment5='000'
      -- ),'NA')  Rec_Accout,
       gl.CURRENCY_CODE led_currcode
    , hou.name          bu_name
    , gl.name           ledger
    FROM
      ap_payment_schedules_all ps
    , ap_invoices_all          aia
    , hz_parties               supp
    , ap_lookup_codes          alc
    , gl_ledgers               gl
    , gl_code_combinations     gcc
    , hr_operating_units       hou
    , (
        SELECT
          SUM
            (
                (
                  CASE
                    when p.AMOUNT_INV_CURR is Null
                      then p.amount
                      else p.amount_inv_curr
                  end
                )
              + nvl(p.discount_taken, 0)
            )
          invoice_amt_paid
        , p.invoice_id
        FROM
          ap_invoice_payments_all p
        WHERE
          p.accounting_date <= :p_as_of_date
          and p.POSTED_FLAG  ='Y'
        GROUP BY
          p.invoice_id
      )
      aipa
    , (
        SELECT
          SUM(d.amount) invoice_amount
        , d.invoice_id
        FROM
          ap_invoice_distributions_all d
        WHERE
          d.accounting_date <= :p_as_of_date
          and d.POSTED_FLAG  ='Y'
        GROUP BY
          d.invoice_id
      )
      aida
    WHERE
      1                       = 1
      AND aia.invoice_id      = ps.invoice_id
      AND ps.payment_num      = '1'
      AND aia.set_of_books_id = gl.ledger_id
      AND aia.org_id          =hou.organization_id
      -- AND aia.set_of_books_id = gl.ledger_id
      --AND aia.org_id=hou.organization_id
      AND aia.party_id = supp.party_id
      --            AND aia.cancelled_by IS NULL
      AND alc.lookup_type (+) = 'INVOICE TYPE'
      AND alc.lookup_code (+) = aia.invoice_type_lookup_code
      --            AND aia.invoice_type_lookup_code != 'PREPAYMENT'
      AND aia.invoice_id                                                                = aipa.invoice_id (+)
      AND aia.invoice_id                                                                = aida.invoice_id (+)
      AND aia.accts_pay_code_combination_id                                             = gcc.code_combination_id
      AND nvl(aida.invoice_amount, aia.invoice_amount) - nvl(aipa.invoice_amt_paid, 0) != 0
      AND nvl(
               (
                 SELECT
                   MIN(d.accounting_date)
                 FROM
                   ap_invoice_distributions_all d
                 WHERE
                   d.invoice_id = aia.invoice_id
              )
              ,(aia.gl_date)) <= ( :p_as_of_date )
      AND aia.set_of_books_id  = :p_ledger
      -- and aia.approval_status='APPROVED'
      and AP_INVOICES_PKG.GET_POSTING_STATUS(aia.invoice_id) IN('Y'
                                                              ,'P')
      -- and supp.party_name = 'SELBA SA'
      -- and aia.INVOICE_CURRENCY_CODE='USD'
      and gcc.segment1='200'
      and gcc.segment2 in ('230010','230022')
      and gcc.segment3='0000'
      and gcc.segment4='0000'
      and gcc.segment5='000'
  )
  -- where
  -- Rec_Accout <> 'NA'
group by
  -- Rec_Accout,
   -- bu_name,
   ledger
, segment1
, segment2
,
   -- segment3,
   -- segment4,
   segment5
, led_currcode
  -- vendor_name
  -- order by
  -- vendor_name
  -- 2,388,322.54
  -- 2388322.53636075130304