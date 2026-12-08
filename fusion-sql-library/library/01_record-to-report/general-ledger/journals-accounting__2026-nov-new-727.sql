-- ============================================================
-- REPORT  : Journals Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_CODE_COMBINATIONS, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES_B, GL_LEDGERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 727.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       -- gjh.name
     
	  gjs.JE_SOURCE_KEY
     -- , gjh.JE_CATEGORY
	 , gl.name
	 , count(gjl.je_line_num)
FROM   gl_je_headers   gjh
     , gl_je_batches   gjb
     , gl_je_sources_b gjs
     , gl_je_lines     gjl
	 , gl_ledgers GL
       -- , gl_import_references     imp
       -- , xla_ae_lines             xal
       -- , xla_ae_headers           xah
       -- , xla_events               xe
       -- , xla_transaction_entities xte
     , gl_code_combinations gcc
WHERE  gjh.je_batch_id  = gjb.je_batch_id
AND    gjh.je_source    = gjs.je_source_name
AND    gjh.je_header_id = gjl.je_header_id
AND gjh.ledger_id= gl.ledger_id
       -- AND    gjl.je_header_id     = imp.je_header_id
       -- AND    gjl.je_line_num      = imp.je_line_num
       -- AND    imp.gl_sl_link_id    = xal.gl_qsl_link_id
       -- AND    imp.gl_sl_link_table = xal.gl_sl_link_table
       -- AND    xal.application_id   = xah.application_id
       -- AND    xal.ae_header_id     = xah.ae_header_id
       -- AND    xah.application_id   = xe.application_id
       -- AND    xah.event_id         = xe.event_id
       -- AND    xe.application_id    = xte.application_id
       -- AND    xe.entity_id         = xte.entity_id
       -- AND    gjs.je_source_name = 'Receivables'
       -- AND    xte.entity_code <> 'RECEIPTS'
       -- AND    xah.GL_TRANSFER_STATUS_CODE = 'Y'
AND    gcc.ACCOUNT_TYPE='R'
and gjh.JE_FROM_SLA_FLAG is null
       -- AND    (
       -- gjh.period_name IN (:p_period)
       -- OR LEAST(:p_period) IS NULL )
AND    gcc.code_combination_id = gjl.code_combination_id
       -- AND    xal.ACCOUNTING_CLASS_CODE = 'TAX'
	   and gl.name in ('US USGAAP USD','CA USGAAP USD')
	   GROUP by gjs.JE_SOURCE_KEY, gl.name
	   order by gjs.JE_SOURCE_KEY