-- ============================================================
-- REPORT  : Shipments (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_ATTACHED_DOCUMENTS, FND_DOCUMENTS_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Nov 24/new 39.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Comments AS
(
  select
    FAD.PK1_VALUE
    , FDt.TITLE
  from
    fnd_attached_documents FAD
    , fnd_documents_tl FDt
  where
    ENTITY_NAME    ='WshNewDeliveries'
  and CATEGORY_NAME='MISC' fad.document_id = FDt.document_id
  AND FDt.language = 'US' )