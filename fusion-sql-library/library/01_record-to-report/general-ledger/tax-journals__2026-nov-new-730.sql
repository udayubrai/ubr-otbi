-- ============================================================
-- REPORT  : Tax Journals (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : AR_LOOKUPS, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES_B, GL_LEDGERS, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_EVENTS, ZX_LINES_V, ZX_RATES_VL
-- PARAMS  : :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 730.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : tax, journals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with xla_hdr AS
     (
            SELECT
                   -- z.customer_trx_id
                   z.journal_Name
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
                 , z.Net_Entered Net_Entered
                 , z.TAX_LINE_REF_ID
            FROM   (
                          SELECT
                                 -- RCTLG.customer_trx_id AS customer_trx_id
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
                               , gcc.segment4 AS Account
                               
                               , gl.name Ledger_name
                               , NVL(xal.accounted_Cr,0)- NVL(xal.accounted_Dr,0) Net_Accounted
                               , NVL(xal.entered_Cr,0) - NVL(xal.entered_Dr,0) Net_Entered
                               , gjs.JE_SOURCE_KEY Journal_Source
                                 -- , xte.TAX_LINE_REF_ID
                               , xal.application_id
                               , xal.ae_header_id
                               , xal.AE_LINE_NUM
                               , xah.event_id
                          FROM   gl_je_headers gjh
                               , gl_je_batches gjb
                               , gl_je_sources_b gjs
                               , gl_je_lines gjl
                               , gl_import_references imp
                               , xla_ae_lines xal
                               , xla_ae_headers xah
                               , xla_events xe
                                 -- , XLA_DISTRIBUTION_LINKS       xte
                               , gl_code_combinations gcc
                               , gl_ledgers GL
                                 -- , RA_CUST_TRX_LINE_GL_DIST_ALL RCTLG
                          WHERE  gjh.je_batch_id = gjb.je_batch_id
                          AND    gjh.je_source = gjs.je_source_name
                          AND    gjh.je_header_id = gjl.je_header_id
                          AND    gjl.je_header_id = imp.je_header_id
                          AND    gjl.je_line_num = imp.je_line_num
                          AND    imp.gl_sl_link_id = xal.gl_sl_link_id
                          AND    imp.gl_sl_link_table = xal.gl_sl_link_table
                          AND    xal.application_id = xah.application_id
                          AND    xal.ae_header_id = xah.ae_header_id
                          AND    xah.application_id = xe.application_id
                          AND    xah.event_id = xe.event_id
                                 -- AND    xah.event_id         = xte.event_id
                                 -- AND    xe.application_id    = xte.application_id
                                 -- AND    xe.entity_id = xte.entity_id
                          AND    gjs.je_source_name = 'Receivables'
                                 -- AND    xte.AE_HEADER_ID              = xah.ae_header_id
                                 -- AND    xte.SOURCE_DISTRIBUTION_TYPE  = 'RA_CUST_TRX_LINE_GL_DIST_ALL'
                                 -- AND    xte.ACCOUNTING_LINE_CODE      = 'INV_TAX'
                                 -- AND    xte.AE_LINE_NUM               =xal.AE_LINE_NUM
                                 -- AND    RCTLG.CUST_TRX_LINE_GL_DIST_ID=xte.SOURCE_DISTRIBUTION_ID_NUM_1
                                 -- AND    RCTLG.ACCOUNT_CLASS           ='TAX'
                          AND    xah.GL_TRANSFER_STATUS_CODE = 'Y'
                          AND    (
                                   gjh.period_name IN (:p_period)
                                   OR LEAST(:p_period) IS NULL )
                          AND    gcc.code_combination_id = xal.code_combination_id
                          AND    gjh.ledger_id = gl.ledger_id
                          AND    xal.ACCOUNTING_CLASS_CODE = 'TAX' ) z
            WHERE  1=1
            -- z.rn = 1
     )
   , TAX_Details AS
     (
       -- SELECT
       -- customer_trx_id_Tax
       -- , SUM(Local_Tax) Local_Tax
       -- , SUM(State_tax) State_tax
       -- , SUM(HST) HST
       -- , SUM(GST) GST
       -- , SUM(PST) PST
       -- FROM     (
       SELECT
              -- to_char(sum(c.extended_amount),fnd_currency.get_format_mask(trx.invoice_currency_code,40)) extended_amount_Tax
              -- v.tax_rate_code code_Tax
              -- , z.tax_full_name full_name_Tax
              c.customer_trx_id customer_trx_id_Tax
            , c_line.customer_trx_line_id
            ,
              Case
              when
                z.TAX_FULL_NAME = 'Provincial Sales Tax'
              then
                nvl(c.extended_amount,0)
              end AS PST
            ,
              Case
              when
                z.TAX_FULL_NAME = 'Canada Goods and Services Tax'
              then
                nvl(c.extended_amount,0)
              end AS GST
            ,
              Case
              when
                z.TAX_FULL_NAME = 'US State Sales and Use Tax'
              then
                nvl(c.extended_amount,0)
              end AS State_tax
            ,
              Case
              when
                z.TAX_FULL_NAME in ('Harmonized Sales Tax'
                                  , 'Canada Harmonized Sales Tax')
              then
                nvl(c.extended_amount,0)
              end AS HST
            ,
              Case
              when
                z.TAX_FULL_NAME in ('US Special Sales and Use Tax'
                                  , 'US County Sales and Use Tax'
                                  , 'US City Sales and Use Tax')
              then
                nvl(c.extended_amount,0)
              end AS Local_Tax
			  ,xte.application_id
			  ,xte.ae_header_id
			  ,xte.AE_LINE_NUM
			  ,xte.event_id
			  
       FROM   ra_customer_trx_lines_all c
            , zx_rates_vl v
            , ra_customer_trx_lines_all c_line
            , ar_lookups lkp
            , ra_customer_trx_all trx
            , zx_lines_v z
            , XLA_DISTRIBUTION_LINKS xte
              -- , xla_hdr xhd
       where  1=1
              -- AND      c.customer_trx_id = :customer_trx_id
       and    z.trx_line_id = c_line.customer_trx_line_id
       and    z.tax_line_id = c.tax_line_id
       and    c.vat_tax_id = v.tax_rate_id(+)
       and    c_line.customer_trx_line_id (+) = c.link_to_cust_trx_line_id
       and    c.line_type = 'TAX'
       and    lkp.lookup_type = 'YES/NO'
       and    lkp.lookup_code = nvl(c.amount_includes_tax_flag,'N')
       AND    trx.customer_trx_id = c.customer_trx_id
       AND    trx.complete_flag = 'Y'
       AND    c.extended_amount!=0
       AND    xte.TAX_LINE_REF_ID= z.TAX_LINE_ID
       AND    trx.trx_number='25001'
       --AND      trx.trx_number='3000126'
     )
-- group by customer_trx_id_Tax)
SELECT
       *
FROM TAX_Details