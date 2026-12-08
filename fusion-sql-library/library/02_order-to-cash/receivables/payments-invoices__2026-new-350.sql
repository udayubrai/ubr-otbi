-- ============================================================
-- REPORT  : Payments Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, FUN_ALL_BUSINESS_UNITS_V, RA_CUSTOMER_TRX_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 350.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : payments, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       *
FROM   (
                       SELECT distinct
                                       to_char(nvl(ps.amount_due_original,to_number(0)) , fnd_currency.get_format_mask(trx.invoice_currency_code,40))                                                                                                                                                                                  amount_due_original
                                     , to_char(nvl(ps.amount_applied,to_number(0)) , fnd_currency.get_format_mask(trx.invoice_currency_code,40))                                                                                                                                                                                       amount_applied
                                     , nvl(ps.amount_due_remaining,to_number(0))                                                                                                                                                                                                                                                       outstanding_balance
                                     , to_char(nvl(ps.amount_due_remaining,to_number(0)) , fnd_currency.get_format_mask(trx.invoice_currency_code,40))                                                                                                                                                                                 amount_due_remaining
                                     , to_char(nvl(ps.amount_applied,to_number(0)) - nvl(ps.amount_credited,to_number(0)) + nvl(ps.discount_taken_earned,to_number(0)) + nvl(ps.discount_taken_unearned,to_number(0)) + nvl(ps.receivables_charges_charged,to_number(0)) , fnd_currency.get_format_mask(trx.invoice_currency_code,40)) payments_and_credits
                                     , to_char(                                    - nvl(ps.amount_applied,to_number(0)), fnd_currency.get_format_mask(trx.invoice_currency_code,40))                                                                                                                                                  payments
                                     , to_char(nvl(ps.amount_credited,to_number(0)), fnd_currency.get_format_mask(trx.invoice_currency_code,40))                                                                                                                                                                                       credits
                                     , to_char(nvl(ps.receivables_charges_charged,to_number(0)) , fnd_currency.get_format_mask(trx.invoice_currency_code,40))                                                                                                                                                                          amount_charges
                                     , to_char(nvl(ps.amount_adjusted,to_number(0)) , fnd_currency.get_format_mask(trx.invoice_currency_code,40))                                                                                                                                                                                      amount_adjusted
                                     , trx.trx_number                                                                                                                                                                                                                                                                                  trx_number
                                     , to_char(trx.trx_date,'YYYY-MM-DD')                                                                                                                                                                                                                                                              trx_date
                                     , houft.Bu_name                                                                                                                                                                                                                                                                                   BUSINESS_UNIT
                       FROM            ar_payment_schedules_all                                                                                                                                                                                                                                                                     ps
                                     , ra_customer_trx_all                                                                                                                                                                                                                                                                          trx
                                     , fun_all_business_units_v                                                                                                                                                                                                                                                                   houft
                       WHERE           1                   =1
                       AND             TRX.ORG_ID          = HOUFT.BU_ID
                       AND             trx.customer_trx_id = PS.customer_trx_id)
where  1=1
-- AND BUSINESS_UNIT  IN ('US Parking Solutions')
AND CREDITS != '0.00'
AND AMOUNT_ADJUSTED != '0.00'
