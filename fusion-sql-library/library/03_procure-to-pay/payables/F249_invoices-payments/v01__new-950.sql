-- ============================================================
-- REPORT  : Invoices Payments (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_LOOKUP_CODES, AP_PAYMENT_SCHEDULES_ALL, GL_CODE_COMBINATIONS, GL_DATE, GL_LEDGERS, HR_OPERATING_UNITS, HZ_PARTIES
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 950.sql (last saved 2025-07-28)
-- FAMILY  : F249 (variant)
-- TAGS    : invoices, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         -- ledger                          LEDGER_NAME
         segment1                        ENTITY
       , segment2                        ACCOUNT
       , segment3                        COST_CENTER
       , segment5                        INTERCOMPANY
       , ROUND(SUM(amt_due_remaining),2 )FUNCTIONAL_AMOUNT
       , led_currcode                    FUNCTIONAL_CURRENCY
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
                     , gl.CURRENCY_CODE led_currcode
                     , hou.name         bu_name
                     , gl.name          ledger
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
                       1                                                                                 = 1
                       AND aia.invoice_id                                                                = ps.invoice_id
                       AND ps.payment_num                                                                = '1'
                       AND aia.set_of_books_id                                                           = gl.ledger_id
                       AND aia.org_id                                                                    =hou.organization_id
                       AND aia.party_id                                                                  = supp.party_id
                       AND alc.lookup_type (+)                                                           = 'INVOICE TYPE'
                       AND alc.lookup_code (+)                                                           = aia.invoice_type_lookup_code
                       AND aia.invoice_id                                                                = aipa.invoice_id (+)
                       AND aia.invoice_id                                                                = aida.invoice_id (+)
                       AND aia.accts_pay_code_combination_id                                             = gcc.code_combination_id
                       AND nvl(nvl(aida.invoice_amount, aia.invoice_amount),0) - nvl(aipa.invoice_amt_paid, 0) != 0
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
                       AND aia.set_of_books_id in
                       (
                              select
                                     ledger_id
                              from
                                     gl_ledgers
                              where
                                     -- name in (:p_ledger)
                                     name in ('METCO MX PL MXN', 'MT MEX PL MXN')
                       )
                       and AP_INVOICES_PKG.GET_POSTING_STATUS(aia.invoice_id) IN('Y'
                                                                               ,'P')
                       -- and gcc.segment1='200'
                       -- and gcc.segment2 in ('230010'
                       -- ,'230022')
                       -- and gcc.segment3='0000'
                       -- and gcc.segment4='0000'
                       -- and gcc.segment5='000'
         )
group by
         -- ledger
         segment1
       , segment2
       , segment3
       , segment5
       , led_currcode
         -- order by
         -- segment2