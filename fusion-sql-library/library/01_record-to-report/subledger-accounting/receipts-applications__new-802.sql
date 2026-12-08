-- ============================================================
-- REPORT  : Receipts Applications (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : AR_RECEIVABLE_APPLICATIONS_ALL, GL_CODE_COMBINATIONS, GL_LEDGERS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_LEDGER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 802.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts, applications
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  SUM (ARAC.AMOUNT_APPLIED)
FROM
  AR_RECEIVABLE_APPLICATIONS_ALL ARAC
WHERE
  ARAC.CASH_RECEIPT_ID = 300000241716797
  AND ARAC.STATUS IN ('UNAPP'
                    , 'UNID')
					select * from (
					 SELECT
      xte.source_id_int_1
    , ROW_NUMBER() OVER( PARTITION BY source_id_int_1 ORDER BY
                        gl_sl_link_id ASC ) AS rownumber
    , gcc.segment1
    , gcc.segment2
    , gcc.segment3
    , gcc.segment4
    , gcc.segment5
    , gcc.segment6
    , gcc.segment7
    , gl.name
    FROM
      xla_transaction_entities xte
    , xla_events               xev
    , xla_ae_headers           xah
    , xla_ae_lines             xal
    , gl_code_combinations     gcc
    , GL_ledgers               gl
    WHERE
      1 = 1
      --AND ROWNUM = 1
      --AND GCC.segment2 IN('120159')
      --AND acr.cash_receipt_id = xte.source_id_int_1
      AND xev.entity_id               = xte.entity_id
      AND xah.event_id                = xev.event_id
      AND xah.ae_header_id            = xal.ae_header_id
      AND xah.je_category_name        = 'Receipts'
      -- AND xah.gl_transfer_status_code = 'Y'
      -- AND xah.ledger_id = substr(:p_ledger, 1, 15)
      -- AND xah.ledger_id = (:p_ledger)
      AND xah.ledger_id = xal.ledger_id
      AND xal.accounting_class_code IN ('UNAPP')
                                      -- ,'APP'
                                      -- ,'ACC')
      -- AND xal.accounting_class_code IN ('ACC')
      AND xal.code_combination_id = gcc.code_combination_id
      and XTE.ENTITY_CODE         = 'RECEIPTS'
      --and XEV.EVENT_TYPE_CODE     ='RECP_CREATE'
      --and XEV.EVENT_TYPE_CODE     ='RECP_UPDATE'
      and xah.ledger_id = gl.ledger_id
      and GL.name in (:p_ledger)
      -- and xte.source_id_int_1 = '300000143749227'
      and gcc.segment2 in ('120159')
      and gcc.segment1 in ('200')
	  and source_id_int_1 = 300000241716797
	        )
    where
      rownumber=1