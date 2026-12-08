-- ============================================================
-- REPORT  : Journals Customers (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_LEDGERS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1188.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       'GL' line_type
     , geh.je_source
     , to_char(geh.posted_Date,'MM/DD/YY')   geh_posted_Date
     , to_char(geh.creation_Date,'MM/DD/YY') geh_creation_Date
     , gjb.je_batch_id
     , gjb.created_by  batch_created_by
     , geh.name        journal_name
     , gjb.name        batch_name
     , gjb.description batch_description
     , geh.posting_acct_seq_value
     , geh.je_category je_category_name
     , geh.period_name
     , TO_CHAR(gel.effective_date, 'MM/DD/YY') accounting_date
     , gel.attribute1                          vendor_customer_name
     , xte.transaction_number                  transaction_number
     , xe.transaction_date                     transaction_date
     , null                                    trx_creation_date
     , nvl(gel.description,xal.description)    line_description
     , geh.currency_code
     , geh.je_header_id
     , gel.je_line_num
     , gel.description                                                    je_line_description
     , geh.description                                                    je_hdr_description
     , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr) accounted_amount
     , gel.code_combination_id
     , gll.chart_of_accounts_id

     , geh.ledger_id
     , gll.currency_code        gll_currency_code
FROM   xla_transaction_entities xte
     , xla_events               xe
     , xla_ae_headers           xah
     , xla_ae_lines             xal
     , xla_distribution_links   xdl
     , gl_import_references     gir
     , gl_je_lines              gel
     , gl_je_headers            geh
     , gl_je_batches            gjb
     , gl_ledgers               gll
WHERE  1                 = 1
AND    xe.entity_id      = xte.entity_id
AND    xah.event_id      = xe.event_id
AND    xah.ledger_id     = gll.ledger_id
AND    xah.ae_header_id  = xal.ae_header_id
AND    xal.ae_header_id  = xdl.ae_header_id
AND    xal.ae_line_num   = xdl.ae_line_num
AND    xal.gl_sl_link_id = gir.gl_sl_link_id
AND    gir.je_header_id  = gel.je_header_id
AND    gir.je_line_num   = gel.je_line_num
AND    gel.ledger_id     = gll.ledger_id
AND    gel.je_header_id  = geh.je_header_id
AND    geh.je_batch_id   = gjb.je_batch_id
-- AND    geh.status        = 'P'
       --    AND     gll.ledger_id in (300000007263022)

-- AND    geh.je_source NOT IN ('Receivables'
                           -- , 'Cash Management')
-- AND    (
         -- (
           -- geh.je_source = 'Payables'
           -- AND gjb.name  LIKE 'Reverses%')
         -- OR (
           -- geh.je_source = 'Assets'
           -- AND gjb.name  LIKE 'Reverses%')
         -- OR (
           -- geh.je_source     != 'Payables'
           -- AND geh.je_source != 'Assets'))
		   AND xte.transaction_number='KR100165'
