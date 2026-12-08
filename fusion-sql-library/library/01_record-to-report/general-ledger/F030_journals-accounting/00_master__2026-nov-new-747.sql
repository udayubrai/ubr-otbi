-- ============================================================
-- REPORT  : Journals Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES_B, GL_LEDGERS, HR_OPERATING_UNITS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, JE_SOURCE_KEY, RA_BATCH_SOURCES_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_ACCT_NUMBER, :P_BU, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 747.sql (last saved 2026-11-25)
-- FAMILY  : F030 (master)
-- TAGS    : journals, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===========================================================================================================*
|                   			VM Revenue By Customer By State Report                 	 		 		|
|---------------------------------------------------------------------------------------------------------- |
|                           		MODIFICATION LOG                                         		 		|
|---------------------------------------------------------------------------------------------------------- |
|   Date         		|   Author          |   Description                    								|
|---------------------  |------------------ |---------------------------------------------------------------|
| 24 April 2026    		| Uday Bhasker      | Added  province for CA country 						 		|
| 11 May 2026    		| Uday Bhasker      | Removed Manual source as confirmed by Vince 			 		|
| 11 May 2026    		| Uday Bhasker      | Added entered amount, fx and currency code 			 		|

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
                       , ship.ship_to_city
                       , ship.ship_to_state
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
               LEFT JOIN
                         (
                                SELECT
                                       *
                                FROM   (
                                              SELECT
                                                     hcasa.cust_account_id
                                                   , loc.city AS ship_to_city
                                                   , NVL(loc.state,loc.province) AS ship_to_state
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
                                              WHERE  hcsua.site_use_code = 'SHIP_TO' )
                                WHERE  rn = 1 ) ship
               ON        hca.cust_account_id = ship.cust_account_id
               WHERE     1 = 1
               --and hca.cust_account_id = 300000053980707
     )
-----------------Main SELECT-------------------------
SELECT
         *
FROM     (
                SELECT
                       trx.trx_date transaction_date
                     , gjh.NAME journal_entry
                     , gjs.je_source_key source_document
                     , gjh.period_name
                     , gcc.segment1 company
                     , gcc.segment2 line_of_business
                     , gcc.segment3 department
                     , gcc.segment4 account
                     , gcc.segment5 location
                     , gcc.segment6 product_line
                     , gcc.segment7 intercompany
                     , gcc.segment8 future1
                     , gcc.segment9 future2
                     , (
                              SELECT
                                     xle.legal_entity_name
                              FROM   XLE_LE_OU_LEDGER_V xle
                              WHERE  1 = 1
                              AND    xle.legal_entity_id = trx.LEGAL_ENTITY_ID
                              AND    ROWNUM = 1)
                       --
                       entity
                     , ( gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 1, gcc.segment1)
                       ||'-'
                       ||gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 2, gcc.segment2)
                       ||'-'
                       ||gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 3, gcc.segment3)
                       ||'-'
                       ||gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 4, gcc.segment4)
                       ||'-'
                       ||gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 5, gcc.segment5)
                       ||'-'
                       ||gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 6, gcc.segment6)
                       ||'-'
                       ||gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 7, gcc.segment7)
                       ||'-'
                       ||gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 8, gcc.segment8)
                       ||'-'
                       ||gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 9, gcc.segment9) ) --
                       acc_desc
                     , Nvl(xal.accounted_dr, 0) debit_amount
                     , Nvl(xal.accounted_cr, 0) credit_amount
                     , ( COALESCE(xal.accounted_dr, gjl.accounted_dr, 0) - COALESCE(xal.accounted_cr, gjl.accounted_cr, 0) ) net_amount
                     , Nvl(xal.ENTERED_DR, 0) Ent_debit_amount
                     , Nvl(xal.ENTERED_CR, 0) Ent_credit_amount
                     , ( COALESCE(xal.ENTERED_DR, gjl.ENTERED_DR, 0) - COALESCE(xal.ENTERED_CR, gjl.ENTERED_CR, 0) ) ent_net_amount
                     , Nvl(hp_bill.party_name, (
                              SELECT
                                     hp.party_name
                              FROM   hz_cust_accounts acc
                                   , hz_parties hp
                              WHERE  1 = 1
                              AND    xal.sr6 = acc.account_number
                              AND    acc.party_id = hp.party_id )) --
                       customer_name
                     , Nvl(hca_bill.account_number, xal.sr6) customer_number
                     , trx.trx_number invoice_number
                     , gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 6, gcc.segment6) product_line_description
                     , gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 2, gcc.segment2) LOB_description
                     , addr.bill_to_city
                     , addr.bill_to_state
                     , addr.ship_to_city
                     , addr.ship_to_state
                     , gjb.name journal_batch_name
                     ,
                       CASE
                         gjb.status
                       WHEN
                         'U'
                       THEN
                         'Unposted'
                       WHEN
                         'P'
                       THEN
                         'Posted'
                       WHEN
                         'S'
                       THEN
                         'Selected for Posting'
                       WHEN
                         'I'
                       THEN
                         'Posting In Process'
                       ELSE
                         'Error / Other'
                       END--
                       AS batch_status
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
                       END --
                       AS journal_status
                     ,
                       CASE
                         gjb.approval_status_code
                       WHEN
                         'Z'
                       THEN
                         'Not Required'
                       WHEN
                         'I'
                       THEN
                         'In Process'
                       WHEN
                         'A'
                       THEN
                         'Approved'
                       WHEN
                         'R'
                       THEN
                         'Required'
                       WHEN
                         'J'
                       THEN
                         'Rejected'
                       WHEN
                         'V'
                       THEN
                         'Validation Failed'
                       ELSE
                         'Unknown'
                       END --
                       AS approval_status
                     , gl.name AS ledger_name
                     , gjb.approval_status_code AS approval_status_code
                     , gjb.status AS batch_status_code
                     , gjh.status AS journal_status_code
                     , xte.source_id_int_1
                     , hou.name BU_Name
                     , gjs.je_source_key Transaction_source
                     , batch.name batch_source_name
                     , rctt.name document_type
					 , xal.accounting_date
					 , NVL(ROUND(trx.EXCHANGE_RATE,7),1) fx_rate
					 , trx.invoice_currency_code
					 , gjh.posted_date
					 , gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 4, gcc.segment4) Account_Desc
                FROM   gl_je_headers gjh
                     , gl_je_batches gjb
                     , gl_je_sources_b gjs
                     , gl_je_lines gjl
                     , gl_code_combinations gcc
                     , gl_ledgers gl
                     , gl_import_references imp
                     , xla_ae_lines xal
                     , xla_ae_headers xah
                     , xla_events xe
                     , xla_transaction_entities xte
                     , ra_customer_trx_all trx
                     , hz_cust_accounts hca_bill
                     , hz_parties hp_bill
                     , hr_operating_units hou
                     , address addr
                     , RA_CUST_TRX_TYPES_ALL rctt
                     , ra_batch_sources_all batch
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
                AND    xte.source_id_int_1 = trx.customer_trx_id
                AND    trx.bill_to_customer_id = hca_bill.cust_account_id (+)
                AND    hp_bill.party_id (+) = hca_bill.party_id
                AND    xte.entity_code <> 'RECEIPTS'
                AND    gjs.je_source_name = 'Receivables'
                AND    trx.org_id = hou.organization_id(+)
                AND    trx.bill_to_customer_id = addr.cust_account_id(+)
                AND    trx.batch_source_seq_id = batch.batch_source_seq_id
                AND    trx.CUST_TRX_TYPE_SEQ_ID = rctt.CUST_TRX_TYPE_SEQ_ID
                AND    (
                         gjh.period_name IN ( :p_period )
                         OR least(:p_period) IS NULL )
                AND    (
                         hca_bill.account_number IN ( :p_acct_number )
                         OR least(:p_acct_number) IS NULL )
                AND    (
                         hou.name IN ( :p_bu )
                         OR least(:p_bu) IS NULL
                         OR hou.name IS NULL )
                -- AND    (
                         -- :p_source IN ('Receivables'
                                     -- , 'All')
                         -- OR :p_source IS NULL )
                AND    gcc.segment4 LIKE '4%'
                --and    trx.trx_number =  '350296' --'1000003' --'INV0095424'
                --and    gjh.name = 'Jul-23 Conversion'
                --and     xal.accounted_cr = 565.21
                /* UNION ALL
                (SELECT
                CAST(NULL AS VARCHAR2(30)) transaction_date
                , gjh.name journal_entry
                , gjs.je_source_key source_document
                , gjh.period_name
                , gcc.segment1 company
                , gcc.segment2 line_of_business
                , gcc.segment3 department
                , gcc.segment4 account
                , gcc.segment5 location
                , gcc.segment6 product_line
                , gcc.segment7 intercompany
                , gcc.segment8 future1
                , gcc.segment9 future2
                , (
                SELECT
                xle.legal_entity_name
                FROM   XLE_LE_OU_LEDGER_V xle
                WHERE  1 = 1
                AND    xle.legal_entity_id = gjh.LEGAL_ENTITY_ID
                AND    ROWNUM = 1)
                --
                entity
                , ( gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 1, gcc.segment1)
                ||'-'
                ||gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 2, gcc.segment2)
                ||'-'
                ||gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 3, gcc.segment3)
                ||'-'
                ||gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 4, gcc.segment4)
                ||'-'
                ||gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 5, gcc.segment5)
                ||'-'
                ||gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 6, gcc.segment6)
                ||'-'
                ||gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 7, gcc.segment7)
                ||'-'
                ||gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 8, gcc.segment8)
                ||'-'
                ||gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 9, gcc.segment9) )--
                acc_desc
                , COALESCE(xal.accounted_dr, gjl.accounted_dr, 0) debit_amount
                , COALESCE(xal.accounted_cr, gjl.accounted_cr, 0) credit_amount
                , ( COALESCE(xal.accounted_dr, gjl.accounted_dr, 0) - COALESCE(xal.accounted_cr, gjl.accounted_cr, 0) ) net_amount
                , CAST(NULL AS VARCHAR2(360)) customer_name
                , CAST(NULL AS VARCHAR2(100)) customer_number
                , CAST(NULL AS VARCHAR2(100)) invoice_number
                , gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 6, gcc.segment6) product_line_description
                , gl_flexfields_pkg.Get_description_sql(gcc.chart_of_accounts_id, 2, gcc.segment2) lob_description
                , CAST(NULL AS VARCHAR2(240)) bill_to_city
                , CAST(NULL AS VARCHAR2(240)) bill_to_state
                , CAST(NULL AS VARCHAR2(240)) ship_to_city
                , CAST(NULL AS VARCHAR2(240)) ship_to_state
                , gjb.name journal_batch_name
                ,
                CASE
                gjb.status
                WHEN
                'U'
                THEN
                'Unposted'
                WHEN
                'P'
                THEN
                'Posted'
                WHEN
                'S'
                THEN
                'Selected for Posting'
                WHEN
                'I'
                THEN
                'Posting In Process'
                ELSE
                'Error / Other'
                END AS --
                batch_status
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
                END --
                AS journal_status
                ,
                CASE
                gjb.approval_status_code
                WHEN
                'Z'
                THEN
                'Not Required'
                WHEN
                'I'
                THEN
                'In Process'
                WHEN
                'A'
                THEN
                'Approved'
                WHEN
                'R'
                THEN
                'Required'
                WHEN
                'J'
                THEN
                'Rejected'
                WHEN
                'V'
                THEN
                'Validation Failed'
                ELSE
                'Unknown'
                END --
                AS approval_status
                , gl.name AS ledger_name
                , gjb.approval_status_code AS approval_status_code
                , gjb.status AS batch_status_code
                , gjh.status AS journal_status_code
                , NULL AS source_id_int_1
                , NULL AS BU_Name
                , gjs.je_source_key Transaction_source
                , NULL AS batch_source_name
                , NULL AS document_type
                FROM   gl_ledgers gl
                , gl_je_batches gjb
                , gl_je_headers gjh
                , gl_je_lines gjl
                , gl_code_combinations gcc
                , gl_import_references gir
                , xla_ae_headers xah
                , xla_ae_lines xal
                , gl_je_sources gjs
                WHERE  gl.ledger_id = gjh.ledger_id
                AND    gjb.je_batch_id = gjh.je_batch_id
                AND    gjh.je_header_id = gjl.je_header_id
                AND    gjl.code_combination_id = gcc.code_combination_id
                AND    gjb.je_batch_id = gir.je_batch_id (+)
                AND    gjh.je_header_id = gir.je_header_id (+)
                AND    gjl.je_line_num = gir.je_line_num (+)
                AND    gir.gl_sl_link_id = xal.gl_sl_link_id (+)
                AND    xal.ae_header_id = xah.ae_header_id (+)
                AND    gjh.je_source = gjs.je_source_name
                AND    gjs.JE_SOURCE_KEY in ( 'GP MESA'
                , 'Manual'
                , 'T2 GL'
                , 'Spreadsheet')
                AND    (
                gjh.period_name IN ( :p_period )
                OR LEAST(:p_period) IS NULL )
                AND    (
                :p_source IN ('Manual'
                , 'All')
                OR :p_source IS NULL )
                AND    gcc.segment4 LIKE '4%')
                */
         )
order by ledger_name
       , entity
      , invoice_number