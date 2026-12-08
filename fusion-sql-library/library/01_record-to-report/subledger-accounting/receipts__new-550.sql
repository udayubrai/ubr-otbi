-- ============================================================
-- REPORT  : Receipts (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : GL_CODE_COMBINATIONS, GL_LEDGERS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 550.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With argcc as
(
  SELECT
       (decode(gcc.CHART_OF_ACCOUNTS_ID, 1117, gcc.SEGMENT1 ||
                '.'                                                            ||
                  gcc.SEGMENT2                                       ||
                '.'                                                            ||
                  gcc.SEGMENT3                                       ||
                '.'                                                            ||
                  gcc.SEGMENT4                                       ||
                '.'                                                            ||
                  gcc.SEGMENT5                                       ||
                '.'                                                            ||
                  gcc.SEGMENT6                                       ||
                '.'                                                            ||
                  gcc.SEGMENT7
              , null)) AS CONCAT_VALUES
  -- , xte.source_id_int_1
  , gcc.segment1
  , gcc.segment2
  , gcc.segment3
  , gcc.segment4
  , gcc.segment5
  , gcc.segment6
  , gcc.segment7
  FROM
    -- xla_transaction_entities xte
   xla_events               xev
  , xla_ae_headers           xah
  , xla_ae_lines             xal
  , gl_code_combinations     gcc
  WHERE
    1 = 1
    -- AND ROWNUM = '1'
    AND GCC.segment2 IN('239000')
    -- AND acr.cash_receipt_id = xte.source_id_int_1
    -- AND xev.entity_id               = xte.entity_id
    AND xah.event_id                = xev.event_id
    AND xah.ae_header_id            = xal.ae_header_id
    AND xah.je_category_name        = 'Receipts'
    AND xah.gl_transfer_status_code = 'Y'
    -- AND xah.ledger_id = substr(:p_ledger, 1, 15)
    AND xah.ledger_id            in  (select ledger_id from gl_ledgers where name ='COHU US USD PL')
    AND xah.ledger_id             = xal.ledger_id
    AND xal.accounting_class_code = 'UNAPP'
    AND xal.code_combination_id   = gcc.code_combination_id)
	
	select * from argcc