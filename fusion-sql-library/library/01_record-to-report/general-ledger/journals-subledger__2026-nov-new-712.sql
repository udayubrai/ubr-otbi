-- ============================================================
-- REPORT  : Journals Subledger (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES_B, GL_LEDGERS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_EVENTS
-- PARAMS  : :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 712.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       xal.*
FROM   gl_je_headers          gjh
     , gl_je_batches          gjb
     , gl_je_sources_b        gjs
     , gl_je_lines            gjl
     , gl_import_references   imp
     , xla_ae_lines           xal
     , xla_ae_headers         xah
     , xla_events             xe
     , XLA_DISTRIBUTION_LINKS xte
     , gl_code_combinations   gcc
     , gl_ledgers             GL
       -- , RA_CUST_TRX_LINE_GL_DIST_ALL RCTLG
WHERE  gjh.je_batch_id      = gjb.je_batch_id
AND    gjh.je_source        = gjs.je_source_name
AND    gjh.je_header_id     = gjl.je_header_id
AND    gjl.je_header_id     = imp.je_header_id
AND    gjl.je_line_num      = imp.je_line_num
AND    imp.gl_sl_link_id    = xal.gl_sl_link_id
AND    imp.gl_sl_link_table = xal.gl_sl_link_table
AND    xal.application_id   = xah.application_id
AND    xal.ae_header_id     = xah.ae_header_id
AND    xah.application_id   = xe.application_id
AND    xah.event_id         = xe.event_id
AND    xah.event_id         = xte.event_id
AND    xe.application_id    = xte.application_id
       -- AND    xe.entity_id = xte.entity_id
AND    gjs.je_source_name           = 'Receivables'
AND    xte.AE_HEADER_ID             = XAL.ae_header_id
AND    xte.SOURCE_DISTRIBUTION_TYPE = 'RA_CUST_TRX_LINE_GL_DIST_ALL'
AND    xte.ACCOUNTING_LINE_CODE     = 'INV_TAX'
AND    xte.AE_LINE_NUM              = xal.AE_LINE_NUM
       -- AND    RCTLG.CUST_TRX_LINE_GL_DIST_ID=xte.SOURCE_DISTRIBUTION_ID_NUM_1
       -- AND    RCTLG.ACCOUNT_CLASS           ='TAX'
AND    xah.GL_TRANSFER_STATUS_CODE = 'Y'
AND    (
         gjh.period_name IN (:p_period)
         OR LEAST(:p_period) IS NULL )
AND    gcc.code_combination_id   = xal.code_combination_id
AND    gjh.ledger_id             = gl.ledger_id
AND    xal.ACCOUNTING_CLASS_CODE = 'TAX'
-- AND    xte.SOURCE_DISTRIBUTION_ID_NUM_1 IN (592309,592310, 592311)