-- ============================================================
-- REPORT  : Journals Subledger (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, AP_PAYMENT_SCHEDULES_ALL, FND_LOOKUP_VALUES, FUN_FIN_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES_B, GL_LEDGERS, INV_DUE, PER_PERSON_NAMES_F, PER_USERS, POZ_SUPPLIERS_V, XLA_AE_HEADERS, XLA_AE_LINES, XLA_MPA_DISTRIBUTIONS, XLE_ENTITY_PROFILES
-- PARAMS  : :P_ACCOUNTING_PERIOD, :P_LEDGER, :P_NATURAL_ACCOUNT
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 261.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* ==========================================================================
Report  : 121999 - Capitalized Agent Incentives ST
Source  : F11.CIH - 121999 - Capitalized Agent Incentives ST - Report Specification Document (v1.0)
Purpose : Multiperiod Accounting (MPA) invoices from Payables (journal source = Payables) and
          posted GL journals (journal source <> Payables) hitting the deferred natural account
          (default 132125 - ST Capitalized Agent Incentives), with Deal ID and amortization details.
Grain   : Branch 1 = one row per MPA invoice distribution (latest MPA accounting entry)
          Branch 2 = one row per posted non-Payables journal line
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author           Description
** --    --------       -------          -------------------------------
** 1     17/11/26       Anil             Initial Version 1.0
** 2     25/11/26                        FDD alignment, non-ANSI (+) joins:
**                                        - Account/Location/Department now from the journal line
**                                          code combination (the 132125 line); Destination Account
**                                          from the invoice distribution code combination
**                                        - Period from the journal header (GL_PERIODS join removed,
**                                          it was not keyed on period set and could duplicate rows)
**                                        - Item, Amort Dates and Total Amortized at distribution
**                                          level (were MAX() across the whole invoice)
**                                        - Primary Subsidiary from supplier DFF (ATTRIBUTE7)
**                                        - Last Modified is a date from invoice / journal header
**                                        - Transaction Type = 'Journal' for non-AP journals
**                                        - Amount Recognized for non-AP journals = journal line amount
**                                        - Reversal Date and all "Not Applicable" columns are blank
**                                        - Added second Journal Source column (FDD lists it twice)
**                                        - Added ORDER BY creation date
============================================================================ */
WITH inv_due AS
     (
       -- FDD: Due Date/Receive By = invoice due date (latest installment)
       SELECT
                aps.invoice_id      AS invoice_id
              , MAX(aps.due_date)   AS due_date_receive_by
       FROM     ap_payment_schedules_all aps
       GROUP BY aps.invoice_id )
   , XMD AS
     (
       -- MPA remaining balance per invoice distribution
       SELECT
                MAX(xmp.ae_header_id)                                                   AS max_ae_header_id
              , ap_inv_dist.def_acctg_accrual_ccid
              , xmp.source_distribution_id_num_1                                        AS source_distribution_id_num_1
              , NVL(SUM(NVL(xmp.rec_accounted_dr,0) - NVL(xmp.rec_accounted_cr,0)),0)   AS remaining_deferred_balance
              , CASE
                  WHEN NVL(SUM(NVL(xmp.rec_accounted_dr,0) - NVL(xmp.rec_accounted_cr,0)),0) = 0
                  THEN 'Completed'
                  ELSE 'In Progress'
                END                                                                     AS mpa_status
       FROM     xla_mpa_distributions        xmp
              , ap_invoice_distributions_all ap_inv_dist
       WHERE    TO_CHAR(ap_inv_dist.invoice_distribution_id (+)) = TO_CHAR(xmp.source_distribution_id_num_1)
       GROUP BY xmp.source_distribution_id_num_1
              , ap_inv_dist.def_acctg_accrual_ccid )
			      , Person_details AS
     (
            SELECT
                   PU.USERNAME
                 , PU.PERSON_ID
                 , ppnf.DISPLAY_NAME
            FROM   per_users PU
                 , PER_PERSON_NAMES_F PPNF
            WHERE  PPNF.NAME_TYPE='GLOBAL'
            AND    PPNF.PERSON_ID= PU.PERSON_ID )
-- ======================================================================
-- Branch 1 : Payables (MPA invoices)
-- ======================================================================
SELECT
         gcc.segment4                    AS account                  -- FDD: natural account of the journal line (132125)
       , gl_je_headers.period_name       AS period                   -- FDD: accounting period of the journal
       , src.je_source_name              AS journal_source
       , xla_ae_headers.je_category_name AS journal_category
       , fbu.bu_name                     AS business_unit
       , CASE
           WHEN poz.attribute_category = 'External Reference'
           THEN TO_CHAR(poz.attribute7)
         END                             AS primary_subsidiary       -- FDD map: POZ_SUPPLIERS_V.ATTRIBUTE7, ATTRIBUTE_CATEGORY = 'External Reference'
       , xle.name                        AS subsidiary               -- FDD: legal entity of the invoice
       , poz.vendor_name                 AS name_for_bills
       , invoice_type.meaning            AS type
       , gl_je_batches.name              AS je_batch_name            -- not in FDD, kept for traceability
       , gl_je_headers.name              AS je_header_name           -- not in FDD, kept for traceability
       , ap_inv.invoice_num              AS document_number
       , ap_inv.invoice_date             AS posted_date              -- FDD header: Date
       , inv_due.due_date_receive_by     AS due_date_receive_by
       , ap_inv.description              AS memo
       , ap_inv_lines.description        AS item                     -- FDD: invoice LINE description (line of this distribution)
       , CASE
           WHEN ap_inv.attribute_category = 'Platform'
           THEN ap_inv.attribute5
         END                             AS compass_deal_id
       , CASE
           WHEN ap_inv.attribute_category = 'Platform'
           THEN ap_inv.attribute11
         END                             AS deal_id
       , CAST(NULL AS VARCHAR2(240))     AS external_id              -- FDD: no Oracle mapping yet
       , CASE
           WHEN ap_inv.attribute_category = 'External Reference'
           THEN ap_inv.attribute6 || ap_inv.attribute7
         END                             AS listing_type
       , gcc.segment2                    AS location                 -- FDD: segment 2 of the 132125 line
       , gcc.segment3                    AS department              -- FDD: segment 3 of the 132125 line
       , CASE ap_inv.payment_status_flag
           WHEN 'N' THEN 'Unpaid'
           WHEN 'P' THEN 'Partially Paid'
           WHEN 'Y' THEN 'Fully Paid'
           ELSE 'Unknown'
         END                             AS invoice_paid_status
       , CASE gl_je_batches.status
           WHEN 'P' THEN 'Posted'
           ELSE 'Un Posted'
         END                             AS posting
       , ap_inv.last_update_date         AS last_modified            -- FDD: invoice last modified date
       , ap_inv.creation_date            AS date_created
       , ap_inv.created_by  ||'-'
         ||PD.DISPLAY_NAME              AS created_by
       , XMD.mpa_status                  AS mpa_status
       , invoice_type.meaning            AS transaction_type
       , ap_inv.source                   AS source_transaction
       , src.je_source_name              AS journal_source_2         -- FDD lists Journal Source twice ("New Column Added")
       , CAST(NULL AS VARCHAR2(240))     AS template_name            -- FDD: not applicable in Oracle
       , CAST(NULL AS VARCHAR2(240))     AS schedule_name            -- FDD: not applicable in Oracle
       , CAST(NULL AS DATE)              AS move_in_date             -- FDD: not applicable in Oracle
       , CAST(NULL AS DATE)              AS reversal_date            -- FDD: not applicable in Oracle
       , ap_inv_dist.def_acctg_start_date AS amort_start_date        -- FDD: MULTI_PERIOD_START_DATE
       , ap_inv_dist.def_acctg_end_date   AS amort_end_date          -- FDD: MULTI_PERIOD_END_DATE
       , CAST(NULL AS DATE)              AS start_date               -- FDD: not applicable in Oracle
       , CAST(NULL AS DATE)              AS end_date                 -- FDD: not applicable in Oracle
       , ap_inv.invoice_amount           AS amount_schedule_total
       , XMD.remaining_deferred_balance  AS remaining_deferred_balance
       , NVL(ap_inv_dist.amount,0) - NVL(XMD.remaining_deferred_balance,0) AS total_amortized   -- FDD: distribution amount - MPA remaining
       , NVL(xla_ae_lines.accounted_cr, NVL(gl_je_lines.entered_dr,0) - NVL(gl_je_lines.entered_cr,0)) AS amount_recognized_in_that_period
       , gcc_dist.concatenated_segments  AS destination_account      -- FDD: invoice expense distribution account
FROM     ap_invoices_all               ap_inv
       , inv_due
       , fun_fin_business_units_v      fbu
       , ap_invoice_distributions_all  ap_inv_dist
       , ap_invoice_lines_all          ap_inv_lines
       , gl_code_combinations          gcc_dist      -- invoice distribution (expense) account
       , gl_code_combinations          gcc           -- journal line (deferred 132125) account
       , gl_ledgers                    gl_ledgers
       , xle_entity_profiles           xle
       , poz_suppliers_v               poz
       , XMD
       , xla_ae_lines                  xla_ae_lines
       , xla_ae_headers                xla_ae_headers
       , gl_import_references          gir
       , gl_je_headers                 gl_je_headers
       , gl_je_lines                   gl_je_lines
       , gl_je_batches                 gl_je_batches
       , gl_je_sources_b               src
       , fnd_lookup_values             invoice_type
	   , Person_details PD
WHERE    inv_due.invoice_id                (+) = ap_inv.invoice_id
AND      fbu.bu_id                         (+) = ap_inv.org_id
AND      ap_inv_dist.invoice_id            (+) = ap_inv.invoice_id
AND      ap_inv_lines.invoice_id           (+) = ap_inv_dist.invoice_id
AND      ap_inv_lines.line_number          (+) = ap_inv_dist.invoice_line_number
AND      gcc_dist.code_combination_id      (+) = ap_inv_dist.dist_code_combination_id
AND      gl_ledgers.ledger_id              (+) = ap_inv.set_of_books_id
AND      xle.legal_entity_id               (+) = ap_inv.legal_entity_id
AND      poz.vendor_id                     (+) = ap_inv.vendor_id
AND      TO_CHAR(XMD.source_distribution_id_num_1 (+)) = TO_CHAR(ap_inv_dist.invoice_distribution_id)
AND      xla_ae_lines.ae_header_id         (+) = XMD.max_ae_header_id
AND      xla_ae_lines.code_combination_id  (+) = XMD.def_acctg_accrual_ccid
AND      xla_ae_headers.ae_header_id       (+) = xla_ae_lines.ae_header_id
AND      gir.gl_sl_link_id                 (+) = xla_ae_lines.gl_sl_link_id
AND      gir.gl_sl_link_table              (+) = xla_ae_lines.gl_sl_link_table
AND      gl_je_headers.je_header_id        (+) = gir.je_header_id
AND      gl_je_headers.je_batch_id         (+) = gir.je_batch_id
AND      gl_je_lines.je_header_id          (+) = gir.je_header_id
AND      gl_je_lines.je_line_num           (+) = gir.je_line_num
AND      gl_je_batches.je_batch_id         (+) = gl_je_headers.je_batch_id
AND      src.je_source_key                 (+) = gl_je_headers.je_source
AND      gcc.code_combination_id           (+) = gl_je_lines.code_combination_id
AND      invoice_type.lookup_code          (+) = ap_inv.invoice_type_lookup_code
AND      invoice_type.lookup_type          (+) = 'INVOICE TYPE'
AND      invoice_type.language             (+) = USERENV('LANG')
AND      ap_inv.CREATED_BY= PD.USERNAME(+)
         -- filters
AND      src.je_source_name       = 'Payables'
AND      gcc.segment4             = NVL(:P_NATURAL_ACCOUNT, gcc.segment4)
AND      (
           gl_ledgers.ledger_id = :P_LEDGER
           OR :P_LEDGER IS NULL)
AND      (
           gl_je_headers.period_name = :P_ACCOUNTING_PERIOD
           OR :P_ACCOUNTING_PERIOD IS NULL)
AND      (
           ap_inv.attribute_category    = 'Platform'
           OR ap_inv.attribute_category = 'External Reference'
           OR ap_inv.attribute_category IS NULL)

UNION ALL

-- ======================================================================
-- Branch 2 : posted GL journals, journal source <> Payables
-- ======================================================================
SELECT
         gcc.segment4                      AS account
       , gl_je_headers.period_name         AS period
       , src.je_source_name                AS journal_source
       , xla_ae_headers.je_category_name   AS journal_category
       , NULL                              AS business_unit
       , NULL                              AS primary_subsidiary
       , NULL                              AS subsidiary
       , NULL                              AS name_for_bills           -- FDD: supplier name DFF if available (mapping not provided)
       , 'Journal'                         AS type
       , gl_je_batches.name                AS je_batch_name
       , gl_je_headers.name                AS je_header_name
       , TO_CHAR(gl_je_lines.je_line_num)  AS document_number
       , gl_je_headers.posted_date         AS posted_date
       , NULL                              AS due_date_receive_by
       , gl_je_lines.description           AS memo
       , gl_je_lines.description           AS item
       , NULL                              AS compass_deal_id
       , NULL                              AS deal_id
       , NULL                              AS external_id
       , NULL                              AS listing_type
       , gcc.segment2                      AS location
       , gcc.segment3                      AS department
       , NULL                              AS invoice_paid_status
       , CASE gl_je_batches.status
           WHEN 'P' THEN 'Posted'
           ELSE 'Un Posted'
         END                               AS posting
       , gl_je_headers.last_update_date    AS last_modified            -- FDD: journal modified date
       , gl_je_headers.creation_date       AS date_created
       , gl_je_headers.created_by ||'-'
         ||PD.DISPLAY_NAME          AS created_by
       , NULL                              AS mpa_status
       , 'Journal'                         AS transaction_type         -- FDD: "Journal" in other cases
       , 'Journal'                         AS source_transaction
       , src.je_source_name                AS journal_source_2
       , NULL                              AS template_name
       , NULL                              AS schedule_name
       , CAST(NULL AS DATE)                AS move_in_date
       , CAST(NULL AS DATE)                AS reversal_date
       , CAST(NULL AS DATE)                AS amort_start_date
       , CAST(NULL AS DATE)                AS amort_end_date
       , CAST(NULL AS DATE)                AS start_date
       , CAST(NULL AS DATE)                AS end_date
       , NVL(gl_je_lines.entered_dr,0) - NVL(gl_je_lines.entered_cr,0) AS amount_schedule_total
       , NULL                              AS remaining_deferred_balance
       , NULL                              AS total_amortized
       , NVL(gl_je_lines.entered_dr,0) - NVL(gl_je_lines.entered_cr,0) AS amount_recognized_in_that_period   -- FDD: journal line amount
       , NULL                              AS destination_account      -- FDD: blank for non-AP journals
FROM     gl_je_lines          gl_je_lines
       , gl_code_combinations gcc
       , gl_je_headers        gl_je_headers
       , gl_je_batches        gl_je_batches
       , gl_je_sources_b      src
       , gl_ledgers           gl_ledgers
       , xla_ae_lines         xla_ae_lines
       , xla_ae_headers       xla_ae_headers
	   , Person_details PD
WHERE    gcc.code_combination_id     (+) = gl_je_lines.code_combination_id
AND      gl_je_headers.je_header_id  (+) = gl_je_lines.je_header_id
AND      gl_je_batches.je_batch_id   (+) = gl_je_headers.je_batch_id
AND      src.je_source_key           (+) = gl_je_headers.je_source
AND      gl_ledgers.ledger_id        (+) = gl_je_headers.ledger_id
AND      xla_ae_lines.gl_sl_link_id  (+) = gl_je_lines.gl_sl_link_id
AND      xla_ae_lines.gl_sl_link_table (+) = gl_je_lines.gl_sl_link_table
AND      xla_ae_headers.ae_header_id (+) = xla_ae_lines.ae_header_id
AND      gl_je_headers.CREATED_BY= PD.USERNAME(+)
         -- filters
AND      src.je_source_name   <> 'Payables'
AND      gl_je_headers.status = 'P'
AND      gcc.segment4         = NVL(:P_NATURAL_ACCOUNT, gcc.segment4)
AND      (
           gl_ledgers.ledger_id = :P_LEDGER
           OR :P_LEDGER IS NULL)
AND      (
           gl_je_headers.period_name = :P_ACCOUNTING_PERIOD
           OR :P_ACCOUNTING_PERIOD IS NULL)
ORDER BY date_created          -- FDD: sorting by creation date