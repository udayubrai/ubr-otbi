-- ============================================================
-- REPORT  : Journals Accounting (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_SYSTEM_PARAMETERS_ALL, EGP_SYSTEM_ITEMS_VL, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_LEDGERS, HZ_CUST_ACCOUNTS, HZ_PARTIES, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1090.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       /*+ MATERIALIZE PARALLEL(xdl,8) PARALLEL(dist,8) */
       'AR' line_type
     , geh.je_source
     , to_char(geh.posted_Date,'MM/DD/YY') geh_posted_Date
     , to_char(geh.creation_Date,'MM/DD/YY') geh_creation_Date
     , gjb.je_batch_id
     , gjb.created_by batch_created_by
     , geh.name journal_name
     , gjb.name batch_name
     , gjb.description batch_description
     , geh.posting_acct_seq_value
     , aeh.je_category_name
     , geh.period_name
     , TO_CHAR(ael.accounting_date, 'MM/DD/YY') accounting_date
     , NVL(party.party_name, gel.attribute1) vendor_customer_name
     , trx.trx_number transaction_number
     , trx.trx_date transaction_date
     , TO_CHAR(trx.creation_date, 'MM/DD/YY') trx_creation_date
     , trxl.DESCRIPTION line_description
     , ael.currency_code
     , geh.je_header_id
     , gel.je_line_num
     , gel.description je_line_description
     , geh.description je_hdr_description
     , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr) accounted_amount
       -- , gel.code_combination_id
     , ael.code_combination_id
     , gll.chart_of_accounts_id
     , xdl.application_id
     , xdl.ref_ae_header_id
     , xdl.temp_line_num
     , xdl.ae_header_id
     , gll.ledger_id
     , gll.currency_code gll_currency_code
     , NULL AS Product_Category
     , eitem.item_number AS Item
     , nvl(eitem.Description, trxl.DESCRIPTION) AS Item_Description
     , gc.segment4 AS Location
     , gl_flexfields_pkg.get_description_sql(gc.chart_of_accounts_id, 4, gc.segment4) AS Location_Description
	 , gc.segment1
                     ||'-'
                     ||gc.segment2
                     ||'-'
                     ||gc.segment3
                     ||'-'
                     ||gc.segment4
                     ||'-'
                     ||gc.segment5
                     ||'-'
                     ||gc.segment6
                     ||'-'
                     ||gc.segment7
                     ||'-'
                     ||gc.segment8 all_segments
     , trx.PURCHASE_ORDER AS PO_Number
FROM   xla_distribution_links xdl
     , xla_ae_headers aeh
     , xla_ae_lines ael
     , gl_import_references gir
     , gl_je_lines gel
     , gl_ledgers gll
     , gl_je_batches gjb
     , gl_je_headers geh
     , ra_cust_trx_line_gl_dist_all dist
     , ra_customer_trx_all trx
     , ra_customer_trx_lines_all trxl
     , hz_parties party
     , hz_cust_accounts cust
     , egp_system_items_vl eitem
     , ar_system_parameters_all sysp
     , gl_code_combinations GC
WHERE  1 = 1
AND    dist.cust_trx_line_gl_dist_id(+) = xdl.source_distribution_id_num_1
AND    dist.customer_trx_id = trx.customer_trx_id(+)
AND    trxl.customer_trx_id(+) = dist.customer_trx_id
AND    trxl.customer_trx_line_id(+) = dist.customer_trx_line_id
AND    trx.bill_to_customer_id = cust.cust_account_id(+)
AND    cust.party_id = party.party_id(+)
AND    xdl.ae_header_id = ael.ae_header_id
AND    xdl.ae_line_num = ael.ae_line_num
AND    xdl.event_id = aeh.event_id
AND    aeh.ae_header_id = ael.ae_header_id
AND    aeh.ledger_id = gll.ledger_id
AND    gel.ledger_id = gll.ledger_id
-- AND    geh.status = 'P'
AND    ael.gl_sl_link_id = gir.gl_sl_link_id
AND    ael.gl_sl_link_table = gir.gl_sl_link_table
AND    geh.je_source = 'Receivables'
AND    xdl.source_distribution_type = 'RA_CUST_TRX_LINE_GL_DIST_ALL'
AND    gir.je_header_id = gel.je_header_id
AND    gir.je_line_num = gel.je_line_num
AND    geh.je_header_id = gel.je_header_id
AND    gjb.je_batch_id = geh.je_batch_id
AND    gel.ledger_id = gll.ledger_id
-- AND    aeh.gl_transfer_status_code = 'Y'
-- AND    aeh.accounting_entry_status_code = 'F'
AND    trx.trx_number='400063'
-- AND    TO_NUMBER(gir.reference_7) = ael.ae_header_id
-- AND    TO_NUMBER(gir.reference_8) = ael.ae_line_num
AND    gel.ledger_id = ael.ledger_id
AND    trxl.inventory_item_id = eitem.inventory_item_id (+)
AND    trxl.org_id = sysp.org_id(+)
AND    ael.CODE_COMBINATION_ID = gc.CODE_COMBINATION_ID(+)
AND    
          sysp.item_validation_org_id = eitem.organization_id(+)