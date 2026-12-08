-- ============================================================
-- REPORT  : Receipts (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : GL_CODE_COMBINATIONS, GL_LEDGERS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 180.sql (last saved 2025-07-28)
-- FAMILY  : F034 (master)
-- TAGS    : receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT *
            FROM
                   (
                             SELECT
                                       xte.source_id_int_1
                                     , ROW_NUMBER() OVER ( PARTITION BY source_id_int_1 ORDER BY
                                                          gl_sl_link_id ASC ) AS rownumber
                                     , gcc.segment1
                                     , gcc.segment2
                                     , gcc.segment3
                                     , gcc.segment4
                                     , gcc.segment5
                                     , gcc.segment6
                                     , gcc.segment7
                                     , gl.name
									 , accounting_class_code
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
                                       -- AND xah.gl_transfer_status_code = 'Y'
                                       AND xah.ledger_id = xal.ledger_id
                                       -- AND xal.accounting_class_code IN ('ACC')
                                                                       -- ,'UNAPP')
                                       AND xal.code_combination_id = gcc.code_combination_id
                                       AND XTE.ENTITY_CODE         = 'RECEIPTS'
                                       AND xah.ledger_id           = gl.ledger_id
                                       -- AND GL.name IN (:p_ledger)
                                       AND name IN ( 'METCO MX PL MXN'
                                                  ,'TTI MEX PL MXN' )
                   )
            WHERE
                   rownumber = 1