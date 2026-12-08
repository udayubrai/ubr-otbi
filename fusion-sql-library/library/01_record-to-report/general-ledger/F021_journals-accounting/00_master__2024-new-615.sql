-- ============================================================
-- REPORT  : Journals Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, AP_XLA, FND_TREE_NODE, FND_TREE_VERSION, FND_VS_TYPED_VALUES_VL, GL_CODE_COMBINATIONS, GL_DATA, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_CATEGORIES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES, GL_LEDGERS, HZ_PARTIES, POZ_SUPPLIERS_V, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS
-- PARAMS  : :P_ACCOUNTING_PERIOD, :P_COMPANY, :P_JOURNAL_CATEGORY, :P_JOURNAL_SOURCE, :P_LEDGER_ID, :P_PARENT_ACCOUNT
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 615.sql (last saved 2025-07-28)
-- FAMILY  : F021 (master)
-- TAGS    : journals, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH acc_parent
     AS (SELECT ftn.pk1_start_value  acc_value,
                ftn.parent_pk1_value parent_acc_value,
                fvtv.description     parent_acc_desc
         FROM   fnd_tree_version ftv,
                fnd_tree_node ftn,
                fnd_vs_typed_values_vl fvtv
         WHERE  ftv.tree_version_id = ftn.tree_version_id
                AND ftv.tree_structure_code = 'GL_ACCT_FLEX'
                AND ftn.tree_structure_code = 'GL_ACCT_FLEX'
                AND ( SYSDATE BETWEEN ftv.effective_start_date AND
                                      Nvl(ftv.effective_end_date, SYSDATE
                                          + 1) )
                AND ftn.tree_code = 'Account SN_JP_Ledger'
                AND ftn.tree_code = ftv.tree_code
                AND ftn.enterprise_id = ftv.enterprise_id
                AND fvtv.value_set_code = 'Account SN_JP_Ledger'
                AND ftn.parent_pk1_value = fvtv.value
                AND ftn.child_count = 0),
     offset_hrs
     AS (SELECT Nvl(To_number(Substr(
                    Tz_offset(fnd_profile.Value('FND_TIMEZONE')), 1, 3)
                    ), 0) /
                           24 AS add_hrs
         FROM   dual),
     category
     AS (SELECT fvtv.value,
                fvtv.description
         FROM   fnd_vs_typed_values_vl fvtv
         WHERE  fvtv.value_set_code = 'Account SN_JP_Ledger'),
     department
     AS (SELECT fvtv.value,
                fvtv.description
         FROM   fnd_vs_typed_values_vl fvtv
         WHERE  fvtv.value_set_code = 'CostCenter SN_JP_Ledger'),
     ap_xla
     AS (SELECT gjl.je_header_id,
                gjl.je_line_num,
                gir.gl_sl_link_id,
                xal.ae_header_id,
                xal.ae_line_num,
                aila.invoice_id,
                Decode(xal.accounting_class_code, 'ITEM EXPENSE',
                aila.line_number,
                                                  NULL) inv_line_num,
                SUM(Nvl(xdl.unrounded_accounted_dr, 0)) dr_amt,
                SUM(Nvl(xdl.unrounded_accounted_cr, 0)) cr_amt
         FROM   gl_je_headers gjh,
                gl_je_lines gjl,
                gl_import_references gir,
                xla_ae_lines xal,
                xla_ae_headers xah,
                xla_distribution_links xdl,
                ap_invoice_distributions_all aida,
                ap_invoice_lines_all aila
         WHERE  1 = 1
                AND gjh.status = 'P'
                AND gjh.je_header_id = gjl.je_header_id
                AND gjh.je_category = 'Purchase Invoices'
                AND gjl.je_header_id = gir.je_header_id(+)
                AND gjl.je_line_num = gir.je_line_num(+)
                AND gir.gl_sl_link_id = xal.gl_sl_link_id(+)
                AND gir.gl_sl_link_table = xal.gl_sl_link_table(+)
                AND xal.ae_header_id = xah.ae_header_id(+)
                AND xal.application_id = xah.application_id(+)
                AND xal.ae_header_id = xdl.ae_header_id(+)
                AND xal.ae_line_num = xdl.ae_line_num(+)
                AND xdl.source_distribution_id_num_1 =
                    aida.invoice_distribution_id(+)
                AND xdl.source_distribution_type(+) = 'AP_INV_DIST'
                AND aida.invoice_id = aila.invoice_id(+)
                AND aida.invoice_line_number = aila.line_number(+)
                --AND aia.invoice_id = 3682662
                AND gjh.period_name = :p_accounting_period
                AND gjl.period_name = :p_accounting_period
                AND gjh.ledger_id = :p_ledger_id
                AND ( gjh.je_source IN ( :p_journal_source )
                       OR Least(:p_journal_source) IS NULL )
                AND ( gjh.je_category IN ( :p_journal_category )
                       OR Least(:p_journal_category) IS NULL )
         GROUP  BY gjl.je_header_id,
                   gjl.je_line_num,
                   gir.gl_sl_link_id,
                   xal.ae_header_id,
                   xal.ae_line_num,
                   aila.invoice_id,
                   Decode(xal.accounting_class_code, 'ITEM EXPENSE',
        aila.line_number,
                                                     NULL)),
     gl_data
     AS (SELECT gjh.je_batch_id,
                gjh.je_header_id,
                gjl.je_line_num,
                gjh.period_name,
                gll.name                 ledgder_name,
                gjh.je_source,
                gjh.je_category,
                gjh.posted_date,
                gjh.creation_date + add_hrs creation_date,
                gjh.created_by,
                gjh.status               head_post,
                gjl.status               line_post,
                gjb.name                 batch_name,
                gjb.actual_flag,
                gjh.name                 head_name,
                Nvl(gjl.accounted_dr, 0) dr_amt,
                Nvl(gjl.accounted_cr, 0) cr_amt,
                gcc.segment1             company,
                gcc.segment2             costcenter,
                gcc.segment3             account,
                gcc.segment4             subcategory,
                gcc.segment5             party,
                gcc.segment6             channel,
                gcc.segment7             region,
                gcc.segment8             intercompany,
                gcc.segment9             project,
                gcc.segment10            spare1,
                gcc.segment11            spare2,
                gcc.segment12            spare3,
                gcc.segment1
                ||'.'
                ||gcc.segment2
                ||'.'
                ||gcc.segment3
                ||'.'
                ||gcc.segment4
                ||'.'
                ||gcc.segment5
                ||'.'
                ||gcc.segment6
                ||'.'
                ||gcc.segment7
                ||'.'
                ||gcc.segment8
                ||'.'
                ||gcc.segment9
                ||'.'
                ||gcc.segment10
                ||'.'
                ||gcc.segment11
                ||'.'
                ||gcc.segment12          AS gl_account,
                acp_tab.parent_acc_desc  expense_group,
                dpt_tab.description      department,
                cat_tab.description      category
         FROM   gl_je_headers gjh,
                gl_je_lines gjl,
                gl_ledgers gll,
                gl_je_batches gjb,
                gl_je_sources gjs,
                gl_je_categories gjc,
                gl_code_combinations gcc,
                acc_parent acp_tab,
                category cat_tab,
                department dpt_tab,
				offset_hrs
         WHERE  1 = 1
                AND gjh.status = 'P'
                AND gjh.je_header_id = gjl.je_header_id
                AND gjl.ledger_id = gll.ledger_id
                AND gjh.je_batch_id = gjb.je_batch_id(+)
                AND gjh.je_source = gjs.je_source_name
                AND gjh.je_category = gjc.je_category_name
                AND gjl.code_combination_id = gcc.code_combination_id
                AND gcc.segment3 = acp_tab.acc_value(+)
                AND gcc.segment3 = cat_tab.value(+)
                AND gcc.segment2 = dpt_tab.value(+)
                AND gjh.period_name = :p_accounting_period
                AND gjl.period_name = :p_accounting_period
                AND gjh.ledger_id = :p_ledger_id
                AND ( gcc.
				IN ( :p_company ) )
                AND ( gjh.je_source IN ( :p_journal_source )
                       OR Least(:p_journal_source) IS NULL )
                AND ( gjh.je_category IN ( :p_journal_category )
                       OR Least(:p_journal_category) IS NULL )
                AND ( acp_tab.parent_acc_value IN ( :p_parent_account )
                       OR Least(:p_parent_account) IS NULL )
        --AND (gcc.segment3 IN (:p_account) OR least(:p_account) IS NULL)
        --AND (gcc.segment5 IN (:p_party) OR least(:p_party) IS NULL)
        --AND (gcc.segment6 IN (:p_channel) OR least(:p_channel) IS NULL)
        --AND ( gjh.status IN ( :p_posting_status )
        --OR Least(:p_posting_status) IS NULL )
        ) SELECT gld.*,
       apx.dr_amt - apx.cr_amt            amount,
       aia.invoice_num,
       aia.invoice_date,
       Nvl(pv.vendor_name, hp.party_name) supplier_name,
       aila.description                   description,
       aila.attribute1                    coupa_po_number,
       aila.attribute5                    project_no,
       aila.attribute4                    brand,
       aila.attribute2                    project_sku,
       aila.attribute3                    commodity,
       aila.attribute6                    sku_activity,
       aia.attribute5                     service_period,
       aia.invoice_id                     transaction_id
FROM   ap_xla apx,
       gl_data gld,
       ap_invoice_lines_all aila,
       ap_invoices_all aia,
       poz_suppliers_v pv,
       hz_parties hp
WHERE  1 = 1
       AND gld.je_category = 'Purchase Invoices'
       AND gld.je_header_id = apx.je_header_id
       AND gld.je_line_num = apx.je_line_num
       AND apx.invoice_id = aila.invoice_id(+)
       AND apx.inv_line_num = aila.line_number(+)
       AND apx.invoice_id = aia.invoice_id(+)
       AND aia.vendor_id = pv.vendor_id(+)
       AND aia.party_id = hp.party_id(+)
-- AND gld.je_header_id = 8622266
-- AND gld.je_line_num = 46
-- 8384264
--150,283,505,506    */
UNION ALL
SELECT gld.*,
       gld.dr_amt - gld.cr_amt amount,
       NULL                    invoice_num,
       NULL                    invoice_date,
       NULL                    supplier_name,
       NULL                    description,
       NULL                    coupa_po_number,
       NULL                    project_no,
       NULL                    brand,
       NULL                    project_sku,
       NULL                    commodity,
       NULL                    sku_activity,
       NULL                    service_period,
       NULL                    transaction_id
FROM   gl_data gld
WHERE  1 = 1
       AND gld.je_category != 'Purchase Invoices'
--AND gld.je_header_id = 8622266
ORDER  BY 1,
          2,
          3