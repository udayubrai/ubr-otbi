-- ============================================================
-- REPORT  : Receipts Credit Memos (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : GL_CODE_COMBINATIONS, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUSTOMER_TRX_ALL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 562.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts, credit-memos
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with ragcc as
  (
    SELECT
    
    xte.source_id_int_1
    , gcc.segment1
    , gcc.segment2
    , gcc.segment3
    , gcc.segment4
    , gcc.segment5
    , gcc.segment6
    , gcc.segment7
	, TransactionHeaderDist.trx_number
    FROM
      xla_transaction_entities xte
    , xla_events               xev
    , xla_ae_headers           xah
    , xla_ae_lines             xal
    , gl_code_combinations     gcc
	    , RA_CUSTOMER_TRX_ALL          TransactionHeaderDist
    , RA_CUST_TRX_LINE_GL_DIST_ALL TransactionLineDistribution
    WHERE
      1 = 1
      -- AND ROWNUM = '1'
      -- AND GCC.segment2 IN('120010','195000','195100','120159')
      -- AND ra.customer_trx_id = xte.source_id_int_1
      AND xev.entity_id    = xte.entity_id
      AND xah.event_id     = xev.event_id
      AND xah.ae_header_id = xal.ae_header_id
      AND xah.je_category_name IN ('Sales Invoices'
                                 ,'Receipts'
                                 ,'Credit Memos'
                                 ,'Debit Memos')
      AND xah.gl_transfer_status_code = 'Y'
      -- AND xah.ledger_id               = (:p_ledger)
      -- AND xah.ledger_id = substr(:p_ledger, 1, 15)
      AND xah.ledger_id             = xal.ledger_id
      AND xal.accounting_class_code = 'RECEIVABLE'
      AND xal.code_combination_id   = gcc.code_combination_id
	  and GCC.segment2 = '195000'
	  and GCC.segment1 = '200'
	  and GCC.segment5 = '662'
	  AND TransactionLineDistribution.CUST_TRX_LINE_GL_DIST_ID= xal.SOURCE_DISTRIBUTION_ID_NUM_1
	  AND TransactionLineDistribution.CUSTOMER_TRX_ID         = TransactionHeaderDist.CUSTOMER_TRX_ID
	  -- 200.195000.0000.0000.662.0000.0000

  ) ----Jumpstart
  
  select * from ragcc