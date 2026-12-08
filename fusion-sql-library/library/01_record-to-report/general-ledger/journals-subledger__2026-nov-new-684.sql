-- ============================================================
-- REPORT  : Journals Subledger (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES_B, GL_LEDGERS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_HDR
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 684.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH xla_hdr AS
     (
            SELECT
                   -- z.customer_trx_id
                  z.journal_Name
                 , z.accounting_date
                 , z.ae_header_id
                 , z.code_combination_id
                 , z.tax_gl_account
                 , z.ledger_name
                 , z.Journal_Batch
                 , z.Journal_Source
                 , z.Account
                 , z.Net_Accounted Net_Accounted
                 , z.Net_Entered   Net_Entered
				 -- , z.Local_Tax
				 -- ,z.pst
				 -- ,z.gst
            FROM   (
                          SELECT 
                                 -- RCTLG.customer_trx_id AS customer_trx_id
                                 gjh.name AS journal_Name
                               , gjb.name AS Journal_Batch
                               , xah.ae_header_id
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
                               -- , ROW_NUMBER() OVER
                                                   -- (
                                                     -- PARTITION BY xte.SOURCE_DISTRIBUTION_ID_NUM_1
                                                     -- ORDER BY xal.accounting_date DESC
                                                     -- , gjh.je_header_id DESC
                                                     -- , gjl.je_line_num
                                                   -- )
                                                                                  -- rn
                               , gl.name                                          Ledger_name
                               , NVL(xal.accounted_Cr,0)- NVL(xal.accounted_Dr,0) Net_Accounted
                               , NVL(xal.entered_Cr,0)  - NVL(xal.entered_Dr,0)   Net_Entered
                               , gjs.JE_SOURCE_KEY                                Journal_Source
                                 -- , xte.SOURCE_DISTRIBUTION_ID_NUM_1 customer_trx_id
                               -- , zx.TRX_ID customer_trx_id
                              /*  ,
                          (Select
                                 Case
                                 when
                                   z.TAX_FULL_NAME in ('US Special Sales and Use Tax'
                                                     , 'US County Sales and Use Tax'
                                                     , 'US City Sales and Use Tax')
                                 then
                                   SUM(nvl(z.tax_amt,0))
                                 end        AS Local_Tax
                          FROM   zx_lines_v z
                          where  zx.tax_line_id =z.tax_line_id
						  GROUP BY z.TAX_FULL_NAME) Local_Tax
						  ,
                          (Select
                                 Case
                                 when
                                   z.TAX_FULL_NAME in ('Canada Goods and Services Tax')
                                 then
                                   SUM(nvl(z.tax_amt,0))
                                 end        AS GST
                          FROM   zx_lines_v z
                          where  zx.tax_line_id =z.tax_line_id
						  GROUP BY z.TAX_FULL_NAME) GST,
                          (Select
                                 Case
                                 when
                                   z.TAX_FULL_NAME in ('Provincial Sales Tax')
                                 then
                                   SUM(nvl(z.tax_amt,0))
                                 end        AS PST
                          FROM   zx_lines_v z
                          where  zx.tax_line_id =z.tax_line_id
						  GROUP BY z.TAX_FULL_NAME) PST */
            FROM   gl_je_headers          gjh
                 , gl_je_batches          gjb
                 , gl_je_sources_b        gjs
                 , gl_je_lines            gjl
                 , gl_import_references   imp
                 , xla_ae_lines           xal
                 , xla_ae_headers         xah
                 , xla_events             xe
                 -- , XLA_DISTRIBUTION_LINKS xte
                 , gl_code_combinations   gcc
                 , gl_ledgers             GL
                 -- , zx_lines_v             zx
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
            -- AND    xah.event_id         = xte.event_id
            -- AND    xe.application_id    = xte.application_id
                   -- AND    xe.entity_id = xte.entity_id
            AND    gjs.je_source_name           = 'Receivables'
            -- AND    xte.AE_HEADER_ID             =  xah.ae_header_id
            -- AND    xte.SOURCE_DISTRIBUTION_TYPE = 'RA_CUST_TRX_LINE_GL_DIST_ALL'
            -- AND    xte.ACCOUNTING_LINE_CODE     = 'INV_TAX'
            -- AND    xte.AE_LINE_NUM              = xal.AE_LINE_NUM
            -- AND    zx.tax_line_id               = xte.TAX_LINE_REF_ID
                   -- AND    RCTLG.CUST_TRX_LINE_GL_DIST_ID=xte.SOURCE_DISTRIBUTION_ID_NUM_1
                   -- AND    RCTLG.ACCOUNT_CLASS           ='TAX'
            AND    xah.GL_TRANSFER_STATUS_CODE = 'Y'

            AND    gcc.code_combination_id   = xal.code_combination_id
            AND    gjh.ledger_id             = gl.ledger_id
            AND    xal.ACCOUNTING_CLASS_CODE = 'TAX'
			) z
WHERE        1=1
             -- z.rn = 1
)
SELECT
       *
FROM   xla_hdr
where  Journal_Batch = 'Receivables A 2973900000001 2973899 N' and CODE_COMBINATION_ID=300000004333773