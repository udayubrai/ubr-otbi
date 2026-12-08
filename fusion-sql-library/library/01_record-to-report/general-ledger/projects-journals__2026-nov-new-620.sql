-- ============================================================
-- REPORT  : Projects Journals (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES, GL_LEDGERS, PJB_REV_DISTRIBUTIONS, PJC_COST_DIST_LINES_ALL, PJF_PROJECTS_ALL_B, PJF_PROJECTS_ALL_TL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 620.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : projects, journals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Project_Cost_Details AS
     (
            SELECT distinct
                   pcdl.expenditure_item_id
                 , ppa.segment1
                 , ppa.project_id
            FROM   pjf_projects_all_b      ppa
                 , pjc_cost_dist_lines_all pcdl
            WHERE  ppa.project_id = pcdl.project_id)
   , Project_Rev_Details AS
     (
            SELECT
                   PRD.REV_DISTRIBUTION_ID
                 , PRD.TRANSACTION_PROJECT_ID
                 , PPAT.NAME
                 , PPA.SEGMENT1
                 , PPA.PROJECT_ID
            FROM   PJB_REV_DISTRIBUTIONS PRD
                 , PJF_PROJECTS_ALL_B    PPA
                 , PJF_PROJECTS_ALL_TL   PPAT
            WHERE  PPA.PROJECT_ID             = PPAT.PROJECT_ID
            AND    PRD.TRANSACTION_PROJECT_ID = PPA.PROJECT_ID
            AND    USERENV('LANG')            = PPAT.LANGUAGE)
--Project Accounting
SELECT
       *
FROM   (
              SELECT
                     gjs.je_source_key
                   , gjb.name j_batch
                   , (
                            SELECT
                                   s.meaning
                            FROM   fnd_lookup_values s
                            WHERE  1             = 1
                            AND    gjh.status    = s.lookup_code
                            AND    s.lookup_type = 'JL_INQ_STATUS'
                            AND    s.language    = userenv('lang') ) je_status
                     -- , ( nvl(gjl.accounted_dr, 0) - nvl(gjl.accounted_cr, 0) ) net_amount
                   , ( nvl(xal.accounted_dr, 0) - nvl(xal.accounted_cr, 0) ) net_amount
                   , gjh.name                                                j_name
                   , to_char(gjh.default_effective_date, 'MM/DD/YYYY')       date_o_tra
                   , gjh.period_name
                   , gcc.segment1 "COMPANY"
                   , gcc.segment2 lob
                   , gcc.segment3 "DEPARTMENT"
                   , gcc.segment4 "ACCOUNT"
                   , gcc.segment5 "LOCATION"
                   , gcc.segment6 pl
                   , gcc.segment7 "INTERCOMPANY"
                   , gcc.segment8 future1
                   , gcc.segment9 future2
                   , ( gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 1, gcc.segment1)
                     ||'-'
                     ||gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 2, gcc.segment2)
                     ||'-'
                     ||gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 3, gcc.segment3)
                     ||'-'
                     ||gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 4, gcc.segment4)
                     ||'-'
                     ||gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 5, gcc.segment5)
                     ||'-'
                     ||gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 6, gcc.segment6)
                     ||'-'
                     ||gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 7, gcc.segment7)
                     ||'-'
                     ||gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 8, gcc.segment8)
                     ||'-'
                     ||gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 9, gcc.segment9) ) acc_desc
                   , gjl.description                                                                      jl_desc
                   /* , (
                                     SELECT DISTINCT
                                                     TO_CHAR ( hp.party_id)
                                     FROM            pjb_cntrct_proj_links  pcpl
                                                   , pjf_projects_all_b     ppa1
                                                   , okc_k_headers_all_b    okh
                                                   , okc_k_lines_b          okl
                                                   , hz_cust_site_uses_all  hcsu
                                                   , hz_cust_acct_sites_all hcas
                                                   , hz_cust_accounts       hca
                                                   , hz_parties             hp
                                     WHERE           1                       = 1
                                     AND             pcpl.project_id         = ppa1.project_id
                                     AND             pcpl.contract_id        = okh.id
                                     AND             pcpl.contract_line_id   = okl.id
                                     AND             okl.ship_to_site_use_id = hcsu.site_use_id
                                     AND             hcsu.cust_acct_site_id  = hcas.cust_acct_site_id
                                     AND             hcas.cust_account_id    = hca.cust_account_id
                                     AND             hca.party_id            = hp.party_id
                                     and             PCD.project_id          = ppa1.project_id
                                     and             rownum                  =1) cus_id
                   , (
                                     SELECT DISTINCT
                                                     hp.party_name
                                     FROM            pjb_cntrct_proj_links  pcpl
                                                   , pjf_projects_all_b     ppa1
                                                   , okc_k_headers_all_b    okh
                                                   , okc_k_lines_b          okl
                                                   , hz_cust_site_uses_all  hcsu
                                                   , hz_cust_acct_sites_all hcas
                                                   , hz_cust_accounts       hca
                                                   , hz_parties             hp
                                     WHERE           1                       = 1
                                     AND             pcpl.project_id         = ppa1.project_id
                                     AND             pcpl.contract_id        = okh.id
                                     AND             pcpl.contract_line_id   = okl.id
                                     AND             okl.ship_to_site_use_id = hcsu.site_use_id
                                     AND             hcsu.cust_acct_site_id  = hcas.cust_acct_site_id
                                     AND             hcas.cust_account_id    = hca.cust_account_id
                                     AND             hca.party_id            = hp.party_id
                                     and             PCD.project_id          = ppa1.project_id
                                     and             rownum                  =1) cus_name */
                   , NULL                                                        vendor_id
                   , NULL                                                        vendor_name
                   , (
                       CASE
                       WHEN
                         gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                       THEN
                         gjl.attribute6
                       ELSE
                         gjl.attribute3
                       END ) master_id
                   , (
                       CASE
                       WHEN
                         gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                       THEN
                         gjl.attribute5
                       ELSE
                         gjl.attribute4
                       END )        master_name
                   , gjl.attribute1 project_id
                   , NULL           invoice_numberar
                   , NULL           invoice_numberap
                   , (
                       CASE
                       WHEN
                         gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                       THEN
                         gjl.attribute7
                       ELSE
                         gjl.attribute5
                       END ) doc_name
                   , (
                       CASE
                       WHEN
                         gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                       THEN
                         gjl.attribute9
                       ELSE
                         gjl.attribute8
                       END ) legacy_je
                   , gjh.created_by
                   , gl.name
                   , --ledger name for parameters
                     '14' source
                   , gjl.je_line_num
                   , NULL debit_amount
                   , NULL credit_amount
                   , gjh.posted_date
                   , gjh.currency_code
                   , NULL asset_number
                   , --Added by sagar on 29-jan-2026
                     NULL cash_management_transaction_number
                   , --Added by sagar on 2-feb-2026
                     PCD.segment1 project_contract_num
                   , --Added by sagar on 03-feb-2026
                     NULL subscription_contract_num
                   ,                                                         --Added by sagar on 03-feb-2026
                     NULL                             inv_transaction_number --Added by sagar on 04-feb-2026
                   , xdl.source_distribution_id_num_1 Transaction_number
              FROM   gl_ledgers                       gl
                   , gl_je_batches                    gjb
                   , gl_je_headers                    gjh
                   , gl_je_lines                      gjl
                   , gl_code_combinations             gcc
                   , gl_import_references             gir
                   , xla_ae_headers                   xah
                   , xla_ae_lines                     xal
                   , gl_je_sources                    gjs
                   , Project_Cost_Details             PCD
                   , xla_distribution_links           xdl
              WHERE  gl.ledger_id            = gjh.ledger_id
              AND    gjb.je_batch_id         = gjh.je_batch_id
              AND    gjh.je_header_id        = gjl.je_header_id
              AND    gjl.code_combination_id = gcc.code_combination_id
              AND    gjh.je_header_id        = gir.je_header_id ( +)
              AND    gjl.je_line_num         = gir.je_line_num (  +)
              AND    gir.gl_sl_link_id       = xal.gl_sl_link_id (+)
              AND    xal.ae_header_id        = xah.ae_header_id ( +)
              AND    gjh.je_source           = gjs.je_source_name
              AND    gjs.je_source_key       = 'Project Accounting' --'Project Accounting'
              AND    PCD.expenditure_item_id = xdl.source_distribution_id_num_1
                     -- AND xdl.application_id = 10036 -- Project Costing
              AND    xdl.ae_header_id = xal.ae_header_id
              AND    xdl.ae_line_num  = xal.ae_line_num
              
              
              --Project Accounting
       )       
WHERE  1=1
AND j_name='Feb-26 Miscellaneous Cost 75-2533462'
AND j_batch='Projects A 2843273000001 2843272 N'
AND Transaction_number=21003