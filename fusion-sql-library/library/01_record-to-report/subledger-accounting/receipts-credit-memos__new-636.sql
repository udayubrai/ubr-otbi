-- ============================================================
-- REPORT  : Receipts Credit Memos (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : GL_CODE_COMBINATIONS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_LEDGER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 636.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts, credit-memos
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- 2787498
select * from (
    SELECT
      xte.source_id_int_1
	  , ROW_NUMBER() OVER( PARTITION BY source_id_int_1  ORDER BY
                            gl_sl_link_id  ASC ) AS rownumber
    , gcc.segment1
    , gcc.segment2
    , gcc.segment3
    , gcc.segment4
    , gcc.segment5
    , gcc.segment6
    , gcc.segment7
	, gl_sl_link_id
    FROM
      xla_transaction_entities xte
    , xla_events               xev
    , xla_ae_headers           xah
    , xla_ae_lines             xal
    , gl_code_combinations     gcc
    WHERE
      1 = 1
      -- AND ROWNUM = 1
      -- AND GCC.segment2 IN('120010','195000','195100','120159')
      -- AND 2787498 = xte.source_id_int_1
      AND xev.entity_id    = xte.entity_id
      AND xah.event_id     = xev.event_id
      AND xah.ae_header_id = xal.ae_header_id
      AND xah.je_category_name IN ('Sales Invoices'
                                 ,'Receipts'
                                 ,'Credit Memos'
                                 ,'Debit Memos')
      AND xah.gl_transfer_status_code = 'Y'
      AND xah.ledger_id               = (:p_ledger)
      AND xah.ledger_id             = xal.ledger_id
      AND xal.accounting_class_code = 'RECEIVABLE'

      AND xal.code_combination_id   = gcc.code_combination_id
	  and xev.EVENT_NUMBER='1'
	  )where rownumber=1