-- ============================================================
-- REPORT  : Journals Projects (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICES_ALL, GL_CODE_COMBINATIONS_KFV, GL_IMPORT_REFERENCES, GL_JE_HEADERS, GL_JE_LINES, GL_LEDGERS, HZ_PARTIES, PO_VENDOR_SITES_ALL, PO_VENDORS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_EVENTS, XLA_GL_LEDGER_OPTIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 720.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, projects
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- =============================================================================
-- Oracle Fusion: AP Invoice → Project → Subledger Accounting
-- Matches: Account Analysis Report (Subledger Accounting)
-- Author : Automus Consulting
-- Date   : 2026-04-28
-- =============================================================================
-- Columns:
--   Invoice details, Project details, GL Account (CCID),
--   Accounted DR, Accounted CR, Currency, Period, Journal details
-- =============================================================================

SELECT
    -- ── Ledger & Period ──────────────────────────────────────────────────────
    gl.name                                         AS ledger_name,
    xah.period_name                                 AS accounting_period,
    xah.accounting_date                             AS accounting_date,

    -- ── Journal / Event Info ─────────────────────────────────────────────────
    xah.JE_CATEGORY_NAME                            AS journal_category,
    xah.description                                 AS journal_description,
    xte.transaction_number                          AS event_transaction_number,
    xte.event_type_code                             AS event_type,
    xal.ae_line_num                                 AS journal_line_number,
    xldc.source_distribution_type                   AS distribution_type,

    -- ── Invoice Header ───────────────────────────────────────────────────────
    aia.invoice_num                                 AS invoice_number,
    aia.invoice_date                                AS invoice_date,
    aia.invoice_type_lookup_code                    AS invoice_type,
    aia.description                                 AS invoice_description,
    aia.invoice_amount                              AS invoice_amount,
    aia.invoice_currency_code                       AS invoice_currency,

    -- ── Supplier Info ────────────────────────────────────────────────────────
    hp.party_name                                   AS supplier_name,
    pv.vendor_name                                  AS vendor_name,
    pvs.vendor_site_code                            AS vendor_site,

    -- ── Invoice Distribution ─────────────────────────────────────────────────
    aid.distribution_line_number                    AS dist_line_number,
    aid.line_type_lookup_code                       AS dist_type,
    aid.description                                 AS dist_description,
    aid.amount                                      AS dist_entered_amount,
    aid.base_amount                                 AS dist_accounted_amount,

    -- ── Project Info (PA) ────────────────────────────────────────────────────
    pp.segment1                                     AS project_number,
    pp.name                                         AS project_name,
    pp.project_status_code                          AS project_status,
    pt.task_number                                  AS task_number,
    pt.task_name                                    AS task_name,
    peia.expenditure_item_date                      AS expenditure_item_date,
    et.expenditure_type                             AS expenditure_type,
    peia.quantity                                   AS expenditure_quantity,
    peia.raw_cost                                   AS expenditure_raw_cost,

    -- ── GL Account (Code Combination) ────────────────────────────────────────
    gcc.concatenated_segments                       AS account_combination,
    gcc.segment1                                    AS company,
    gcc.segment2                                    AS cost_center,
    gcc.segment3                                    AS natural_account,
    gcc.segment4                                    AS project_segment,   -- adjust per COA
    gcc.segment5                                    AS spare_segment,     -- adjust per COA

    -- ── Subledger Accounted Amounts (DR / CR) ────────────────────────────────
    xal.currency_code                               AS entered_currency,
    xal.entered_dr                                  AS entered_dr,
    xal.entered_cr                                  AS entered_cr,
    xal.accounted_dr                                AS accounted_dr,
    xal.accounted_cr                                AS accounted_cr,

    -- ── Derived Net (matches Account Analysis balances) ──────────────────────
    NVL(xal.accounted_dr, 0) - NVL(xal.accounted_cr, 0)
                                                    AS net_accounted_amount,

    -- ── SLA Header / Line References ─────────────────────────────────────────
    xah.ae_header_id                                AS ae_header_id,
    xal.ae_line_num                                 AS ae_line_id,
    xal.accounting_class_code                       AS accounting_class,

    -- ── GL Transfer Status ───────────────────────────────────────────────────
    xah.gl_transfer_status_code                     AS gl_transfer_status,
    xah.gl_transfer_date                            AS gl_transfer_date,

    -- ── Posted Journal Line (GL) ─────────────────────────────────────────────
    gjh.name                                        AS gl_journal_name,
    gjh.status                                      AS gl_journal_status,
    gjl.je_line_num                                 AS gl_line_number,
    gjl.description                                 AS gl_line_description,
    gjl.accounted_dr                                AS gl_accounted_dr,
    gjl.accounted_cr                                AS gl_accounted_cr

FROM
    -- ── SLA: Accounting Headers ───────────────────────────────────────────────
    XLA_AE_HEADERS                  xah

    -- ── SLA: Accounting Lines ─────────────────────────────────────────────────
    JOIN xla_ae_lines               xal
        ON  xal.ae_header_id        = xah.ae_header_id

    -- ── SLA: Events ───────────────────────────────────────────────────────────
    JOIN xla_events                 xte
        ON  xte.event_id            = xah.event_id
        AND xte.application_id      = xah.application_id

    -- ── SLA: Distribution Links (AP = application_id 200) ────────────────────
    JOIN xla_distribution_links     xldc
        ON  xldc.ae_header_id       = xal.ae_header_id
        AND xldc.ae_line_num        = xal.ae_line_num
        AND xldc.application_id     = 200

    -- ── AP Invoice Distributions ──────────────────────────────────────────────
    JOIN ap_invoice_distributions_all aid
        ON  aid.invoice_distribution_id = xldc.source_distribution_id_num_1
        AND xldc.source_distribution_type = 'AP_INV_DIST'

    -- ── AP Invoice Header ─────────────────────────────────────────────────────
    JOIN ap_invoices_all            aia
        ON  aia.invoice_id          = aid.invoice_id

    -- ── Supplier / Vendor ─────────────────────────────────────────────────────
    JOIN po_vendors                 pv
        ON  pv.vendor_id            = aia.vendor_id
    JOIN po_vendor_sites_all        pvs
        ON  pvs.vendor_site_id      = aia.vendor_site_id
    JOIN hz_parties                 hp
        ON  hp.party_id             = pv.party_id

    -- ── GL Code Combination ───────────────────────────────────────────────────
    JOIN gl_code_combinations_kfv   gcc
        ON  gcc.code_combination_id = xal.code_combination_id

    -- ── Ledger ────────────────────────────────────────────────────────────────
    JOIN gl_ledgers                 gl
        ON  gl.ledger_id            = xah.ledger_id

    -- ── GL Journal Link (for posted journals) ─────────────────────────────────
    LEFT JOIN xla_gl_ledger_options xglo
        ON  xglo.ledger_id          = xah.ledger_id
        AND xglo.application_id     = 200
    LEFT JOIN gl_import_references  gir
        ON  gir.gl_sl_link_id       = xal.gl_sl_link_id
        AND gir.gl_sl_link_table    = xal.gl_sl_link_table
    LEFT JOIN gl_je_lines           gjl
        ON  gjl.je_header_id        = gir.je_header_id
        AND gjl.je_line_num         = gir.je_line_num
    LEFT JOIN gl_je_headers         gjh
        ON  gjh.je_header_id        = gjl.je_header_id

    -- ── Project Expenditure Items (PA — optional, only when project-coded) ────
    LEFT JOIN pa_expenditure_items_all  peia
        ON  peia.orig_transaction_reference = TO_CHAR(aid.invoice_distribution_id)
        AND peia.document_type              = 'AP_INVOICE'
    LEFT JOIN pa_projects_all           pp
        ON  pp.project_id           = peia.project_id
    LEFT JOIN pa_tasks                  pt
        ON  pt.task_id              = peia.task_id
    LEFT JOIN pa_expenditure_types      et
        ON  et.expenditure_type     = peia.expenditure_type

WHERE
    -- ── Application Filter: AP = 200 ─────────────────────────────────────────
    xah.application_id              = 200

    -- ── Finalized / Final Accounting only (matches Account Analysis) ──────────
    AND xah.accounting_entry_status_code  = 'F'

    -- ── *** ADJUST FILTERS BELOW AS NEEDED *** ───────────────────────────────

    -- Ledger filter (replace with your ledger name)
    -- AND gl.name                     = 'Vision Corporation (USD)'

    -- Period filter
    -- AND xah.period_name             IN ('JAN-25', 'FEB-25')

    -- Accounting Date range
    -- AND xah.accounting_date         BETWEEN DATE '2025-01-01' AND DATE '2025-03-31'

    -- Specific account (natural account segment)
    -- AND gcc.segment3                = '2210'          -- AP Liability account

    -- Specific supplier
    -- AND pv.vendor_name              LIKE '%ACME%'

    -- Specific invoice
    -- AND aia.invoice_num             = 'INV-2025-0001'

    -- Project-coded lines only
    -- AND pp.segment1                 IS NOT NULL

    -- GL Transfer Status (T = Transferred)
    -- AND xah.gl_transfer_status_code = 'T'

ORDER BY
    xah.period_name,
    xah.accounting_date,
    aia.invoice_num,
    xal.ae_line_num;

-- =============================================================================
-- NOTES:
-- 1. application_id = 200  → Oracle Payables
-- 2. xla_ae_headers.accounting_entry_status_code = 'F' → Final (posted to SLA)
-- 3. gl_transfer_status_code = 'T' → means lines are transferred to GL
-- 4. xla_distribution_links.source_distribution_type = 'AP_INV_DIST' links
--    SLA lines back to ap_invoice_distributions_all
-- 5. The GL columns (gjl / gjh) will be NULL if the journal hasn't been
--    posted to GL yet.
-- 6. PA join is LEFT JOIN — rows appear even when not project-coded.
--    Filter WHERE pp.project_id IS NOT NULL to restrict to project lines only.
-- 7. Adjust gcc.segmentN aliases to match your Chart of Accounts structure.
-- 8. This query is designed to match Oracle Fusion's standard
--    "Account Analysis" OTBI/BI Publisher report output columns.
-- =============================================================================
