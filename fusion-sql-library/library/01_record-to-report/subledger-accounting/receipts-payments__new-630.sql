-- ============================================================
-- REPORT  : Receipts Payments (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_AS_OF_DATE, :P_LEDGER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 630.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With argcc as
  (
    SELECT
        -- (
          -- CASE
            -- WHEN :p_link = '2'
              -- THEN (gcc.segment1 ||
              -- '.'                ||
                -- gcc.segment2     ||
              -- '.'                ||
                -- gcc.segment3     ||
              -- '.'                ||
                -- gcc.segment4     ||
              -- '.'                ||
                -- gcc.segment5     ||
              -- '.'                ||
                -- gcc.segment6     ||
              -- '.'                ||
                -- gcc.segment7)
              -- ELSE 'NA'
          -- END
        -- )
      -- gl_account
     xte.source_id_int_1
    , gcc.segment1
    , gcc.segment2
    , gcc.segment3
    , gcc.segment4
    , gcc.segment5
    , gcc.segment6
    , gcc.segment7
	, accounting_class_code
    FROM
      xla_transaction_entities xte
    , xla_events               xev
    , xla_ae_headers           xah
    , xla_ae_lines             xal
    , gl_code_combinations     gcc
    WHERE
      1 = 1
      -- AND ROWNUM = '1'
      --AND GCC.segment2 IN('120159')
      -- AND acr.cash_receipt_id = xte.source_id_int_1
      AND xev.entity_id               = xte.entity_id
      AND xah.event_id                = xev.event_id
      AND xah.ae_header_id            = xal.ae_header_id
      AND xah.je_category_name        = 'Receipts'
      AND xah.gl_transfer_status_code = 'Y'
      -- AND xah.ledger_id = substr(:p_ledger, 1, 15)
      AND xah.ledger_id             = (:P_LEDGER)
      AND xah.ledger_id             = xal.ledger_id
      AND xal.accounting_class_code IN ('ACC','UNAPP')
      AND xal.code_combination_id   = gcc.code_combination_id
  ) ----Jumpstart
  
  -- select 
-- segment1    Entity
-- , segment2  Account 
-- , segment3  Cost_Center 
 -- , segment5           Intercompany
-- , sum (amt_due_remaining) amt_due_remaining
-- from (
Select
  '' "Transaction Type Name"

, null "Payment Terms"
-- , TRUNC(TO_DATE(aps.gl_date,'YYYY-MM-DD'))     gl_date
-- , to_date(trunc(:p_as_of_date)) - aps.due_date total_days
, Null "Transaction Date"
, acr.receipt_number "Transaction Number"
, '' purchase_order
-- , aps.invoice_currency_code
-- , nvl(aps.exchange_rate,1) exchange_rate
-- , aps.amount_due_original
-- , aps.amount_adjusted
, null "CM Amount"
, null "CASH Amount"
, ( -nvl(
          (
            select
              sum(ara.amount_applied)
            from
              ar_cash_receipts_all           acr1
            , AR_RECEIVABLE_APPLICATIONS_ALL ara
            where
              1                        =1
              AND acr1.CASH_RECEIPT_ID = ara.CASH_RECEIPT_ID
              AND acr1.CASH_RECEIPT_ID = acr.cash_receipt_id
              AND ara.status IN ( 'ACC'
                               , 'UNAPP' )
              AND
              (
                (
                  ara.REVERSAL_GL_DATE is Null
                )
                OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date
              )
              AND ara.gl_date <= :p_as_of_date
         )
         ,0) )amt_due_remaining
-- , hc.ORIG_SYSTEM_REFERENCE "Orig_Sys_Bill_To_Cust_Ref"

-- , hc.ORIG_SYSTEM_REFERENCE "Orig_Sys_Ship_to_Cus_Acc_Ref"

, bu.bu_name --Jumpstart
, argcc.segment1 --Jumpstart
, argcc.segment2 --Jumpstart
, argcc.segment3 --Jumpstart
, argcc.segment4 --Jumpstart
, argcc.segment5 --Jumpstart
, argcc.segment6 --Jumpstart
, argcc.segment7 --Jumpstart
, argcc.accounting_class_code

, acr.cash_receipt_id
,'AR' col
FROM
  ar_cash_receipts_all     acr
, ar_payment_schedules_all aps
, fun_all_business_units_v bu --Jumpstart
, argcc                       --Jumpstart
where
  1=1
  -- and acr.set_of_books_id = SUBSTR(:P_LEDGER,1,15)
  AND acr.set_of_books_id = (:P_LEDGER)
  and acr.cash_receipt_id = aps.cash_receipt_id
  AND acr.status IN ('UNAPP'
                   ,'APP')
  AND aps.gl_date          <= :p_as_of_date
  AND aps.gl_date_closed    > :p_as_of_date
  AND bu.bu_id(+)         = acr.org_id               --Jumpstart
  AND acr.cash_receipt_id = argcc.source_id_int_1(+) --Jumpstart
  and acr.receipt_number='2002'
 -- AND  segment2='239000'
   -- ) 
   
   -- where segment2='239000'
   -- group by 
  -- segment1    
           -- , segment2  
           -- , segment3  
            -- , segment5 