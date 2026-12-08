-- ============================================================
-- REPORT  : Tax Journals (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : AR_LOOKUPS, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES_B, GL_LEDGERS, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_EVENTS, XLA_HDR, ZX_LINES_V, ZX_RATES_VL
-- PARAMS  : :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 731.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : tax, journals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH xla_hdr AS
     (
            SELECT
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
                 , z.Net_Entered Net_Entered
                 , z.period_name
                 , z.posted_date
                 , z.application_id
                 , z.AE_LINE_NUM
                 , z.event_id
            FROM   (
                          SELECT
                                 xal.application_id
                               , xal.ae_header_id
                               , xal.AE_LINE_NUM
                               , xah.event_id
                               , gjh.name AS journal_Name
                               , gjh.posted_date
                               , gjb.name AS Journal_Batch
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
                               , gjh.period_name
                          FROM   gl_je_headers gjh
                               , gl_je_batches gjb
                               , gl_je_sources_b gjs
                               , gl_je_lines gjl
                               , gl_import_references imp
                               , xla_ae_lines xal
                               , xla_ae_headers xah
                               , xla_events xe
                                 -- , xla_transaction_entities xte
                               , gl_code_combinations gcc
                               , gl_ledgers GL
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
                                 -- AND    xe.application_id = xte.application_id
                                 -- AND    xe.entity_id = xte.entity_id
                          AND    gjs.je_source_name = 'Receivables'
                                 -- AND    xte.entity_code <> 'RECEIPTS'
                          AND    xah.GL_TRANSFER_STATUS_CODE = 'Y'
                          AND    (
                                   gjh.period_name IN (:p_period)
                                   OR LEAST(:p_period) IS NULL )
                          AND    gcc.code_combination_id = xal.code_combination_id
                          AND    gjh.ledger_id= gl.ledger_id
                          AND    xal.ACCOUNTING_CLASS_CODE = 'TAX' ) z
            WHERE  1=1
            -- z.rn = 1
     )
   , TAX_DETALS AS
     (
              SELECT
                       SUM(Local_Tax) Local_Tax
                     , SUM(State_tax) State_tax
                     , SUM(HST) HST
                     , SUM(GST) GST
                     , SUM(PST) PST
                     , application_id
                     , ae_header_id
                     , AE_LINE_NUM
                     , event_id
					 , customer_trx_id_Tax
              FROM     (
                              SELECT
                                     -- to_char(sum(c.extended_amount),fnd_currency.get_format_mask(trx.invoice_currency_code,40)) extended_amount_Tax
                                     -- v.tax_rate_code code_Tax
                                     -- , z.tax_full_name full_name_Tax
                                     c.customer_trx_id customer_trx_id_Tax
                                     -- , c_line.customer_trx_line_id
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
                                   , xte.application_id
                                   , xte.ae_header_id
                                   , xte.AE_LINE_NUM
                                   , xte.event_id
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
                              -- AND    trx.trx_number='25001' 
							  )
              GROUP BY application_id
                     , ae_header_id
                     , AE_LINE_NUM
                     , event_id
					 , customer_trx_id_Tax)
select
       xd.*, td.State_tax, td.Local_Tax, td.HST, td.PST, td.GST
FROM   TAX_DETALS td
     , xla_hdr XD where 1=1
	 AND td.event_id= xd.event_id
	 AND td.AE_LINE_NUM= xd.AE_LINE_NUM
	 AND td.ae_header_id=xd.ae_header_id
	 -- AND td.customer_trx_id_Tax=300000055280894
	 AND td.customer_trx_id_Tax=300000059164031