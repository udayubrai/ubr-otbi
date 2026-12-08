-- ============================================================
-- REPORT  : Journals Subledger (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_V, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_LEDGERS, PO_HEADERS_ALL, POZ_SUPPLIERS_V, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 787.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       'AP' line_type
       /* Payables */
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
     ,
       /*TO_CHAR(aid.accounting_date, 'MM/DD/YY')*/
       TO_CHAR(ael.accounting_date, 'MM/DD/YY') accounting_date
     , NVL(ail.attribute1, pov.vendor_name) vendor_customer_name --,GEL.ATTRIBUTE1)
     , aia.invoice_num transaction_number
     , aia.invoice_date transaction_date
     , TO_CHAR(aia.creation_date, 'MM/DD/YY') trx_creation_date
     , ael.description line_description
     , ael.currency_code
     , geh.je_header_id
     , gel.je_line_num
     , gel.description je_line_description
     , geh.description je_hdr_description
     , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr) accounted_amount
     , gel.code_combination_id
     , gll.chart_of_accounts_id
       ---  ,1,1,1,1
     , xdl.application_id
     , xdl.ref_ae_header_id
     , xdl.temp_line_num
     , xdl.ae_header_id
     , gll.ledger_id
     , gll.currency_code gll_currency_code
       -- ADDED on 25-May-2026
     , Category.CATEGORY_NAME AS Product_Category
     , esi.item_number AS Item
     , nvl(esi.Description, ail.DESCRIPTION) AS Item_Description
     , gc.segment4 AS Location
     , gl_flexfields_pkg.get_description_sql(gc.chart_of_accounts_id, 4, gc.segment4) AS Location_Description
     , pha.segment1 AS PO_Number
     , geh.status
     , aeh.accounting_entry_status_code
     , aeh.gl_transfer_status_code
FROM   gl_import_references gir
     , gl_je_batches gjb
     , gl_je_headers geh
     , gl_je_lines gel
     , gl_ledgers gll
     , ap_invoice_distributions_all aid
     , xla_distribution_links xdl
     , xla_ae_headers aeh
     , xla_ae_lines ael
     , ap_invoices_all aia
     , poz_suppliers_v pov
     , ap_invoice_lines_all ail
     , EGP_SYSTEM_ITEMS_V esi
     , PO_headers_all pha
     , EGP_CATEGORIES_VL Category
     , gl_code_combinations GC
WHERE  1 = 1
AND    geh.je_source = 'Payables'
AND    aeh.ledger_id = gll.ledger_id
AND    gel.ledger_id = gll.ledger_id
AND    gel.ledger_id = ael.ledger_id
AND    geh.je_batch_id = gjb.je_batch_id
AND    geh.je_header_id = gel.je_header_id
AND    gir.je_header_id = gel.je_header_id
AND    gir.je_line_num = gel.je_line_num
AND    gir.gl_sl_link_id = ael.gl_sl_link_id
AND    gir.gl_sl_link_table = ael.gl_sl_link_table
AND    aeh.ae_header_id = ael.ae_header_id
AND    xdl.ae_header_id = ael.ae_header_id
AND    xdl.ae_line_num = ael.ae_line_num
AND    xdl.event_id = aeh.event_id
AND    xdl.source_distribution_id_num_1 = aid.invoice_distribution_id(+)
AND    xdl.source_distribution_type = 'AP_INV_DIST'
AND    aia.invoice_id = aid.invoice_id
AND    aia.vendor_id = pov.vendor_id(+)
AND    aia.invoice_id(+) = ail.invoice_id
AND    aid.invoice_line_number = ail.line_number
AND    ail.inventory_item_id=esi.inventory_item_id(+)
AND    Ail.Org_Id=Esi.Organization_Id(+)
AND    Ail.Po_Header_Id = Pha.Po_Header_Id(+)
AND    ail.PURCHASING_CATEGORY_ID= Category.Category_id(+)
AND    GC.code_combination_id(+) = aid.dist_code_combination_id
AND    GC.segment3='20190'
       -- and aia.invoice_num='KR100015-test'
       /*AND     aid.org_id NOT IN (300000001493140,
       300000001493143)*/
       --    AND gll.ledger_id in (300000007263022)
AND    geh.status = 'P'
AND    aeh.gl_transfer_status_code = 'Y'
AND    aeh.accounting_entry_status_code = 'F'
       /* AND    (
       gll.name = :p_ledger_name
       OR :p_ledger_name IS NULL )
       AND    geh.period_name IN
       (
       SELECT
       glp.period_name
       FROM   gl_periods glp
       WHERE  glp.start_date >= NVL(
       (
       SELECT
       glp_from.start_date
       FROM   gl_periods glp_from
       WHERE  glp_from.period_name = :p_period_from) ,glp.start_date)
       AND    glp.end_date <= NVL(
       (
       SELECT
       glp_to.end_date
       FROM   gl_periods glp_to
       WHERE  glp_to.period_name = :p_period_to) ,glp.end_date)) */