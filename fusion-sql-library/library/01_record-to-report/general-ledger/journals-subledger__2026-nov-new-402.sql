-- ============================================================
-- REPORT  : Journals Subledger (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FA_ADDITIONS_VL, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES, GL_LEDGERS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_TRANSACTION_ENTITIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 402.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       COUnt(*)
FROM   gl_ledgers               gl
     , gl_je_batches            gjb
     , gl_je_headers            gjh
     , gl_je_lines              gjl
     , gl_code_combinations     gcc
     , gl_import_references     gir
     , xla_ae_headers           xah
     , xla_ae_lines             xal
     , gl_je_sources            gjs
     , fa_additions_vl          fa
     , xla_transaction_entities xte
WHERE  gl.ledger_id            = gjh.ledger_id
AND    gjb.je_batch_id         = gjh.je_batch_id
AND    gjh.je_header_id        = gjl.je_header_id
AND    gjl.code_combination_id = gcc.code_combination_id
AND    gjh.je_header_id        = gir.je_header_id ( +)
AND    gjl.je_line_num         = gir.je_line_num (  +)
AND    gir.gl_sl_link_id       = xal.gl_sl_link_id (+)
AND    xal.ae_header_id        = xah.ae_header_id ( +)
AND    gjh.je_source           = gjs.je_source_name
AND    gjh.je_source           = 'Assets'
AND    xte.source_id_int_1     = fa.asset_id(       +)
AND    xah.entity_id           = xte.entity_id(     +)
AND    xah.application_id      = xte.application_id(+)