-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_SYSTEM_ITEMS_ALL_V, FND_ATTACHED_DOCUMENTS, FND_DOCUMENTS_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 651.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  a.attached_document_id
  , a.creation_date
  , a.document_id
  , a.entity_name
  , a.pk1_value AS organization_id
  ,-- Inventory Org ID
  c.organization_code
  , a.pk2_value AS inventory_item_id
  ,-- Inventory Item ID
  c.item_number
  , a.category_name
  , a.enterprise_id
  , b.description
  , b.title
  , b.file_name
  , b.url
  , b.dm_folder_path
  , b.dm_document_id
  , b.dm_repository
FROM
  fusion.fnd_attached_documents a
  , fusion.fnd_documents_tl b
  , fusion.egp_system_items_all_v c
WHERE
  a.document_id     = b.document_id
AND b.language      = 'US'
AND a.entity_name   = 'ITEM_ENTITY'
AND a.category_name = 'IMAGE'
AND a.pk2_value     = c.inventory_item_id
AND a.pk1_value     = c.organization_id
ORDER BY
  c.organization_code
  , c.item_number