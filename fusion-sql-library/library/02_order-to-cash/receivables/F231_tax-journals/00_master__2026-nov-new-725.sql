-- ============================================================
-- REPORT  : Tax Journals (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_LOOKUPS, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES_B, HR_OPERATING_UNITS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES, ZX_LINES_V, ZX_RATES_VL
-- PARAMS  : :P_BU, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 725.sql (last saved 2026-11-25)
-- FAMILY  : F231 (master)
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
| 04 May 2026    		| Uday Bhasker      | Added USD Conversion amount 												|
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
     /*xla AS
     (SELECT gcc.segment1||'-'||gcc.segment2||'-'||gcc.segment3||'-'||gcc.segment4||'-'||gcc.segment5||'-'||gcc.segment6
     ||'-'||gcc.segment7||'-'||gcc.segment8||'-'||gcc.segment9 gl_account ,
     	   gjh.NAME          journal_entry,
     	   xte.source_id_int_1,
     	   xal.accounting_date
     FROM   gl_je_headers gjh ,
     gl_je_batches gjb ,
     gl_je_sources_b gjs ,
     gl_je_lines gjl ,
     gl_code_combinations gcc ,
     gl_ledgers gl ,
     gl_import_references imp ,
     xla_ae_lines xal ,
     xla_ae_headers xah ,
     xla_events xe ,
     xla_transaction_entities xte
     WHERE  1 = 1
     AND    gjh.je_batch_id = gjb.je_batch_id
     AND    gjh.je_source = gjs.je_source_name
     AND    gjh.je_header_id = gjl.je_header_id
     AND    gjl.code_combination_id = gcc.code_combination_id
     AND    gjh.ledger_id = gl.ledger_id
     AND    gjl.je_header_id = imp.je_header_id (+)
     AND    gjl.je_line_num = imp.je_line_num (+)
     AND    imp.gl_sl_link_id = xal.gl_sl_link_id (+)
     AND    imp.gl_sl_link_table = xal.gl_sl_link_table (+)
     AND    xal.application_id = xah.application_id (+)
     AND    xal.ae_header_id = xah.ae_header_id (+)
     AND    xah.application_id = xe.application_id (+)
     AND    xah.event_id = xe.event_id (+)
     AND    xe.application_id = xte.application_id (+)
     AND    xe.entity_id = xte.entity_id (+)
     --AND    xte.source_id_int_1 = trx.customer_trx_id
     AND    xte.entity_code <> 'RECEIPTS'
     AND    gjs.je_source_name = 'Receivables'
     AND    (
     gjh.period_name IN ( :p_period )
     OR least(:p_period) IS NULL )
     AND    gcc.segment4  LIKE '4%' 		
     ) */
     gl_dist AS
     (
            SELECT
                   y.customer_trx_line_id
                 , y.customer_trx_id
                 , y.gl_account
            FROM   (
                          SELECT
                                 rctgd.customer_trx_line_id
                               , rctgd.customer_trx_id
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
                                 ||gcc.segment9 AS gl_account
                               , ROW_NUMBER() OVER
                                                   (
                                                     PARTITION BY rctgd.customer_trx_line_id
                                                     ORDER BY NVL(rctgd.latest_rec_flag,'Y') DESC
                                                     , rctgd.cust_trx_line_gl_dist_id
                                                   )
                                 rn
                          FROM   ra_cust_trx_line_gl_dist_all rctgd
                               , gl_code_combinations gcc
                          WHERE  rctgd.code_combination_id = gcc.code_combination_id
                          AND    rctgd.account_class = 'REV'
                          AND    NVL(rctgd.latest_rec_flag,'Y') = 'Y' ) y
            WHERE  y.rn = 1 )
   ,
     /* One journal entry + accounting date per invoice header */
     xla_hdr AS
     (
            SELECT
                   z.customer_trx_id
                 , z.journal_entry
                 , z.accounting_date
                 , z.journal_status
                 , z.ae_header_id
                 , z.code_combination_id
                 , z.tax_gl_account
            FROM   (
                          SELECT
                                 xte.source_id_int_1 AS customer_trx_id
                               , gjh.name AS journal_entry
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
                               , ROW_NUMBER() OVER
                                                   (
                                                     PARTITION BY xte.source_id_int_1
                                                     ORDER BY xal.accounting_date DESC
                                                     , gjh.je_header_id DESC
                                                     , gjl.je_line_num
                                                   )
                                 rn
                          FROM   gl_je_headers gjh
                               , gl_je_batches gjb
                               , gl_je_sources_b gjs
                               , gl_je_lines gjl
                               , gl_import_references imp
                               , xla_ae_lines xal
                               , xla_ae_headers xah
                               , xla_events xe
                               , xla_transaction_entities xte
                               , gl_code_combinations gcc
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
                          AND    xe.application_id = xte.application_id
                          AND    xe.entity_id = xte.entity_id
                          AND    gjs.je_source_name = 'Receivables'
                          AND    xte.entity_code <> 'RECEIPTS'
                          AND    xah.GL_TRANSFER_STATUS_CODE = 'Y'
                          AND    (
                                   gjh.period_name IN (:p_period)
                                   OR LEAST(:p_period) IS NULL )
                          AND    gcc.code_combination_id = xal.code_combination_id
                          AND    xal.ACCOUNTING_CLASS_CODE = 'TAX' ) z
            WHERE  z.rn = 1 )
   , TAX_Details AS
     (
              SELECT
                       customer_trx_id_Tax
                     , SUM(Local_Tax) Local_Tax
                     , SUM(State_tax) State_tax
                     , SUM(HST) HST
                     , SUM(GST) GST
                     , SUM(PST) PST
              FROM     (
                              SELECT
                                     -- to_char(sum(c.extended_amount),fnd_currency.get_format_mask(trx.invoice_currency_code,40)) extended_amount_Tax
                                     v.tax_rate_code code_Tax
                                     -- , z.tax_full_name full_name_Tax
                                   , c.customer_trx_id customer_trx_id_Tax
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
                              FROM   ra_customer_trx_lines_all c
                                   , zx_rates_vl v
                                   , ra_customer_trx_lines_all c_line
                                   , ar_lookups lkp
                                   , ra_customer_trx_all trx
                                   , zx_lines_v z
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
                              --AND      trx.trx_number='3000126'
                       )
              group by customer_trx_id_Tax)
----------------Main Select----------------------
SELECT
         rcta.trx_number document_number
       , rctt.name document_type
       , TO_CHAR(rcta.trx_date,'YYYY-MM-DD') document_date
         -- , rctla.extended_amount line_amt
       , NVL(ROUND(rcta.EXCHANGE_RATE,7),1) * sum(rctla.TAX_RECOVERABLE) tax_amt_USD
	   , sum(rctla.TAX_RECOVERABLE) tax_amt
       , rcta.invoice_currency_code
       , hp_bill.party_name customer_name
       , hca_bill.account_number customer_number
       , addr.bill_to_city
       , addr.bill_to_state
       , addr.country
       , amt.invoice_amount
       , NVL(ROUND(rcta.EXCHANGE_RATE,7),1)* amt.invoice_amount invoice_amount_USD
       , amt.taxable_amount
       , NVL(ROUND(rcta.EXCHANGE_RATE,7),1)* amt.taxable_amount taxable_amount_USD
       , rcta.customer_trx_id
       , xle.name
         /* ,
         --hou.name entity,
         (
         SELECT
         xle.legal_entity_name
         FROM   XLE_LE_OU_LEDGER_V xle
         WHERE  1 = 1
         AND    xle.legal_entity_id = rcta.LEGAL_ENTITY_ID
         AND    ROWNUM = 1) entity */
       , NVL(ROUND(rcta.EXCHANGE_RATE,7),1) fx_rate
       , ftt.territory_short_name
       , TO_CHAR(xh.accounting_date,'YYYY-MM-DD') accounting_date
       , xh.journal_entry
       , xh.journal_status
       , xh.tax_gl_account gl_account
       , xh.ae_header_id
       , NVL(ROUND(rcta.EXCHANGE_RATE,7),1) * TD.PST PST_USD
       , NVL(ROUND(rcta.EXCHANGE_RATE,7),1) * TD.GST GST_USD
       , NVL(ROUND(rcta.EXCHANGE_RATE,7),1) * TD.HST HST_USD
       , NVL(ROUND(rcta.EXCHANGE_RATE,7),1) * TD.State_tax State_tax_USD
       , NVL(ROUND(rcta.EXCHANGE_RATE,7),1) * TD.Local_Tax Local_Tax_USD
FROM     ra_customer_trx_all rcta
       , ra_customer_trx_lines_all rctla
       , RA_CUST_TRX_TYPES_ALL rctt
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
       , gl_dist gd
       , xla_hdr xh
         -- , XLE_LE_OU_LEDGER_V
       , XLE_FIRSTPARTY_INFORMATION_V xle
       , TAX_Details TD
WHERE    1 = 1
AND      rcta.customer_trx_id = rctla.customer_trx_id
AND      rcta.CUST_TRX_TYPE_SEQ_ID = rctt.CUST_TRX_TYPE_SEQ_ID
AND      rcta.bill_to_customer_id = hca_bill.cust_account_id (+)
AND      hp_bill.party_id (+) = hca_bill.party_id
AND      hou.organization_id = rcta.org_id
AND      rcta.bill_to_customer_id = addr.cust_account_id(+)
AND      rctla.LINE_TYPE <> 'TAX'
AND      amt.customer_trx_id = rctla.customer_trx_id
AND      addr.country = ftt.territory_code
AND      ftt.language = 'US'
AND      rcta.customer_trx_id= td.customer_trx_id_Tax(+)
AND      (
           hou.name IN ( :p_bu )
           OR least(:p_bu) IS NULL
           OR hou.name IS NULL )
AND      gd.customer_trx_line_id(+) = rctla.customer_trx_line_id
AND      xh.customer_trx_id = rcta.customer_trx_id
AND      xle.legal_entity_id = rcta.LEGAL_ENTITY_ID
         -- AND    rctla.extended_amount >= 1
         -- AND    rctla.TAX_RECOVERABLE >= 1
         -- AND    rctla.extended_amount > 0 --Added this to remove negative and zero lines.
         -- AND    rctla.TAX_RECOVERABLE > 0 --Added this to remove negative and zero lines.
         -- AND rcta.trx_number = '16012' ---16012- this has other tax
         --and rcta.customer_trx_id = 327248
GROUP BY rcta.trx_number
       , rctt.name
       , TO_CHAR(rcta.trx_date,'YYYY-MM-DD')
         -- , rctla.extended_amount
       , rcta.invoice_currency_code
       , hp_bill.party_name
       , hca_bill.account_number
       , addr.bill_to_city
       , addr.bill_to_state
       , addr.country
       , amt.invoice_amount
       , NVL(ROUND(rcta.EXCHANGE_RATE,7),1)* amt.taxable_amount
       , amt.taxable_amount
       , NVL(ROUND(rcta.EXCHANGE_RATE,7),1)* amt.invoice_amount
       , rcta.customer_trx_id
       , xle.name
       , NVL(ROUND(rcta.EXCHANGE_RATE,7),1)
       , ftt.territory_short_name
       , TO_CHAR(xh.accounting_date,'YYYY-MM-DD')
       , xh.journal_entry
       , xh.journal_status
       , xh.tax_gl_account
       , xh.ae_header_id
       , NVL(ROUND(rcta.EXCHANGE_RATE,7),1) * TD.PST
       , NVL(ROUND(rcta.EXCHANGE_RATE,7),1) * TD.GST
       , NVL(ROUND(rcta.EXCHANGE_RATE,7),1) * TD.HST
       , NVL(ROUND(rcta.EXCHANGE_RATE,7),1) * TD.State_tax
       , NVL(ROUND(rcta.EXCHANGE_RATE,7),1) * TD.Local_Tax