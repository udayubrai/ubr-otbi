-- ============================================================
-- REPORT  : Invoices Payments (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_LOOKUP_CODES, AP_PAYMENT_SCHEDULES_ALL, GL_CODE_COMBINATIONS, GL_DATE, GL_IMPORT_REFERENCES, GL_LEDGERS, HR_OPERATING_UNITS, HZ_PARTIES, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_AS_OF_DATE, :P_LEDGER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 579.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : invoices, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  Rec_Accout
, SUM(amt_due_remaining) total_balance
, led_currcode
, bu_name
, ledger
from
  (
    SELECT
      supp.party_name vendor_name
    , aia.invoice_id
    , aia.invoice_num invoice_number
    , aia.invoice_currency_code
    , aia.payment_currency_code
    , aia.payment_status_flag
    , aia.invoice_type_lookup_code                                                                                     invoice_type
    , aia.invoice_date                                                                                                 invoice_date
    , aia.gl_date                                                                                                      gl_date
    , ps.due_date                                                                                                      due_date
    , ceil(TO_DATE(TO_CHAR(:p_as_of_date, 'DD-MON-RRRR'), 'DD-MON-RRRR') - ps.due_date)                                past_due_days
    , nvl(aia.exchange_rate, 1)                                                                                        exchange_rate
    , ( ( nvl(aida.invoice_amount, aia.invoice_amount) - nvl(aipa.invoice_amt_paid, 0) ) * nvl(aia.exchange_rate, 1) ) amt_due_remaining
    , ps.amount_remaining
    , aia.amount_paid
    , aia.invoice_amount
    , nvl (
            (
              SELECT
                gcc.segment1   ||
                '.'            ||
                  gcc.segment2 ||
                '.'            ||
                  gcc.segment3 ||
                '.'            ||
                  gcc.segment4 ||
                '.'            ||
                  gcc.segment5 ||
                '.'            ||
                  gcc.segment6 ||
                '.'            ||
                  gcc.segment7 AS account
              FROM
                ap_invoices_all          aia
              , xla_transaction_entities XTE
              , xla_events               xev
              , xla_ae_headers           XAH
              , xla_ae_lines             XAL
              , GL_IMPORT_REFERENCES     gir
              , gl_code_combinations     gcc
              WHERE
                1                               =1
                AND rownum                      = 1
                AND aia.INVOICE_ID              = xte.source_id_int_1
                AND xev.entity_id               = xte.entity_id
                AND xah.entity_id               = xte.entity_id
                AND xah.event_id                = xev.event_id
                AND XAH.ae_header_id            = XAL.ae_header_id
                AND XAH.je_category_name        = 'Purchase Invoices'
                AND XAH.gl_transfer_status_code = 'Y'
                AND XAL.GL_SL_LINK_ID           = gir.GL_SL_LINK_ID
                AND gir.GL_SL_LINK_TABLE        = xal.GL_SL_LINK_TABLE
                -- AND xah.ledger_id                =  (:p_ledger)
                AND xah.ledger_id                = xal.ledger_id
                AND xal.code_combination_id      = gcc.code_combination_id
                AND xal.accounting_class_code    = 'LIABILITY'
                AND xal.currency_conversion_type = 'Corporate'
           )
           ,'NA' )     Rec_Accout
    , gl.CURRENCY_CODE led_currcode
    , hou.name         bu_name
    , gl.name          ledger
    FROM
      ap_invoices_all          aia
    , ap_payment_schedules_all ps
    , hz_parties               supp
    , ap_lookup_codes          alc
    , gl_ledgers               gl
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
      AND aia.org_id          = hou.organization_id
      AND aia.party_id        = supp.party_id
      AND alc.lookup_type (+) = 'INVOICE TYPE'
      AND alc.lookup_code (+) = aia.invoice_type_lookup_code
      AND aia.invoice_id      = aipa.invoice_id (+)
      AND aia.invoice_id      = aida.invoice_id (+)
      AND
      (
        nvl(aida.invoice_amount, aia.invoice_amount) - nvl(aipa.invoice_amt_paid, 0)
      )
      <> 0
      AND nvl (
                (
                  SELECT
                    MIN(d.accounting_date)
                  FROM
                    ap_invoice_distributions_all d
                  WHERE
                    d.invoice_id = aia.invoice_id
               )
               ,(aia.gl_date) ) <= ( :p_as_of_date )
      AND aia.set_of_books_id    = :p_ledger
  )
where
  Rec_Accout <> 'NA'
group by
  Rec_Accout
, led_currcode
, bu_name
, ledger