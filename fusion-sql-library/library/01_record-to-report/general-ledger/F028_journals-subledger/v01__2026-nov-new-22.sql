-- ============================================================
-- REPORT  : Journals Subledger (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, AP_PAYMENT_SCHEDULES_ALL, FND_LOOKUP_VALUES, FUN_FIN_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES_B, GL_LEDGERS, GL_PERIODS, POZ_SUPPLIERS_V, XLA_AE_HEADERS, XLA_AE_LINES, XLA_MPA_DISTRIBUTIONS, XLE_ENTITY_PROFILES
-- PARAMS  : :P_ACCOUNTING_PERIOD, :P_LEDGER, :P_NATURAL_ACCOUNT
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 22.sql (last saved 2026-11-25)
-- FAMILY  : F028 (variant)
-- TAGS    : journals, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH AILA AS
     (
               SELECT
                         ap_inv_dist.invoice_id                AS INVOICE_ID
                       , MAX(ap_inv_lines.description)         AS ITEM
                       , MAX(ap_inv_dist.def_acctg_start_date) AS AMORT_START_DATE
                       , MAX(ap_inv_dist.def_acctg_end_date)   AS AMORT_END_DATE
                       , MAX(ap_inv_dist.amount)               AS AMOUNT
                       , MAX(aps.due_date)                     AS DUE_DATE_RECEIVE_BY
               FROM      ap_invoice_distributions_all          ap_inv_dist
               LEFT JOIN ap_invoice_lines_all ap_inv_lines
               ON        ap_inv_lines.invoice_id = ap_inv_dist.invoice_id
               LEFT JOIN ap_payment_schedules_all aps
               ON        aps.invoice_id = ap_inv_dist.invoice_id
               GROUP BY  ap_inv_dist.invoice_id )
   , XMD AS
     (
               SELECT
                         MAX(ae_header_id) max_ae_header_id
                       , ap_inv_dist.def_acctg_accrual_ccid
                       , xmp.source_distribution_id_num_1                                      AS source_distribution_id_num_1
                       , NVL(SUM(NVL(xmp.rec_accounted_dr,0) - NVL(xmp.rec_accounted_cr,0)),0) AS remaining_deferred_balance
                       , MAX(xmp.last_gl_date)                                                 AS last_gl_date
                       ,
                         CASE
                         WHEN
                           NVL(SUM(NVL(xmp.rec_accounted_dr,0) - NVL(xmp.rec_accounted_cr,0)),0) = 0
                         THEN
                           'Completed'
                         WHEN
                           ABS(NVL(SUM(NVL(xmp.rec_accounted_dr,0) - NVL(xmp.rec_accounted_cr,0)),0)) < ABS(NVL(MAX(ap_inv_dist.amount),0))
                         THEN
                           'In Progress'
                         ELSE
                           'In Progress'
                         END                   AS mpa_status
               FROM      xla_mpa_distributions xmp
               LEFT JOIN ap_invoice_distributions_all ap_inv_dist
               ON        TO_CHAR(ap_inv_dist.invoice_distribution_id) = xmp.source_distribution_id_num_1
               GROUP BY  xmp.source_distribution_id_num_1
                       , ap_inv_dist.def_acctg_accrual_ccid )
SELECT
          gcc.segment4                    AS account
        , gl_periods.period_name          AS period
        , src.je_source_name              AS journal_source
        , xla_ae_headers.je_category_name AS journal_category
        , fbu.bu_name                     AS business_unit
        , xle_primary.name                AS primary_subsidiary
        , xle.name                        AS subsidiary
        , poz.vendor_name                 AS name_for_bills
        ,
          CASE
          WHEN
            src.je_source_name = 'Payables'
          THEN
            invoice_type.meaning
          ELSE
            'Journal'
          END                AS TYPE
        , gl_je_batches.name AS je_batch_name
        , gl_je_headers.name AS je_header_name
        ,
          CASE
          WHEN
            src.je_source_name = 'Payables'
          THEN
            ap_inv.invoice_num
          ELSE
            TO_CHAR(gl_je_lines.je_line_num)
          END AS document_number
        ,
          CASE
          WHEN
            src.je_source_name = 'Payables'
          THEN
            ap_inv.invoice_date
          ELSE
            gl_je_headers.posted_date
          END                      AS posted_date
        , AILA.due_date_receive_by AS due_date_receive_by
        ,
          CASE
          WHEN
            src.je_source_name = 'Payables'
          THEN
            ap_inv.description
          ELSE
            gl_je_lines.description
          END       AS memo
        , AILA.item AS item
        ,
          CASE
          WHEN
            ap_inv.attribute_category = 'Platform'
          THEN
            ap_inv.attribute5
          ELSE
            'NA'
          END AS compass_deal_id
        ,
          CASE
          WHEN
            ap_inv.attribute_category = 'Platform'
          THEN
            ap_inv.attribute11
          ELSE
            'NA'
          END  AS deal_id
        , 'NA' AS external_id
        ,
          CASE
          WHEN
            ap_inv.attribute_category = 'External Reference'
          THEN
            ap_inv.attribute6
            ||ap_inv.attribute7
          ELSE
            'NA'
          END          AS listing_type
        , gcc.segment2 AS location
        , gcc.segment3 AS department
        ,
          CASE
          WHEN
            src.je_source_name = 'Payables'
          THEN
            CASE
              ap_inv.payment_status_flag
            WHEN
              'N'
            THEN
              'Unpaid'
            WHEN
              'P'
            THEN
              'Partially Paid'
            WHEN
              'Y'
            THEN
              'Fully Paid'
            ELSE
              'Unknown'
            END
          ELSE
            'NA'
          END AS invoice_paid_status
        ,
          CASE
            gl_je_batches.status
          WHEN
            'P'
          THEN
            'Posted'
          ELSE
            'Un Posted'
          END                          AS posting
        , gl_je_lines.last_update_date AS last_modified
        ,
          CASE
          WHEN
            src.je_source_name = 'Payables'
          THEN
            ap_inv.creation_date
          ELSE
            gl_je_headers.creation_date
          END AS date_created
        ,
          CASE
          WHEN
            src.je_source_name = 'Payables'
          THEN
            ap_inv.created_by
          ELSE
            gl_je_headers.created_by
          END                   AS created_by
        , XMD.mpa_status        AS mpa_status
        , invoice_type.meaning  AS transaction_type
        , ap_inv.source         AS source_transaction
        , 'NA'                  AS template_name
        , 'NA'                  AS schedule_name
        , 'NA'                  AS move_in_date
        , XMD.last_gl_date      AS reversal_date
        , AILA.amort_start_date AS amort_start_date
        , AILA.amort_end_date   AS amort_end_date
        , 'NA'                  AS start_date
        , 'NA'                  AS end_date
        ,
          CASE
          WHEN
            src.je_source_name = 'Payables'
          THEN
            ap_inv.invoice_amount
          ELSE
            NVL(gl_je_lines.entered_dr,0) - NVL(gl_je_lines.entered_cr,0)
          END                                                                                           AS amount_schedule_total
        , XMD.remaining_deferred_balance                                                                AS remaining_deferred_balance
        , NVL(AILA.amount,0) - NVL(XMD.remaining_deferred_balance,0)                                    AS total_amortized
        , NVL(xla_ae_lines.accounted_cr, NVL(gl_je_lines.entered_dr,0) - NVL(gl_je_lines.entered_cr,0)) AS amount_recognized_in_that_period
        , gcc.concatenated_segments                                                                     AS destination_account
FROM      ap_invoices_all                                                                               ap_inv
LEFT JOIN AILA
ON        AILA.invoice_id = ap_inv.invoice_id
LEFT JOIN fun_fin_business_units_v fbu
ON        fbu.bu_id = ap_inv.org_id
LEFT JOIN ap_invoice_distributions_all ap_inv_dist
ON        ap_inv_dist.invoice_id = ap_inv.invoice_id
LEFT JOIN gl_code_combinations gcc
ON        gcc.code_combination_id = ap_inv_dist.dist_code_combination_id
LEFT JOIN gl_ledgers gl_ledgers
ON        gl_ledgers.ledger_id = ap_inv.set_of_books_id
LEFT JOIN gl_periods gl_periods
ON        gl_periods.period_name = ap_inv_dist.period_name
LEFT JOIN xle_entity_profiles xle
ON        xle.legal_entity_id = ap_inv.legal_entity_id
LEFT JOIN xle_entity_profiles xle_primary
ON        xle_primary.legal_entity_id = ap_inv.legal_entity_id
LEFT JOIN poz_suppliers_v poz
ON        poz.vendor_id = ap_inv.vendor_id
LEFT JOIN XMD
ON        XMD.source_distribution_id_num_1 = TO_CHAR(ap_inv_dist.invoice_distribution_id)
LEFT JOIN xla_ae_lines xla_ae_lines
ON        xla_ae_lines.ae_header_id        = xmd.max_ae_header_id
AND       xla_ae_lines.code_combination_id = xmd.def_acctg_accrual_ccid
          /* (SELECT MAX(ae_header_id)
          FROM xla_mpa_distributions
          																								 WHERE source_distribution_id_num_1 = TO_CHAR(ap_inv_dist.invoice_distribution_id)) */
LEFT JOIN xla_ae_headers xla_ae_headers
ON        xla_ae_headers.ae_header_id = xla_ae_lines.ae_header_id
LEFT JOIN gl_import_references gir
ON        gir.gl_sl_link_id = xla_ae_lines.gl_sl_link_id
LEFT JOIN gl_je_headers gl_je_headers
ON        gl_je_headers.je_header_id = gir.je_header_id
AND       gir.je_batch_id            = gir.je_batch_id
LEFT JOIN gl_je_lines gl_je_lines
ON        gl_je_lines.je_header_id = gl_je_headers.je_header_id
AND       gl_je_lines.je_line_num  = gir.je_line_num
LEFT JOIN gl_je_batches gl_je_batches
ON        gl_je_batches.je_batch_id = gl_je_headers.je_batch_id
AND       gl_je_batches.je_batch_id = gir.je_batch_id
LEFT JOIN gl_je_sources_b src
ON        src.je_source_key = gl_je_headers.je_source
LEFT JOIN fnd_lookup_values invoice_type
ON        invoice_type.lookup_code = ap_inv.invoice_type_lookup_code
AND       invoice_type.lookup_type = 'INVOICE TYPE'
WHERE     src.je_source_name       = 'Payables'
AND       gcc.segment4             = NVL(:P_NATURAL_ACCOUNT, gcc.segment4)
AND       (
            gl_ledgers.name = NVL(:P_LEDGER, gl_ledgers.name)
            OR :P_LEDGER IS NULL)
AND       (
            gl_periods.period_name = NVL(:P_ACCOUNTING_PERIOD, gl_periods.period_name)
            OR :P_ACCOUNTING_PERIOD IS NULL)
AND       (
            ap_inv.attribute_category    = 'Platform'
            OR ap_inv.attribute_category = 'External Reference'
            OR ap_inv.attribute_category IS NULL)

UNION ALL

SELECT
          gcc.segment4                     AS account
        , gl_periods.period_name           AS period
        , src.je_source_name               AS journal_source
        , xla_ae_headers.je_category_name  AS journal_category
        , NULL                             AS business_unit
        , NULL                             AS primary_subsidiary
        , NULL                             AS subsidiary
        , NULL                             AS name_for_bills
        , 'Journal'                        AS type
        , gl_je_batches.name               AS je_batch_name
        , gl_je_headers.name               AS je_header_name
        , TO_CHAR(gl_je_lines.je_line_num) AS document_number
        , gl_je_headers.posted_date        AS posted_date
        , NULL                             AS due_date_receive_by
        , gl_je_lines.description          AS memo
        , gl_je_lines.description          AS item
        , NULL                             AS compass_deal_id
        , NULL                             AS deal_id
        , 'NA'                             AS external_id
        , NULL                             AS listing_type
        , gcc.segment2                     AS location
        , gcc.segment3                     AS department
        , NULL                             AS invoice_paid_status
        ,
          CASE
            gl_je_batches.status
          WHEN
            'P'
          THEN
            'Posted'
          ELSE
            'Un Posted'
          END                                                                                           AS posting
        , gl_je_lines.last_update_date                                                                  AS last_modified
        , gl_je_headers.creation_date                                                                   AS date_created
        , gl_je_headers.created_by                                                                      AS created_by
        , NULL                                                                                          AS mpa_status
        , xla_ae_lines.accounting_class_code                                                            AS transaction_type
        , 'Journal'                                                                                     AS source_transaction
        , 'NA'                                                                                          AS template_name
        , 'NA'                                                                                          AS schedule_name
        , 'NA'                                                                                          AS move_in_date
        , NULL                                                                                          AS reversal_date
        , NULL                                                                                          AS amort_start_date
        , NULL                                                                                          AS amort_end_date
        , 'NA'                                                                                          AS start_date
        , 'NA'                                                                                          AS end_date
        , NVL(gl_je_lines.entered_dr,0) - NVL(gl_je_lines.entered_cr,0)                                 AS amount_schedule_total
        , NULL                                                                                          AS remaining_deferred_balance
        , NULL                                                                                          AS total_amortized
        , NVL(xla_ae_lines.accounted_cr, NVL(gl_je_lines.entered_dr,0) - NVL(gl_je_lines.entered_cr,0)) AS amount_recognized_in_that_period
        , gcc.concatenated_segments                                                                     AS destination_account
FROM      gl_je_lines                                                                                   gl_je_lines
LEFT JOIN gl_code_combinations gcc
ON        gcc.code_combination_id = gl_je_lines.code_combination_id
LEFT JOIN gl_je_headers gl_je_headers
ON        gl_je_headers.je_header_id = gl_je_lines.je_header_id
LEFT JOIN gl_je_batches gl_je_batches
ON        gl_je_batches.je_batch_id = gl_je_headers.je_batch_id
LEFT JOIN gl_je_sources_b src
ON        src.je_source_key = gl_je_headers.je_source
LEFT JOIN gl_ledgers gl_ledgers
ON        gl_ledgers.ledger_id = gl_je_headers.ledger_id
LEFT JOIN gl_periods gl_periods
ON        gl_periods.period_name = gl_je_lines.period_name
LEFT JOIN xla_ae_lines xla_ae_lines
ON        xla_ae_lines.gl_sl_link_id = gl_je_lines.gl_sl_link_id
LEFT JOIN xla_ae_headers xla_ae_headers
ON        xla_ae_headers.ae_header_id = xla_ae_lines.ae_header_id
WHERE     src.je_source_name          <> 'Payables'
AND       gl_je_headers.status        = 'P'
AND       gcc.segment4                = NVL(:P_NATURAL_ACCOUNT, gcc.segment4)
AND       (
            gl_ledgers.name = NVL(:P_LEDGER, gl_ledgers.name)
            OR :P_LEDGER IS NULL)
AND       (
            gl_periods.period_name = NVL(:P_ACCOUNTING_PERIOD, gl_periods.period_name)
            OR :P_ACCOUNTING_PERIOD IS NULL)
AND       1=1