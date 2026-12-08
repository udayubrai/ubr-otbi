-- ============================================================
-- REPORT  : Purchase Orders Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_ACTION_HISTORY, PO_HEADERS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 361.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  MIN(pah.ACTION_DATE)
, ph.segment1
FROM
  po_action_history pah
, po_headers_all    ph
WHERE
  pah.action_code   = 'ACCEPT'
  AND pah.OBJECT_ID = ph.po_header_id
group by
  segment1