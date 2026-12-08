-- ============================================================
-- REPORT  : Invoices (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : CMR_AP_INVOICE_DTLS, XLA_DISTRIBUTION_LINKS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 831.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  INVOICE_QTY
from
  CMR_AP_INVOICE_DTLS caid
  , XLA_DISTRIBUTION_LINKS xdl
where
  xdl.ae_header_id                = A.ae_header_id
and xdl.ae_line_num               = A.AE_LINE_NUM
and xdl.event_id                  = A.event_id
and xdl.application_id            = A.application_id
and xdl.ROUNDING_CLASS_CODE       = 'ACCRUAL'
and xdl.SOURCE_DISTRIBUTION_TYPE  ='AP_INV_DIST'
and xdl.ALLOC_TO_ENTITY_CODE      ='AP_INVOICES'
-- and xdl.APPLIED_TO_DIST_ID_NUM_1  =caid.PO_DISTRIBUTION_ID
and xdl.SOURCE_DISTRIBUTION_ID_NUM_1  =caid.EXTERNAL_SYSTEM_REF_ID
and caid.INVOICE_DISTRIBUTION_TYPE='ACCRUAL'
AND a.ae_header_id =34880
and AE_LINE_NUM=1