-- ============================================================
-- REPORT  : Invoices (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_ATTACHED_DOCUMENTS, FND_DOCUMENTS_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 17.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  fdt.dm_document_id
FROM
  fnd_attached_documents fad
  , fnd_documents_tl     fdt
WHERE
  fad.entity_name   = 'AP_INVOICES_ALL'
AND fad.pk1_value   = AIA.INVOICE_ID
AND fdt.document_id = fad.document_id
AND fdt.language    = 'US'