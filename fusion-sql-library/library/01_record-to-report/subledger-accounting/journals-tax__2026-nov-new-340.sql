-- ============================================================
-- REPORT  : Journals Tax (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES_B, GL_LEDGERS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_EVENTS, XLA_HDR
-- PARAMS  : :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 340.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, tax
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with xla_hdr AS
     (
            SELECT
                   z.customer_trx_id
                 , z.journal_Name
                 , z.accounting_date
                 , z.journal_status
                 , z.ae_header_id
                 , z.code_combination_id
                 , z.tax_gl_account
                 , z.ledger_name
                 , z.Journal_Batch
                 , z.Journal_Source
                 , z.Account
                 , z.Net_Accounted Net_Accounted
                 , z.Net_Entered   Net_Entered
            FROM   (
                          SELECT
                                 gjh.name AS journal_Name
                               , gjb.name AS Journal_Batch
                               , xah.ae_header_id
                               ,
                                 CASE
                                   gjh.status
                                 WHEN
                                   'U'
                                 THEN
                                   'Unposted'
                                 WHEN
                                   'P'
                                 THEN
                                   'Posted'
                                 WHEN
                                   '1'
                                 THEN
                                   'Invalid Currency Code'
                                 WHEN
                                   '2'
                                 THEN
                                   'Invalid Source'
                                 WHEN
                                   '3'
                                 THEN
                                   'Invalid Category'
                                 WHEN
                                   '4'
                                 THEN
                                   'Invalid Ledger'
                                 WHEN
                                   '5'
                                 THEN
                                   'Invalid Period Name'
                                 WHEN
                                   '6'
                                 THEN
                                   'Invalid / Unopened Period / Budget / Encumbrance'
                                 WHEN
                                   '7'
                                 THEN
                                   'Invalid Entry'
                                 WHEN
                                   '8'
                                 THEN
                                   'Invalid Entry'
                                 WHEN
                                   'A'
                                 THEN
                                   'Code Combination Does Not Exist'
                                 WHEN
                                   'C'
                                 THEN
                                   'Code Combination: Detail Posting Not Allowed'
                                 WHEN
                                   'F'
                                 THEN
                                   'Code Combination Not Enabled'
                                 WHEN
                                   'G'
                                 THEN
                                   'Invalid or Inactive Suspense Account'
                                 WHEN
                                   'H'
                                 THEN
                                   'Invalid or Inactive Reserve for Encumbrance Account'
                                 WHEN
                                   'J'
                                 THEN
                                   'Code Combination Not Yet Valid on Effective Date'
                                 WHEN
                                   'K'
                                 THEN
                                   'Unbalanced Intercompany Journal Entry'
                                 WHEN
                                   'L'
                                 THEN
                                   'Unbalanced Journal Entry by Account Category'
                                 WHEN
                                   'M'
                                 THEN
                                   'Code Combination Past Effective Date'
                                 WHEN
                                   'N'
                                 THEN
                                   'Intercompany Processing Error'
                                 WHEN
                                   'O'
                                 THEN
                                   'Missing Conversion Rate to Replicate Journal'
                                 WHEN
                                   'V'
                                 THEN
                                   'Multiple Lines Have Code Combination Errors'
                                 WHEN
                                   'W'
                                 THEN
                                   'Frozen Budget'
                                 WHEN
                                   'X'
                                 THEN
                                   'Frozen Budget Organization'
                                 WHEN
                                   'Y'
                                 THEN
                                   'Frozen Budget Account'
                                 WHEN
                                   'Z'
                                 THEN
                                   'Multiple Lines Have Code Combination Errors'
                                 WHEN
                                   '-'
                                 THEN
                                   'Invalid or Inactive Rounding Differences Account'
                                 WHEN
                                   '<'
                                 THEN
                                   'Sequence Assignment Failed'
                                 WHEN
                                   '>'
                                 THEN
                                   'Cutoff Rule Violated'
                                 WHEN
                                   '+'
                                 THEN
                                   'CTA Account Failed Validation'
                                 WHEN
                                   'b'
                                 THEN
                                   'No Write Access to Generated Ledger Account'
                                 WHEN
                                   'd'
                                 THEN
                                   'No Write Access to Reporting Currency / Segment'
                                 WHEN
                                   'e'
                                 THEN
                                   'Invalid Segment in Generated Ledger Account'
                                 WHEN
                                   'h'
                                 THEN
                                   'Invalid Account in Chart of Accounts Mapping'
                                 WHEN
                                   'i'
                                 THEN
                                   'Unable to Determine Journal Effective Date'
                                 ELSE
                                   'Other / Unknown'
                                 END AS journal_status
                               , xal.accounting_date
                               , xal.code_combination_id
                               , gcc.segment1
                                 ||'-'
                                 ||gcc.segment2
                                 ||'-'
                                 ||gcc.segment3
                                 ||'-'
                                 ||gcc.segment4
                                 ||'-'
                                 ||gcc.segment5
                                 ||'-'
                                 ||gcc.segment6
                                 ||'-'
                                 ||gcc.segment7
                                 ||'-'
                                 ||gcc.segment8
                                 ||'-'
                                 ||gcc.segment9 AS tax_gl_account
                               , gcc.segment4   AS Account
                               , ROW_NUMBER() OVER
                                                   (
                                                     PARTITION BY xte.SOURCE_DISTRIBUTION_ID_NUM_1
                                                     ORDER BY xal.accounting_date DESC
                                                     , gjh.je_header_id DESC
                                                     , gjl.je_line_num
                                                   )
                                                                                  rn
                               , gl.name                                          Ledger_name
                               , NVL(xal.accounted_Cr,0)- NVL(xal.accounted_Dr,0) Net_Accounted
                               , NVL(xal.entered_Cr,0)  - NVL(xal.entered_Dr,0)   Net_Entered
                               , gjs.JE_SOURCE_KEY                                Journal_Source
                               -- , RCTLG.customer_trx_id
                                 , xte.SOURCE_DISTRIBUTION_ID_NUM_1 customer_trx_id
                          FROM   gl_je_headers                gjh
                               , gl_je_batches                gjb
                               , gl_je_sources_b              gjs
                               , gl_je_lines                  gjl
                               , gl_import_references         imp
                               , xla_ae_lines                 xal
                               , xla_ae_headers               xah
                               , xla_events                   xe
                               , XLA_DISTRIBUTION_LINKS       xte
                               , gl_code_combinations         gcc
                               , gl_ledgers                   GL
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
                          AND    gjs.je_source_name            = 'Receivables'
                          AND    xte.AE_HEADER_ID              =xah.ae_header_id
                          AND    xte.SOURCE_DISTRIBUTION_TYPE  = 'RA_CUST_TRX_LINE_GL_DIST_ALL'
                          AND    xte.ACCOUNTING_LINE_CODE      = 'INV_TAX'
                          AND    xte.AE_LINE_NUM               =xal.AE_LINE_NUM
                          -- AND    RCTLG.CUST_TRX_LINE_GL_DIST_ID=xte.SOURCE_DISTRIBUTION_ID_NUM_1
                          -- AND    RCTLG.ACCOUNT_CLASS           ='TAX'
                          AND    xah.GL_TRANSFER_STATUS_CODE   = 'Y'
                          AND    (
                                   gjh.period_name IN (:p_period)
                                   OR LEAST(:p_period) IS NULL )
                          AND    gcc.code_combination_id   = xal.code_combination_id
                          AND    gjh.ledger_id             = gl.ledger_id
                          AND    xal.ACCOUNTING_CLASS_CODE = 'TAX' ) z
            WHERE  1=1
            -- z.rn = 1
     )
SELECT
       *
FROM   xla_hdr
where
       -- customer_trx_id=685286
       customer_trx_id=300000055280894