-- ============================================================
-- REPORT  : Journals Subledger (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : AP_INVOICES_ALL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES, POZ_SUPPLIERS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES, XLE_ENTITY_PROFILES
-- PARAMS  : :P_ACC_DATE, :P_BUSINESS_UNIT, :P_INV
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 649.sql (last saved 2026-11-25)
-- FAMILY  : F024 (variant)
-- TAGS    : journals, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with exe_invoice as
     (
            SELECT
                   aia1.invoice_num
                 , aia1.invoice_id
            FROM   ap_invoices_all          aia1
                 , xla_transaction_entities xte1
                 , xla_events               xev1
                 , xla_ae_headers           xah1
                 , xla_ae_lines             xal1
                 , gl_import_references     gir1
                 , gl_je_headers            gjh1
                 , gl_je_lines              gjl1
                 , gl_code_combinations     gcc1
                 , gl_je_sources            gjs1
                 , poz_suppliers            poz1
                 , gl_je_batches            gjb1
                 , XLE_ENTITY_PROFILES      xle1
                 , FUN_ALL_BUSINESS_UNITS_V BU1
            WHERE  1                        = 1
            AND    aia1.legal_entity_id     = xle1.legal_entity_id
            AND    gcc1.code_combination_id = gjl1.code_combination_id
            AND    gjh1.je_source           = gjs1.je_source_name
            AND    gjs1.je_source_name      = 'Payables'
            AND    gjl1.je_header_id        = gjh1.je_header_id
            AND    gjl1.je_header_id        = gir1.je_header_id (    +)
            AND    gjl1.je_line_num         = gir1.je_line_num (     +)
            AND    gir1.gl_sl_link_table    = xal1.gl_sl_link_table (+)
            AND    gir1.gl_sl_link_id       = xal1.gl_sl_link_id (   +)
            AND    xal1.ae_header_id        = xah1.ae_header_id (    +)
            AND    xah1.entity_id           = xte1.entity_id (       +)
            AND    xah1.event_id            = xev1.event_id (        +)
            AND    xte1.entity_id           = xev1.entity_id (       +)
            AND    xte1.source_id_int_1     = aia1.invoice_id
            AND    gjh1.je_batch_id         = gjb1.je_batch_id
            AND    xah1.je_category_name NOT IN ( 'Payments'
                                                , 'Reconciled Payments' )
            AND    AIA1.ORG_ID = BU1.BU_ID
            AND    (
                     (
                       aia1.invoice_num ) IN (:P_INV)
                     OR COALESCE (:P_INV,NULL) IS NULL )
            AND    (
                     (
                       BU1.BU_NAME ) IN (:P_BUSINESS_UNIT)
                     OR COALESCE (:P_BUSINESS_UNIT,NULL) IS NULL )
            AND    TRunc( xal1.accounting_date) >=(:p_acc_date)
                   ---
            AND    gl_flexfields_pkg.get_description_sql(gcc1.chart_of_accounts_id, 1, gcc1.segment1) = xle1.name )
SELECT
         ( coalesce(xal.accounted_dr, gjl.accounted_dr, 0) - coalesce(xal.accounted_cr, gjl.accounted_cr, 0) ) net_amount
       , to_char(xal.accounting_date, 'MM/DD/YYYY')                                                            date_o_tra
       , gcc.segment1                                                                                          "COMPANY"
       , gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 1, gcc.segment1)                      GCC_LE_NAME
       , gjl.description                                                                                       jl_desc
       , aia.invoice_num                                                                                       invoice_number
       , gjl.je_line_num
       , xle.name                 LE_NAME
FROM     ap_invoices_all          aia
       , xla_transaction_entities xte
       , xla_events               xev
       , xla_ae_headers           xah
       , xla_ae_lines             xal
       , gl_import_references     gir
       , gl_je_headers            gjh
       , gl_je_lines              gjl
       , gl_code_combinations     gcc
       , gl_je_sources            gjs
       , poz_suppliers            poz
       , gl_je_batches            gjb
       , XLE_ENTITY_PROFILES      xle
       , FUN_ALL_BUSINESS_UNITS_V BU
WHERE    1                       = 1
AND      gcc.code_combination_id = gjl.code_combination_id
AND      gjh.je_source           = gjs.je_source_name
AND      gjs.je_source_name      = 'Payables'
AND      gjl.je_header_id        = gjh.je_header_id
AND      gjl.je_header_id        = gir.je_header_id (    +)
AND      gjl.je_line_num         = gir.je_line_num (     +)
AND      gir.gl_sl_link_table    = xal.gl_sl_link_table (+)
AND      gir.gl_sl_link_id       = xal.gl_sl_link_id (   +)
AND      xal.ae_header_id        = xah.ae_header_id (    +)
AND      xah.entity_id           = xte.entity_id (       +)
AND      xah.event_id            = xev.event_id (        +)
AND      xte.entity_id           = xev.entity_id (       +)
AND      xte.source_id_int_1     = aia.invoice_id
AND      gjh.je_batch_id         = gjb.je_batch_id
AND      aia.legal_entity_id     = xle.legal_entity_id
AND      xah.je_category_name NOT IN ( 'Payments'
                                     , 'Reconciled Payments' )
AND      AIA.ORG_ID                  = BU.BU_ID
AND      TRunc( xal.accounting_date) >=(:p_acc_date)
AND      (
           (
             BU.BU_NAME ) IN (:P_BUSINESS_UNIT)
           OR COALESCE (:P_BUSINESS_UNIT,NULL) IS NULL )
AND      (
           (
             aia1.invoice_num ) IN (:P_INV)
           OR COALESCE (:P_INV,NULL) IS NULL )
AND      aia.vendor_id = poz.vendor_id (+)
AND      not EXISTS
         (
                SELECT
                       1
                FROM   exe_invoice aia1
                WHERE  1              = 1
                AND    aia.invoice_id = aia1.invoice_id
                ---
         )
ORDER BY invoice_num