-- ============================================================
-- REPORT  : Tax Journals (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : AR_LOOKUPS, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES_B, GL_LEDGERS, HR_OPERATING_UNITS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, RA_BATCH_SOURCES_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_EVENTS, XLA_HDR, ZX_LINES_V
-- PARAMS  : :P_BU, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 746.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : tax, journals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===========================================================================================================*
|                   			VM Sales Tax by Customer by State Report                   	 		 		|
|---------------------------------------------------------------------------------------------------------- |
|                           		MODIFICATION LOG                                         		 		|
|---------------------------------------------------------------------------------------------------------- |
|   Date         		|   Author          |   Description                    								|
|---------------------  |------------------ |---------------------------------------------------------------|
| 10 April 2026    		| Uday Bhasker      | Modified the taxable amount, logic to bring positive rocords  |
| 10 April 2026    		| Uday Bhasker      | Added  province for CA country 						 		|
| 13 April 2026    		| Uday Bhasker      | Added  Summation of tax to get single record at invoice level	|
| 22 April 2026    		| Uday Bhasker      | Changed XLE_FIRSTPARTY_INFORMATION_V							|
| 23 April 2026    		| Uday Bhasker      | Added Tax details												|
| 04 May 2026    		| Uday Bhasker      | Added USD Conversion amount 									|
| 05 May 2026    		| Uday Bhasker      | Added ledger Details and removed rownum in tax				|
*===========================================================================================================*
*/
WITH Address AS
     (
               SELECT
                         hca.account_number AS customer_account_number
                       , hca.cust_account_id
                       , hp.party_name AS customer_name
                       , bill.bill_to_city
                       , bill.bill_to_state
                       , bill.country
               FROM      hz_cust_accounts hca
               JOIN      hz_parties hp
               ON        hp.party_id = hca.party_id
               LEFT JOIN
                         (
                                SELECT
                                       *
                                FROM   (
                                              SELECT
                                                     hcasa.cust_account_id
                                                   , loc.city AS bill_to_city
                                                   , NVL(loc.state,loc.province) AS bill_to_state
                                                   , loc.country
                                                   , ROW_NUMBER() OVER
                                                                       (
                                                                         PARTITION BY hcasa.cust_account_id
                                                                         ORDER BY
                                                                           CASE
                                                                           WHEN
                                                                             hcsua.primary_flag = 'Y'
                                                                           THEN
                                                                             1
                                                                           ELSE
                                                                             2
                                                                           END
                                                                         , hcsua.site_use_id
                                                                       )
                                                     rn
                                              FROM   hz_cust_acct_sites_all hcasa
                                              JOIN   hz_cust_site_uses_all hcsua
                                              ON     hcasa.cust_acct_site_id = hcsua.cust_acct_site_id
                                              JOIN   hz_party_sites hps
                                              ON     hcasa.party_site_id = hps.party_site_id
                                              JOIN   hz_locations loc
                                              ON     hps.location_id = loc.location_id
                                              WHERE  hcsua.site_use_code = 'BILL_TO' )
                                WHERE  rn = 1 ) bill
               ON        hca.cust_account_id = bill.cust_account_id
               WHERE     1 = 1
               --and hca.cust_account_id = 300000053980707
     )
   ,
     /* One journal entry + accounting date per invoice header */
     xla_hdr AS
     (
            SELECT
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
                 , z.period_name
                 , z.posted_date
                 , z.application_id
                 , z.AE_LINE_NUM
                 , z.event_id
            FROM   (
                          SELECT
                                 gjh.name AS journal_Name
                               , gjh.posted_date
                               , gjb.name AS Journal_Batch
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
                               , gjh.period_name
                               , xal.application_id
                               , xal.ae_header_id
                               , xal.AE_LINE_NUM
                               , xah.event_id
                          FROM   gl_je_headers gjh
                               , gl_je_batches gjb
                               , GL_JE_SOURCES_B gjs
                               , gl_je_lines gjl
                               , gl_import_references imp
                               , xla_ae_lines xal
                               , xla_ae_headers xah
                               , xla_events xe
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
                          AND    gjs.je_source_name = 'Receivables'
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
   , TAX_Details AS
     (
              SELECT
                       application_id
                     , ae_header_id
                     , AE_LINE_NUM
                     , event_id
                     , customer_trx_id_Tax
                     , SUM(Local_Tax) Local_Tax
                     , SUM(State_tax) State_tax
                     , SUM(HST) HST
                     , SUM(GST) GST
                     , SUM(PST) PST
                     , SUM(Other_Tax) Other_Tax
              FROM     (
                              SELECT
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
                                   ,
                                     Case
                                     when
                                       z.TAX_FULL_NAME NOT IN ('US Special Sales and Use Tax'
                                                             , 'US County Sales and Use Tax'
                                                             , 'US City Sales and Use Tax'
                                                             , 'Harmonized Sales Tax'
                                                             , 'Canada Harmonized Sales Tax'
                                                             , 'US State Sales and Use Tax'
                                                             , 'Canada Goods and Services Tax'
                                                             , 'Provincial Sales Tax')
                                     then
                                       nvl(c.extended_amount,0)
                                     end AS Other_Tax
                                   , xdl.application_id
                                   , xdl.ae_header_id
                                   , xdl.AE_LINE_NUM
                                   , xdl.event_id
                              FROM   ra_customer_trx_lines_all c
                                   , ra_customer_trx_lines_all c_line
                                   , ar_lookups lkp
                                   , ra_customer_trx_all trx
                                   , zx_lines_v z
                                   , XLA_DISTRIBUTION_LINKS xdl
                              where  1=1
                                     -- AND      c.customer_trx_id = :customer_trx_id
                              and    z.trx_line_id = c_line.customer_trx_line_id
                              and    z.tax_line_id = c.tax_line_id
                              and    c_line.customer_trx_line_id (+) = c.link_to_cust_trx_line_id
                              and    c.line_type = 'TAX'
                              and    lkp.lookup_type = 'YES/NO'
                              and    lkp.lookup_code = nvl(c.amount_includes_tax_flag,'N')
                              AND    trx.customer_trx_id = c.customer_trx_id
                              AND    trx.complete_flag = 'Y'
                              AND    c.extended_amount!=0
                              AND    xdl.TAX_LINE_REF_ID= z.TAX_LINE_ID
                              and    xdl.SOURCE_DISTRIBUTION_TYPE='RA_CUST_TRX_LINE_GL_DIST_ALL'
                              AND    xdl.ACCOUNTING_LINE_CODE IN ('INV_TAX'
                                                                , 'CM_DEFAULT_TAX'
                                                                , 'DM_TAX')
                              -- AND      trx.trx_number='36004'
                       )
              GROUP BY application_id
                     , ae_header_id
                     , AE_LINE_NUM
                     , event_id
                     , customer_trx_id_Tax)
   , XL_TAX AS
     (
            SELECT
                   TD.customer_trx_id_Tax
                 , TD.Local_Tax
                 , TD.State_tax
                 , TD.HST
                 , TD.GST
                 , TD.PST
				 , TD.Other_Tax
                 , xh.journal_Name
                 , xh.accounting_date
                 , xh.journal_status
                 , xh.ae_header_id
                 , xh.code_combination_id
                 , xh.tax_gl_account
                 , xh.ledger_name
                 , xh.Journal_Batch
                 , xh.Journal_Source
                 , xh.Account
                 , xh.Net_Accounted Net_Accounted
                 , xh.Net_Entered Net_Entered
                 , xh.period_name
                 , xh.posted_date
            FROM   TAX_DETAILS TD
                 , XLA_HDR XH
            WHERE  td.event_id = xh.event_id
            AND    td.ae_line_num = xH.ae_line_num
            AND    td.ae_header_id= xH.ae_header_id)
----------------Main Select----------------------
SELECT
         rcta.trx_number AS document_number
       , rcta.invoice_currency_code
       , rcta.customer_trx_id
       , rctt.name document_type
       , hp_bill.party_name AS customer_name
       , hca_bill.account_number AS customer_number
       , addr.bill_to_city
       , addr.bill_to_state
       , addr.country
       , amt.invoice_amount
       , amt.taxable_amount
       , xle.name
       , hou.name BU_Name
       , ftt.territory_short_name
       , xt.journal_Name
       , xt.Journal_Batch
       , xt.journal_status
       , xt.tax_gl_account gl_account
       , xt.ae_header_id
       , xt.ledger_name
       , xt.Journal_Source
       , xt.Account
       , xt.Net_Accounted tax_amt_USD
       , xt.Net_Entered tax_amt
       , xt.period_name
       , xt.posted_date
       , xt.Other_Tax
       , TO_CHAR(xt.accounting_date,'YYYY-MM-DD') accounting_date
       , TO_CHAR(rcta.trx_date,'YYYY-MM-DD') document_date
       , Round(NVL(ROUND(rcta.EXCHANGE_RATE,7),1) * XT.PST,2) PST_USD
       , Round(NVL(ROUND(rcta.EXCHANGE_RATE,7),1) * XT.GST,2) GST_USD
       , Round(NVL(ROUND(rcta.EXCHANGE_RATE,7),1) * XT.HST,2) HST_USD
       , Round(NVL(ROUND(rcta.EXCHANGE_RATE,7),1) * XT.State_tax,2) State_tax_USD
       , ROUND(NVL(ROUND(rcta.EXCHANGE_RATE,7),1) * XT.Local_Tax,2) Local_Tax_USD
       , Round(NVL(ROUND(rcta.EXCHANGE_RATE,7),1) * amt.taxable_amount,2) taxable_amount_USD
       , Round(NVL(ROUND(rcta.EXCHANGE_RATE,7),1) * amt.invoice_amount,2) invoice_amount_USD
       , NVL(ROUND(rcta.EXCHANGE_RATE,7),1) fx_rate
       , batch.name batch_source_name
FROM     ra_customer_trx_all rcta
       , RA_CUST_TRX_TYPES_ALL rctt
       , ra_batch_sources_all batch
       , hz_cust_accounts hca_bill
       , hz_parties hp_bill
       , address addr
       , hr_operating_units hou
       , (
                  SELECT
                           rctla2.customer_trx_id
                         , (SUM(rctla2.extended_amount)+ SUM(rctla2.TAX_RECOVERABLE)) invoice_amount
                           -- , SUM(rctla2.TAX_RECOVERABLE) taxable_amount
                         , SUM(rctla2.extended_amount) taxable_amount
                  FROM     ra_customer_trx_lines_all rctla2
                  WHERE    1 = 1
                  AND      rctla2.LINE_TYPE <> 'TAX'
                  GROUP BY rctla2.customer_trx_id ) amt
       , fnd_territories_tl ftt
       , XL_TAX XT
       , XLE_FIRSTPARTY_INFORMATION_V xle
WHERE    1 = 1
AND      rcta.batch_source_seq_id = batch.batch_source_seq_id
AND      rcta.CUST_TRX_TYPE_SEQ_ID = rctt.CUST_TRX_TYPE_SEQ_ID
AND      rcta.bill_to_customer_id = hca_bill.cust_account_id (+)
AND      hp_bill.party_id (+) = hca_bill.party_id
AND      hou.organization_id = rcta.org_id
AND      rcta.bill_to_customer_id = addr.cust_account_id(+)
AND      amt.customer_trx_id = rcta.customer_trx_id
AND      addr.country = ftt.territory_code
AND      ftt.language = 'US'
AND      rcta.customer_trx_id= XT.customer_trx_id_Tax
AND      xle.legal_entity_id = rcta.LEGAL_ENTITY_ID
         -- AND      rcta.trx_number IN ('36004'
         -- , '48004')
AND      (
           hou.name IN ( :p_bu )
           OR least(:p_bu) IS NULL
           OR hou.name IS NULL )
Order BY hou.name
       , rcta.trx_number