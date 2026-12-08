-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_SYSTEM_ITEMS_VL, FND_ATTACHED_DOCUMENTS, FND_DOCUMENTS_VL, FND_PROFILE_OPTION_VALUES, FND_PROFILE_OPTIONS_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 652.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  ItemBasePEO.item_number
  , ItemBasePEO.description
  , ItemBasePEO.organization_id
  , (
    SELECT
      (
        SELECT
          profile_option_value
        FROM
          fnd_profile_option_values
        WHERE
          profile_option_id IN
          (
            SELECT
              profile_option_id
            FROM
              fnd_profile_options_vl
            where
              profile_option_name = 'EGP_UCM_URL'))||'/cs/idcplg'||'?IdcService=GET_FILE&dID='||
      (
        SELECT
          dm_version_number
        FROM
          fnd_documents_vl
        WHERE
          document_id =
          (
            SELECT
              document_id
            FROM
              fnd_attached_documents
            WHERE
              pk1_value       = To_Char(ItemBasePEO.organization_id)
            AND pk2_value     = To_Char(ItemBasePEO.inventory_item_id)
            AND CATEGORY_NAME = 'IMAGE'
            AND ROWNUM        = 1))
    FROM
      dual) AS IMAGE
FROM
  egp_system_items_vl ItemBasePEO
WHERE 1=1
  and ItemBasePEO.item_number = '200BH1100'
 