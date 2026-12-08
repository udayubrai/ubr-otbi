-- ============================================================
-- REPORT  : Receipts (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPTS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 937.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* SELECT
             xev.*, TRANSACTION_NUMBER
FROM
             xla_transaction_entities xte
           , xla_events               xev
           , xla_ae_headers           xah
           , xla_ae_lines             xal
           , gl_code_combinations     gcc
           , GL_ledgers               gl
WHERE
             1                        = 1
             AND xev.entity_id        = xte.entity_id
             AND xah.event_id         = xev.event_id
             AND xah.ae_header_id     = xal.ae_header_id
             AND xah.je_category_name = 'Receipts'
             AND xah.ledger_id        = xal.ledger_id
             AND xal.accounting_class_code IN ('UNAPP')
             AND xal.code_combination_id = gcc.code_combination_id
             AND XTE.ENTITY_CODE         = 'RECEIPTS'
             AND xah.ledger_id           = gl.ledger_id
             AND GL.name             IN (:p_ledger)
             and xte.source_id_int_1 in ('3001'
                                       ,'300000103974266', 300000095149131)
									   -- EVENT_STATUS_CODE='U' */
									   
									   
									   select * from ar_cash_receipts_all where 1=1 and receipt_number in ('SPR-RCT-001')
									   
									   