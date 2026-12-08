-- ============================================================
-- REPORT  : Invoices (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : AP_INVOICES_ALL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 662.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
        Select aia.invoice_num FROM   ap_invoices_all aia
            , xla_transaction_entities xte
            , xla_events xev
            , xla_ae_headers xah
            , xla_ae_lines xal
	   AND    xal.ae_header_id = xah.ae_header_id (+)
       AND    xah.entity_id = xte.entity_id (+)
       AND    xah.event_id = xev.event_id (+)
       AND    xte.entity_id = xev.entity_id (+)
       AND    xte.source_id_int_1 = aia.invoice_id (+)
	   
	   
	   		Phase 2 Conversion - VM - GL Subledger Detail Report Updated --	/shared/Custom/Conversions/Finance/Phase 2 Conversion Accounting Related Reports