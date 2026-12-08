-- ============================================================
-- REPORT  : Projects Journals (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FND_LOOKUP_VALUES, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES, GL_LEDGERS, PJB_REV_DISTRIBUTIONS, PJC_COST_DIST_LINES_ALL, PJF_PROJECTS_ALL_B, PJF_PROJECTS_ALL_TL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 616.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : projects, journals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Project_Cost_Details AS
     (
            SELECT
                   pcdl.expenditure_item_id
                 , ppa.segment1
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
            FROM   PJB_REV_DISTRIBUTIONS PRD
                 , PJF_PROJECTS_ALL_B    PPA
                 , PJF_PROJECTS_ALL_TL   PPAT
            WHERE  PPA.PROJECT_ID             = PPAT.PROJECT_ID
            AND    PRD.TRANSACTION_PROJECT_ID = PPA.PROJECT_ID
            AND    USERENV('LANG')            = PPAT.LANGUAGE)
--Project Accounting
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
              AND    s.language    = userenv('lang') )         je_status
     -- , ( nvl(gjl.accounted_dr, 0) - nvl(gjl.accounted_cr, 0) ) net_amount
     , ( nvl(xal.accounted_dr, 0) - nvl(xal.accounted_cr, 0) ) net_amount
	 , gjl.accounted_dr
	 , gjl.accounted_cr
     , gjh.name                                                j_name
     , to_char(gjh.default_effective_date, 'MM/DD/YYYY')       date_o_tra
     , gjh.period_name
     , gcc.segment1    "COMPANY"
     , gcc.segment2    lob
     , gcc.segment3    "DEPARTMENT"
     , gcc.segment4    "ACCOUNT"
     , gcc.segment5    "LOCATION"
     , gcc.segment6    pl
     , gcc.segment7    "INTERCOMPANY"
     , gcc.segment8    future1
     , gcc.segment9    future2
     , gjl.description jl_desc
     , NULL            vendor_id
     , NULL            vendor_name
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
       --Added by sagar on 2-feb-2026
       -- , pRd.segment1 project_contract_num
       --Added by sagar on 03-feb-2026
     , NULL subscription_contract_num
     , NULL inv_transaction_number
     , xdl.source_distribution_id_num_1
FROM   gl_ledgers           gl
     , gl_je_batches        gjb
     , gl_je_headers        gjh
     , gl_je_lines          gjl
     , gl_code_combinations gcc
     , gl_import_references gir
     , xla_ae_headers       xah
     , xla_ae_lines         xal
     , gl_je_sources        gjs
       -- , Project_Rev_Details  PRD
     , xla_distribution_links xdl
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
       -- AND    PRD.REV_DISTRIBUTION_ID = xdl.source_distribution_id_num_1
AND    xdl.ae_header_id = xal.ae_header_id
AND    xdl.ae_line_num  = xal.ae_line_num
AND    gjb.name         ='Projects A 2991930000001 2991929 N'
AND    gjh.name         ='Feb-26 External Revenue 75-2533462'