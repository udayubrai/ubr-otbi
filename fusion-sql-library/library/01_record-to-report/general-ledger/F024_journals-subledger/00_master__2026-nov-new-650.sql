-- ============================================================
-- REPORT  : Journals Subledger (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : AP_INVOICES_ALL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES, POZ_SUPPLIERS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES, XLE_ENTITY_PROFILES
-- PARAMS  : :P_ACC_DATE, :P_BUSINESS_UNIT, :P_INV
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 650.sql (last saved 2026-11-25)
-- FAMILY  : F024 (master)
-- TAGS    : journals, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with exe_invoice as
     (
            SELECT distinct 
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
			
			-- NOT Liability	
			SELECT * from exe_invoice