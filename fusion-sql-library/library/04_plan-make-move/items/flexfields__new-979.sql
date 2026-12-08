-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 979.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
 SELECT
             distinct
            , e.attribute_char1 MD_Packaging_Types

 FROM
              EGO_ITEM_EFF_B e
 WHERE
              UPPER(e.context_code) IN ( 'MD_PACKAGING_TYPES' )
              AND implementation_date IS NOT NULL
              -- AND organization_id               = :p_morg
              AND acd_type = 'PROD'
              AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)